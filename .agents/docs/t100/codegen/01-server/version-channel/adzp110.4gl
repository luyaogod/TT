#&define DEBUG
#cch:adzp110主要是單純產生tap檔
# Modify         : 2013/10/24 by Hiko : 修正dzba_t複製時跳版次的問題
# Modify         : 2014/05/27 by Hiko : 1.adzp110_gen_structure_tree與adzp110_gen_section_structure_tree都改在sadzp060_2_after_check_out_for_download執行
#                                       2.將原本在tsd內的<other>改在tap
#                                       3.增加DZBA010(PK)和DZBC007(PK)為條件
#                : 2014/08/06 by Hiko : 1.同一個版次的status要完整呈現u和d,因此取得SQL要變成生/失效兩句UNION,同時設計器Table也需要調整:本版次異動:dzax004
#                : 2014/10/03 by Hiko : 增加dzax007(接收參數起始順序)
#                : 2014/12/10 by Hiko : 本版次異動只記錄版次>1的情況,這樣比較有意義.
#                : 2014/12/10 by Hiko : 本版次異動調整:dzba005(使用標示)=dzba010(客製標示)時,版次>1才設定u,這可提升剛開發程式的上傳效能;但d就不論版次都需要設定.
#                : 2014/12/22 by Hiko : topstd可以簽出c1的規格,程式則不限版次.
#                : 2014/12/27 by Hiko : 失效的資料多一層防呆措施
#                : 2015/04/27 by Hiko : 增加設計器版次資訊的讀取,讓sadzp060_2得以判斷.
#                : 2015/09/01 by Hiko : 程式類型除了M/S外, 其餘類型section的readonly設定為Y.
#                : 2015/11/10 by madey: 1.new function固定給Y
#                                     : 2.修正ORDER BY 順序
#                : 2015/11/09 by Hiko : 1.改善上傳效能,增加一個屬性'ch'來當作本版次異動.
#                                       2.dzax_t/dzbc_t取消本版次異動.
#                : 2015/12/14 by Hiko : 增加權限不足的防呆.
#                : 20160125 by Hiko : 下載路徑改在$TEMPDIR, 以免因為權限不足而無法下載.
#                : 20160707 160707-00033 by Hiko : 增加ind_extra屬性來表示有行業的額外設定需要關注.
#                : 20160809 160809-00022 by Hiko : 修正Z類程式也可以解開Section的問題.
#                : 20160913 160913-00057 by Hiko : 修正add-point設定ch的問題.
#                : 20160929 160922-00039 by Hiko : topstd不可以轉Free Style.
#                : 20170309 170309-00038 by Hiko : 標頭增加屬性:std_to_cus;add point增加屬性:modi_by_topstd
#                : 20170517 170515-00013 by Hiko : 新增加預編譯屬性:pre_compile
#                : 20170725 170725-00043 by madey: 1.新增屬性mapping for 單一內容差異比對
#                                                  2.新增屬性topind for 控卡能否編輯global.memo_industry
#                : 20190320 190312-00029 by 00742: 新增支持標準程式插入行業別函式
#                : 20200224 200215-00009 by 10553: MSSQL Server相容性調整
#                : 20210901 210826-00030#2  by 02431: 新增屬性std_section_verify for產中環境[標準解開section授權]
#                : 20221229 221229-00008#1  by 02431: 修正標準sub行業函式可以在客戶環境設計器正常顯示及轉客制調整

IMPORT os
IMPORT util
IMPORT XML

SCHEMA ds

CONSTANT cs_null_value  STRING = "!@#"
      
GLOBALS "../../cfg/top_global.inc"

#執行的環境變數
DEFINE ms_dgenv  STRING
DEFINE ms_erpver STRING
DEFINE ms_zone   STRING
DEFINE mb_std_to_cus BOOLEAN #170309-00038
DEFINE mb_ind    BOOLEAN #170725-00043 是否行業平台
DEFINE ms_topind STRING  #170725-00043 TOPIND

#為行業別程式
DEFINE mb_is_industry BOOLEAN
DEFINE gs_type STRING #建構類型 #2015/09/01 by Hiko

