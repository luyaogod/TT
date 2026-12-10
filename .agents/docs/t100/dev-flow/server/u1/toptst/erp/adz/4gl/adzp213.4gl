#+ 程式版本......: 
#
#+ 程式代碼......: adzp213
#+ 設計人員......: 
# Prog. Version..: 
#
# Program name   : adzp213.4gl
# Description    : 開窗專用:依據SQL產生開窗設定資料
# Modify         : 250603-00018#1 20250602 by 02632 : 新建程式

IMPORT os
IMPORT util
IMPORT xml

SCHEMA ds

GLOBALS "../../cfg/top_global.inc"

CONSTANT cs_field_tag_start = "<field>"
CONSTANT cs_field_tag_end = "</field>"
CONSTANT cs_table_tag_start = "<table>"
CONSTANT cs_table_tag_end = "</table>"
CONSTANT cs_wc_tag_start = "<wc>"
CONSTANT cs_wc_tag_end = "</wc>"
CONSTANT cs_inwc_tag_start = "<inwc>"
CONSTANT cs_inwc_tag_end = "</inwc>"

DEFINE ga_tag_list ARRAY[8] OF STRING

DEFINE ga_sql_sample DYNAMIC ARRAY OF RECORD
                     seq  LIKE gzcb_t.gzcb002,   #序號
                     desc LIKE gzcbl_t.gzcbl004, #說明
                     sql  LIKE gzcb_t.gzcb014    #範例SQL
                     END RECORD

DEFINE ga_global_var DYNAMIC ARRAY OF RECORD
                     symbol LIKE gzcb_t.gzcb002,  #變數
                     desc   LIKE gzcbl_t.gzcbl004 #說明
                     END RECORD

DEFINE ga_not_allowed_tags DYNAMIC ARRAY OF RECORD
                           tag  LIKE gzcb_t.gzcb002,  #標籤
                           desc LIKE gzcbl_t.gzcbl004 #說明
                           END RECORD

DEFINE gs_rq_id STRING #r.q的編號
DEFINE gs_dgenv STRING

CONSTANT cs_select = "select"
CONSTANT cs_distinct = "distinct"
CONSTANT cs_from = "from"
CONSTANT cs_where = "where"
CONSTANT cs_order = "order"

CONSTANT cs_bracket_l = "("
CONSTANT cs_bracket_r = ")"
CONSTANT cs_tag_l = "<"
CONSTANT cs_tag_r = ">"
CONSTANT cs_dot = "."
CONSTANT cs_space = " "
CONSTANT cs_square_bracket_l = "["
CONSTANT cs_square_bracket_r = "]"
CONSTANT cs_arg = "arg"
CONSTANT cs_between = "between"

CONSTANT ci_max_loop_cnt = 30 #限制最大迴圈數,避免無窮迴圈.
CONSTANT ci_max_before_arg_len = 15 #取得arg之前的字串,最多15個字,抓錯就算了.

DEFINE gjson_map util.JSONObject #SUBQUERY的取替代暫存器.

DEFINE ga_field_list DYNAMIC ARRAY OF RECORD
                     show_seq    LIKE dzcc_t.dzcc002,   #顯現順序
                     field_id    LIKE dzcc_t.dzcc003,   #欄位編號
                     field_name  LIKE dzebl_t.dzebl003, #欄位名稱
                     widget      LIKE dzcc_t.dzcc004,   #顯示控件:取自adzi150
                     is_return   LIKE dzcc_t.dzcc005,   #是否回傳:Y
                     data_case   LIKE dzcc_t.dzcc006,   #資料大小寫:取自adzi150
                     table_alias LIKE dzcc_t.dzcc008,   #對應表格別名
                     cust_flag   LIKE dzcc_t.dzcc009,   #客製
                     format      LIKE dzcc_t.dzcc010    #顯示格式:取自adzi150
                     END RECORD

TYPE T_FIELD_INFO RECORD
                  field_name LIKE dzebl_t.dzebl003, #欄位名稱
                  field_type LIKE dzeb_t.dzeb006,   #欄位屬性 #arg使用.
                  widget     LIKE dzcc_t.dzcc004,   #顯示控件
                  data_case  LIKE dzcc_t.dzcc006,   #資料大小寫
                  format     LIKE dzcc_t.dzcc010    #顯示格式
                  END RECORD

DEFINE ga_arg_list DYNAMIC ARRAY OF RECORD
                   arg_seq     LIKE dzcb_t.dzcb002,   #參數順序
                   arg_name    LIKE dzcb_t.dzcb003,   #參數名稱
                   arg_desc    LIKE dzcbl_t.dzcbl004, #參數說明
                   date_format LIKE dzcb_t.dzcbstus   #轉換日期格式
                   END RECORD

MAIN
   DEFINE lw_window   ui.Window,
          ls_cfg_path STRING,
          ls_4st_path STRING,
          ls_img_path STRING

   CALL cl_tool_init()

   LET gs_rq_id = ARG_VAL(2)

   IF gs_rq_id.getLength()=0 THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = "adz-00876" #執行此程式需要 %1 個參數!
      LET g_errparam.replace[1] = '1'
      LET g_errparam.popup = TRUE
      CALL cl_err()
      RETURN
   END IF

   OPEN WINDOW w_adzp213 WITH FORM cl_ap_formpath("adz","adzp213") ATTRIBUTE(STYLE="openwin")

   CALL cl_ui_wintitle(1) 

   CALL cl_load_4ad_interface(NULL)

   LET lw_window = ui.Window.getCurrent()
   LET ls_img_path = os.Path.join(os.Path.join(FGL_GETENV("RES"), "img"), "ui")
   CALL lw_window.setImage(os.Path.join(os.Path.join(ls_img_path, "logo"), "dsc_logo.ico"))

   LET ls_cfg_path = os.Path.join(FGL_GETENV("ERP"), "cfg")
   LET ls_4st_path = os.Path.join(os.Path.join(os.Path.join(ls_cfg_path, "4st"), g_lang), "designer.4st")
   CALL ui.Interface.loadStyles(ls_4st_path)

   CALL adzp213_init()

   CALL adzp213_ui_dialog()
   
   CLOSE WINDOW w_adzp213
