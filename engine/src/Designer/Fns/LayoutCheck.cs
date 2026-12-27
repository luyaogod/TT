using System;
using System.Collections;
using System.Collections.Generic;
using System.Xml.Linq;
using Newtonsoft.Json.Linq;
using DS = TzsCli.Designer.Session;

namespace TzsCli.Designer.Fns
{
    /// <summary>
    /// Read-only TT layout lint. This is deliberately NOT the designer's validate:
    /// validate answers whether the native model/rules accept a form; it does not look at Table
    /// column semantics. The rules here come from the designer's own layout implementation:
    ///   * TableTemplate renders every direct child of a Table/Tree as a column, while the real
    ///     database drag path filters Label companions out at a Table/Tree drop point;
    ///   * XmlElement.MeasurePos derives a Table column's posX from child order and width;
    ///   * the save path must persist the model's order and derived attributes, not stale text.
    /// Findings are returned as data (the RPC is still ok:true). Nothing is repaired or written.
    /// </summary>
    public static class LayoutCheck
    {
        public static object Run(DS s0, JObject a) {
            DS s = Session.Resolve(s0, a);
            object formNode = Reflect.Prop(s.Si, "FormNode");
            if (formNode == null) throw new TzsError("internal", "句柄没有 FormNode，不能检查布局");
            FormWriter w = Session.Layout(s);

            var paths = new List<string>();
            var els = new List<object>();
            string start = (w.Index.All.Count > 0 ? w.Index.All[0].Name : "managedform")
                + "/" + DS.Seg(formNode);
            DS.CollectAll(formNode, start, paths, els);

            var errors = new JArray();
            var warnings = new JArray();
            int tableCount = 0, columnCount = 0;

            for (int i = 0; i < els.Count; i++) {
                object container = els[i];
                string tag = TagOf(container);
                if (tag != "Table" && tag != "Tree") continue;
                if (tag == "Table") tableCount++;
                string containerPath = paths[i];
                List<object> children = Children(container);
                int expectedX = 0;
                for (int j = 0; j < children.Count; j++) {
                    object child = children[j];
                    string name = NameOf(child);
                    string childTag = TagOf(child);
                    string childPath = containerPath + "/" + (name ?? childTag);

                    if (childTag == "Label") {
                        Add(errors, "LABEL_COLUMN", childPath, name,
                            tag + " 的直接子项是 Label；TableTemplate 会把每个直接子项渲染为一列，"
                            + "配套 Label 应留在容器外。");
                    }

                    if (tag == "Table") {
                        columnCount++;
                        string actualX = Raw(child, "posX");
                        if (!string.Equals(actualX, expectedX.ToString(), StringComparison.Ordinal)) {
                            JObject f = Finding("COLUMN_X_DRIFT", childPath, name,
                                "Table 列的 posX 与子节点顺序推导值不一致：按当前列序和列宽应为 "
                                + expectedX + "，实际为 " + (actualX ?? "<缺失>")
                                + "。显示列顺序由子节点顺序决定；请用 move 调序并从模型重同步，不要用 posX 代改顺序。");
                            f["expected"] = expectedX;
                            if (actualX != null) f["actual"] = actualX;
                            warnings.Add(f);
                        }
                        expectedX += GridWidth(child);

                        string actualY = Raw(child, "posY");
                        int y;
                        if (!string.IsNullOrEmpty(actualY) && int.TryParse(actualY, out y) && y != 0) {
                            JObject f = Finding("COLUMN_Y_NONZERO", childPath, name,
                                "Table 列的 posY 为 " + actualY + "，偏离标准 Table 列布局约定 0。"
                                + "Designer 预览按列模板横向排列，不读 posY；这通常表示坐标已被误改。");
                            f["actual"] = actualY;
                            warnings.Add(f);
                        }
                    }
                }

                ElementSpan span = w.Index.ByPath(containerPath);
                if (span == null) {
                    Add(errors, "MODEL_TEXT_CONTAINER_MISSING", containerPath, NameOf(container),
                        "句柄模型里有这个 " + tag + "，但待保存的 .4fd 文本里没有对应容器；模型与文本已分叉。");
                    continue;
                }

                CompareText(w, tag, container, containerPath, children, span, errors, warnings);
            }

            var res = new JObject();
            res["clean"] = errors.Count == 0 && warnings.Count == 0;
            res["errors"] = errors;
            res["warnings"] = warnings;
            res["errorCount"] = errors.Count;
            res["warningCount"] = warnings.Count;
            res["tableCount"] = tableCount;
            res["columnCount"] = columnCount;
            res["scope"] = "tt-layout-lint";
            res["readOnly"] = true;
            res["note"] = "只读检查，不改模型、不改文件、不调用原生 validate。"
                + "LABEL_COLUMN / MODEL_TEXT_*_DRIFT 是 error；派生坐标偏差是 warning。";
            return res;
        }