MAIN
   DEFINE lo_channel_read         base.Channel
   DEFINE ls_file_name            STRING
   DEFINE ls_module_name          STRING
   DEFINE ls_tgl_mod_name         STRING
   DEFINE ls_tgl_file_name        STRING
   DEFINE ls_tgl_main_name        STRING
   DEFINE ls_tgl_random_name      STRING
   DEFINE ls_random_name          STRING
   DEFINE ls_working_path         STRING
   DEFINE ls_prev_working_path    STRING
   DEFINE lb_chrwx_return         BOOLEAN 
   DEFINE ls_os_separator         STRING 
   DEFINE ls_std_prog_name        STRING
   DEFINE ls_version              STRING
   DEFINE ls_std_version          STRING
   DEFINE ls_normal_style         STRING
   ################################################
   DEFINE ls_arg_val1             STRING
   DEFINE ls_arg_val2             STRING
   DEFINE ls_arg_val3             STRING
   DEFINE ls_arg_val4             STRING
   DEFINE ls_arg_val5             STRING
   DEFINE ls_arg_val6             STRING
   DEFINE ls_arg_val7             STRING
   ################################################
   DEFINE lo_line_string_buf      base.StringBuffer
   DEFINE lo_add_point_strbuf     base.StringBuffer
   ################################################
   DEFINE ls_tap_filename         STRING
   DEFINE ls_tap_tmp_filename     STRING
   DEFINE ls_tap_back_filename    STRING
   DEFINE ls_tap_tmp_back_filename STRING
   DEFINE ls_tap_path_name        STRING
   ################################################
   DEFINE ls_tgl_ext_name         STRING
   DEFINE ls_tap_ext_name         STRING
   ################################################
   DEFINE ls_dzx_path             STRING 
   DEFINE ls_tap_full_path_name   STRING
   DEFINE ls_tmp_tap_full_path_name STRING
   ################################################
   DEFINE lo_xml_tap_document     xml.DomDocument
   DEFINE lo_xml_tap_elements     xml.DomNode
   ################################################
   DEFINE ls_booking_y            STRING
   DEFINE ls_booking_n            STRING
   DEFINE ls_type                 STRING 
   DEFINE ls_DGENV                STRING
   DEFINE ls_section_flag         STRING 
   DEFINE lb_result               BOOLEAN, #2013/10/11 by Hiko
          ls_err_msg              STRING   #2013/10/11 by Hiko
   DEFINE ls_belong_module STRING, #170309-00038
          lc_cust_flag     CHAR(1) #170309-00038
   DEFINE ls_std_section_verify   STRING #210826-00030#2

   &ifndef DEBUG
   #CONNECT TO "ds"
   CALL cl_tool_init()
   &else
   CONNECT TO "local"
   &endif
   
   #取得參數
   LET ls_arg_val1 = ARG_VAL(2) #Program Name
   LET ls_arg_val2 = ARG_VAL(3) #Module Name
   LET ls_arg_val3 = ARG_VAL(4) #Version
   LET ls_arg_val4 = ARG_VAL(5) #Standard program name
   LET ls_arg_val5 = ARG_VAL(6) #Standard program Version
   LET ls_arg_val6 = ARG_VAL(7) #Spec Type (M,S,B....)
   LET ls_arg_val7 = ARG_VAL(8) #DGENV

   #驗證參數
   &ifndef DEBUG
   CALL adzp110_check_argument(ls_arg_val1) RETURNING ls_arg_val1 
   IF ls_arg_val1 IS NULL THEN
     EXIT PROGRAM
   ELSE
     LET ls_file_name     = ls_arg_val1
     LET ls_version       = ls_arg_val3
     LET ls_std_prog_name = NVL(ls_arg_val4,ls_file_name)
     LET ls_std_version   = ls_arg_val5
     LET ls_type          = ls_arg_val6   
     LET ls_DGENV         = ls_arg_val7
   END IF
   &endif

   LET gs_type = ls_type #2015/09/01 by Hiko

   ##############################
   #begin For Debug
   IF ls_arg_val1 IS NULL THEN
     LET ls_file_name = "aiti333"
   END IF  
   #end For Debug
   ##############################

   #取得模組名稱
   IF ls_arg_val2 IS NULL THEN
     LET ls_module_name = ls_file_name.subString(1,3)
   ELSE  
     LET ls_module_name = ls_arg_val2.trim()
   END IF

   #Begin:170309-00038
   LET mb_std_to_cus = FALSE
   CALL sadzp062_1_find_belong_module(ls_file_name, ls_type) RETURNING ls_belong_module,lc_cust_flag
   #目前模組和註冊的歸屬模組不同, 表示已經是標準轉客製.
   IF NOT ls_module_name.equalsIgnoreCase(ls_belong_module) THEN
      LET mb_std_to_cus = TRUE
   END IF
   #End

   #取得標準或是客製化變數
   LET ms_dgenv  = NVL(FGL_GETENV("DGENV"),"NO DEFINE!!")
   LET ms_erpver = NVL(FGL_GETENV("ERPVER"),"NO DEFINE!!")
   LET ms_zone   = NVL(FGL_GETENV("ZONE"),"NO DEFINE!!")
   
   #Begin: 170725-00043
   LET ms_topind = FGL_GETENV("TOPIND") CLIPPED
   IF cl_null(ms_topind) THEN LET ms_topind="sd" END IF
   CALL sadzp060_ind_check_area() RETURNING mb_ind #是否行業平台
   #End: 170725-00043
   

   #判斷是否為行業別程式
   IF ls_std_prog_name = ls_file_name THEN
     LET mb_is_industry = FALSE
   ELSE
     LET mb_is_industry = TRUE
   END IF

   #取得作業系統的分隔符號
   CALL os.Path.separator() RETURNING ls_os_separator 
   
   #設定延伸檔名
   LET ls_tgl_ext_name  = "tgl"
   #LET ls_tap_path_name = "..",ls_os_separator,"tap",ls_os_separator
   LET ls_tap_path_name = FGL_GETENV("TEMPDIR"),ls_os_separator #20160125 by Hiko
   LET ls_tap_ext_name  = "tap"
   
   #取得及切換目前工作目錄
   CALL os.Path.pwd() RETURNING ls_prev_working_path

   LET ls_working_path = os.Path.join(os.Path.join(FGL_GETENV(ls_module_name.toUpperCase()),"dzx"),"tgl")
   
   CALL adzp110_change_working_path(ls_working_path)

   #建立 String Buffer 讀取通道
   LET lo_channel_read     = base.Channel.create()
   LET lo_line_string_buf  = base.StringBuffer.create()
   LET lo_add_point_strbuf = base.StringBuffer.create()

   CALL lo_channel_read.setDelimiter("")
   
   #呼叫亂數產生器
   CALL util.Math.srand()
   
   #定義取用樣板檔案(先將原始檔案複製一份為亂數取碼的檔案, 再讀取這個檔案, 避免同時間多人讀取情形)
   LET ls_tgl_file_name = ls_file_name,".",ls_tgl_ext_name
   LET ls_tgl_main_name = ls_file_name
   LET ls_tgl_mod_name  = ls_module_name #ls_tgl_file_name.subString(1,3)
   
   CALL adzp110_gen_random_name() RETURNING ls_random_name #產生亂數副檔名
   LET ls_tgl_random_name = ls_tgl_file_name,".",ls_random_name
   
   #CALL adzp110_get_program_style(ls_tgl_main_name) RETURNING ls_normal_style

   #############################################################################

   LET ls_booking_y = "Y"
   LET ls_booking_n = "N"
   
   #取得該程式是否有經過異動框架
   CALL adzp110_get_section_if_modify(ls_file_name,ls_version,ls_DGENV) RETURNING ls_section_flag
   #Begin:210826-00030#2
   #取得該程式是否取得解開section授權
   CALL adzp110_get_std_section_verify(ls_file_name,ls_version) RETURNING ls_std_section_verify
   #End
   
   #產出 XML 標頭
   LET lo_xml_tap_document = xml.DomDocument.CreateDocument("add_points")
   LET lo_xml_tap_elements = lo_xml_tap_document.getDocumentElement()
   CALL lo_xml_tap_elements.setAttribute("prog",ls_tgl_main_name)
   CALL lo_xml_tap_elements.setAttribute("std_prog",ls_std_prog_name)
   CALL lo_xml_tap_elements.setAttribute("erpver",ms_erpver)
   CALL lo_xml_tap_elements.setAttribute("module",ls_module_name.toUpperCase())
   CALL lo_xml_tap_elements.setAttribute("ver",ls_version)
   CALL lo_xml_tap_elements.setAttribute("env",ms_dgenv)
   CALL lo_xml_tap_elements.setAttribute("zone",ms_zone)
   #CALL lo_xml_tap_elements.setAttribute("normal_style",ls_normal_style)
   CALL lo_xml_tap_elements.setAttribute("booking", ls_booking_y)
   CALL lo_xml_tap_elements.setAttribute("type", ls_type)   
   CALL lo_xml_tap_elements.setAttribute("identity", ls_DGENV)   
   CALL lo_xml_tap_elements.setAttribute("section_flag", ls_section_flag)   
   CALL lo_xml_tap_elements.setAttribute("designer_ver", sadzp060_2_get_designer_ver()) #2015/04/27 by Hiko     
   CALL lo_xml_tap_elements.setAttribute("login_user", g_account) #160922-00039     
   CALL lo_xml_tap_elements.setAttribute("std_section_verify", ls_std_section_verify) #210826-00030#2
   
   #Begin:170309-00038
   IF mb_std_to_cus THEN
      CALL lo_xml_tap_elements.setAttribute("std_to_cus", "Y")
   ELSE
      CALL lo_xml_tap_elements.setAttribute("std_to_cus", "")
   END IF
   #End
   CALL lo_xml_tap_elements.setAttribute("pre_compile", "Y") #170515-00013
   CALL lo_xml_tap_elements.setAttribute("topind", ms_topind)#170725-00043

   CALL adzp110_gen_other(ls_file_name, ls_version, lo_xml_tap_elements, ls_DGENV) RETURNING lb_result #2014/05/27 by Hiko

   #cch:在抓出Add Point function前,判斷ls_version是否存在,不存在則產生新的結構樹
   #CALL adzp110_gen_structure_tree(ls_file_name,ls_version) #2014/05/27 by Hiko
   #CALL adzp110_gen_section_structure_tree(ls_file_name,ls_version) #2014/05/27 by Hiko

   #抓出 Add Point function 
   CALL adzp110_get_custom_function(ls_file_name,ls_version,ls_std_prog_name,ls_std_version,TRUE,lo_xml_tap_document,ls_DGENV) 
   CALL adzp110_get_section_custom_function(ls_file_name,ls_version,ls_std_prog_name,ls_std_version,TRUE,lo_xml_tap_document,ls_DGENV) 
   
   #############################################################################
   
   #將舊tap檔案備份為原副檔名加上亂數的名稱
   CALL adzp110_gen_random_name() RETURNING ls_random_name
   LET ls_tap_filename      = ls_tap_path_name,ls_file_name,".",ls_tap_ext_name
   LET ls_tap_tmp_filename  = ls_tap_path_name,ls_file_name,".",ls_tap_ext_name,".read"
   
   LET ls_tap_back_filename = ls_tap_path_name,ls_file_name,".",ls_tap_ext_name,".bak" --,ls_random_name
   LET ls_tap_tmp_back_filename = ls_tap_path_name,ls_file_name,".",ls_tap_ext_name,".read.bak" --,ls_random_name
   
   CALL adzp110_backup_file(ls_tap_filename,ls_tap_back_filename)
   CALL adzp110_backup_file(ls_tap_tmp_filename,ls_tap_tmp_back_filename)

   TRY
      #開檔將String Buffer寫入實體檔案
      CALL lo_xml_tap_document.setFeature("format-pretty-print", "TRUE")
      CALL lo_xml_tap_document.save(ls_tap_filename)
      
      #開檔將String Buffer寫入實體無權限檔案
      CALL lo_xml_tap_elements.setAttribute("booking", ls_booking_n)
      CALL lo_xml_tap_document.save(ls_tap_tmp_filename)
   CATCH
      #Begin:2015/12/14 by Hiko
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = ""
      LET g_errparam.code   = "adz-00739" #使用者的權限不足, 無法建立設計檔.
      LET g_errparam.popup  = TRUE
      CALL cl_err()
      EXIT PROGRAM
      #End:2015/12/14 by Hiko
   END TRY
   #############################################################################
   
   #更改產出tap權限
   CALL os.Path.pwd() RETURNING ls_dzx_path
   LET ls_dzx_path = ls_dzx_path.subString(1,ls_dzx_path.getIndexOf("dzx",1)+2)
   #DISPLAY ls_dzx_path

   LET ls_tap_full_path_name = ls_dzx_path,ls_os_separator,ls_tap_ext_name,ls_os_separator,ls_file_name,".",ls_tap_ext_name
   LET ls_tmp_tap_full_path_name = ls_dzx_path,ls_os_separator,ls_tap_ext_name,ls_os_separator,ls_file_name,".",ls_tap_ext_name,".read"
   
   CALL os.Path.chrwx(ls_tap_full_path_name, 511) RETURNING lb_chrwx_return
   CALL os.Path.chrwx(ls_tmp_tap_full_path_name, 511) RETURNING lb_chrwx_return
   
   #刪除檔案
   --CALL adzp110_delete_backup_file(ls_tap_back_filename)
   --CALL adzp110_delete_backup_file(ls_tap_tmp_back_filename)

   #切換回原始工作目錄
   CALL adzp110_change_working_path(ls_prev_working_path)
   DISPLAY "Generate tap file finished."
   