END MAIN

PRIVATE FUNCTION adzp213_init()
   DEFINE ls_sql STRING,
          li_i   SMALLINT,
          li_j   SMALLINT,
          li_k   SMALLINT
   DEFINE la_scc_210     DYNAMIC ARRAY OF RECORD
                         no   LIKE gzcb_t.gzcb002,   #編號
                         desc LIKE gzcbl_t.gzcbl004  #說明
                         END RECORD,
          ls_desc        STRING,
          li_bracket_idx SMALLINT,
          ls_var         STRING,
          ls_var_desc    STRING
   DEFINE la_scc_404     DYNAMIC ARRAY OF RECORD
                         no   LIKE gzcb_t.gzcb002,   #編號
                         desc LIKE gzcbl_t.gzcbl004  #說明
                         END RECORD,
          li_tag_idx     SMALLINT,
          ls_tag         STRING,
          ls_tag_desc    STRING

   LET gs_dgenv = FGL_GETENV("DGENV") CLIPPED

   LET ga_tag_list[1] = cs_field_tag_start
   LET ga_tag_list[2] = cs_field_tag_end
   LET ga_tag_list[3] = cs_table_tag_start
   LET ga_tag_list[4] = cs_table_tag_end
   LET ga_tag_list[5] = cs_wc_tag_start
   LET ga_tag_list[6] = cs_wc_tag_end
   LET ga_tag_list[7] = cs_inwc_tag_start
   LET ga_tag_list[8] = cs_inwc_tag_end

   LET ls_sql = "SELECT gzcb002,gzcbl004,gzcb014",
                "  FROM gzcb_t",
                "  LEFT JOIN gzcbl_t ON gzcbl001 = gzcb001 AND gzcbl002 = gzcb002 AND gzcbl003 = '",g_lang,"'",
                " WHERE gzcb001 = '408'",
                " ORDER BY gzcb002"
   PREPARE prep_408 FROM ls_sql
   DECLARE curs_408 CURSOR FOR prep_408

   LET li_i = 1
   FOREACH curs_408 INTO ga_sql_sample[li_i].*
      LET li_i = li_i + 1
   END FOREACH
   CALL ga_sql_sample.deleteElement(li_i)
   
   LET ls_sql = "SELECT gzcb002,gzcbl004",
                "  FROM gzcb_t",
                "  LEFT JOIN gzcbl_t ON gzcbl001 = gzcb001 AND gzcbl002 = gzcb002 AND gzcbl003 = '",g_lang,"'",
                " WHERE gzcb001 = '210'",
                " ORDER BY gzcb002"
   PREPARE prep_210 FROM ls_sql
   DECLARE curs_210 CURSOR FOR prep_210

   LET li_j = 1
   FOREACH curs_210 INTO la_scc_210[li_j].*
      LET li_j = li_j + 1
   END FOREACH
   CALL la_scc_210.deleteElement(li_j)

   FOR li_j = 1 TO la_scc_210.getLength()
      LET ls_desc = la_scc_210[li_j].desc
      LET li_bracket_idx = ls_desc.getIndexOf(cs_bracket_l, 1)
      IF li_bracket_idx > 0 THEN #NOTE:以這個SCC的資料來看,肯定會有左括號,主要是程式寫法的習慣.
         LET ls_var = ls_desc.subString(1, li_bracket_idx-1)
         LET ls_var_desc = ls_desc.subString(li_bracket_idx+1, ls_desc.getLength())
         LET ga_global_var[li_j].symbol = ls_var
         LET ga_global_var[li_j].desc = ls_var_desc
      END IF
   END FOR

   LET ls_sql = "SELECT gzcb002,gzcbl004",
                "  FROM gzcb_t",
                "  LEFT JOIN gzcbl_t ON gzcbl001 = gzcb001 AND gzcbl002 = gzcb002 AND gzcbl003 = '",g_lang,"'",
                " WHERE gzcb001 = '404'", #開窗SQL專用標籤.
                " ORDER BY gzcb002"
   PREPARE prep_404 FROM ls_sql
   DECLARE curs_404 CURSOR FOR prep_404

   LET li_k = 1
   FOREACH curs_404 INTO la_scc_404[li_k].*
      LET li_k = li_k + 1
   END FOREACH
   CALL la_scc_404.deleteElement(li_k)

   FOR li_k = 1 TO la_scc_404.getLength()
      LET ls_desc = la_scc_404[li_k].desc
      LET li_tag_idx = ls_desc.getIndexOf(cs_tag_r, 1)
      IF li_tag_idx > 0 THEN #NOTE:以這個SCC的資料來看,肯定會有右標籤符號,主要是程式寫法的習慣.
         LET ls_tag = ls_desc.subString(1, li_tag_idx)
         LET ls_tag_desc = ls_desc.subString(li_tag_idx+1, ls_desc.getLength())
         LET ga_not_allowed_tags[li_k].tag = ls_tag
         LET ga_not_allowed_tags[li_k].desc = ls_tag_desc
      END IF
   END FOR

   LET gjson_map = util.JSONObject.create()
END FUNCTION

PRIVATE FUNCTION adzp213_ui_dialog()
   DEFINE li_sql_idx SMALLINT
   DEFINE ls_sql_text STRING,
          lb_accept   BOOLEAN, 
          lb_result   BOOLEAN,
          ls_rq_sql   STRING

   LET lb_result = FALSE
   LET lb_accept = FALSE

   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
      DISPLAY ARRAY ga_sql_sample TO sr_sql_sample.*
         BEFORE ROW
            LET li_sql_idx = ARR_CURR()
            DISPLAY ga_sql_sample[li_sql_idx].sql TO txt_sql_sample      
      END DISPLAY

      DISPLAY ARRAY ga_global_var TO sr_global_var.*
      END DISPLAY
      
      DISPLAY ARRAY ga_not_allowed_tags TO sr_tag_list.*
      END DISPLAY
      
      INPUT ls_sql_text FROM txt_sql
      END INPUT

      ON ACTION accept
         CALL adzp213_parse_sql(ls_sql_text) RETURNING lb_result,ls_rq_sql

         IF lb_result THEN
            LET lb_accept = TRUE
            EXIT DIALOG
         END IF

      ON ACTION exit
         LET lb_accept = FALSE
         EXIT DIALOG

      ON ACTION cancel
         LET lb_accept = FALSE
         EXIT DIALOG
   END DIALOG

   #將SQL寫入暫存檔,讓r.q重新讀取.
   IF lb_accept THEN
      CALL adzp213_save_file(ls_rq_sql, "Y") #要解析.
   ELSE
      CALL adzp213_save_file(ls_rq_sql, "N") #放棄.
   END IF
