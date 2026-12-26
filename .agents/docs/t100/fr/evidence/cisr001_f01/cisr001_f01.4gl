#該程式未解開Section, 採用最新樣板產出!
#該程式非freestyle程式!
{<section id="cisr001_f01.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:1(2026-12-24 11:40:53), PR版次:0001(1900-01-01 00:00:00)
#+ Customerized Version.: SD版次:(), PR版次:0001(2026-12-24 11:49:17)
#+ Build......: 000005
#+ Filename...: cisr001_f01
#+ Description: 晶圆对账单打印
#+ Creator....: 00000(2026-12-07 19:43:01)
#+ Modifier...: 00000 -SD/PR- 00000
 
{</section>}
 
{<section id="cisr001_f01.global" readonly="Y" type="s" >}
#報表 f01 樣板自動產生(Version:2)
#add-point:註解 name="global.memo"
#Memos
#add-point:
#add-point:填寫註解說明 name="global.memo_customerization"

#end add-point
#add-point:填寫註解說明(行業用) name="global.memo_industry"

#end add-point
 
IMPORT os
#add-point:增加匯入項目 name="global.import"

#end add-point
 
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"
GLOBALS "../../cfg/top_report.inc"                  #報表使用的global
 
#報表 type 宣告
DEFINE tm RECORD
       wc STRING                   #where condition
       END RECORD
 
DEFINE g_str           STRING,                      #列印條件回傳值              
       g_sql           STRING,
       g_tmp_table     STRING,                      #主報表暫存檔
       g_sql_ins       STRING                       #insert暫存檔SQL    
       
 
#add-point:自定義環境變數(Global Variable)(客製用) name="global.variable_customerization"

#end add-point
#add-point:自定義環境變數(Global Variable)(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="global.variable"

#end add-point
 
{</section>}
 
{<section id="cisr001_f01.main" readonly="Y" type="s" >}
PUBLIC FUNCTION cisr001_f01(p_arg1)
DEFINE  p_arg1 STRING                  #tm.wc  where condition
#add-point:init段define(客製用) name="component.define_customerization"

#end add-point
#add-point:init段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="component.define"

#end add-point
 
   LET tm.wc = p_arg1
 
   #add-point:報表元件參數準備 name="component.arg.prep"
   
   #end add-point
   
   #設定SQL錯誤記錄方式 (模組內定義有效)
   WHENEVER ERROR CALL cl_err_msg_log
 
   ##報表元件執行期間是否有錯誤代碼
   LET g_rep_success = 'Y'
   
   #報表元件代號      
   LET g_rep_code = "cisr001_f01"
   IF cl_null(tm.wc) THEN LET tm.wc = " 1=1" END IF
 
   #檢核 報表檔欄位數是否一致
   CALL cisr001_f01_chk_reptable()
   
   IF g_rep_success = 'N' THEN
      RETURN
   END IF
   #報表select欄位準備
   CALL cisr001_f01_sel_prep()
 
   IF g_rep_success = 'N' THEN
      RETURN
   END IF   
 
   #將資料存入tmptable
   CALL cisr001_f01_ins_data() 
 
   IF g_rep_success = 'N' THEN
      RETURN
   END IF   
   #將tmptable資料印出
   CALL cisr001_f01_rep_data()
 
END FUNCTION
 
{</section>}
 
{<section id="cisr001_f01._chk_reptable" readonly="Y" type="s" >}
PRIVATE FUNCTION cisr001_f01_chk_reptable()
 
 
   #可切換資料庫，避免大量資料佔資源及空間
   #add-point:create_tmp.before name="chk_reptable.before"
   
   #end add-point:chk_reptable.before
 
   #主報表TEMP TABLE的欄位SQL   
   LET g_sql = "fr_sessionid.gzgh_t.gzgh013,fr_timestamp.gzgh_t.gzgh007,isafdocno.isaf_t.isafdocno,isaf002.isaf_t.isaf002,pmaal_t_pmaal004.pmaal_t.pmaal004,isaf008.isaf_t.isaf008,isacl_t_isacl004.isacl_t.isacl004,isaf058.isaf_t.isaf058,ooibl_t_ooibl004.ooibl_t.ooibl004,ooag_t_ooag011.ooag_t.ooag011,isaf100.isaf_t.isaf100,isaf010.isaf_t.isaf010,isaf011.isaf_t.isaf011,isaf027.isaf_t.isaf027,isaf029.isaf_t.isaf029,isaf030.isaf_t.isaf030,isaf068.isaf_t.isaf068,isag009.isag_t.isag009,isag005.isag_t.isag005,isag004.isag_t.isag004,isag017.isag_t.isag017,isag103.isag_t.isag103,xmdk_t_xmdkdocno.xmdk_t.xmdkdocno,xmdk_t_xmdkdocdt.xmdk_t.xmdkdocdt,xmda_t_xmdadocno.xmda_t.xmdadocno,xmda_t_xmdadocdt.xmda_t.xmdadocdt,pmdl_t_pmdldocno.pmdl_t.pmdldocno,pmdl_t_pmdldocdt.pmdl_t.pmdldocdt,xmdc_t_xmdcua020.xmdc_t.xmdcua020" 
   
   #建立TEMP TABLE,主報表序號1 
   LET g_rep_tmpname[1] = "cisr001_f01_t"
   IF NOT cl_fr_check_reptable(g_sql) THEN
      LET g_rep_success = 'N'  
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = "lib-00438"
      LET g_errparam.extend = NULL
      LET g_errparam.popup = FALSE
      LET g_errparam.replace[1] = "cisr001_f01_t"
      CALL cl_err()            
   END IF
   #可切換資料庫，避免大量資料佔資源及空間
   #add-point:create_tmp.after name="chk_reptable.after"
   
   #end add-point:chk_reptable.after
END FUNCTION
 
{</section>}
 
{<section id="cisr001_f01.sel_prep" readonly="Y" type="s" >}
#+ 選單功能實際執行處
PRIVATE FUNCTION cisr001_f01_sel_prep()
DEFINE g_select      STRING
DEFINE g_from        STRING
DEFINE g_where       STRING
DEFINE l_sid         LIKE gzgh_t.gzgh013   #FR sessionid
DEFINE l_timestamp   LIKE gzgh_t.gzgh007   #FR timestamp
DEFINE l_sb          base.StringBuffer
 
#add-point:sel_prep段define(客製用) name="sel_prep.define_customerization"

#end add-point
#add-point:sel_prep段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="sel_prep.define"

#end add-point
 
   #add-point:sel_prep before name="sel_prep.before"
   
   #end add-point
 
   #add-point:sel_prep g_select name="sel_prep.g_select"
   
   #end add-point
   #FR前2個欄位為sessionid、timestamp
   CALL cl_fr_get_sid_timestamp() RETURNING g_fr_sessionid,g_fr_timestamp
   LET g_select = " SELECT '",g_fr_sessionid,"',to_timestamp('",g_fr_timestamp,"','yyyy-mm-dd hh24:mi:ss'),","isafdocno,isaf002,pmaal_t.pmaal004,isaf008,isacl_t.isacl004,isaf058,ooibl_t.ooibl004,ooag_t.ooag011,isaf100,isaf010,isaf011,isaf027,isaf029,isaf030,isaf068,isag009,isag005,isag004,isag017,isag103, 
       xmdk_t.xmdkdocno,xmdk_t.xmdkdocdt,xmda_t.xmdadocno,xmda_t.xmdadocdt,pmdl_t.pmdldocno,pmdl_t.pmdldocdt,xmdc_t.xmdcua020"
 
   #add-point:sel_prep g_from name="sel_prep.g_from"
   LET g_select = " SELECT '",g_fr_sessionid,"',to_timestamp('",g_fr_timestamp,"','yyyy-mm-dd hh24:mi:ss'),","isafdocno,isaf002,pmaal_t.pmaal004,isaf008,isacl_t.isacl004,isaf058,ooibl_t.ooibl004,ooag_t.ooag011,isaf100,isaf010,isaf011,isaf027,isaf029,isaf030,isaf068,isag009,isag005,isag004,isag017,isag103*isag015,xmdk_t.xmdkdocno,xmdk_t.xmdkdocdt, 
       xmda_t.xmdadocno,xmda_t.xmdadocdt,xmda_t.xmda033,NULL,xmdc_t.xmdcua020"
   #end add-point
    LET g_from = " FROM isaf_t,isag_t,isacl_t,ooibl_t,pmaal_t,xmdk_t,xmda_t,pmdl_t,ooag_t,xmdc_t"
 
   #add-point:sel_prep g_where name="sel_prep.g_where"
    LET g_from = " FROM isaf_t ",
                 " LEFT JOIN isag_t ON isagent = isafent AND isagcomp = isafcomp AND isagdocno = isafdocno ",
                 " LEFT JOIN ooef_t ON ooefent = isafent AND ooef001 = isafcomp AND ooefstus = 'Y' ",
                 " LEFT JOIN isacl_t ON isaclent = isafent AND isacl001 = ooef019 AND isacl002 = isaf008 AND isacl003 = '",g_dlang,"' ",
                 " LEFT JOIN ooibl_t ON ooiblent = isafent AND ooibl001 = '2' AND ooibl002 = isaf058 AND ooibl003 = '",g_dlang,"' ",
                 " LEFT JOIN pmaal_t ON pmaalent = isafent AND pmaal001 = isaf002 AND pmaal002 =  '",g_dlang,"' ", 
                 " LEFT JOIN xmdk_t ON xmdkent = isagent AND xmdksite = isafsite AND xmdkdocno = isag002 ",
                 " LEFT JOIN xmdl_t ON xmdlent = xmdkent AND xmdlsite = xmdksite AND xmdldocno = xmdkdocno ",
                 " LEFT JOIN xmda_t ON xmdaent = isagent AND xmdasite = isafsite AND xmdadocno = isag019 ",
                 " LEFT JOIN xmdc_t ON xmdcent = xmdaent AND xmdcsite = xmdasite AND xmdcdocno = xmdl003 AND xmdcseq = xmdl004  ",
#                 " LEFT JOIN pmdl_t ON ",
                 " LEFT JOIN ooag_t ON ooagent = isafent AND ooag001 = isaf005 AND ooagstus = 'Y' "
   #end add-point
    LET g_where = " WHERE " ,tm.wc CLIPPED
 
   #add-point:sel_prep g_order name="sel_prep.g_order"
   LET g_where = " WHERE isafent = ",g_enterprise," AND isafsite = '",g_site,"' AND ",tm.wc CLIPPED
   #end add-point
 
   #add-point:sel_prep.sql.before name="sel_prep.sql.before"
   
   #end add-point:sel_prep.sql.before
   LET g_where = g_where ,cl_sql_add_filter("isaf_t")   #資料過濾功能
   LET g_sql = g_select CLIPPED ," ",g_from CLIPPED ," ",g_where CLIPPED
   LET g_sql = cl_sql_add_mask(g_sql)    #遮蔽特定資料, 若寫至add-point也需複製此段
   LET g_sql_ins = g_sql
   #add-point:sel_prep.sql.after name="sel_prep.sql.after"
   DISPLAY "g_sql: ",g_sql
   #end add-point
   PREPARE cisr001_f01_prepare FROM g_sql
   IF STATUS THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = 'prepare:'
      LET g_errparam.code   = STATUS
      LET g_errparam.popup  = TRUE
      CALL cl_err()
      LET g_rep_success = 'N' 
   END IF
   DECLARE cisr001_f01_curs CURSOR FOR cisr001_f01_prepare
 
END FUNCTION
 
{</section>}
 
{<section id="cisr001_f01.ins_data" readonly="Y" type="s" >}
PRIVATE FUNCTION cisr001_f01_ins_data()
DEFINE sr RECORD 
   isafdocno LIKE isaf_t.isafdocno, 
   isaf002 LIKE isaf_t.isaf002, 
   pmaal_t_pmaal004 LIKE pmaal_t.pmaal004, 
   isaf008 LIKE isaf_t.isaf008, 
   isacl_t_isacl004 LIKE isacl_t.isacl004, 
   isaf058 LIKE isaf_t.isaf058, 
   ooibl_t_ooibl004 LIKE ooibl_t.ooibl004, 
   ooag_t_ooag011 LIKE ooag_t.ooag011, 
   isaf100 LIKE isaf_t.isaf100, 
   isaf010 LIKE isaf_t.isaf010, 
   isaf011 LIKE isaf_t.isaf011, 
   isaf027 LIKE isaf_t.isaf027, 
   isaf029 LIKE isaf_t.isaf029, 
   isaf030 LIKE isaf_t.isaf030, 
   isaf068 LIKE isaf_t.isaf068, 
   isag009 LIKE isag_t.isag009, 
   isag005 LIKE isag_t.isag005, 
   isag004 LIKE isag_t.isag004, 
   isag017 LIKE isag_t.isag017, 
   isag103 LIKE isag_t.isag103, 
   xmdk_t_xmdkdocno LIKE xmdk_t.xmdkdocno, 
   xmdk_t_xmdkdocdt LIKE xmdk_t.xmdkdocdt, 
   xmda_t_xmdadocno LIKE xmda_t.xmdadocno, 
   xmda_t_xmdadocdt LIKE xmda_t.xmdadocdt, 
   pmdl_t_pmdldocno LIKE pmdl_t.pmdldocno, 
   pmdl_t_pmdldocdt LIKE pmdl_t.pmdldocdt, 
   xmdc_t_xmdcua020 LIKE xmdc_t.xmdcua020
 END RECORD
#add-point:ins_data段define (客製用) name="ins_data.define_customerization"

#end add-point
#add-point:ins_data段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ins_data.define"

#end add-point
 
    #add-point:ins_data段before name="ins_data.before"
    
    #end add-point
 
    LET g_rep_success = 'Y'
    LET g_tmp_table = g_rep_db,"cisr001_f01","_t"
    LET g_sql_ins = "INSERT INTO ",g_tmp_table," ",g_sql_ins    
    PREPARE cisr001_f01_pre_ins FROM g_sql_ins
    EXECUTE cisr001_f01_pre_ins
    IF SQLCA.sqlcode THEN
       INITIALIZE g_errparam TO NULL
       LET g_errparam.extend = "cisr001_f01_ins_tmp"
       LET g_errparam.code   = SQLCA.sqlcode
       LET g_errparam.popup  = FALSE
       CALL cl_err()       
       LET g_rep_success = 'N'
    END IF    
    
    #add-point:ins_data段foreach name="ins_data.foreach"
    
    #end add-point
 
    #add-point:ins_data段before.save name="ins_data.before.save"
    
    #end add-point    
 
    #add-point:ins_data段after_save name="ins_data.after.save"
    
    #end add-point
 
    
    #add-point:ins_data段after name="ins_data.after"
    
    #end add-point
 
END FUNCTION
 
{</section>}
 
{<section id="cisr001_f01.rep_data" readonly="Y" type="s" >}
PRIVATE FUNCTION cisr001_f01_rep_data()
#add-point:rep_data.define (客製用) name="rep_data.define_customerization"

#end add-point:rep_data.define
#add-point:rep_data.define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="rep_data.define"

#end add-point:rep_data.define
 
    #add-point:rep_data.before name="rep_data.before"
    
    #end add-point:rep_data.before
    
    CALL cl_fr_view()
    #add-point:rep_data.after name="rep_data.after"
    
    #end add-point:rep_data.after
END FUNCTION
 
{</section>}
 
{<section id="cisr001_f01.other_function" readonly="Y" type="s" >}

 
{</section>}
 