END MAIN

##########################################################################
# Access Modifier : PRIVATE
# Descriptions    : 建立<other>其他設定
# Input parameter : p_prog 程式代號
#                 : p_version 程式版次
#                 : p_node_tap <tsd> node
#                 : p_identity 客製標示
# Return code     : BOOLEAN(執行成功:TRUE,執行失敗:FALSE)
# Date & Author   : 2014/05/27 by Hiko
##########################################################################
PRIVATE FUNCTION adzp110_gen_other(p_prog, p_version, p_node_tap, p_identity)
   DEFINE p_prog STRING,
          p_version LIKE dzaf_t.dzaf004, #2014/12/10 by Hiko
          p_node_tap xml.DomNode,
          p_identity STRING
   DEFINE lnode_other xml.DomNode,
          lnode_child xml.DomNode,
          ls_sql STRING,
          lr_dzax RECORD LIKE dzax_t.*
   DEFINE ls_upd STRING, #2014/08/06 by Hiko
          l_revision LIKE dzaf_t.dzaf004 #2014/12/10 by Hiko

   TRY
      DISPLAY "adzp110_gen_other : get ",p_prog," other setting"
      #Begin:200215-00009
      LET ls_sql = "select *",
                    " from dzax_t",
                   " where dzax001='",p_prog,"' and dzax006='",p_identity,"' and dzaxstus='Y'" 
      #End:200215-00009
      DECLARE dzax_curs SCROLL CURSOR FROM ls_sql
      OPEN dzax_curs
      FETCH FIRST dzax_curs INTO lr_dzax.*
      CLOSE dzax_curs

      LET lnode_other = p_node_tap.appendChildElement("other")
      LET lnode_child = lnode_other.appendChildElement("code_template")
      CALL lnode_child.setAttribute("value", lr_dzax.dzax002 CLIPPED)

      #Begin:2014/08/06 by Hiko
      LET ls_upd = ""
      #Begin:2015/11/09 by Hiko
      #LET l_revision = p_version
      #IF lr_dzax.dzax006=p_identity THEN #2014/12/17 by Hiko
      #   IF lr_dzax.dzax004 CLIPPED="Y" THEN
      #      LET ls_upd = "u"
      #   END IF
      #END IF
      #End:2015/11/09 by Hiko
      CALL lnode_child.setAttribute("status", ls_upd)
      #End:2014/08/06 by Hiko

      LET lnode_child = lnode_other.appendChildElement("free_style")
      CALL lnode_child.setAttribute("value", lr_dzax.dzax003 CLIPPED)
      CALL lnode_child.setAttribute("status", ls_upd)

      #Begin:2014/10/03 by Hiko
      LET lnode_child = lnode_other.appendChildElement("start_arg")
      CALL lnode_child.setAttribute("value", lr_dzax.dzax007 CLIPPED)
      CALL lnode_child.setAttribute("status", ls_upd)
      #End:2014/10/03 by Hiko

      RETURN TRUE
   CATCH 
      DISPLAY "ERROR : adzp110_gen_other failure!"
      DISPLAY "STATUS=",STATUS
      DISPLAY "SQLCA.SQLCODE=",SQLCA.SQLCODE
      DISPLAY "ls_sql=",ls_sql,"<<"

      RETURN FALSE
   END TRY
END FUNCTION

FUNCTION adzp110_get_custom_function(p_file_name,p_version,p_std_file_name,p_std_version,p_is_industry,p_xml_document,p_dgenv)
DEFINE
  p_file_name     STRING,
  p_version       STRING,
  p_std_file_name STRING,
  p_std_version   STRING,
  p_is_industry   BOOLEAN,
  p_xml_document  xml.DomDocument,
  p_dgenv         STRING
DEFINE
  ls_file_name      STRING,
  ls_version        STRING,
  ls_std_file_name  STRING,
  ls_std_version    STRING,
  lb_is_industry    BOOLEAN,
  ls_dgenv          STRING,
  ls_tap_xml        STRING,
  li_space          SMALLINT,
  ls_tap_content    STRING,
  ls_function_name  STRING,
  lsb_tap_strbuf    base.StringBuffer,
  ls_sql            STRING,
  li_func_index     INTEGER,
  li_func_pos       INTEGER,
  ls_cite_std       STRING,
  ls_cdata          STRING,
  li_function_count INTEGER,  
  ls_new_function   STRING,
  lo_tap_function_xml xml.DomNode,
  lo_tap_node_xml     xml.DomNode,
  lo_tap_cdata_xml    xml.DomNode,
  lo_contents RECORD
                function_name      LIKE dzbb_t.dzbb002,
                order_by           LIKE dzba_t.dzba006,  
                dzbastus           LIKE dzba_t.dzbastus, #2014/08/06 by Hiko  
                tap_function_name  LIKE dzbb_t.dzbb002,
                point_version      LIKE dzbb_t.dzbb003,
                point_type         LIKE dzbb_t.dzbb004,
                cite_std           VARCHAR(3),
                mark_hard          VARCHAR(3),
                standard_contents  TEXT
              END RECORD