END FUNCTION

#解析完整SQL.
PRIVATE FUNCTION adzp213_parse_sql(ps_sql_text)
   DEFINE ps_sql_text STRING
   DEFINE ls_lower    STRING,
          lb_result   BOOLEAN,
          ls_range    STRING,
          ls_new_text STRING
   DEFINE sb_range   base.StringBuffer,
          li_map_cnt SMALLINT,
          li_i       SMALLINT,
          ls_map_key STRING
   DEFINE ls_rq_field STRING,
          ls_rq_table STRING,
          ls_rq_where STRING,
          ls_rq_order STRING 
   DEFINE lb_return BOOLEAN,
          ls_rq_sql STRING

   LET lb_return = TRUE
   LET ls_rq_sql = ""
   
   LET ls_lower = ps_sql_text.toLowerCase() #轉換成小(大)寫在判斷上比較單純.

   CALL adzp213_before_parse_sql(ls_lower) RETURNING lb_result
   IF NOT lb_result THEN
      LET lb_return = FALSE
      RETURN lb_return,ls_rq_sql
   END IF

   #1-1.SELECT到FROM之間為'欄位'(<field>)清單.
   CALL adzp213_parse_sql_text(ps_sql_text, cs_select, cs_from) RETURNING lb_result,ls_range,ls_new_text
   #1-2.解析欄位資訊.
   CALL adzp213_parse_field(ls_range) RETURNING lb_result,ls_range

   IF lb_result THEN
      #1-3.組合成r.q的標籤格式:SELECT DISTINCT <field> ~ </field>.
      LET ls_rq_field = "SELECT DISTINCT ",cs_field_tag_start,ls_range,cs_field_tag_end
   END IF

   INITIALIZE ga_arg_list TO NULL

   IF lb_result THEN
      #2-1.若找到WHERE之前存在SUBQUERY,則先替換為簡單字串([[table]])再解析,這樣比較單純.
      CALL adzp213_parse_table(ls_new_text) RETURNING ls_new_text
      #2-2.FROM到WHERE之間的SQL為<table>範圍.
      CALL adzp213_parse_sql_text(ls_new_text, cs_from, cs_where) RETURNING lb_result,ls_range,ls_new_text

      IF lb_result THEN
         LET li_map_cnt = gjson_map.getLength()

         IF li_map_cnt > 0 THEN
            #2-3.最後再還原.
            LET sb_range = base.StringBuffer.create()
            CALL sb_range.append(ls_range)
      
            FOR li_i = 1 TO li_map_cnt
               LET ls_map_key = gjson_map.name(li_i)
               CALL sb_range.replace(ls_map_key, gjson_map.get(ls_map_key), 1)
            END FOR

            LET ls_range = sb_range.toString()
         END IF
         
         #2-4.組合成r.q的標籤格式:FROM <table> ~ </table>.
         LET ls_rq_table = "  FROM ",cs_table_tag_start,ls_range,cs_table_tag_end

         #2-5.在<table>範圍內解析參數設定.
         CALL adzp213_parse_arg(ls_range)
      END IF
   END IF

   IF lb_result THEN
      #3-1.WHERE到ORDER BY之間的SQL為<wc>範圍.
      CALL adzp213_parse_sql_text(ls_new_text, cs_where, cs_order) RETURNING lb_result,ls_range,ls_new_text

      IF lb_result THEN
         #3-2.組合成r.q的標籤格式:WHERE <wc>itbgent = :ENT</wc><inwc></inwc>.
         LET ls_rq_where = " WHERE ",cs_wc_tag_start,ls_range,cs_wc_tag_end
         LET ls_rq_where = ls_rq_where,cs_inwc_tag_start,cs_inwc_tag_end

         #2-5.在<where>範圍內解析參數設定.
         CALL adzp213_parse_arg(ls_range)
      END IF
   END IF
   
   IF lb_result THEN
      #4.最後剩下來的ls_new_text肯定是ORDER BY.
      LET ls_rq_order = ls_new_text
   END IF

   IF lb_result THEN
      #5.組合成完整的r.q標籤SQL.
      LET ls_rq_sql = ls_rq_field,"\n",
                      ls_rq_table,"\n",
                      ls_rq_where,"\n",
                      ls_rq_order
   END IF
   
   DISPLAY "[DEBUG]adzp213_parse_sql:ls_rq_sql="
   DISPLAY ls_rq_sql,"<<"

   RETURN lb_return,ls_rq_sql
END FUNCTION