        static void CompareText(FormWriter w, string tag, object container, string containerPath,
                                List<object> children, ElementSpan span, JArray errors, JArray warnings) {
            bool sameMembers = children.Count == span.Children.Count;
            var modelNames = new JArray();
            var textNames = new JArray();
            int n = Math.Max(children.Count, span.Children.Count);
            for (int i = 0; i < n; i++) {
                string mn = i < children.Count ? (NameOf(children[i]) ?? TagOf(children[i])) : null;
                string tn = i < span.Children.Count ? (span.Children[i].Name ?? span.Children[i].Tag) : null;
                if (mn != null) modelNames.Add(mn);
                if (tn != null) textNames.Add(tn);
                if (!string.Equals(mn, tn, StringComparison.Ordinal)) sameMembers = false;
            }
            if (!sameMembers) {
                JObject f = Finding("MODEL_TEXT_CHILD_DRIFT", containerPath, NameOf(container),
                    "模型里的 " + tag + " 直接子节点顺序与待保存的 .4fd 文本不一致；"
                    + "save 会写文本顺序。请先修结构写回并从模型重新同步后再保存。");
                f["modelChildren"] = modelNames;
                f["textChildren"] = textNames;
                errors.Add(f);
                return;
            }

            // Tree's stock coordinates are sparse (columns can omit posX); the derived-X rule is
            // Table-specific. Order is still checked for both because both render Nodes as columns.
            if (tag != "Table") return;
            for (int i = 0; i < children.Count; i++) {
                object child = children[i];
                XElement textEl = SpanElement(w, span.Children[i]);
                if (textEl == null) {
                    Add(errors, "MODEL_TEXT_ATTRIBUTE_UNREADABLE", containerPath + "/" + DS.Seg(child),
                        NameOf(child), "无法读取 .4fd 中该列的开始标签，不能验证派生坐标是否已写回。");
                    continue;
                }
                string modelX = Raw(child, "posX");
                string modelY = Raw(child, "posY");
                string textX = (string)textEl.Attribute("posX");
                string textY = (string)textEl.Attribute("posY");
                if (string.Equals(modelX, textX, StringComparison.Ordinal)
                    && string.Equals(modelY, textY, StringComparison.Ordinal)) continue;
                string childPath = containerPath + "/" + DS.Seg(child);
                JObject f = Finding("MODEL_TEXT_ATTR_DRIFT", childPath, NameOf(child),
                    "模型与待保存的 .4fd 中该列坐标不同；save 会保留文本中的旧坐标。"
                    + "请让结构命令从命令后的模型同步布局属性后再保存。");
                f["model"] = new JObject { { "posX", modelX }, { "posY", modelY } };
                f["text"] = new JObject { { "posX", textX }, { "posY", textY } };
                errors.Add(f);
            }
        }

        static XElement SpanElement(FormWriter w, ElementSpan sp) {
            try {
                string raw = w.Index.Text.Substring(sp.OpenStart, sp.OpenEnd - sp.OpenStart);
                if (sp.SelfClosing) return XElement.Parse(raw);
                return XElement.Parse(raw + "</" + sp.Tag + ">");
            } catch {
                return null;
            }
        }

        static List<object> Children(object el) {
            var list = new List<object>();
            var nodes = Reflect.Prop(el, "Nodes") as IEnumerable;
            if (nodes != null) foreach (object c in nodes) list.Add(c);
            return list;
        }

        static string TagOf(object el) { return Reflect.S(Reflect.Prop(el, "NodeName")); }

        static string NameOf(object el) {
            object n = Reflect.Prop(el, "Name");
            return n == null ? null : n.ToString();
        }

        static string Raw(object el, string attr) {
            object v = Reflect.Call(el, "GetAttribute", attr);
            return v == null ? null : v.ToString();
        }

        static int GridWidth(object el) {
            object v = Reflect.Prop(el, "GridWidth");
            try { return v == null ? 0 : Convert.ToInt32(v); }
            catch { return 0; }
        }

        static JObject Finding(string code, string path, string name, string message) {
            var f = new JObject();
            f["code"] = code;
            f["path"] = path;
            if (name != null) f["name"] = name;
            f["message"] = message;
            return f;
        }

        static void Add(JArray into, string code, string path, string name, string message) {
            into.Add(Finding(code, path, name, message));
        }
    }
}