DEFINE
  l_tap_return STRING,
  ls_upd       STRING, #2014/08/06 by Hiko
  l_revision   LIKE dzaf_t.dzaf004 #2014/12/10 by Hiko
  DEFINE ls_ch STRING #2015/11/09 by Hiko
  #Begin:160707-00033
  DEFINE ls_lower_func_name STRING,
         li_func_idx        SMALLINT,
         ls_real_func       STRING,
         ls_gzoj_sql        STRING,
         li_gzoj_cnt        SMALLINT
  #End:160707-00033
  DEFINE lsb_tmp_strbuf     base.StringBuffer #170725-00043
  DEFINE lr_dzas RECORD     LIKE dzas_t.*     #170725-00043
  #Begin:190312-00029
  DEFINE lr_gzol RECORD
         prog     LIKE gzol_t.gzol001,    #程式編號
         ind      LIKE gzol_t.gzol002,    #插入行業
         func     LIKE gzol_t.gzol003,    #行業函式名稱
         order_by LIKE gzol_t.gzol004,    #插入順序
         dgenv    LIKE gzol_t.gzol005,    #客製碼
         stus     LIKE gzol_t.gzolstus, 
         contents TEXT
         END RECORD
  DEFINE l_gzol001   LIKE gzol_t.gzol001  #程式編號
  DEFINE l_gzol005   LIKE gzol_t.gzol005  #客製碼
  DEFINE li_gzolcnt  INTEGER              #GZOL_T資料計數
  #End:190312-00029

  DEFINE ls_flag       LIKE type_t.chr1   #221229-00008#1
  DEFINE ls_i          LIKE type_t.num5   #221229-00008#1
  DEFINE l_cnt         LIKE type_t.num5   #221229-00008#1

  LET ls_file_name     = p_file_name
  LET ls_version       = p_version
  LET ls_std_file_name = p_std_file_name
  LET ls_std_version   = p_std_version
  LET lb_is_industry   = p_is_industry
  LET ls_dgenv         = p_dgenv.trim()
  LET l_tap_return = ""

  LET li_space       = 10
  LET ls_tap_content = ""
  LET ls_cite_std    = ""
  LET ls_cdata       = ""
  
  LET lsb_tap_strbuf = base.StringBuffer.create()

  CALL lsb_tap_strbuf.clear()

  LET lsb_tmp_strbuf = base.StringBuffer.create() #170725-00043

  #LET ls_sql = "SELECT BB.DZBB002 FUNCTION_NAME,                         ", #BB002-->BA003      
  #Begin:200215-00009
  LET ls_sql = "select ba.dzba003 function_name,                         ",       
               "       ba.dzba006,                                       ",
               "       ba.dzbastus,                                      ", #2014/08/06 by Hiko
               "       ba.dzba003,                                       ",  #BB002-->BA003                             
               "       ba.dzba004,                                       ",  #BB003-->BA004                             
               "       ba.dzba005,                                       ",  #BB004-->BA005                             
               "       ba.dzba007,                                       ",
               "       ba.dzba009,                                       ",
               "       bb.dzbb098                                        ",
               "  from dzba_t ba                                         ",
               " inner join dzbb_t bb  on bb.dzbb001 = ba.dzba001        ",#2014/05/27 by Hiko:LEFT改INNER
               "                            and bb.dzbb002 = ba.dzba003  ",  
               "                            and bb.dzbb003 = ba.dzba004  ",  
               "                            and bb.dzbb004 = ba.dzba005  ",  
              ##" WHERE BA.DZBASTUS = 'Y'                                 ", #2014/08/06 by Hiko
               " where ba.dzba001  = '",ls_file_name,"'                  ",
               "   and ba.dzba002  = '",ls_version,"'                    ",
               "   and ba.dzba010  = '",ls_dgenv,"'                      ", #2014/05/27 by Hiko
               "   and ba.dzbastus = 'Y'                                 ", #2015/11/09 by Hiko:失效就不取得了
              #" ORDER BY 2, 3                                           " 
               " order by 2, 1                                           "  #20151110 modify 
  #End:200215-00009
  PREPARE lpre_get_custom_function FROM ls_sql
  DECLARE lcur_get_custom_function CURSOR FOR lpre_get_custom_function

  LOCATE lo_contents.standard_contents IN FILE
  
  FOREACH lcur_get_custom_function INTO lo_contents.*
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    IF NVL(lo_contents.function_name,cs_null_value) <> cs_null_value THEN 
      LET ls_tap_xml = ""

      LET ls_tap_content   = lo_contents.standard_contents
      LET ls_function_name = lo_contents.function_name
      LET ls_cite_std      = lo_contents.cite_std

      LET ls_cdata = ls_tap_content

      LET li_func_index = ls_function_name.getIndexOf("(",1)-1
      IF (li_func_index <= 0) THEN
        LET li_func_pos = ls_function_name.getLength()
      ELSE
        LET li_func_pos = ls_function_name.subString(1,li_func_index)
      END IF    

      LET ls_function_name = lo_contents.tap_function_name 
      
     #20151110 :mark 
     #CALL adzp110_get_function_counts(ls_file_name,ls_function_name,ls_dgenv) RETURNING li_function_count
     #LET ls_new_function = "N" 
     #IF li_function_count > 1 OR (ls_function_name.subString(1,9) <> "function." AND ls_function_name.subString(1,7) <> "dialog." AND ls_function_name.subString(1,7) <> "report.") THEN
     #  LET ls_new_function = "N" 
     #ELSE
     #  LET ls_new_function = "Y" 
     #END IF 
     #20151110 :mark 

      LET lo_tap_function_xml = p_xml_document.getDocumentElement()
      
      LET lo_tap_node_xml = lo_tap_function_xml.appendChildElement("point")
      
      CALL lo_tap_node_xml.setAttribute("name",ls_function_name)
      CALL lo_tap_node_xml.setAttribute("order",lo_contents.order_by)
      CALL lo_tap_node_xml.setAttribute("ver",lo_contents.point_version)
      CALL lo_tap_node_xml.setAttribute("cite_std",ls_cite_std)
      #CALL lo_tap_node_xml.setAttribute("cite_ver",lo_contents.cite_ver CLIPPED)
     #CALL lo_tap_node_xml.setAttribute("new",ls_new_function) #20151110 mark
      CALL lo_tap_node_xml.setAttribute("new","Y")
      CALL lo_tap_node_xml.setAttribute("ind_fun","sd") #190320 從dzbb_t抓取的一定是標準行業
    
      #Begin:160707-00033
      CALL lo_tap_node_xml.setAttribute("ind_extra","N") #預設為沒有行業額外設定.

      LET ls_lower_func_name = ls_function_name.toLowerCase()
      LET li_func_idx = ls_lower_func_name.getIndexOf("function.", 1)
      IF li_func_idx>0 THEN
         LET ls_real_func = ls_function_name.subString(li_func_idx+1, ls_function_name.getLength())
         #不需要刻意判斷行業條件, 同一個環境只需要判斷是否有設定就可以了.
         #Begin:200215-00009
         LET ls_gzoj_sql = "select count(*) from gzoj_t",
                           " where gzoj001='",ls_file_name.trim(),"'",
                           "   and gzoj006='",ls_real_func.trim(),"'"
         #End:200215-00009
         PREPARE gzoj_prep FROM ls_gzoj_sql
         EXECUTE gzoj_prep INTO li_gzoj_cnt
         FREE gzoj_prep
         IF li_gzoj_cnt>0 THEN
            CALL lo_tap_node_xml.setAttribute("ind_extra","Y")
         END IF
      END IF
      #End:160707-00033

      #Begin:2015/11/09 by Hiko
      ##Begin:2014/08/06 by Hiko
      #LET ls_upd = ""
      #IF lo_contents.dzbastus CLIPPED="N" THEN #2014/12/27 by Hiko:若發生不該發生的問題,這裡至少要防呆.
      #   LET ls_upd = "d"
      #END IF
      #LET l_revision = ls_version
      #IF lo_contents.point_type=ls_dgenv AND #2014/12/17 by Hiko:dzba005(使用標示)=dzba010(客製標示)
      #   lo_contents.point_version=ls_version THEN
      #   IF lo_contents.dzbastus CLIPPED="Y" THEN
      #      IF l_revision>1 THEN #2014/12/10 by Hiko
      #         LET ls_upd = "u"
      #      END IF
      #   ELSE
      #      IF lo_contents.dzbastus CLIPPED="N" THEN
      #         LET ls_upd = "d"
      #      END IF
      #   END IF
      #END IF
      
      #CALL lo_tap_node_xml.setAttribute("status",ls_upd)
      ##End:2014/08/06 by Hiko
      LET l_revision = ls_version #160913-00057
      LET ls_ch = ""
      IF lo_contents.point_type=ls_dgenv AND #2014/12/17 by Hiko:dzba005(使用標示)=dzba010(客製標示)
         lo_contents.point_version=ls_version THEN
         IF lo_contents.dzbastus CLIPPED="Y" THEN
            IF l_revision>1 THEN #2014/12/10 by Hiko
               LET ls_ch = "Y"
            END IF
         END IF
      END IF

      CALL lo_tap_node_xml.setAttribute("ch",ls_ch)
      CALL lo_tap_node_xml.setAttribute("status","")
      #End:2015/11/09 by Hiko

      CALL lo_tap_node_xml.setAttribute("src",lo_contents.point_type)

      #Begin:2014/12/22 by Hiko:topstd不能修改客製的設計資料.
      CALL lo_tap_node_xml.setAttribute("readonly","")
      IF g_account="topstd" THEN
         IF lo_contents.point_type CLIPPED="c" THEN
            CALL lo_tap_node_xml.setAttribute("readonly","Y")
         END IF
      END IF
      #End:2014/12/22 by Hiko

      CALL lo_tap_node_xml.setAttribute("mark_hard",NVL(lo_contents.mark_hard,"N"))
      CALL lo_tap_node_xml.setAttribute("modi_by_topstd","") #170309-00038
     
      #Begin: 170725-00043
      CALL lo_tap_node_xml.setAttribute("mapping",ls_function_name)
      IF mb_ind AND (gs_type="S" OR gs_type="B") 
      THEN
         CALL sadzp060_ind_get_dzas_t(ls_file_name) RETURNING lr_dzas.*
         IF NOT cl_null(lr_dzas.dzas001) THEN
           CALL lsb_tmp_strbuf.clear()
           CALL lsb_tmp_strbuf.append(ls_function_name)  
           CALL lsb_tmp_strbuf.replace(lr_dzas.dzas001,lr_dzas.dzas003,0)  
           CALL lo_tap_node_xml.setAttribute("mapping",lsb_tmp_strbuf.toString())
         END IF
      END IF
      #End: 170725-00043

      LET lo_tap_cdata_xml = p_xml_document.createCDATASection(ls_cdata)
      CALL lo_tap_node_xml.appendChild(lo_tap_cdata_xml)
    END IF 
  END FOREACH  
  
  CLOSE lcur_get_custom_function

  #Begin:221229-00008#1
  ##Begin:190312-00029
  #IF sadzp060_ind_check_area() OR ls_dgenv = "c" THEN   #判斷是否為行業環境, 若為行業環境才繼續做
  #   #檢查標準插入行業函式是否存在
  #   #Begin:200215-00009
  #   LET ls_sql = "select count(1) from gzol_t ",
  #                " where gzol001=? and gzol005=? and gzolstus='Y'"
  #   #End:200215-00009

  #   LET l_gzol001 = ls_file_name
  #   LET l_gzol005 = 'c'

  #   #先檢查客製插入行業函式是否存在
  #   PREPARE lpre_count_gzol FROM ls_sql
  #   EXECUTE lpre_count_gzol USING l_gzol001, l_gzol005 INTO li_gzolcnt

  #   #找不到客製, 檢查標準插入行業函式是否存在
  #   IF li_gzolcnt = 0 THEN
  #      LET l_gzol005 = 's'
  #      EXECUTE lpre_count_gzol USING l_gzol001, l_gzol005 INTO li_gzolcnt
  #   END IF

  #   #有找到插入行業函式
  #   IF li_gzolcnt > 0 THEN
  #      #Begin:200215-00009
  #      LET ls_sql = "select gzol001, gzol002, gzol003, gzol004, gzol005, ",
  #                   "       gzolstus, gzol098                            ",
  #                   "  from gzol_t                                       ",
  #                   " where gzol001=? and gzol005=? and gzolstus='Y'     ",
  #                   " order BY gzol004, gzol003                          "
  #      #End:200215-00009

  #      PREPARE lpre_select_gzol FROM ls_sql
  #      DECLARE lcur_select_gzol CURSOR FOR lpre_select_gzol

  #      LOCATE lr_gzol.contents IN FILE
  #     
  #      FOREACH lcur_select_gzol USING l_gzol001, l_gzol005 INTO lr_gzol.*
  #         IF SQLCA.sqlcode THEN
  #            DISPLAY "[err]: ",SQLCA.sqlcode #debug
  #            EXIT FOREACH
  #         END IF

  #         IF NVL(lr_gzol.func,cs_null_value) <> cs_null_value THEN 
  #            LET ls_tap_xml = ""

  #            LET ls_tap_content   = lr_gzol.contents
  #            LET ls_function_name = "function.",lr_gzol.func
  #            LET ls_cdata = ls_tap_content

  #            LET lo_tap_function_xml = p_xml_document.getDocumentElement()
  #         
  #            LET lo_tap_node_xml = lo_tap_function_xml.appendChildElement("point")
  #            
  #            CALL lo_tap_node_xml.setAttribute("name", ls_function_name)
  #            CALL lo_tap_node_xml.setAttribute("order", lr_gzol.order_by)
  #            CALL lo_tap_node_xml.setAttribute("ver", "")
  #            CALL lo_tap_node_xml.setAttribute("cite_std", "N")
  #            CALL lo_tap_node_xml.setAttribute("new", "Y")
  #            CALL lo_tap_node_xml.setAttribute("ind_extra", "N")
  #            CALL lo_tap_node_xml.setAttribute("ch", "")
  #            CALL lo_tap_node_xml.setAttribute("status", "")
  #            CALL lo_tap_node_xml.setAttribute("src", lr_gzol.dgenv)
  #            CALL lo_tap_node_xml.setAttribute("readonly", "")
  #            CALL lo_tap_node_xml.setAttribute("mark_hard", "N")
  #            CALL lo_tap_node_xml.setAttribute("modi_by_topstd", "")
  #            CALL lo_tap_node_xml.setAttribute("mapping", ls_function_name)
  #            CALL lo_tap_node_xml.setAttribute("ind_fun", lr_gzol.ind)

  #            LET lo_tap_cdata_xml = p_xml_document.createCDATASection(ls_cdata)
  #            CALL lo_tap_node_xml.appendChild(lo_tap_cdata_xml)
  #         END IF
  #      END FOREACH

  #      FREE lpre_select_gzol
  #   END IF

  #   FREE lpre_count_gzol
  #END IF
  ##End:190312-00029
   LET l_cnt = 0
   LET ls_sql = "SELECT COUNT(1) FROM gzol_t WHERE gzol001 = '",ls_file_name,"' ",
                "   AND gzolstus = 'Y' "
   PREPARE gzol_totalcnt_pre FROM ls_sql
   EXECUTE gzol_totalcnt_pre INTO l_cnt
   IF l_cnt > 0 THEN
      LET ls_flag = "Y" 
      LET l_gzol001 = ls_file_name
      LET l_gzol005 = ls_dgenv
      LET ls_sql = "SELECT gzol001, gzol002, gzol003, gzol004, gzol005, ",
                   "       gzolstus, gzol098                            ",
                   "  FROM gzol_t                                       ",
                   " WHERE gzol001=?  AND gzolstus='Y'     ",
                   " ORDER BY gzol004, gzol003                          "

      PREPARE lpre_select_gzol FROM ls_sql
      DECLARE lcur_select_gzol CURSOR FOR lpre_select_gzol

      LOCATE lr_gzol.contents IN FILE
      FOREACH lcur_select_gzol USING l_gzol001 INTO lr_gzol.*
         IF SQLCA.sqlcode THEN
            DISPLAY "[err]: ",SQLCA.sqlcode #debug
            EXIT FOREACH
         END IF
    

         LET ls_sql = "SELECT COUNT(1) FROM gzol_t WHERE gzol001 = '",l_gzol001,"' ",
                      "   AND gzol003 = '",lr_gzol.func,"' AND gzolstus = 'Y' "
         PREPARE gzol_cnt_pre FROM ls_sql
         EXECUTE gzol_cnt_pre INTO l_cnt
         #有客制的話表示該FUNCTION會有2顆，則s的那顆就不用取
         IF l_cnt =2 AND lr_gzol.dgenv = "s" THEN
            LET ls_flag = "N"
         ELSE
            LET ls_flag = "Y" 
         END IF            
         IF ls_flag = "Y" THEN
            IF NVL(lr_gzol.func,cs_null_value) <> cs_null_value THEN 
               LET ls_tap_xml = ""
            
               LET ls_tap_content   = lr_gzol.contents
               LET ls_function_name = "function.",lr_gzol.func
               LET ls_cdata = ls_tap_content
            
               LET lo_tap_function_xml = p_xml_document.getDocumentElement()
            
               LET lo_tap_node_xml = lo_tap_function_xml.appendChildElement("point")
               
               CALL lo_tap_node_xml.setAttribute("name", ls_function_name)
               CALL lo_tap_node_xml.setAttribute("order", lr_gzol.order_by)
               CALL lo_tap_node_xml.setAttribute("ver", "")
               CALL lo_tap_node_xml.setAttribute("cite_std", "N")
               CALL lo_tap_node_xml.setAttribute("new", "Y")
               CALL lo_tap_node_xml.setAttribute("ind_extra", "N")
               CALL lo_tap_node_xml.setAttribute("ch", "")
               CALL lo_tap_node_xml.setAttribute("status", "")
               CALL lo_tap_node_xml.setAttribute("src", lr_gzol.dgenv)
               CALL lo_tap_node_xml.setAttribute("readonly", "")
               CALL lo_tap_node_xml.setAttribute("mark_hard", "N")
               CALL lo_tap_node_xml.setAttribute("modi_by_topstd", "")
               CALL lo_tap_node_xml.setAttribute("mapping", ls_function_name)
               CALL lo_tap_node_xml.setAttribute("ind_fun", lr_gzol.ind)
            
               LET lo_tap_cdata_xml = p_xml_document.createCDATASection(ls_cdata)
               CALL lo_tap_node_xml.appendChild(lo_tap_cdata_xml)
            END IF
         END IF
      END FOREACH
      FREE lpre_select_gzol
   END IF
  #End:221229-00008#1
  LET l_tap_return = lsb_tap_strbuf.toString()
  
  FREE lo_contents.standard_contents
  FREE lcur_get_custom_function
  FREE lpre_get_custom_function