#解析SQL內容.
PRIVATE FUNCTION adzp213_parse_sql_text(ps_sql_text, ps_skey, ps_ekey)
   DEFINE ps_sql_text STRING, #原始SQL內容.
          ps_skey     STRING, #解析之起始關鍵字.
          ps_ekey     STRING  #解析之截止關鍵字.
   DEFINE tok_text     base.StringTokenizer,
          ls_text      STRING, #最後解析結果要使用原始SQL內容.
          ls_text_trim STRING
   DEFINE ls_lower     STRING,
          tok_lower    base.StringTokenizer,
          ls_line      STRING,
          ls_line_trim STRING,
          li_line_no   SMALLINT
   DEFINE lb_start      BOOLEAN,
          li_skey_idx   SMALLINT,
          ls_range      STRING,
          li_range_line SMALLINT
   DEFINE lb_end         BOOLEAN,
          li_ekey_idx    SMALLINT,
          ls_before_ekey STRING,
          ls_after_ekey  STRING
   DEFINE lb_return   BOOLEAN,
          ls_new_text STRING 

   LET lb_return = TRUE
   
   LET li_line_no = 0
   LET lb_start = FALSE
   LET lb_end = FALSE
   LET ls_range = ""

   LET tok_text = base.StringTokenizer.create(ps_sql_text, "\n")

   LET ls_lower = ps_sql_text.toLowerCase() #轉換成小(大)寫在判斷上比較單純.
   LET tok_lower = base.StringTokenizer.create(ls_lower, "\n")

   WHILE tok_lower.hasMoreTokens()
      LET ls_text = tok_text.nextToken()
      LET ls_text_trim = ls_text.trim()

      LET ls_line = tok_lower.nextToken()

      IF lb_end THEN #只要解析完畢,就開始組合還未解析的SQL內容,以提供給後續解析使用.
         IF ls_text_trim.getLength() > 0 THEN 
            IF ls_new_text.getLength() > 0 THEN
               LET ls_new_text = ls_new_text,"\n",ls_text
            ELSE
               LET ls_new_text = ls_text
            END IF
         END IF

         CONTINUE WHILE
      END IF

      #LET ls_text = ls_text.trim() #NOTE:不能轉小寫.
      LET ls_line_trim = ls_line.trim() #NOTE:只用來判斷字串長度使用.
      LET li_line_no = li_line_no + 1
   
      IF ls_line_trim.getLength() = 0 THEN
         CONTINUE WHILE
      END IF

      IF NOT lb_start THEN
         LET li_skey_idx = ls_line.getIndexOf(ps_skey, 1)
         IF li_skey_idx > 0 THEN
            LET lb_start = TRUE
            LET li_range_line = li_line_no #此設定是為了判斷ps_skey和ps_ekey是否在同一行.
            
            IF ps_skey.getLength() = ls_line_trim.getLength() THEN #表示這一行單純只有ps_skey關鍵字.
               CONTINUE WHILE
            ELSE
               LET ls_range = ls_text.subString(li_skey_idx+ps_skey.getLength()+1, ls_text.getLength()) #'+1'是ps_skey後面的空格.
               LET ls_range = ls_range.trim() #這裡絕對不會是空字串.
               LET ls_text = ls_range #NOTE:不能轉小寫.
               LET ls_line = ls_range.toLowerCase() #為了際繼續判斷同一行是否有ps_ekey.
            END IF
         END IF
      END IF

      IF lb_start THEN
         LET li_ekey_idx = ls_line.getIndexOf(ps_ekey, 1)
         IF li_ekey_idx = 0 THEN
            IF li_line_no = li_range_line THEN
               LET ls_range = ls_text #這裡其實可以不用重新設定,只是為了方便閱讀.
            ELSE
               IF ls_text_trim.getLength() > 0 THEN
                  LET ls_range = ls_range,"\n",ls_text
               END IF
            END IF
         END IF

         IF li_ekey_idx > 0 THEN
            IF ps_ekey.getLength() = ls_line_trim.getLength() THEN #表示這一行單純只有ps_ekey關鍵字.
               LET lb_end = TRUE
            END IF

            IF li_line_no = li_range_line THEN
               LET ls_range = ls_text.subString(1, li_ekey_idx-1) 

               LET lb_end = TRUE
               LET ls_after_ekey = ls_text.subString(li_ekey_idx, ls_text.getLength()) #NOTE:要保留ps_ekey給下個解析使用.
               LET ls_new_text = ls_after_ekey #用ls_after_ekey只是為了可讀性.
            ELSE
               LET ls_before_ekey = ls_text.subString(1, li_ekey_idx-1)   
               IF ls_before_ekey.getLength() > 0 THEN
                  LET ls_range = ls_range," ",ls_before_ekey
               END IF

               LET lb_end = TRUE
               LET ls_after_ekey = ls_text.subString(li_ekey_idx, ls_text.getLength()) #NOTE:要保留ps_ekey給下個解析使用.
               LET ls_new_text = ls_after_ekey #用ls_after_ekey只是為了可讀性.
            END IF
         END IF        
      END IF
   END WHILE

   RETURN lb_return,ls_range,ls_new_text
END FUNCTION

#解析完整SQL之前的檢查.
#NOTE:此時傳進來的參數是轉小寫的SQL.
PRIVATE FUNCTION adzp213_before_parse_sql(ps_lower)
   DEFINE ps_lower STRING
   DEFINE li_i SMALLINT 
   DEFINE lb_return BOOLEAN

   LET lb_return = TRUE

   FOR li_i = 1 TO ga_tag_list.getLength()
      IF ps_lower.getIndexOf(ga_tag_list[li_i], 1) > 0 THEN #既然要解析,就不能有開窗原本的標籤.
         LET lb_return = FALSE
         EXIT FOR
      END IF
   END FOR

   IF NOT lb_return THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = "adz-01883" #SQL內有起訖標籤,無法解析.
      LET g_errparam.popup = TRUE
      CALL cl_err()
   END IF

   IF lb_return THEN
      #檢查是否有ORDER BY.
      IF ps_lower.getIndexOf(cs_order, 1) = 0 THEN
         LET lb_return = FALSE

         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = "adz-00715" #SQL指令必須包含ORDER BY語法.
         LET g_errparam.popup = TRUE
         CALL cl_err()
      END IF
   END IF

   RETURN lb_return
END FUNCTION

#解析欄位資訊.
#NOTE:檢查的範圍(參數)都是原始SQL內容.
PRIVATE FUNCTION adzp213_parse_field(ps_range)
   DEFINE ps_range STRING #傳入原始字串.
   DEFINE li_bracket_idx  SMALLINT,
          ls_lower_field  STRING,
          li_distinct_idx SMALLINT
   DEFINE sb_range       base.StringBuffer,
          l_token        base.StringTokenizer,
          ls_field       STRING,
          li_n           SMALLINT, #for ga_field_list
          li_dot_idx     SMALLINT,
          ls_table_alias STRING,
          ls_pure_field  STRING,
          li_space_idx   SMALLINT
   DEFINE ls_sql        STRING,
          li_cnt        SMALLINT,
          ls_msg        STRING,
          lr_field_info T_FIELD_INFO
   DEFINE lb_return BOOLEAN,
          ls_fields STRING 

   LET lb_return = TRUE
   LET ls_fields = NULL

   LET ps_range = ps_range.toLowerCase() #NOTE:(別名.)欄位都轉小寫比較單純.至於其他地方就維持原本格式.

   #1.先檢查'select'範圍內是否存在(左)括號:有括號就不對.
   LET li_bracket_idx = ps_range.getIndexOf(cs_bracket_l, 1)
   IF li_bracket_idx > 0 THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = "adz-01884" #SELECT範圍內有括號,無法解析.
      LET g_errparam.popup = TRUE
      CALL cl_err()

      LET lb_return = FALSE
      RETURN lb_return,ls_fields
   END IF

   #2.只有r.t內的欄位,才會寫入dzcc_t(開窗顯現設定表格)內.
   INITIALIZE ga_field_list TO NULL

   LET sb_range = base.StringBuffer.create()
   CALL sb_range.append(ps_range)
   CALL sb_range.replace("\n", "", 0) #NOTE:解決'\n'和欄位編號相連而造成判斷錯誤的問題.
   LET ps_range = sb_range.toString() 

   LET l_token = base.StringTokenizer.create(ps_range, ",")

   WHILE l_token.hasMoreTokens()
      LET ls_field = l_token.nextToken()
   
      #這裡先替除'DISTINCT',後續處理比較單純.
      LET ls_lower_field = ls_field.toLowerCase()
      LET li_distinct_idx = ls_lower_field.getIndexOf(cs_distinct, 1)
      IF li_distinct_idx > 0 THEN
         LET ls_field = ls_field.subString(li_distinct_idx+cs_distinct.getLength(), ls_field.getLength())
      END IF

      LET ls_field = ls_field.trim() #例如a.dzaf001 prog_id

      IF ls_field.getLength() = 0 THEN
         CONTINUE WHILE
      END IF

      LET li_dot_idx = ls_field.getIndexOf(cs_dot, 1)
      IF li_dot_idx > 0 THEN
         LET ls_table_alias = ls_field.subString(1, li_dot_idx-1) #例如a
         LET ls_table_alias = ls_table_alias.trim()

         LET ls_pure_field = ls_field.subString(li_dot_idx+1, ls_field.getLength()) #例如dzaf001 prog_id
         LET ls_pure_field = ls_pure_field.trim()

         LET li_space_idx = ls_pure_field.getIndexOf(cs_space, 1)
         IF li_space_idx > 0 THEN
            LET ls_pure_field = ls_pure_field.subString(1, li_space_idx-1) #例如dzaf001
         END IF
      ELSE
         LET ls_table_alias = ""
         LET ls_pure_field = ls_field
      END IF

      #檢查欄位編號是否唯一.
      LET ls_sql = "SELECT COUNT(1)",
                   "  FROM dzeb_t",
                   " WHERE dzeb002 = '",ls_pure_field,"'"
      PREPARE prep_dzeb002 FROM ls_sql
      EXECUTE prep_dzeb002 INTO li_cnt

      CASE li_cnt
         WHEN li_cnt = 0
            LET ls_msg = "[INFO]adzp213_parse_field:The field '",ls_pure_field,"' does not exist."
            DISPLAY ls_msg
            CONTINUE WHILE 
         WHEN li_cnt > 1
            LET ls_msg = "[INFO]adzp213_parse_field:There are two or more tables with the same field '",ls_pure_field,"'."
            DISPLAY ls_msg
            CONTINUE WHILE 
         WHEN li_cnt = 1
            #show_seq    LIKE dzcc_t.dzcc002, #顯現順序
            #field_id    LIKE dzcc_t.dzcc003, #欄位編號
            #field_name  LIKE dzebl_t.dzebl003, #欄位名稱
            #widget      LIKE dzcc_t.dzcc004, #顯示控件:取自adzi150
            #is_return   LIKE dzcc_t.dzcc005, #是否回傳:Y
            #data_case   LIKE dzcc_t.dzcc006, #資料大小寫:取自adzi150
            #table_alias LIKE dzcc_t.dzcc008, #對應表格別名
            #cust_flag   LIKE dzcc_t.dzcc009, #客製
            #format      LIKE dzcc_t.dzcc010  #顯示格式:取自adzi150
            
            CALL adzp213_get_field_info(ls_pure_field) RETURNING lr_field_info.*
            
            LET li_n = ga_field_list.getLength() + 1
            LET ga_field_list[li_n].show_seq = li_n
            LET ga_field_list[li_n].field_id = ls_pure_field
            LET ga_field_list[li_n].field_name = lr_field_info.field_name
            LET ga_field_list[li_n].widget = lr_field_info.widget
            IF li_n = 1 THEN
               LET ga_field_list[li_n].is_return = "Y" #預設第一個欄位回傳.
            ELSE
               LET ga_field_list[li_n].is_return = "N"
            END IF
            LET ga_field_list[li_n].data_case = lr_field_info.data_case
            LET ga_field_list[li_n].table_alias = ls_table_alias
            LET ga_field_list[li_n].cust_flag = gs_dgenv
            LET ga_field_list[li_n].format = lr_field_info.format
      END CASE

      IF ls_fields IS NULL THEN
         LET ls_fields = ls_field
      ELSE
         LET ls_fields = ls_fields,",",ls_field
      END IF
   END WHILE
   
   RETURN lb_return,ls_fields
END FUNCTION