END FUNCTION

FUNCTION adzp110_get_section_custom_function(p_file_name,p_version,p_std_file_name,p_std_version,p_is_industry,p_xml_document,p_dgenv)
DEFINE
  p_file_name     STRING,
  p_version       STRING,
  p_std_file_name STRING,
  p_std_version   STRING,
  p_is_industry   BOOLEAN,
  p_xml_document  xml.DomDocument,
  p_dgenv         STRING
DEFINE
  ls_file_name      STRING,
  ls_version        STRING,
  ls_std_file_name  STRING,
  ls_std_version    STRING,
  lb_is_industry    BOOLEAN,
  ls_dgenv          STRING,
  ls_tap_xml        STRING,
  li_space          SMALLINT,
  ls_tap_content    STRING,
  ls_function_name  STRING,
  lsb_tap_strbuf    base.StringBuffer,
  ls_sql            STRING,
  li_func_index     INTEGER,
  li_func_pos       INTEGER,
  ls_cite_std       STRING,
  ls_cdata          STRING,
  li_function_count INTEGER,  
  ls_new_function   STRING,
  lo_tap_function_xml xml.DomNode,
  lo_tap_node_xml     xml.DomNode,
  lo_tap_cdata_xml    xml.DomNode,
  lo_contents RECORD
                function_name      LIKE dzbd_t.dzbd002,
                #order_by           LIKE dzbc_t.dzbc006,  
                order_by           LIKE dzbc_t.dzbc010,  #2015/11/09 by Hiko:移除DZBC006改成DZBC010
                this_ver_modify    LIKE dzbc_t.dzbc009, #2014/08/06 by Hiko  
                tap_function_name  LIKE dzbd_t.dzbd002,
                point_version      LIKE dzbd_t.dzbd003,
                point_type         LIKE dzbd_t.dzbd004,
                standard_contents  TEXT
              END RECORD