#取得欄位相關資訊.
PRIVATE FUNCTION adzp213_get_field_info(ps_field_id)
   DEFINE ps_field_id STRING
   DEFINE ls_sql     STRING,
          l_table_id LIKE dzeb_t.dzeb001 
   DEFINE lr_field_info T_FIELD_INFO

   #NOTE:ps_field_id在傳入時已經去除左右空白.

   #1.取得表格編號,欄位名稱與欄位屬性.
   LET ls_sql = "SELECT dzeb001,dzebl003,dzeb006",
                "  FROM dzeb_t",
                "  LEFT JOIN dzebl_t ON dzebl001=dzeb002 AND dzebl002='",g_lang CLIPPED,"'",
                " WHERE dzeb002 = '",ps_field_id,"'"
   PREPARE prep_dzeb001 FROM ls_sql
   EXECUTE prep_dzeb001 INTO l_table_id,lr_field_info.field_name,lr_field_info.field_type
   FREE prep_dzeb001

   #2.取得顯示控件,資料大小寫與顯示格式.
   #field_name LIKE dzebl_t.dzebl003, #欄位名稱
   #widget     LIKE dzcc_t.dzcc004,   #顯示控件
   #data_case  LIKE dzcc_t.dzcc006,   #資料大小寫
   #format     LIKE dzcc_t.dzcc010    #顯示格式
   LET ls_sql = "SELECT dzep010,dzep023,dzep021",
                "  FROM dzep_t",
                " WHERE dzep001 = '",l_table_id CLIPPED,"'",
                "   AND dzep002 = '",ps_field_id,"'" 
   PREPARE prep_dzep FROM ls_sql
   EXECUTE prep_dzep INTO lr_field_info.widget,lr_field_info.data_case,lr_field_info.format
   FREE prep_dzep

   RETURN lr_field_info.*
END FUNCTION

#解析<table>範圍:檢查WHERE之前是否存在SUBQUERY,並簡單替換.
#NOTE:檢查的範圍(參數)都是原始SQL內容.
PRIVATE FUNCTION adzp213_parse_table(ps_sql_text)
   DEFINE ps_sql_text STRING 
   DEFINE ls_lower         STRING,
          li_bracket_l_idx SMALLINT,
          li_bracket_r_idx SMALLINT,
          li_where_idx     SMALLINT 
   DEFINE li_loop_cnt      SMALLINT,
          li_spos          SMALLINT,
          li_bracket_l_cnt SMALLINT,
          li_bracket_r_cnt SMALLINT,
          li_range_l_idx   SMALLINT,
          li_range_r_idx   SMALLINT
   DEFINE li_map_cnt       SMALLINT,
          ls_map_key       STRING,
          ls_map_value     STRING,
          ls_sql_text_l    STRING,
          ls_sql_text_r    STRING,
          ls_new_text      STRING 

   LET ls_lower = ps_sql_text.toLowerCase() #轉換成小(大)寫在判斷上比較單純.

   #1.先找第1個左括號.
   LET li_bracket_l_idx = ls_lower.getIndexOf(cs_bracket_l, 1)
   #2.再找第1個where關鍵字.
   LET li_where_idx = ls_lower.getIndexOf(cs_where, 1)
   #NOTE:若有SUBQUERY,則要一直找到最後一個右括號是在WHERE之前才停止.
   IF li_bracket_l_idx > 0 THEN
      IF li_bracket_l_idx < li_where_idx THEN #表示存在SUBQUERY.
         LET li_range_l_idx = li_bracket_l_idx #先記錄最左邊括號的索引值.

         LET li_spos = li_bracket_l_idx + 1
         LET li_bracket_l_cnt = 1
         LET li_bracket_r_cnt = 0
         LET li_loop_cnt = 0

         WHILE li_loop_cnt <= ci_max_loop_cnt #防呆:避免無窮迴圈.
            LET li_bracket_l_idx = ls_lower.getIndexOf(cs_bracket_l, li_spos) 
            LET li_bracket_r_idx = ls_lower.getIndexOf(cs_bracket_r, li_spos) 
            
            IF li_bracket_l_idx > 0 THEN #以正常的SQL來判斷,在右括號還未找齊之前,左括號的'個數'有可能會提早結束.
               IF li_bracket_l_idx < li_bracket_r_idx THEN
                  LET li_spos = li_bracket_l_idx + 1 #以左括號為主繼續往下搜尋.
                  LET li_bracket_l_cnt = li_bracket_l_cnt + 1
               ELSE
                  LET li_range_r_idx = li_bracket_r_idx #記錄最右邊括號的索引值.
                  LET li_spos = li_bracket_r_idx + 1 #以右括號為主繼續往下搜尋.
                  LET li_bracket_r_cnt = li_bracket_r_cnt + 1
               END IF
            ELSE #已經沒有左括號,就單純找右括號即可.
               LET li_range_r_idx = li_bracket_r_idx #記錄最右邊括號的索引值.
               LET li_spos = li_bracket_r_idx + 1 #以右括號為主繼續往下搜尋.
               LET li_bracket_r_cnt = li_bracket_r_cnt + 1
            END IF

            IF li_bracket_l_cnt = li_bracket_r_cnt THEN
               #取得範圍後就離開迴圈.
               LET ls_map_value = ps_sql_text.subString(li_range_l_idx, li_range_r_idx)
               EXIT WHILE
            END IF

            LET li_loop_cnt = li_loop_cnt + 1
         END WHILE

         LET li_map_cnt = gjson_map.getLength() + 1
         LET ls_map_key = li_map_cnt
         LET ls_map_key = cs_square_bracket_l,ls_map_key.trim(),cs_square_bracket_r
         CALL gjson_map.put(ls_map_key, ls_map_value)

         LET ls_sql_text_l = ps_sql_text.subString(1, li_range_l_idx-1)
         LET ls_sql_text_r = ps_sql_text.subString(li_range_r_idx+1, ps_sql_text.getLength())
         LET ls_new_text = ls_sql_text_l,ls_map_key,ls_sql_text_r
         
         CALL adzp213_parse_table(ls_new_text) RETURNING ps_sql_text
      END IF
   END IF

   RETURN ps_sql_text
END FUNCTION

#解析參數設定資料.
PRIVATE FUNCTION adzp213_parse_arg(ps_range)
   DEFINE ps_range STRING
   DEFINE l_token       base.StringTokenizer,
          ls_line       STRING,
          li_loop_cnt   SMALLINT,
          li_arg_sidx   SMALLINT,
          li_arg_eidx   SMALLINT,
          ls_arg_name   STRING,
          li_n          SMALLINT, #for ga_arg_list
          li_i          SMALLINT,
          lb_exist      BOOLEAN
   DEFINE ls_before_arg  STRING,
          li_before_len  SMALLINT,
          li_between_idx SMALLINT,
          li_j           SMALLINT,
          li_k           SMALLINT,
          lc_char        CHAR(1),
          ls_tmp         STRING,
          l_token_tmp    base.StringTokenizer,
          ls_field       STRING,
          ls_sql         STRING,
          li_cnt         SMALLINT,
          lr_field_info  T_FIELD_INFO,
          ls_arg_desc    STRING,
          ls_date_format STRING
   
   LET ps_range = ps_range.toLowerCase() #NOTE:轉小寫比對比較單純.

   LET l_token = base.StringTokenizer.create(ps_range, "\n")

   WHILE l_token.hasMoreTokens()
      LET ls_line = l_token.nextToken()
      LET ls_line = ls_line.trim()
      IF ls_line.getLength() = 0 THEN
         CONTINUE WHILE
      END IF

      LET li_loop_cnt = 0

      WHILE li_loop_cnt <= ci_max_loop_cnt #防呆:避免無窮迴圈.
         LET ls_tmp = NULL
         LET ls_arg_desc = NULL 
         LET ls_date_format = NULL

         LET li_arg_sidx = ls_line.getIndexOf(cs_arg, 1)
         IF li_arg_sidx > 0 THEN
            LET li_arg_eidx = li_arg_sidx+cs_arg.getLength()
            LET ls_arg_name = ls_line.subString(li_arg_sidx, li_arg_eidx) #r.q/r.v的參數,理論上不可能超過9個,所以就簡單取得arg_name即可.
         
            LET lb_exist = FALSE
            LET li_n = ga_arg_list.getLength()

            FOR li_i = 1 TO li_n
               IF ls_arg_name = ga_arg_list[li_i].arg_name THEN
                  LET lb_exist = TRUE
                  EXIT FOR
               END IF
            END FOR

            IF NOT lb_exist THEN
               LET li_n = li_n + 1
               #arg_seq  LIKE dzcb_t.dzcb002,  #參數順序
               #arg_name LIKE dzcb_t.dzcb003,  #參數名稱
               #arg_desc LIKE dzcbl_t.dzcbl004 #參數說明
               LET ga_arg_list[li_n].arg_seq = li_n
               LET ga_arg_list[li_n].arg_name = ls_arg_name

               LET ls_before_arg = ls_line.subString(1, li_arg_sidx-1)
               LET li_before_len = ls_before_arg.getLength() #NOTE:其實可以簡單用li_arg_sidx-1.

               LET li_between_idx = ls_before_arg.getIndexOf(cs_between, 1) 
               IF li_between_idx > 0 THEN
                  LET li_before_len = li_before_len - cs_between.getLength() #NOTE:這裡是彈性扣除,避免特殊狀況.扣除'between'的長度.
               END IF
               
               IF li_before_len > ci_max_before_arg_len THEN #arg之前的字串長度限制在15個字元內.
                  LET ls_before_arg = ls_line.subString(li_before_len-ci_max_before_arg_len, li_arg_sidx-1)
               END IF

               FOR li_k = 1 TO ls_before_arg.getLength()
                  LET lc_char = ls_before_arg.getCharAt(li_k)
                  IF lc_char NOT MATCHES("[0-9a-z]") THEN
                     LET lc_char = " "
                  END IF
                  LET ls_tmp = ls_tmp,lc_char
               END FOR

               LET l_token_tmp = base.StringTokenizer.create(ls_tmp, cs_space)
               WHILE l_token_tmp.hasMoreTokens()
                  LET ls_field = l_token_tmp.nextToken()
                  LET ls_field = ls_field.trim()
                  IF ls_field.getLength() = 0 THEN
                     CONTINUE WHILE
                  END IF

                  LET ls_sql = "SELECT COUNT(1)",
                               "  FROM dzeb_t",
                               " WHERE dzeb002 = '",ls_field,"'"
                  PREPARE prep_field FROM ls_sql
                  EXECUTE prep_field INTO li_cnt
               
                  IF li_cnt = 1 THEN #簡單判斷就好了.
                     CALL adzp213_get_field_info(ls_field) RETURNING lr_field_info.*

                     LET ls_arg_desc = lr_field_info.field_name
                     
                     IF lr_field_info.field_type = "D001" THEN
                        LET ls_date_format = "1"
                     END IF

                     IF lr_field_info.field_type = "D002" THEN
                        LET ls_date_format = "3"
                     END IF
                  END IF
               END WHILE 

               LET ga_arg_list[li_n].arg_desc = ls_arg_desc
               LET ga_arg_list[li_n].date_format = ls_date_format

               #DISPLAY "[DEBUG]adzp213_parse_arg:arg_seq     =",ga_arg_list[li_n].arg_seq,"<<" #tode
               #DISPLAY "                         arg_name    =",ga_arg_list[li_n].arg_name,"<<"
               #DISPLAY "                         arg_desc    =",ga_arg_list[li_n].arg_desc,"<<"
               #DISPLAY "                         date_format =",ga_arg_list[li_n].date_format,"<<"
            END IF

            LET ls_line = ls_line.subString(li_arg_eidx+1, ls_line.getLength())
            LET ls_line = ls_line.trim()
         END IF

         LET li_loop_cnt = li_loop_cnt + 1
      END WHILE
   END WHILE
END FUNCTION