DEFINE
  l_tap_return STRING,
  ls_upd       STRING, #2014/08/06 by Hiko
  l_revision   LIKE dzaf_t.dzaf004 #2014/12/10 by Hiko
  DEFINE ls_ch STRING #2015/11/09 by Hiko

  LET ls_file_name     = p_file_name
  LET ls_version       = p_version
  LET ls_std_file_name = p_std_file_name
  LET ls_std_version   = p_std_version
  LET lb_is_industry   = p_is_industry
  LET ls_dgenv         = p_dgenv.trim()
  LET l_tap_return = ""

  LET li_space       = 10
  LET ls_tap_content = ""
  LET ls_cite_std    = ""
  LET ls_cdata       = ""
  
  LET lsb_tap_strbuf = base.StringBuffer.create()

  CALL lsb_tap_strbuf.clear()

  #Section 沒有原始程式的問題 2014.03.20
  #Begin:200215-00009
  LET ls_sql = "",
               &ifdef is_ora
               "select substrb(bd.dzbd002,10,lengthb(bd.dzbd002)),      ",
               &endif
               &ifdef is_pgs
               "select substrb(bd.dzbd002,10,octet_length(bd.dzbd002::bytea)),      ",
               &endif
               #"       bc.dzbc006,                                      ",
               "       bc.dzbc010,                                      ", #2015/11/09 by Hiko:移除DZBC006改成DZBC010
               "       bc.dzbc009,                                      ", #2014/08/06 by Hiko
               "       bd.dzbd002,                                      ",
               "       bd.dzbd003,                                      ",
               "       bd.dzbd004,                                      ",
               "       bd.dzbd098                                       ",
               "  from dzbd_t bd                                        ",
               "  inner join dzbc_t bc on bc.dzbc001  = bd.dzbd001      ", #2014/08/06 by Hiko:正常來說不會有對不到的情況,所以這裡就維持INNER JOIN即可
               "                      and bc.dzbc004  = bd.dzbd003      ",
               "                      and bc.dzbc003  = bd.dzbd002      ",
               "                      and bc.dzbc005  = bd.dzbd004      ",
               #Begin:2014/05/27 by Hiko
              ##"                      AND BC.DZBCSTUS = 'Y'             ",
              ##"                      AND BC.DZBC002  = '",ls_version,"'",
              ##" WHERE BD.DZBD001 = '",ls_file_name,"'                  ",
               " where bc.dzbcstus = 'Y'                                ", #2014/08/06 by Hiko:section沒有刪除機會,所以這裡就直接給條件
               "   and bc.dzbc001  = '",ls_file_name,"'                 ",
               &ifdef is_ora
               "   and bc.dzbc002  = '",ls_version,"'                   ",
               &endif
               &ifdef is_pgs
               "   and bc.dzbc002  = '",ls_version,"'::integer          ",
               &endif
               "   and bc.dzbc007  = '",ls_dgenv,"'                     ", #2014/05/27 by Hiko
               #End:2014/05/27 by Hiko
              #" ORDER BY bc.dzbc006, bd.dzbd002                        "
              #" ORDER BY bd.dzbd002                                    "  #20151110
               " order by bc.dzbc010                                    "  #2015/11/09 by Hiko
  #End:200215-00009

  PREPARE lpre_get_section_custom_function FROM ls_sql
  DECLARE lcur_get_section_custom_function CURSOR FOR lpre_get_section_custom_function

  LOCATE lo_contents.standard_contents IN FILE
  
  FOREACH lcur_get_section_custom_function INTO lo_contents.*
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    IF NVL(lo_contents.function_name,cs_null_value) <> cs_null_value THEN 
      LET ls_tap_xml = ""

      LET ls_tap_content   = lo_contents.standard_contents
      LET ls_function_name = lo_contents.function_name

      LET ls_cdata = ls_tap_content

      LET li_func_index = ls_function_name.getIndexOf("(",1)-1
      IF (li_func_index <= 0) THEN
        LET li_func_pos = ls_function_name.getLength()
      ELSE
        LET li_func_pos = ls_function_name.subString(1,li_func_index)
      END IF    

      LET ls_function_name = lo_contents.tap_function_name 
      
     #20151110 mark
     #CALL adzp110_get_function_counts(ls_file_name,ls_function_name,ls_dgenv) RETURNING li_function_count
     #LET ls_new_function = "N" 
     #IF li_function_count > 1 OR (ls_function_name.subString(1,9) <> "function." AND ls_function_name.subString(1,7) <> "dialog.") THEN
     #  LET ls_new_function = "N" 
     #ELSE
     #  LET ls_new_function = "Y" 
     #END IF 
     #20151110 mark

      LET lo_tap_function_xml = p_xml_document.getDocumentElement()
      
      LET lo_tap_node_xml = lo_tap_function_xml.appendChildElement("section")
      
      CALL lo_tap_node_xml.setAttribute("id",ls_function_name)
      CALL lo_tap_node_xml.setAttribute("ver",lo_contents.point_version)

      #Begin:2015/11/09 by Hiko
      ##Begin:2014/08/06 by Hiko
      #LET ls_upd = ""
      #LET l_revision = ls_version
      #IF (lo_contents.point_type='m' AND ls_dgenv='s') OR
      #   (lo_contents.point_type='c' AND ls_dgenv='c') THEN #2014/12/17 by Hiko:dzbc005(使用標示)=dzbc007(客製標示)
      #   IF lo_contents.this_ver_modify CLIPPED="Y" THEN #SECTION都是取得有效的資料,所以這邊直接判斷本版次異動即可.
      #      IF l_revision>1 THEN #2014/12/10 by Hiko
      #         LET ls_upd = "u"
      #      END IF
      #   END IF
      #END IF
      
      #CALL lo_tap_node_xml.setAttribute("status",ls_upd)
      ##End:2014/08/06 by Hiko
      LET ls_ch = ""
      IF (lo_contents.point_type='m' AND ls_dgenv='s') OR
         (lo_contents.point_type='c' AND ls_dgenv='c') THEN #2014/12/17 by Hiko:dzbc005(使用標示)=dzbc007(客製標示)
         IF lo_contents.this_ver_modify CLIPPED="Y" THEN #SECTION都是取得有效的資料,所以這邊直接判斷本版次異動即可.
            LET ls_ch = "Y"
         END IF
      END IF

      CALL lo_tap_node_xml.setAttribute("ch",ls_ch)
      CALL lo_tap_node_xml.setAttribute("status","")
      #End:2015/11/09 by Hiko

      CALL lo_tap_node_xml.setAttribute("src",lo_contents.point_type)

      #Begin:2014/12/22 by Hiko:topstd不能修改客製的設計資料.
      CALL lo_tap_node_xml.setAttribute("readonly","")
      IF g_account="topstd" THEN
         IF lo_contents.point_type CLIPPED="c" THEN
            CALL lo_tap_node_xml.setAttribute("readonly","Y")
         END IF
      END IF
      #End:2015/09/01 by Hiko

      #End:2014/12/22 by Hiko:非M/S就將readonly設定為Y
      IF gs_type<>"M" AND gs_type<>"S" AND gs_type<>"Z" THEN #160809-00022:加上Z
         CALL lo_tap_node_xml.setAttribute("readonly","Y")
      END IF
      #Begin:2015/09/01 by Hiko

      CALL lo_tap_node_xml.setAttribute("modi_by_topstd","") #170309-00038

      LET lo_tap_cdata_xml = p_xml_document.createCDATASection(ls_cdata)
      CALL lo_tap_node_xml.appendChild(lo_tap_cdata_xml)
    END IF 
  END FOREACH  
  
  CLOSE lcur_get_section_custom_function
  
  LET l_tap_return = lsb_tap_strbuf.toString()
  
  FREE lo_contents.standard_contents
  FREE lcur_get_section_custom_function
  FREE lpre_get_section_custom_function