#將解析結果儲存到暫存檔.
PRIVATE FUNCTION adzp213_save_file(ps_rq_sql, ps_parse_flag)
   DEFINE ps_rq_sql     STRING,
          ps_parse_flag STRING
   DEFINE ldoc_rq     xml.DomDocument,
          lnode_rq    xml.DomNode,
          lnode_dzcc  xml.DomNode,
          lnode_field xml.DomNode,
          lnode_dzcb  xml.DomNode,
          lnode_arg   xml.DomNode,
          ls_arg_name STRING,
          lnode_dzca  xml.DomNode,
          lnode_sql   xml.DomNode
   DEFINE li_i         SMALLINT,
          li_j         SMALLINT,
          ch_sql_text  base.Channel,
          ls_temp_dir  STRING,
          ls_file_path STRING 

   LET ldoc_rq = xml.domDocument.createDocument("rq")
   LET lnode_rq = ldoc_rq.getDocumentElement()
   CALL lnode_rq.setAttribute("id", gs_rq_id)
   CALL lnode_rq.setAttribute("parse_flag", ps_parse_flag)

   IF ps_parse_flag.equals("Y") THEN
      LET lnode_dzcc = lnode_rq.appendChildElement("dzcc_t")
      
      FOR li_i = 1 TO ga_field_list.getLength()
          #show_seq    LIKE dzcc_t.dzcc002,   #顯現順序
          #field_id    LIKE dzcc_t.dzcc003,   #欄位編號
          #field_name  LIKE dzebl_t.dzebl003, #欄位名稱
          #widget      LIKE dzcc_t.dzcc004,   #顯示控件:取自adzi150
          #is_return   LIKE dzcc_t.dzcc005,   #是否回傳:Y
          #data_case   LIKE dzcc_t.dzcc006,   #資料大小寫:取自adzi150
          #table_alias LIKE dzcc_t.dzcc008,   #對應表格別名
          #cust_flag   LIKE dzcc_t.dzcc009,   #客製
          #format      LIKE dzcc_t.dzcc010    #顯示格式:取自adzi150
      
          #DISPLAY "[INFO]adzp213_save_file:show_seq    =",ga_field_list[li_i].show_seq,"<<" #tode
          #DISPLAY "                        field_id    =",ga_field_list[li_i].field_id,"<<"
          #DISPLAY "                        field_name  =",ga_field_list[li_i].field_name,"<<"
          #DISPLAY "                        widget      =",ga_field_list[li_i].widget,"<<"
          #DISPLAY "                        is_return   =",ga_field_list[li_i].is_return,"<<"
          #DISPLAY "                        data_case   =",ga_field_list[li_i].data_case,"<<"
          #DISPLAY "                        table_alias =",ga_field_list[li_i].table_alias,"<<"
          #DISPLAY "                        cust_flag   =",ga_field_list[li_i].cust_flag,"<<"
          #DISPLAY "                        format      =",ga_field_list[li_i].format,"<<"
      
          LET lnode_field = lnode_dzcc.appendChildElement("field")
          CALL lnode_field.setAttribute("dzcc002", ga_field_list[li_i].show_seq)
          CALL lnode_field.setAttribute("dzcc003", ga_field_list[li_i].field_id)
          CALL lnode_field.setAttribute("dzebl003", ga_field_list[li_i].field_name)
          IF (    ga_field_list[li_i].widget <> "02"
              AND ga_field_list[li_i].widget <> "03" 
              AND ga_field_list[li_i].widget <> "04" 
              AND ga_field_list[li_i].widget <> "05") THEN
             LET ga_field_list[li_i].widget = "05"
          END IF 
          CALL lnode_field.setAttribute("dzcc004", ga_field_list[li_i].widget)
          CALL lnode_field.setAttribute("dzcc005", ga_field_list[li_i].is_return)
          CALL lnode_field.setAttribute("dzcc006", ga_field_list[li_i].data_case)
          CALL lnode_field.setAttribute("dzcc008", ga_field_list[li_i].table_alias)
          CALL lnode_field.setAttribute("dzcc009", ga_field_list[li_i].cust_flag)
          CALL lnode_field.setAttribute("dzcc010", ga_field_list[li_i].format)
      END FOR
      
      LET lnode_dzca = lnode_rq.appendChildElement("dzca_t")
      LET lnode_sql = ldoc_rq.createCDATASection(ps_rq_sql)
      CALL lnode_dzca.appendChild(lnode_sql)
      
      LET lnode_dzcb = lnode_rq.appendChildElement("dzcb_t")
      
      FOR li_j = 1 TO ga_arg_list.getLength()
          #arg_seq     LIKE dzcb_t.dzcb002,  #參數順序
          #arg_name    LIKE dzcb_t.dzcb003,  #參數名稱
          #arg_desc    LIKE dzcbl_t.dzcbl004 #參數說明
          #date_format LIKE dzcb_t.dzcbstus  #日期轉換格式
      
          #DISPLAY "[INFO]adzp213_save_file:arg_seq     =",ga_arg_list[li_j].arg_seq,"<<" #tode
          #DISPLAY "                        arg_name    =",ga_arg_list[li_j].arg_name,"<<"
          #DISPLAY "                        arg_desc    =",ga_arg_list[li_j].arg_desc,"<<"
          #DISPLAY "                        date_format =",ga_arg_list[li_j].date_format,"<<"
      
          LET lnode_arg = lnode_dzcb.appendChildElement("arg")
          CALL lnode_arg.setAttribute("dzcb002", ga_arg_list[li_j].arg_seq)
          LET ls_arg_name = ga_arg_list[li_j].arg_name
          LET ls_arg_name = ls_arg_name.subString(cs_arg.getLength()+1, ls_arg_name.getLength()) #NOTE:最簡單的做法是直接取得最後1碼(第4碼).
          CALL lnode_arg.setAttribute("dzcb003", ls_arg_name)
          CALL lnode_arg.setAttribute("dzcbl004", ga_arg_list[li_j].arg_desc)
          CALL lnode_arg.setAttribute("dzcbstus", ga_arg_list[li_j].date_format)
      END FOR
   END IF

   LET ls_temp_dir = FGL_GETENV("TEMPDIR")
   LET ls_file_path = os.Path.join(ls_temp_dir, "adzp213_"||gs_rq_id||".tmp")
   IF os.Path.exists(ls_file_path) THEN
      IF NOT os.Path.delete(ls_file_path) THEN
         DISPLAY "[INFO]adzp213_save_file:",ls_file_path," deletion failed!" #失敗沒關係.
      END IF
   END IF

   CALL ldoc_rq.setFeature("format-pretty-print", "TRUE")
   CALL ldoc_rq.save(ls_file_path)

   IF NOT os.Path.chrwx(ls_file_path, 511) THEN
      DISPLAY "[INFO]adzp213_save_file:",ls_file_path," change rwx failed!" #失敗沒關係.
   END IF
END FUNCTION