END FUNCTION

FUNCTION adzp110_get_section_if_modify(p_file_name,p_version,p_dgenv)
DEFINE
  p_file_name STRING,
  p_version   STRING,
  p_dgenv     STRING
DEFINE
  ls_file_name STRING,
  ls_version   STRING,
  ls_dgenv     STRING,
  ls_SQL       STRING,
  li_counts    INTEGER,
  ls_return    STRING

  LET ls_file_name = p_file_name.trim()
  LET ls_version   = p_version.trim()
  LET ls_dgenv     = p_dgenv.trim()

  LET li_counts = 0

  #Begin:200215-00009
  LET ls_sql = "select count(*)                                     ",
               "  from dzbd_t bd                                    ",
               "  inner join dzbc_t bc on bc.dzbc001  = bd.dzbd001  ",
               "                      and bc.dzbc004  = bd.dzbd003  ",
               "                      and bc.dzbc003  = bd.dzbd002  ",
               "                      and bc.dzbc005  = bd.dzbd004  ",
               " where bc.dzbcstus = 'Y'                            ",
               "   and bc.dzbc001  = '",ls_file_name,"'             ",
               "   and bc.dzbc002  = '",ls_version,"'               ",
               "   and bc.dzbc007  = '",ls_dgenv,"'                 ",
               "   and bd.dzbd004  <> 's'                           "
  #End:200215-00009
               
  PREPARE lpre_get_section_if_modify FROM ls_SQL
  DECLARE lcur_get_section_if_modify CURSOR FOR lpre_get_section_if_modify

  OPEN lcur_get_section_if_modify
  FETCH lcur_get_section_if_modify INTO li_counts
  CLOSE lcur_get_section_if_modify
  
  FREE lpre_get_section_if_modify
  FREE lcur_get_section_if_modify  

  LET ls_return = IIF(li_counts > 0,"Y","N")
  
  RETURN ls_return
  
END FUNCTION

################################################################################
#+ Other Functions
################################################################################

#以亂數產出副檔名
FUNCTION adzp110_gen_random_name()
DEFINE
  lr_random_name RECORD
    segment1 STRING,
    segment2 STRING,
    segment3 STRING,
    segment4 STRING
  END RECORD
DEFINE 
  li_random_value   INTEGER,
  li_max_random_num INTEGER,
  ls_final_name     STRING,
  ls_using_format   STRING
DEFINE  
  ls_return  STRING

  LET li_max_random_num = 9999
  LET ls_using_format   = "&&&&"
  
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_random_name.segment1 = li_random_value USING ls_using_format
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_random_name.segment2 = li_random_value USING ls_using_format
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_random_name.segment3 = li_random_value USING ls_using_format
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_random_name.segment4 = li_random_value USING ls_using_format
  
  LET ls_final_name = lr_random_name.segment1,".",
                      lr_random_name.segment2,".",
                      lr_random_name.segment3,".",
                      lr_random_name.segment4

  LET ls_return = ls_final_name
  
  RETURN ls_return                     
  
END FUNCTION

#+ 檢核輸入的參數
FUNCTION adzp110_check_argument(p_value)
DEFINE 
  p_value STRING
DEFINE 
  l_value    STRING,
  ls_crlf    STRING,
  ls_command STRING
DEFINE 
  l_return STRING

  LET l_value  = p_value
  LET l_return = ""

  LET ls_crlf = "\n"

  IF l_value IS NULL THEN
    LET ls_command = ls_crlf,
                     "Usage : r.r ",ui.Interface.getName()," [ProgramName(or ComponentName)] [ModuleName] [Version] [StdProgName] [StdProgVer] [SpecType] [DGENV]",
                     ls_crlf 
    DISPLAY ls_command
  ELSE
    LET l_return = l_value.trim()
  END IF
  
  RETURN l_return
  
END FUNCTION

FUNCTION adzp110_backup_file(p_src_filename,p_dst_filename)
DEFINE
  p_src_filename STRING,
  p_dst_filename STRING
DEFINE   
  ls_src_filename  STRING,
  ls_dst_filename  STRING,
  lb_delete        BOOLEAN,
  li_rename_status INTEGER

  LET ls_src_filename = p_src_filename
  LET ls_dst_filename = p_dst_filename

  CALL os.Path.delete(ls_dst_filename) RETURNING lb_delete
  CALL os.Path.rename(ls_src_filename,ls_dst_filename) RETURNING li_rename_status
  IF li_rename_status > 0 THEN
    DISPLAY "Original file ",ls_src_filename," rename to : ",ls_dst_filename
  END IF  
   
END FUNCTION

FUNCTION adzp110_delete_backup_file(p_file_name)
DEFINE
  p_file_name STRING
DEFINE   
  ls_file_name     STRING,
  li_delete_status INTEGER

  LET ls_file_name = p_file_name
  
  CALL os.Path.delete(ls_file_name) RETURNING li_delete_status #刪除tst備份檔
  
  IF li_delete_status > 0 THEN
    DISPLAY ls_file_name," Delete SUCCESS !!"
  ELSE  
    DISPLAY ls_file_name," Delete FAULT !!"
  END IF
   
END FUNCTION

FUNCTION adzp110_change_working_path(p_working_path)
DEFINE
  p_working_path STRING
DEFINE
  ls_working_path  STRING,
  ls_pwd           STRING,
  ls_status        STRING,
  li_ch_dir_status INTEGER
  
  LET ls_working_path = p_working_path
  LET ls_status = ""
  
  CALL os.Path.chdir(ls_working_path) RETURNING li_ch_dir_status
  CASE
    WHEN li_ch_dir_status = 0
      LET ls_status = "FAULT"
    WHEN li_ch_dir_status = 1
      LET ls_status = "SUCCESS" 
    OTHERWISE
      LET ls_status = ""
  END CASE
  
  DISPLAY "Changing path to : ",ls_working_path," --> ",ls_status
  CALL os.Path.pwd() RETURNING ls_pwd
  DISPLAY "Current working path : ",ls_pwd
  
END FUNCTION



FUNCTION adzp110_get_function_counts(p_program_name,p_function_name,p_dgenv)
DEFINE
  p_program_name  STRING,
  p_function_name STRING,
  p_dgenv         STRING
DEFINE
  ls_program_name  STRING,
  ls_function_name STRING,
  ls_dgenv         STRING,
  ls_SQL           STRING,
  li_counts        INTEGER,
  li_return        INTEGER

  LET ls_program_name  = p_program_name
  LET ls_function_name = p_function_name
  LET ls_dgenv         = p_dgenv 

  LET li_counts = 0

  #2013.05.15 只找 function or dialog 開頭的, 其他new值均設為"N"
  #Begin:200215-00009
  LET ls_SQL = "select count(*)                            ",
               "  from dzba_t ba                           ",
               " where 1=1                                 ",
               "   and ba.dzba001 = '",ls_program_name,"'  ",
               "   and ba.dzba003 = '",ls_function_name,"' ",
               "   and (                                   ",
               "        ba.dzba003 like 'function.%'       ",
               "        or                                 ", 
               "        ba.dzba003 like 'dialog.%'         ",
               "        or                                 ", 
               "        ba.dzba003 like 'report.%'         ",
               "       )                                   ",
               "   and ba.dzba010  = '",ls_dgenv,"'        "  #2014/05/27 by Hiko
  #End:200215-00009
               
  PREPARE lpre_function_counts FROM ls_SQL
  DECLARE lcur_function_counts CURSOR FOR lpre_function_counts

  OPEN lcur_function_counts
  FETCH lcur_function_counts INTO li_counts
  CLOSE lcur_function_counts
  
  FREE lpre_function_counts
  FREE lcur_function_counts  

  -- VER1_FLAG begin
  IF li_counts >= 1 THEN
    LET li_counts = 1
  END IF 
  -- VER1_FLAG end
  
  LET li_return = li_counts
  
  RETURN li_return
  
END FUNCTION

FUNCTION adzp110_get_program_style(p_program_name)
DEFINE
  p_program_name  STRING
DEFINE
  ls_program_name  STRING,
  ls_style         VARCHAR(100),
  ls_SQL           STRING
DEFINE  
  ls_return  STRING

  LET ls_program_name = p_program_name

  #Begin:200215-00009
  LET ls_SQL = "select nvl(gzza007,'Y') style             ",
               "  from gzza_t                             ",
               " where gzza001  = '",ls_program_name,"'   ",
               "   and gzzastus = 'Y'                     ",
               " union all                                ",
               "select nvl(de.gzde004,'Y') style          ",
               "  from gzde_t de                          ",
               " where de.gzde001 = '",ls_program_name,"' ",
               "   and de.gzdestus = 'Y'                  "
  #End:200215-00009
               
  PREPARE lpre_get_program_style FROM ls_SQL
  DECLARE lcur_get_program_style CURSOR FOR lpre_get_program_style

  OPEN lcur_get_program_style
  FETCH lcur_get_program_style INTO ls_style
  CLOSE lcur_get_program_style
  
  FREE lpre_get_program_style
  FREE lcur_get_program_style  

  LET ls_return = ls_style
  
  RETURN ls_return
  
END FUNCTION

#Begin:210826-00030#2
FUNCTION adzp110_get_std_section_verify(p_file_name,p_version)
DEFINE
  p_file_name   STRING,
  p_version     STRING
DEFINE
  ls_file_name  STRING,
  ls_version    STRING,
  ls_sql        STRING,
  li_counts     INTEGER,
  ls_return     STRING

  LET ls_file_name = p_file_name.trim()
  LET ls_version   = p_version.trim()

  LET li_counts = 0


  LET ls_sql = "select count(*)                                    ",
               "  from dzsf_t  df                                  ",
               " where df.dzsf001 = '",ls_file_name,"'             ",
               "   and df.dzsf005 = '",ls_version,"'               "


  PREPARE lpre_get_std_section_verify FROM ls_sql
  DECLARE lcur_get_std_section_verify CURSOR FOR lpre_get_std_section_verify

  OPEN lcur_get_std_section_verify
  FETCH lcur_get_std_section_verify INTO li_counts
  CLOSE lcur_get_std_section_verify

  FREE lpre_get_std_section_verify
  FREE lcur_get_std_section_verify

  IF li_counts > 0 THEN
     LET ls_return = "Y"
  ELSE
     LET ls_return = "N"
  END IF

  RETURN ls_return

END FUNCTION
#End
