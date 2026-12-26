#該程式未解開Section, 採用最新樣板產出!
#該程式非freestyle程式!
{<section id="azzi910.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0025(2024-07-01 09:23:45), PR版次:0025(2024-11-28 17:15:49)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000979
#+ Filename...: azzi910
#+ Description: 作業基本資料維護
#+ Creator....: <工号>(2013-06-01 00:00:00)
#+ Modifier...: <工号> -SD/PR- <工号>
 
{</section>}
 
{<section id="azzi910.global" type="s" >}
#應用 i01 樣板自動產生(Version:82)
#add-point:填寫註解說明 name="global.memo"
#160419-00008 #1 2016/04/19 by <人员> 新增ph作業時，發現"歸屬行業別"未被帶出ph
#160524-00047 #1 2016/05/24 by <人员> 註冊ACC 作業在azzi910的程式編號(gzzz002) 也要可以通過不可以擋住
#160720-00010 #1 2016/07/20 by <人员> 刪除作業編號時，順便把azzi800 及azzi850 註冊資料一併刪除 
#170313-00024 #1 2017/03/13 by <人员> 修正 azzi910 程式編號檢核邏輯到azzi900檢核是否有此編號
#171016-00029 #1 2017/10/16 by <工号>  新增時 gzzal003 由程式名稱給 修改時不給值
#180903-00002 #1 2018/09/19 by <工号>  新增維護作業icon的功能
#181001-00021 #1 2018/10/01 by <工号>  調整新增作業編號時，當按下確定 預設帶出 作業編號=程式編號的程式名稱 
#181011-00002 #1 2018/10/11 by <工号>  azzi910 增加控卡當程式編號是azzi310歸屬模組，就強制指定AZZ
#181031-00033 #1 2018/10/31 by <工号>  調整首頁示意圖存放路徑
#181128-00048 #1 2018/12/03 by <工号>  3.0功能回追1.0環境(1.調整判斷系統版本的方式 2.取消180903-00002相關段落)
#                                     (代追單190424-00003) 新增作業時，額外insert azzi850 當下ENT 的admin-01 or admin
#210201-00028 #1 2021/02/01 by <工号>  修正在行業主機，無法註冊標準程式(_ux)問題
#211125-00008 #1 2021/11/26 by <工号>  <HOST_A>和<HOST_B>主機改為標準環境，為避免和<HOST_C>主機標準有衝突，配合調整在<HOST_A>及<HOST_B>環境下不允許異動
#240621-00021 #5 2024/07/01 by <工号>  作業批次同步到雅典娜athena智區平台  
#end add-point
#add-point:填寫註解說明(客製用) name="global.memo_customerization"

#end add-point
#(ver:55) ---start---
#add-point:填寫註解說明(行業用) name="global.memo_industry"

#end add-point
#(ver:55) --- end --- 
 
IMPORT os
IMPORT util
IMPORT FGL lib_cl_dlg
IMPORT JAVA com.fourjs.fgl.lang.FglRecord  #(ver:56) add
#add-point:增加匯入項目 name="global.import"

#end add-point
 
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"  
#(ver:56) ---add start---
GLOBALS
#單身匯excel POI變數
TYPE rec_arr_type           ARRAY [] OF com.fourjs.fgl.lang.FglRecord
DEFINE g_export_tag         DYNAMIC ARRAY OF rec_arr_type                 #畫面欄位數
DEFINE g_export_tabname     DYNAMIC ARRAY OF STRING                       #畫面名稱
END GLOBALS
#(ver:56) --- add end ---
 
#add-point:增加匯入變數檔 name="global.inc"

#end add-point
 
#單頭 type 宣告
PRIVATE TYPE type_g_gzzz_m RECORD
       gzzz001 LIKE gzzz_t.gzzz001, 
   gzzz002 LIKE gzzz_t.gzzz002, 
   gzzz002_desc LIKE gzzal_t.gzzal003, 
   gzzal003 LIKE gzzal_t.gzzal003, 
   gzzal005 LIKE gzzal_t.gzzal005, 
   gzzal004 LIKE gzzal_t.gzzal004, 
   gzzz003 LIKE gzzz_t.gzzz003, 
   gzzz003_desc LIKE gzzk_t.gzzk004, 
   gzzz004 LIKE gzzz_t.gzzz004, 
   gzzz005 LIKE gzzz_t.gzzz005, 
   gzzz010 LIKE gzzz_t.gzzz010, 
   gzzz006 LIKE gzzz_t.gzzz006, 
   gzzzstus LIKE gzzz_t.gzzzstus, 
   gzzz007 LIKE gzzz_t.gzzz007, 
   gzzz008 LIKE gzzz_t.gzzz008, 
   gzzzownid LIKE gzzz_t.gzzzownid, 
   gzzzownid_desc LIKE ooag_t.ooag011, 
   gzzzowndp LIKE gzzz_t.gzzzowndp, 
   gzzzowndp_desc LIKE ooefl_t.ooefl003, 
   gzzzcrtid LIKE gzzz_t.gzzzcrtid, 
   gzzzcrtid_desc LIKE ooag_t.ooag011, 
   gzzzcrtdp LIKE gzzz_t.gzzzcrtdp, 
   gzzzcrtdp_desc LIKE ooefl_t.ooefl003, 
   gzzzcrtdt LIKE gzzz_t.gzzzcrtdt, 
   gzzzmodid LIKE gzzz_t.gzzzmodid, 
   gzzzmodid_desc LIKE ooag_t.ooag011, 
   gzzzmoddt LIKE gzzz_t.gzzzmoddt
       END RECORD
 
DEFINE g_browser    DYNAMIC ARRAY OF RECORD  #查詢方案用陣列 
         b_statepic     LIKE type_t.chr50,
         b_b_state LIKE type_t.chr50,
      b_gzzz001 LIKE gzzz_t.gzzz001,
   b_gzzz001_desc LIKE type_t.chr200,
      b_gzzz002 LIKE gzzz_t.gzzz002,
      b_gzzz005 LIKE gzzz_t.gzzz005
      END RECORD 
 
#add-point:自定義模組變數(Module Variable) (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="global.variable"
#DEFINE g_status_sw           LIKE type_t.num5              #是否重新產生str
DEFINE lm_tmp                 STRING   #211125-00008
#240621-00021#5 add(s)
PRIVATE TYPE type_parameter RECORD
      gzzz001      LIKE gzzz_t.gzzz001,
      p_cmd        LIKE type_t.chr1,
      p_lang       LIKE gzzy_t.gzzy001,
      gzzal003     LIKE gzzal_t.gzzal003,
        wc               STRING
                     END RECORD
DEFINE g_param type_parameter
DEFINE g_run_param      RECORD
            prog        STRING,
            param       DYNAMIC ARRAY OF STRING
                        END RECORD
#240621-00021#5 add(e)
#end add-point
 
#模組變數(Module Variables)
DEFINE g_gzzz_m        type_g_gzzz_m  #單頭變數宣告
DEFINE g_gzzz_m_t      type_g_gzzz_m  #單頭舊值宣告(系統還原用)
DEFINE g_gzzz_m_o      type_g_gzzz_m  #單頭舊值宣告(其他用途)
DEFINE g_gzzz_m_mask_o type_g_gzzz_m  #轉換遮罩前資料
DEFINE g_gzzz_m_mask_n type_g_gzzz_m  #轉換遮罩後資料
 
   DEFINE g_gzzz001_t LIKE gzzz_t.gzzz001
 
   
 
   
DEFINE g_master_multi_table_t    RECORD
      gzzal001 LIKE gzzal_t.gzzal001,
      gzzal003 LIKE gzzal_t.gzzal003,
      gzzal005 LIKE gzzal_t.gzzal005,
      gzzal004 LIKE gzzal_t.gzzal004
      END RECORD
 
DEFINE g_wc                  STRING                        #儲存查詢條件
DEFINE g_wc_t                STRING                        #備份查詢條件
DEFINE g_wc_filter           STRING                        #儲存過濾查詢條件
DEFINE g_wc_filter_t         STRING                        #備份過濾查詢條件
DEFINE g_sql                 STRING                        #資料撈取用SQL(含reference)
DEFINE g_forupd_sql          STRING                        #資料鎖定用SQL
DEFINE g_cnt                 LIKE type_t.num10             #指標/統計用變數
DEFINE g_jump                LIKE type_t.num10             #查詢指定的筆數 
DEFINE g_no_ask              LIKE type_t.num5              #是否開啟指定筆視窗 
DEFINE g_rec_b               LIKE type_t.num10             #單身筆數                         
DEFINE l_ac                  LIKE type_t.num10             #目前處理的ARRAY CNT 
DEFINE g_curr_diag           ui.Dialog                     #Current Dialog     
DEFINE gwin_curr             ui.Window                     #Current Window
DEFINE gfrm_curr             ui.Form                       #Current Form
DEFINE g_pagestart           LIKE type_t.num10             #page起始筆數
DEFINE g_page_action         STRING                        #page action
DEFINE g_header_hidden       LIKE type_t.num5              #隱藏單頭
DEFINE g_worksheet_hidden    LIKE type_t.num5              #隱藏工作Panel
DEFINE g_page                STRING                        #第幾頁
DEFINE g_current_sw          BOOLEAN                       #Browser所在筆數用開關
DEFINE g_ch                  base.Channel                  #外串程式用
DEFINE g_state               STRING                        #確認前一個動作是否為新增/複製
DEFINE g_ref_fields          DYNAMIC ARRAY OF VARCHAR(500) #reference用陣列
DEFINE g_ref_vars            DYNAMIC ARRAY OF VARCHAR(500) #reference用陣列
DEFINE g_rtn_fields          DYNAMIC ARRAY OF VARCHAR(500) #reference用陣列
DEFINE g_error_show          LIKE type_t.num5              #是否顯示資料過多的錯誤訊息
DEFINE g_aw                  STRING                        #確定當下點擊的單身(modify_detail用)
DEFINE g_chk                 BOOLEAN                       #助記碼判斷用
DEFINE g_default             BOOLEAN                       #是否有外部參數查詢
DEFINE g_log1                STRING                        #cl_log_modified_record用(舊值)
DEFINE g_log2                STRING                        #cl_log_modified_record用(新值)
 
#快速搜尋用
DEFINE g_searchcol           STRING                        #查詢欄位代碼
DEFINE g_searchstr           STRING                        #查詢欄位字串
DEFINE g_order               STRING                        #查詢排序模式
 
#Browser用
DEFINE g_current_idx         LIKE type_t.num10             #Browser 所在筆數(當下page)
DEFINE g_current_row         LIKE type_t.num10             #Browser 所在筆數(暫存用)
DEFINE g_current_cnt         LIKE type_t.num10             #Browser 總筆數(當下page)
DEFINE g_browser_idx         LIKE type_t.num10             #Browser 所在筆數(所有資料)
DEFINE g_browser_cnt         LIKE type_t.num10             #Browser 總筆數(所有資料)
DEFINE g_row_index           LIKE type_t.num10             #階層樹狀用指標
DEFINE g_add_browse          STRING                        #新增填充用WC
DEFINE g_err_rec             LIKE type_t.chr1              #紀錄是否有錯誤   #161130-00056
 
#190108-00038 ---start---
DEFINE g_simple_mode         LIKE type_t.num5              #是否切換為簡化模式(TRUE:簡化  FALSE:標準)
DEFINE g_simple_name         LIKE dzzc_t.dzzc002           #簡易畫面的名稱
DEFINE g_current_mode        LIKE type_t.chr10             #紀錄目前的畫面是什麼模式(simple:簡化  standard:標準)
DEFINE g_simple_mode_exists  LIKE type_t.chr1              #紀錄是否有簡化模式可供切換(Y/N)
DEFINE gs_first_time         LIKE type_t.chr1              ##紀錄是否為第一次進入init()段
#190108-00038 --- end ---
DEFINE g_autocomplete_param  DYNAMIC ARRAY OF LIKE type_t.chr1000   #autocomplete功能的傳入參數   #190121-00003
DEFINE g_other_wc            LIKE type_t.chr2000           #其他條件   #190121-00003
 
#add-point:自定義客戶專用模組變數(Module Variable) name="global.variable_customerization" 

#end add-point
 
#add-point:傳入參數說明(global.argv) name="global.argv"

#end add-point
 
{</section>}
 
{<section id="azzi910.main" type="s" >}
#應用 a26 樣板自動產生(Version:9)
#+ 作業開始(主程式類型)
MAIN
   #add-point:main段define(客製用) name="main.define_customerization"
   
   #end add-point   
   #add-point:main段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="main.define"
 
   #end add-point   
   
   OPTIONS
   INPUT NO WRAP
   DEFER INTERRUPT
   
   #設定SQL錯誤記錄方式 (模組內定義有效)
   WHENEVER ERROR CALL cl_err_msg_log
       
   #依模組進行系統初始化設定(系統設定)
   CALL cl_ap_init("azz","")
 
   #add-point:作業初始化 name="main.init"
   
   #end add-point
   
   
 
   #LOCK CURSOR (identifier)
   #add-point:SQL_define name="main.define_sql"
   
   #end add-point
   LET g_forupd_sql = " SELECT gzzz001,gzzz002,'','','','',gzzz003,'',gzzz004,gzzz005,gzzz010,gzzz006,gzzzstus,gzzz007,gzzz008,gzzzownid,'',gzzzowndp,'',gzzzcrtid,'',gzzzcrtdp,'',gzzzcrtdt,gzzzmodid,'',gzzzmoddt", 
                      " FROM gzzz_t",
                      " WHERE gzzz001=? FOR UPDATE"
   #add-point:SQL_define name="main.after_define_sql"
   
   #end add-point
   LET g_forupd_sql = cl_sql_forupd(g_forupd_sql)                #轉換不同資料庫語法
   LET g_forupd_sql = cl_sql_add_mask(g_forupd_sql)              #遮蔽特定資料
   DECLARE azzi910_cl CURSOR FROM g_forupd_sql                 # LOCK CURSOR
   CALL azzi910_chk_data_exist(g_forupd_sql)   #190806-00019
 
   LET g_sql = " SELECT DISTINCT t0.gzzz001,t0.gzzz002,t0.gzzz003,t0.gzzz004,t0.gzzz005,t0.gzzz010,t0.gzzz006,t0.gzzzstus,t0.gzzz007,t0.gzzz008,t0.gzzzownid,t0.gzzzowndp,t0.gzzzcrtid,t0.gzzzcrtdp,t0.gzzzcrtdt,t0.gzzzmodid,t0.gzzzmoddt,t1.gzzal003 ,t2.gzzk004 ,t3.ooag011 ,t4.ooefl003 ,t5.ooag011 ,t6.ooefl003 , 
       t7.ooag011",
               " FROM gzzz_t t0",
                              " LEFT JOIN gzzal_t t1 ON t1.gzzal001=t0.gzzz002 AND t1.gzzal002='"||g_lang||"' ",
               " LEFT JOIN gzzk_t t2 ON t2.gzzk001=t0.gzzz002 AND t2.gzzk002=t0.gzzz003  ",
               " LEFT JOIN ooag_t t3 ON t3.ooagent="||g_enterprise||" AND t3.ooag001=t0.gzzzownid  ",
               " LEFT JOIN ooefl_t t4 ON t4.ooeflent="||g_enterprise||" AND t4.ooefl001=t0.gzzzowndp AND t4.ooefl002='"||g_dlang||"' ",
               " LEFT JOIN ooag_t t5 ON t5.ooagent="||g_enterprise||" AND t5.ooag001=t0.gzzzcrtid  ",
               " LEFT JOIN ooefl_t t6 ON t6.ooeflent="||g_enterprise||" AND t6.ooefl001=t0.gzzzcrtdp AND t6.ooefl002='"||g_dlang||"' ",
               " LEFT JOIN ooag_t t7 ON t7.ooagent="||g_enterprise||" AND t7.ooag001=t0.gzzzmodid  ",
 
               " WHERE  t0.gzzz001 = ?"
   LET g_sql = cl_sql_add_mask(g_sql)              #遮蔽特定資料
   #add-point:SQL_define name="main.after_refresh_sql"
   
   #end add-point
   PREPARE azzi910_master_referesh FROM g_sql
 
    
 
 
   #190108-00038 ---start---
   
   #190108-00038 --- end ---
  
   IF g_bgjob = "Y" THEN
      #add-point:Service Call name="main.servicecall"
      
      #end add-point
   ELSE
      #畫面開啟 (identifier)
      #190108-00038 ---modify start---
      OPEN WINDOW w_azzi910 WITH FORM cl_ap_formpath('azz',g_code)
      #190108-00038 --- modify end ---   
 
      #瀏覽頁簽資料初始化
      CALL cl_ui_init()
   
      #程式初始化
      CALL azzi910_init()   
 
      #進入選單 Menu (="N")
      CALL azzi910_ui_dialog() 
      
      #add-point:畫面關閉前 name="main.before_close"
      
      #end add-point
 
      #畫面關閉
      CLOSE WINDOW w_azzi910
      
   END IF 
   
   CLOSE azzi910_cl
   
   
 
   #add-point:作業離開前 name="main.exit"
   
   #end add-point
 
   #離開作業
   CALL cl_ap_exitprogram("0")
END MAIN
 
 
 
 
{</section>}
 
{<section id="azzi910.init" type="s" >}
#+ 瀏覽頁簽資料初始化
PRIVATE FUNCTION azzi910_init() RETURNS ()   #200213-00032
   #add-point:init段define(客製用) name="init.define_customerization"
   
   #end add-point
   #190108-00038 ---start---
   DEFINE tpl_msg            STRING
   DEFINE tpl_node           om.DomNode
   DEFINE tpl_nodelist       om.NodeList
   DEFINE tpl_node_name      STRING
   DEFINE tpl_node_tagname   STRING
   DEFINE tpl_i              LIKE type_t.num5
   #190108-00038 --- end ---
   #add-point:init段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="init.define"
 
   #end add-point
   
   #add-point:Function前置處理  name="init.pre_function"
   
   #end add-point
   
   #定義combobox狀態
      CALL cl_set_combo_scc_part('gzzzstus','17','N,Y')
 
      CALL cl_set_combo_scc('gzzz006','24') 
 
   LET g_error_show = 1
   LET g_err_rec = "N"   #161130-00056
   LET gwin_curr = ui.Window.getCurrent()
   LET gfrm_curr = gwin_curr.getForm()   
   
   #190108-00038 ---start---
   CALL gfrm_curr.setElementHidden('ui_change',1)   #隱藏畫面切換action
   #190108-00038 --- end ---
  
   #add-point:畫面資料初始化 name="init.init"
   IF FGL_GETENV("DGENV") = "s" THEN
      CALL cl_set_combo_module_reg("gzzz005",1)
   ELSE
      CALL cl_set_combo_module("gzzz005",1)
   END IF
   CALL s_azzi030_cb_gzha001("gzzz007")                    #佈景編號ComboBox
   CALL cl_set_combo_industry("gzzz010")
   #LET g_status_sw =  FALSE
     
   #end add-point
 
   #第一次進入init段時才跑default_search()，以避免後續作畫面轉換時因為重複執行init()段而導致g_wc條件值被異動
   IF cl_null(gs_first_time) OR gs_first_time <> "N" THEN   #190108-00038
      #根據外部參數進行搜尋
      CALL azzi910_default_search()
   END IF   #190108-00038
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.chk_data_exist" type="s" >}
#+ 異動前先確認該筆資料是否存在
PRIVATE FUNCTION azzi910_chk_data_exist(ps_sql) RETURNS ()   #200213-00032
   #add-point:chk_data_exist段define(客製用) name="chk_data_exist.define_customerization"
   
   #end add-point
   DEFINE ps_sql         STRING
   DEFINE ls_sql         STRING
   DEFINE ls_b           LIKE type_t.num5
   DEFINE ls_e           LIKE type_t.num5
   DEFINE ls_table       LIKE type_t.chr20
   DEFINE ls_wc          STRING
   #add-point:chk_data_exist段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="chk_
   
   #end add-point
 
   #add-point:chk_data_exist段action_chk name="chk_data_exist.action_chk"
   
   #end add-point
 
   #200220-00002 ---modify start---
   #因應多資料庫，需依照各資料庫的語法做截取
   #ORACLE
   &ifdef is_ora
      LET ls_table = ""
      LET ls_wc = ""
      LET ls_b = ps_sql.getIndexOf("FROM",1)+5
      LET ls_e = ps_sql.getIndexOf("WHERE",ls_b)-1
      LET ls_table = ps_sql.subString(ls_b,ls_e)
 
      LET ls_b = ps_sql.getIndexOf("WHERE",1)
      LET ls_e = ps_sql.getIndexOf(" FOR ",ls_b)
      LET ls_wc = ps_sql.subString(ls_b,ls_e)
   &endif
 
   #MSV
   &ifdef is_msv
      LET ls_table = ""
      LET ls_wc = ""
      LET ls_b = ps_sql.getIndexOf("FROM",1)+5
      LET ls_e = ps_sql.getIndexOf("WITH",ls_b)-1
      LET ls_table = ps_sql.subString(ls_b,ls_e)
 
      LET ls_b = ps_sql.getIndexOf("WHERE",1)
      LET ls_e = ps_sql.getLength()
      LET ls_wc = ps_sql.subString(ls_b,ls_e)
   &endif
   #200220-00002 --- modify end ---
   
   #210511-00011 ---start---
   #POSTGRE
   &ifdef is_pgs
      LET ls_table = ""
      LET ls_wc = ""
      LET ls_b = ps_sql.getIndexOf("FROM",1)+5
      LET ls_e = ps_sql.getIndexOf("WHERE",ls_b)-1
      LET ls_table = ps_sql.subString(ls_b,ls_e)
 
      LET ls_b = ps_sql.getIndexOf("WHERE",1)
      LET ls_e = ps_sql.getIndexOf(" FOR ",ls_b)
      LET ls_wc = ps_sql.subString(ls_b,ls_e)
   &endif
   #210511-00011 --- end ---
 
   LET ls_sql = "SELECT COUNT(1) FROM ",ls_table," ",ls_wc
   PREPARE azzi910_chk_data_exist_pre FROM ls_sql
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = 'PREPARE azzi910_chk_data_exist_pre ERROR'
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CALL cl_err()
   END IF
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.ui_dialog" type="s" >}
#+ 選單功能實際執行處
PRIVATE FUNCTION azzi910_ui_dialog() RETURNS ()   #200213-00032
   #add-point:ui_dialog段define(客製用) name="ui_dialog.define_customerization"
   
   #end add-point
   DEFINE li_exit   LIKE type_t.num10       #判別是否為離開作業
   DEFINE li_idx    LIKE type_t.num10       #指標變數
   DEFINE ls_wc     STRING                  #wc用
   DEFINE la_param  RECORD                  #程式串查用變數
          prog       STRING,
          actionid   STRING,
          background LIKE type_t.chr1,
          param      DYNAMIC ARRAY OF STRING
                    END RECORD
   DEFINE ls_js     STRING                  #轉換後的json字串
   DEFINE l_cmd_token           base.StringTokenizer   #報表作業cmdrun使用 
   DEFINE l_cmd_next            STRING                 #報表作業cmdrun使用
   DEFINE l_cmd_cnt             LIKE type_t.num5       #報表作業cmdrun使用
   DEFINE l_cmd_prog_arg        STRING                 #報表作業cmdrun使用
   DEFINE l_cmd_arg             STRING                 #報表作業cmdrun使用
   #(ver:53) ---add start---
   DEFINE la_wc      DYNAMIC ARRAY OF RECORD
          tableid    STRING,
          wc         STRING
          END RECORD
   #(ver:53) --- add end ---
   #(ver:56) ---add start---
   DEFINE l_arr_len       INTEGER
   DEFINE l_arr_cnt       INTEGER
   DEFINE lb_get_type     LIKE type_t.chr20
   #(ver:56) --- add end ---
   #add-point:ui_dialog段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_dialog.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="ui_dialog.pre_function"
   
   #end add-point
   
   LET li_exit = FALSE
   LET g_current_row = 0
   LET g_current_idx = 0
 
   #若有外部參數查詢, 則直接顯示資料(隱藏查詢方案)
   IF g_default THEN
      CALL gfrm_curr.setElementHidden("mainlayout",0)
      CALL gfrm_curr.setElementHidden("worksheet",1)
      LET g_main_hidden = 0
   ELSE
      CALL gfrm_curr.setElementHidden("mainlayout",1)
      CALL gfrm_curr.setElementHidden("worksheet",0)
      LET g_main_hidden = 1
   END IF
   
   #action default動作
   #應用 a42 樣板自動產生(Version:3)
   #進入程式時預設執行的動作
   CASE g_actdefault
      WHEN "insert"
         LET g_action_choice="insert"
         LET g_actdefault = ""
         IF cl_auth_chk_act("insert") THEN
            CALL azzi910_insert()
            #add-point:ON ACTION insert name="menu.default.insert"
            
            #END add-point
         END IF
 
      #add-point:action default自訂 name="ui_dialog.action_default"
      
      #end add-point
      OTHERWISE
   END CASE
 
 
 
   
   #add-point:ui_dialog段before dialog  name="ui_dialog.before_dialog"
   
   #end add-point
 
   WHILE li_exit = FALSE
   
      IF g_action_choice = "logistics" THEN
         #清除畫面及相關資料
         CLEAR FORM
         CALL g_browser.clear()       
         INITIALIZE g_gzzz_m.* TO NULL
         LET g_wc  = ' 1=2'
         LET g_action_choice = ""
         CALL azzi910_init()
      END IF
 
      #190108-00038 ---start---
      
      #190108-00038 --- end ---
      
      CALL lib_cl_dlg.cl_dlg_before_display()
      CALL cl_notice()
    
      #確保g_current_idx位於正常區間內
      #小於,等於0則指到第1筆
      IF g_current_idx <= 0 THEN
         LET g_current_idx = 1
      END IF
               
      IF g_main_hidden = 0 THEN
         MENU
            BEFORE MENU 
               #先填充browser資料
               #190108-00038 ---modify start---
            #  CALL azzi910_browser_fill(g_wc,"")   #190114-00003 mark
            #  IF g_action_choice <> "ui_change" THEN   #190114-00003
               IF g_action_choice = "ui_change" THEN
                  DISPLAY g_browser_idx TO FORMONLY.b_index   #當下筆數
                  DISPLAY g_browser_cnt TO FORMONLY.b_count   #總筆數
                  DISPLAY g_browser_idx TO FORMONLY.h_index   #當下筆數
                  DISPLAY g_browser_cnt TO FORMONLY.h_count   #總筆數
               ELSE
                  CALL azzi910_browser_fill(g_wc,"")
               END IF
               #190108-00038 --- modify end ---
               CALL cl_navigator_setting(g_current_idx, g_current_cnt)
               
               #還原為原本指定筆數
               IF g_current_row > 0 THEN
                  LET g_current_idx = g_current_row
               END IF
 
               #當每次點任一筆資料都會需要用到  
               IF g_browser_cnt > 0 THEN
                  CALL azzi910_fetch("")   
               END IF               
               #add-point:ui_dialog段 before menu name="ui_dialog.before_menu"
               #211125-00008 ---start---
               #在<HOST_A>與<HOST_B>環境不允許異動資料
               LET lm_tmp = FGL_GETENV("FGLASIP")
               IF lm_tmp.getIndexOf("<HOST_A>",1) OR lm_tmp.getIndexOf("<HOST_B>",1) THEN
                  CALL cl_set_act_visible("insert,modify,delete,reproduce,statechange", FALSE)
               END IF
               #211125-00008 --- end ---
               #240621-00021#5 add(s)
               IF cl_null(cl_get_para(g_enterprise,"","E-SYS-0751"))  OR cl_get_para(g_enterprise,"","E-SYS-0751") = "N" OR cl_get_para(g_enterprise,"","E-SYS-0751") = "NOT_DEFINED" THEN
                  CALL cl_set_act_visible("sync_prog_athena", FALSE)                  
               END IF
               #240621-00021#5 add(e)              
               #end add-point
            
            #狀態碼切換
            ON ACTION statechange
               LET g_action_choice="statechange"   #250731-00035 modify
               CALL azzi910_statechange()
               #根據資料狀態切換action狀態
               CALL cl_set_act_visible("statechange,modify,delete,reproduce", TRUE)
               CALL azzi910_set_act_visible()
               CALL azzi910_set_act_no_visible()
               IF NOT (g_gzzz_m.gzzz001 IS NULL
 
                 ) THEN
                  #組合條件
                  LET g_add_browse = " ",
                                     " gzzz001 = '", g_gzzz_m.gzzz001, "' "
 
                  #填到對應位置
                  CALL azzi910_browser_fill(g_wc,"")
               END IF
               
            #第一筆資料
            ON ACTION first
               CALL azzi910_fetch("F") 
               LET g_current_row = g_current_idx
            
            #下一筆資料
            ON ACTION next
               CALL azzi910_fetch("N")
               LET g_current_row = g_current_idx
            
            #指定筆資料
            ON ACTION jump
               CALL azzi910_fetch("/")
               LET g_current_row = g_current_idx
            
            #上一筆資料
            ON ACTION previous
               CALL azzi910_fetch("P")
               LET g_current_row = g_current_idx
            
            #最後筆資料
            ON ACTION last 
               CALL azzi910_fetch("L")  
               LET g_current_row = g_current_idx
            
            #離開程式
            ON ACTION exit
               LET g_action_choice="exit"
               LET INT_FLAG = FALSE
               LET li_exit = TRUE
               EXIT MENU 
            
            #離開程式
            ON ACTION close
               LET g_action_choice="exit"
               LET INT_FLAG = FALSE
               LET li_exit = TRUE
               EXIT MENU
 
            #180226-00040 ---modify start---
            #主頁摺疊
            ON ACTION mainhidden   
               LET g_action_choice = "mainhidden"            
               #(ver:54) ---start---
               #add-point:ui_dialog段 menu段 mainhidden name="ui_dialog.menu_mainhidden"
               
               #end add-point
               #(ver:54) --- end ---
            #180226-00040 --- modify end ---
               #180226-00040 ---modify start---
               IF g_main_hidden THEN
                  CALL gfrm_curr.setElementHidden("mainlayout",0)
                  CALL gfrm_curr.setElementHidden("worksheet",1)
                  LET g_main_hidden = 0
               ELSE
                  CALL gfrm_curr.setElementHidden("mainlayout",1)
                  CALL gfrm_curr.setElementHidden("worksheet",0)
                  LET g_main_hidden = 1
                  CALL cl_notice()
               END IF
               EXIT MENU
               #180226-00040 --- modify end ---
           
            #180226-00040 ---modify start---    
            ON ACTION worksheethidden   #瀏覽頁折疊
               #(ver:54) ---start---
               #add-point:ui_dialog段 menu段 worksheethidden name="ui_dialog.menu_worksheethidden"
               
               #end add-point
               #(ver:54) --- end ---
            #180226-00040 --- modify end ---
               IF g_main_hidden THEN
                  CALL gfrm_curr.setElementHidden("mainlayout",0)
                  CALL gfrm_curr.setElementHidden("worksheet",1)
                  LET g_main_hidden = 0
               ELSE
                  CALL gfrm_curr.setElementHidden("mainlayout",1)
                  CALL gfrm_curr.setElementHidden("worksheet",0)
                  LET g_main_hidden = 1
               END IF
               EXIT MENU
            
            #單頭摺疊，可利用hot key "Alt-s"開啟/關閉單頭
            ON ACTION controls   
               IF g_header_hidden THEN
                  CALL gfrm_curr.setElementHidden("vb_master",0)
                  CALL gfrm_curr.setElementImage("controls","small/arr-u.png")
                  LET g_header_hidden = 0     #visible
               ELSE
                  CALL gfrm_curr.setElementHidden("vb_master",1)
                  CALL gfrm_curr.setElementImage("controls","small/arr-d.png")
                  LET g_header_hidden = 1     #hidden     
               END IF
          
            #查詢方案用
            ON ACTION queryplansel
               CALL cl_dlg_qryplan_select() RETURNING ls_wc
               #不是空條件才寫入g_wc跟重新找資料
               IF NOT cl_null(ls_wc) THEN
                  #(ver:53) ---modify start---
                  CALL util.JSON.parse(ls_wc, la_wc)
                  INITIALIZE g_wc TO NULL
                  FOR li_idx = 1 TO la_wc.getLength()
                     CASE
                        WHEN la_wc[li_idx].tableid = "gzzz_t"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -S-
                        WHEN la_wc[li_idx].tableid = "EXTENDWC"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -E-                         
                     END CASE
                  END FOR
                  IF NOT cl_null(g_wc) THEN
                     #取得條件後需要重查、跳到結果第一筆資料的功能程式段
                     CALL azzi910_browser_fill(g_wc,"F")
                     IF g_browser_cnt = 0 THEN
                        INITIALIZE g_errparam TO NULL
                        LET g_errparam.extend = ""
                        LET g_errparam.code   = "-100"
                        LET g_errparam.popup  = TRUE
                        CALL cl_err()
                        CLEAR FORM
                     ELSE
                        CALL azzi910_fetch("F")
                     END IF
                  END IF
                  #(ver:53) --- modify end ---
               END IF
               #重新搜尋會將notice區塊清空,此處不可用EXIT DIALOG, SUBDIALOG重讀會導致部分變數消失
               CALL cl_notice()   #(ver:53) modify
            
            #查詢方案用
            ON ACTION qbe_select
               CALL cl_qbe_list("m") RETURNING ls_wc
               IF NOT cl_null(ls_wc) THEN
                  #(ver:53) ---modify start---
                  CALL util.JSON.parse(ls_wc, la_wc)
                  INITIALIZE g_wc TO NULL
                  FOR li_idx = 1 TO la_wc.getLength()
                     CASE
                        WHEN la_wc[li_idx].tableid = "gzzz_t"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -S-
                        WHEN la_wc[li_idx].tableid = "EXTENDWC"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -E-  
                     END CASE
                  END FOR
                  IF NOT cl_null(g_wc) THEN
                     #取得條件後需要重查、跳到結果第一筆資料的功能程式段
                     CALL azzi910_browser_fill(g_wc,"F")
                     IF g_browser_cnt = 0 THEN
                        INITIALIZE g_errparam TO NULL
                        LET g_errparam.extend = ""
                        LET g_errparam.code   = "-100"
                        LET g_errparam.popup  = TRUE
                        CALL cl_err()
                        CLEAR FORM
                     ELSE
                        CALL azzi910_fetch("F")
                     END IF
                  END IF
                  #(ver:53) --- modify end ---
               END IF
               #重新搜尋會將notice區塊清空,此處不可用EXIT DIALOG, SUBDIALOG重讀會導致部分變數消失
               CALL cl_notice()   #(ver:53) modify
            
            
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION createxcf_app
            LET g_action_choice="createxcf_app"
            IF cl_auth_chk_act("createxcf_app") THEN
               
               #add-point:ON ACTION createxcf_app name="menu2.createxcf_app"
               CALL s_azzi030_createxcf_app(g_gzzz_m.gzzz001,TRUE)   #產生作業xcf
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION delete
            LET g_action_choice="delete"
            IF cl_auth_chk_act("delete") THEN
               CALL azzi910_delete()
               #add-point:ON ACTION delete name="menu2.delete"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION insert
            LET g_action_choice="insert"
            IF cl_auth_chk_act("insert") THEN
               CALL azzi910_insert()
               #add-point:ON ACTION insert name="menu2.insert"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION modify
            LET g_action_choice="modify"
            IF cl_auth_chk_act("modify") THEN
               LET g_aw = ''
               CALL azzi910_modify()
               #add-point:ON ACTION modify name="menu2.modify"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION output
            LET g_action_choice="output"
            IF cl_auth_chk_act("output") THEN
               
               #add-point:ON ACTION output name="menu2.output"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION quickprint
            LET g_action_choice="quickprint"
            IF cl_auth_chk_act("quickprint") THEN
               
               #add-point:ON ACTION quickprint name="menu2.quickprint"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION query
            LET g_action_choice="query"
            IF cl_auth_chk_act("query") THEN
               CALL azzi910_query()
               #add-point:ON ACTION query name="menu2.query"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION reproduce
            LET g_action_choice="reproduce"
            IF cl_auth_chk_act("reproduce") THEN
               CALL azzi910_reproduce()
               #add-point:ON ACTION reproduce name="menu2.reproduce"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION sync_prog_athena
            LET g_action_choice="sync_prog_athena"
            IF cl_auth_chk_act("sync_prog_athena") THEN
               
               #add-point:ON ACTION sync_prog_athena name="menu2.sync_prog_athena"
                #240621-00021#5 add(s)
                IF cl_get_para(g_enterprise,"","E-SYS-0751") = "Y" THEN 
                       LET g_param.gzzz001 = "init"
                       LET g_param.p_cmd = "a"
                       LET g_param.p_lang = g_dlang 
                       LET ls_js = util.JSON.stringify(g_param)

                       LET g_run_param.prog = "awsp701" CLIPPED
                       LET g_run_param.param[1] = ls_js CLIPPED
                       LET ls_js = util.JSON.stringify(g_run_param)                                            
                       CALL cl_cmdrun(ls_js) 
                END IF
                #240621-00021#5 add(e)
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION upd_auth_all
            LET g_action_choice="upd_auth_all"
            IF cl_auth_chk_act("upd_auth_all") THEN
               
               #add-point:ON ACTION upd_auth_all name="menu2.upd_auth_all"
               IF g_gzzz_m.gzzz001 IS NULL THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "std-00003"
                  LET g_errparam.popup  = FALSE
                  CALL cl_err()
               ELSE
                  INITIALIZE g_qryparam.* TO NULL
                  LET g_qryparam.state = 'c'
                  LET g_qryparam.reqry = FALSE
                  CALL q_gzya001()              #呼叫開窗
                  CALL azzi910_upd_auth_all()
               END IF
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION prog_azzi900
            LET g_action_choice="prog_azzi900"
            IF cl_auth_chk_act("prog_azzi900") THEN
               
               #add-point:ON ACTION prog_azzi900 name="menu2.prog_azzi900"
               #+ 此段落由子樣板a41產生
               #使用JSON格式組合參數與作業編號(串查)
               LET la_param.prog     = 'azzi900'
               LET la_param.param[1] = g_gzzz_m.gzzz002

               LET ls_js = util.JSON.stringify(la_param)
               CALL cl_cmdrun_wait(ls_js)


               #END add-point
               
            END IF
 
 
 
 
            
            
 
               #180611-00048
            
            #應用 a46 樣板自動產生(Version:3)
         #新增相關文件
         ON ACTION related_document
            CALL azzi910_set_pk_array()
            IF cl_auth_chk_act("related_document") THEN
               #add-point:ON ACTION related_document name="ui_dialog.menu.related_document"
               
               #END add-point
               CALL cl_doc()
            END IF
            
         ON ACTION agendum
            CALL azzi910_set_pk_array()
            #add-point:ON ACTION agendum name="ui_dialog.menu.agendum"
            
            #END add-point
            CALL cl_user_overview()
            CALL cl_user_overview_set_follow_pic()
         
         ON ACTION followup
            CALL azzi910_set_pk_array()
            #add-point:ON ACTION followup name="ui_dialog.menu.followup"
            
            #END add-point
            CALL cl_user_overview_follow('')
 
 
 
 
            #190108-00038 ---start---
            
            #190108-00038 --- end ---
            
            #主選單用ACTION
            &include "main_menu_exit_menu.4gl"
            &include "relating_action.4gl"
            #交談指令共用ACTION
            &include "common_action.4gl"
            
         END MENU
      
      ELSE
      
         DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
           
      
            #左側瀏覽頁簽
            DISPLAY ARRAY g_browser TO s_browse.* ATTRIBUTE(COUNT=g_rec_b)
            
               BEFORE ROW
                  #回歸舊筆數位置 (回到當時異動的筆數)
                  LET g_current_idx = DIALOG.getCurrentRow("s_browse")
                  IF g_current_idx = 0 THEN
                     LET g_current_idx = 1
                  END IF
                  LET g_current_row = g_current_idx  #目前指標
                  LET g_current_sw = TRUE
                  CALL cl_show_fld_cont()     
                  
                  #當每次點任一筆資料都會需要用到               
                  CALL azzi910_fetch("")
 
               ON ACTION qbefield_user   #欄位隱藏設定 
                  LET g_action_choice="qbefield_user"
                  CALL cl_ui_qbefield_user()
    
               
 
               #180725-00030#1 - S -
               #add-point:ui_dialog段自定義browser_action name="ui_dialog.browser_action"
               
               #end add-point
               #180725-00030#1 - E -
 
            END DISPLAY
 
            #add-point:ui_dialog段自定義display array name="ui_dialog.more_displayarray"
            
            #end add-point
 
            #查詢方案用
            SUBDIALOG lib_cl_dlg.cl_dlg_qryplan
            SUBDIALOG lib_cl_dlg.cl_dlg_relateapps
         
            BEFORE DIALOG
               CALL cl_ap_code_set_action() #171110-00013#1
               #先填充browser資料
               IF g_action_choice <> "mainhidden" THEN
                  #190108-00038 ---modify start---
               #  CALL azzi910_browser_fill(g_wc,"")
                  IF g_action_choice = "ui_change" THEN
                     DISPLAY g_browser_idx TO FORMONLY.b_index #當下筆數
                     DISPLAY g_browser_cnt TO FORMONLY.b_count #總筆數
                     DISPLAY g_browser_idx TO FORMONLY.h_index #當下筆數
                     DISPLAY g_browser_cnt TO FORMONLY.h_count #總筆數
                  ELSE
                     CALL azzi910_browser_fill(g_wc,"")
                  END IF
                  #190108-00038 --- modify end ---
               END IF
               CALL cl_navigator_setting(g_current_idx, g_current_cnt)
               LET g_curr_diag = ui.DIALOG.getCurrent()
               #還原為原本指定筆數
               IF g_current_row > 1 THEN
                  #當刪除最後一筆資料時可能產生錯誤, 進行額外判斷
                  IF g_current_row > g_browser.getLength() THEN
                     LET g_current_row = g_browser.getLength()
                  END IF 
                  LET g_current_idx = g_current_row
                  CALL DIALOG.setCurrentRow("s_browse",g_current_idx)
               END IF
 
               #當每次點任一筆資料都會需要用到  
               IF g_browser_cnt > 0 THEN
                  CALL azzi910_fetch("")   
               END IF          
               CALL cl_notice()
               
               #add-point:ui_dialog段before name="ui_dialog.b_dialog"
               #211125-00008 ---start---
               #在<HOST_A>與<HOST_B>環境不允許異動資料
               LET lm_tmp = FGL_GETENV("FGLASIP")
               IF lm_tmp.getIndexOf("<HOST_A>",1) OR lm_tmp.getIndexOf("<HOST_B>",1) THEN
                  CALL cl_set_act_visible("insert,modify,delete,reproduce,statechange", FALSE)
               END IF
               #211125-00008 --- end ---
               #240621-00021#5 add(s)
               IF cl_null(cl_get_para(g_enterprise,"","E-SYS-0751"))  OR cl_get_para(g_enterprise,"","E-SYS-0751") = "N" OR cl_get_para(g_enterprise,"","E-SYS-0751") = "NOT_DEFINED" THEN
                  CALL cl_set_act_visible("sync_prog_athena", FALSE)                  
               END IF
               #240621-00021#5 add(e)               
               #end add-point  
            
            AFTER DIALOG
               #add-point:ui_dialog段 after dialog name="ui_dialog.after_dialog"
            
            
#            ON ACTION exporttoexcel
#            LET g_action_choice="exporttoexcel"
#            IF cl_auth_chk_act("exporttoexcel") THEN
#               #browser
#               CALL g_export_node.clear()
#               IF g_main_hidden = 1 THEN
#                  LET g_export_node[1] = base.typeInfo.create(g_browser)
#                  LET g_export_id[1]   = "s_browse"
#                  CALL cl_export_to_excel()
               #非browser
#               ELSE
#                  LET g_export_node[1] = base.typeInfo.create(g_gzzc_d)
#                  LET g_export_id[1]   = "s_detail1"
#                  LET g_export_node[2] = base.typeInfo.create(g_gzzc2_d)
#                  LET g_export_id[2]   = "s_detail2"
#                  LET g_export_node[3] = base.typeInfo.create(g_gzzc4_d)
#                  LET g_export_id[3]   = "s_detail4"
#
#                  #add-point:ON ACTION exporttoexcel
#
#                  #END add-point
#                  CALL cl_export_to_excel_getpage()
#                  CALL cl_export_to_excel()
#               END IF
#            END IF
               #end add-point
            
            #狀態碼切換
            ON ACTION statechange
               LET g_action_choice="statechange"   #250731-00035 modify
               CALL azzi910_statechange()
               #根據資料狀態切換action狀態
               CALL cl_set_act_visible("statechange,modify,delete,reproduce", TRUE)
               CALL azzi910_set_act_visible()
               CALL azzi910_set_act_no_visible()
               IF NOT (g_gzzz_m.gzzz001 IS NULL
 
                 ) THEN
                  #組合條件
                  LET g_add_browse = " ",
                                     " gzzz001 = '", g_gzzz_m.gzzz001, "' "
 
                  #填到對應位置
                  CALL azzi910_browser_fill(g_wc,"")
               END IF
         
            #應用 a49 樣板自動產生(Version:4)
            #過濾瀏覽頁資料
            ON ACTION filter
               LET g_action_choice = "fetch"
               #add-point:filter action name="ui_dialog.action.filter"
               
               #end add-point
               CALL azzi910_filter()
               EXIT DIALOG
 
 
 
            
            #第一筆資料
            ON ACTION first
               CALL azzi910_fetch("F") 
               LET g_current_row = g_current_idx
            
            #下一筆資料
            ON ACTION next
               CALL azzi910_fetch("N")
               LET g_current_row = g_current_idx
         
            #指定筆資料
            ON ACTION jump
               CALL azzi910_fetch("/")
               LET g_current_row = g_current_idx
         
            #上一筆資料
            ON ACTION previous
               CALL azzi910_fetch("P")
               LET g_current_row = g_current_idx
          
            #最後筆資料
            ON ACTION last 
               CALL azzi910_fetch("L")  
               LET g_current_row = g_current_idx
         
            #離開程式
            ON ACTION exit
               LET g_action_choice="exit"
               LET INT_FLAG = FALSE
               LET li_exit = TRUE
               EXIT DIALOG 
         
            #離開程式
            ON ACTION close
               LET g_action_choice="exit"
               LET INT_FLAG = FALSE
               LET li_exit = TRUE
               EXIT DIALOG 
    
            #180226-00040 ---modify start---
            #主頁摺疊
            ON ACTION mainhidden 
               LET g_action_choice = "mainhidden"                
               #(ver:54) ---start---
               #add-point:ui_dialog段 mainhidden name="ui_dialog.mainhidden"
               
               #end add-point
               #(ver:54) --- end ---
            #180226-00040 --- modify end ---
               #180226-00040 ---modify start---
               IF g_main_hidden THEN
                  CALL gfrm_curr.setElementHidden("mainlayout",0)
                  CALL gfrm_curr.setElementHidden("worksheet",1)
                  LET g_main_hidden = 0
               ELSE
                  CALL gfrm_curr.setElementHidden("mainlayout",1)
                  CALL gfrm_curr.setElementHidden("worksheet",0)
                  LET g_main_hidden = 1
                  CALL cl_notice()
               END IF
               #EXIT DIALOG
               #180226-00040 --- modify end ---
               
            ON ACTION worksheethidden   #瀏覽頁折疊
               #(ver:54) ---start---
               #add-point:ui_dialog段 worksheethidden name="ui_dialog.worksheethidden"
               
               #end add-point
               #(ver:54) --- end ---
               IF g_main_hidden THEN
                  CALL gfrm_curr.setElementHidden("mainlayout",0)
                  CALL gfrm_curr.setElementHidden("worksheet",1)
                  LET g_main_hidden = 0
               ELSE
                  CALL gfrm_curr.setElementHidden("mainlayout",1)
                  CALL gfrm_curr.setElementHidden("worksheet",0)
                  LET g_main_hidden = 1
               END IF
               #EXIT DIALOG
         
            ON ACTION exporttoexcel
               LET g_action_choice="exporttoexcel"
               IF cl_auth_chk_act("exporttoexcel") THEN
                  #(ver:56) ---start---
                  #因應匯出excel規則調整，需同時符合新舊做法
                  LET lb_get_type = cl_get_exporttoexcel_type()
                  #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_type_change"
                  
                  #END add-point
                  DISPLAY "lb_get_type:",lb_get_type
 
                  CASE
                     WHEN lb_get_type = "poi"   #使用poi樣板
                        #browser
                        CALL g_export_node.clear()
                        LET l_arr_len = g_browser.getLength()
                        LET g_export_tabname[1] = "s_browse"
                        LET g_export_tag[1] = rec_arr_type.create(l_arr_len)
                        FOR l_arr_cnt = 1 TO l_arr_len
                           LET g_export_tag[1][l_arr_cnt] = g_browser[l_arr_cnt]
                        END FOR
 
                        #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_browser_poi"
                        
                        #END add-point
                        CALL cl_export_poi()
                        #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_browser_after_poi"
                        
                        #END add-point
 
                     OTHERWISE   #使用原始樣板
                        #browser
                        CALL g_export_node.clear()
                        LET g_export_node[1] = base.typeInfo.create(g_browser)
                        LET g_export_id[1]   = "s_browse"
                        
                        #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_browser"   #(ver:52)
                        
                        #END add-point
                        CALL cl_export_to_excel()
                        #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_browser_after"   #(ver:52)
                        
                        #END add-point
                  END CASE
                  #(ver:56) --- end ---
               END IF
         
            #單頭摺疊，可利用hot key "Alt-s"開啟/關閉單頭
            ON ACTION controls   
               IF g_header_hidden THEN
                  CALL gfrm_curr.setElementHidden("vb_master",0)
                  CALL gfrm_curr.setElementImage("controls","small/arr-u.png")
                  LET g_header_hidden = 0     #visible
               ELSE
                  CALL gfrm_curr.setElementHidden("vb_master",1)
                  CALL gfrm_curr.setElementImage("controls","small/arr-d.png")
                  LET g_header_hidden = 1     #hidden     
               END IF
 
            
            #查詢方案用
            ON ACTION queryplansel
               CALL cl_dlg_qryplan_select() RETURNING ls_wc
               #不是空條件才寫入g_wc跟重新找資料
               IF NOT cl_null(ls_wc) THEN
                  #(ver:53) ---modify start---
                  CALL util.JSON.parse(ls_wc, la_wc)
                  INITIALIZE g_wc TO NULL
                  FOR li_idx = 1 TO la_wc.getLength()
                     CASE
                        WHEN la_wc[li_idx].tableid = "gzzz_t"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -S-
                        WHEN la_wc[li_idx].tableid = "EXTENDWC"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -E-  
                     END CASE
                  END FOR
                  IF NOT cl_null(g_wc) THEN
                     #取得條件後需要重查、跳到結果第一筆資料的功能程式段
                     CALL azzi910_browser_fill(g_wc,"F")
                     IF g_browser_cnt = 0 THEN
                        INITIALIZE g_errparam TO NULL
                        LET g_errparam.extend = ""
                        LET g_errparam.code   = "-100"
                        LET g_errparam.popup  = TRUE
                        CALL cl_err()
                        CLEAR FORM
                     ELSE
                        CALL azzi910_fetch("F")
                     END IF
                  END IF
                  #(ver:53) --- modify end ---
               END IF
               #重新搜尋會將notice區塊清空,此處不可用EXIT DIALOG, SUBDIALOG重讀會導致部分變數消失
               CALL cl_notice()   #(ver:53) modify
            
            #查詢方案用
            ON ACTION qbe_select
               CALL cl_qbe_list("m") RETURNING ls_wc
               IF NOT cl_null(ls_wc) THEN
                  #(ver:53) ---modify start---
                  CALL util.JSON.parse(ls_wc, la_wc)
                  INITIALIZE g_wc TO NULL
                  FOR li_idx = 1 TO la_wc.getLength()
                     CASE
                        WHEN la_wc[li_idx].tableid = "gzzz_t"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -S-
                        WHEN la_wc[li_idx].tableid = "EXTENDWC"
                           LET g_wc = la_wc[li_idx].wc
                        #190730-00003#4 -E-  
                     END CASE
                  END FOR
                  IF NOT cl_null(g_wc) THEN
                     #取得條件後需要重查、跳到結果第一筆資料的功能程式段
                     CALL azzi910_browser_fill(g_wc,"F")
                     IF g_browser_cnt = 0 THEN
                        INITIALIZE g_errparam TO NULL
                        LET g_errparam.extend = ""
                        LET g_errparam.code   = "-100"
                        LET g_errparam.popup  = TRUE
                        CALL cl_err()
                        CLEAR FORM
                     ELSE
                        CALL azzi910_fetch("F")
                     END IF
                  END IF
                  #(ver:53) --- modify end ---
               END IF
               #重新搜尋會將notice區塊清空,此處不可用EXIT DIALOG, SUBDIALOG重讀會導致部分變數消失
               CALL cl_notice()   #(ver:53) modify
               
            
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION createxcf_app
            LET g_action_choice="createxcf_app"
            IF cl_auth_chk_act("createxcf_app") THEN
               
               #add-point:ON ACTION createxcf_app name="menu.createxcf_app"
               CALL s_azzi030_createxcf_app(g_gzzz_m.gzzz001,TRUE)   #產生作業xcf
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION delete
            LET g_action_choice="delete"
            IF cl_auth_chk_act("delete") THEN
               CALL azzi910_delete()
               #add-point:ON ACTION delete name="menu.delete"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION insert
            LET g_action_choice="insert"
            IF cl_auth_chk_act("insert") THEN
               CALL azzi910_insert()
               #add-point:ON ACTION insert name="menu.insert"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION modify
            LET g_action_choice="modify"
            IF cl_auth_chk_act("modify") THEN
               LET g_aw = ''
               CALL azzi910_modify()
               #add-point:ON ACTION modify name="menu.modify"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION output
            LET g_action_choice="output"
            IF cl_auth_chk_act("output") THEN
               
               #add-point:ON ACTION output name="menu.output"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION quickprint
            LET g_action_choice="quickprint"
            IF cl_auth_chk_act("quickprint") THEN
               
               #add-point:ON ACTION quickprint name="menu.quickprint"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION query
            LET g_action_choice="query"
            IF cl_auth_chk_act("query") THEN
               CALL azzi910_query()
               #add-point:ON ACTION query name="menu.query"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION reproduce
            LET g_action_choice="reproduce"
            IF cl_auth_chk_act("reproduce") THEN
               CALL azzi910_reproduce()
               #add-point:ON ACTION reproduce name="menu.reproduce"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION sync_prog_athena
            LET g_action_choice="sync_prog_athena"
            IF cl_auth_chk_act("sync_prog_athena") THEN
               
               #add-point:ON ACTION sync_prog_athena name="menu.sync_prog_athena"
                #240621-00021#5 add(s)
                IF cl_get_para(g_enterprise,"","E-SYS-0751") = "Y" THEN                
                       LET g_param.gzzz001 = "init"
                       LET g_param.p_cmd = "a"                       
                       LET g_param.p_lang = g_dlang 
                       LET ls_js = util.JSON.stringify(g_param)

                       LET g_run_param.prog = "awsp701" CLIPPED
                       LET g_run_param.param[1] = ls_js CLIPPED
                       LET ls_js = util.JSON.stringify(g_run_param)                       
                       CALL cl_cmdrun(ls_js) 
                END IF
                #240621-00021#5 add(e)
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION upd_auth_all
            LET g_action_choice="upd_auth_all"
            IF cl_auth_chk_act("upd_auth_all") THEN
               
               #add-point:ON ACTION upd_auth_all name="menu.upd_auth_all"
               IF g_gzzz_m.gzzz001 IS NULL THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "std-00003"
                  LET g_errparam.popup  = FALSE
                  CALL cl_err()
               ELSE
                  INITIALIZE g_qryparam.* TO NULL
                  LET g_qryparam.state = 'c'
                  LET g_qryparam.reqry = FALSE
                  CALL q_gzya001()              #呼叫開窗
                  CALL azzi910_upd_auth_all()
               END IF
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION prog_azzi900
            LET g_action_choice="prog_azzi900"
            IF cl_auth_chk_act("prog_azzi900") THEN
               
               #add-point:ON ACTION prog_azzi900 name="menu.prog_azzi900"
               #+ 此段落由子樣板a41產生
               #使用JSON格式組合參數與作業編號(串查)
               LET la_param.prog     = 'azzi900'
               LET la_param.param[1] = g_gzzz_m.gzzz002

               LET ls_js = util.JSON.stringify(la_param)
               CALL cl_cmdrun_wait(ls_js)


               #END add-point
               
            END IF
 
 
 
 
            
            
 
               #180611-00048
 
            #應用 a46 樣板自動產生(Version:3)
         #新增相關文件
         ON ACTION related_document
            CALL azzi910_set_pk_array()
            IF cl_auth_chk_act("related_document") THEN
               #add-point:ON ACTION related_document name="ui_dialog.dialog.related_document"
               
               #END add-point
               CALL cl_doc()
            END IF
            
         ON ACTION agendum
            CALL azzi910_set_pk_array()
            #add-point:ON ACTION agendum name="ui_dialog.dialog.agendum"
            
            #END add-point
            CALL cl_user_overview()
            CALL cl_user_overview_set_follow_pic()
         
         ON ACTION followup
            CALL azzi910_set_pk_array()
            #add-point:ON ACTION followup name="ui_dialog.dialog.followup"
            
            #END add-point
            CALL cl_user_overview_follow('')
 
 
 
            
            #190108-00038 ---start---
            
            #190108-00038 --- end ---
 
            #主選單用ACTION
            &include "main_menu_exit_dialog.4gl"
            &include "relating_action.4gl"
            #交談指令共用ACTION
            &include "common_action.4gl"
            
         END DIALOG 
      
      END IF
      
      #add-point:ui_dialog段 after dialog name="ui_dialog.exit_dialog"
      #14/12/27 不要在離開程式後，產生str檔，是在修改後詢問是否要產生str檔
      #IF g_status_sw THEN 
      #   CALL azzi910_regen_42s()
      #END IF 
      #LET g_status_sw =  FALSE 
      #14/12/27 
      #end add-point
      
      #(ver:50) ---start---
      IF li_exit THEN
         #add-point:ui_dialog段離開dialog前 name="ui_dialog.b_exit"
         
         #end add-point
         EXIT WHILE
      END IF
      #(ver:50) --- end ---
 
   END WHILE
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.browser_fill" type="s" >}
#應用 a29 樣板自動產生(Version:18)
#+ 瀏覽頁簽資料填充(一般單檔)
PRIVATE FUNCTION azzi910_browser_fill(p_wc,ps_page_action) RETURNS ()   #200213-00032
   #add-point:browser_fill段define name="browser_fill.define_customerization"
   
   #end add-point
   DEFINE p_wc              STRING
   DEFINE ls_wc             STRING
   DEFINE ps_page_action    STRING
   DEFINE l_searchcol       STRING
   DEFINE l_sql             STRING
   DEFINE l_sql_rank        STRING
   #add-point:browser_fill段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="browser_fill.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="browser_fill.pre_function"
   
   #end add-point
   
   LET l_searchcol = "gzzz001"
 
   LET p_wc = p_wc.trim() #當查詢按下Q時 按下放棄 g_wc = "  " 所以要清掉空白
   IF cl_null(p_wc) THEN  #p_wc 查詢條件
      LET p_wc = " 1=1 " 
   END IF
   #add-point:browser_fill段wc控制 name="browser_fill.wc"
   
   #end add-point
 
   LET g_sql = " SELECT COUNT(1) FROM gzzz_t ",
               "  ",
               "  LEFT JOIN gzzal_t ON gzzz001 = gzzal001 AND gzzal002 = '",g_dlang,"' ",
               " WHERE  ", 
               p_wc CLIPPED, cl_sql_add_filter("gzzz_t")
                
   #add-point:browser_fill段cnt_sql name="browser_fill.cnt_sql"
   
   #end add-point
                
   IF g_sql.getIndexOf(" 1=2",1) THEN
      DISPLAY "INFO: 1=2 jumped!"
   ELSE
      PREPARE header_cnt_pre FROM g_sql
      EXECUTE header_cnt_pre INTO g_browser_cnt
      FREE header_cnt_pre 
   END IF
   
   #若超過最大顯示筆數
   IF g_browser_cnt > g_max_browse THEN
      #若是因為切換畫面的話，不用再次顯示超過最大顯示筆數的訊息
      IF cl_null(g_action_choice) OR g_action_choice <> "ui_change" THEN   #190108-00038
         IF g_error_show = 1 THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = g_browser_cnt 
            LET g_errparam.code   = 9035
            LET g_errparam.popup  = TRUE 
            CALL cl_err()
         END IF
      END IF   #190108-00038
   END IF
   
   LET g_error_show = 0
   
   IF ps_page_action = "F" OR
      ps_page_action = "P"  OR
      ps_page_action = "N"  OR
      ps_page_action = "L"  THEN
      LET g_page_action = ps_page_action
   END IF
   
   IF cl_null(g_add_browse) THEN
      #清除畫面
      CLEAR FORM
      INITIALIZE g_gzzz_m.* TO NULL
      CALL g_browser.clear()
      LET g_cnt = 1
      LET ls_wc = p_wc
   ELSE
      LET ls_wc = g_add_browse
      LET g_cnt = g_current_idx
   END IF
   
   LET g_sql = " SELECT t0.gzzzstus,t0.gzzz001,t0.gzzz002,t0.gzzz005,t1.gzzal003",
               " FROM gzzz_t t0 ",
               "  ",
                              " LEFT JOIN gzzal_t t1 ON t1.gzzal001=t0.gzzz001 AND t1.gzzal002='"||g_lang||"' ",
 
               " WHERE  ", ls_wc, cl_sql_add_filter("gzzz_t")
   #add-point:browser_fill段fill_wc name="browser_fill.fill_wc"
   
   #end add-point 
   LET g_sql = g_sql, " ORDER BY ",l_searchcol," ",g_order
   #add-point:browser_fill段before_pre name="browser_fill.before_pre"
   
   #end add-point                    
 
   #LET g_sql = cl_sql_add_tabid(g_sql,"gzzz_t")             #WC重組
   LET g_sql = cl_sql_add_mask(g_sql)              #遮蔽特定資料
   
   IF g_sql.getIndexOf(" 1=2",1) THEN
      DISPLAY "INFO: 1=2 jumped!"
   ELSE
      PREPARE browse_pre FROM g_sql
      DECLARE browse_cur CURSOR FOR browse_pre
      
      FOREACH browse_cur INTO g_browser[g_cnt].b_statepic,g_browser[g_cnt].b_gzzz001,g_browser[g_cnt].b_gzzz002,g_browser[g_cnt].b_gzzz005,g_browser[g_cnt].b_gzzz001_desc
         IF SQLCA.sqlcode THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "foreach:" 
            LET g_errparam.code   = SQLCA.sqlcode 
            LET g_errparam.popup  = TRUE 
            CALL cl_err()
            EXIT FOREACH
         END IF
         
         
         
         #add-point:browser_fill段reference name="browser_fill.reference"
      IF cl_chk_app_executed(g_browser[g_cnt].b_gzzz001) THEN
         LET g_browser[g_cnt].b_b_state = "16/lights_green.png"
      ELSE
         LET g_browser[g_cnt].b_b_state = "16/lights_red.png"
      END IF
         #end add-point
         
         #遮罩相關處理
         CALL azzi910_browser_mask()
         
               #應用 a24 樣板自動產生(Version:3)
      #browser顯示圖片
      CASE g_browser[g_cnt].b_statepic
         WHEN "N"
            LET g_browser[g_cnt].b_statepic = "stus/16/inactive.png"
         WHEN "Y"
            LET g_browser[g_cnt].b_statepic = "stus/16/active.png"
         
      END CASE
 
 
 
         LET g_cnt = g_cnt + 1
         #IF g_cnt > g_max_rec THEN #180330-00002#1
         IF g_cnt > g_max_browse THEN  #180330-00002#1
            EXIT FOREACH
         END IF
      END FOREACH
 
      FREE browse_pre
 
   END IF
 
   #清空g_add_browse, 並指定指標位置
   IF NOT cl_null(g_add_browse) THEN
      LET g_add_browse = ""
      CALL g_curr_diag.setCurrentRow("s_browse",g_current_idx)
   END IF
   
   IF cl_null(g_browser[g_cnt].b_gzzz001) THEN
      CALL g_browser.deleteElement(g_cnt)
   END IF
   
   LET g_header_cnt = g_browser.getLength()
   LET g_current_cnt = g_browser.getLength()
   LET g_browser_cnt = g_browser.getLength()
   LET g_rec_b = g_browser.getLength()
   LET g_cnt = 0
   DISPLAY g_browser_cnt TO FORMONLY.b_count
   DISPLAY g_browser_cnt TO FORMONLY.h_count
   
   #若無資料則關閉相關功能
   IF g_browser_cnt = 0 THEN
      CALL cl_set_act_visible("statechange,modify,delete,reproduce,mainhidden", FALSE)
      CALL cl_navigator_setting(0,0)
   ELSE
      CALL cl_set_act_visible("mainhidden", TRUE)
   END IF
   
   #add-point:browser_fill段結束前 name="browser_fill.after"
   
   #end add-point   
   
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi910.construct" type="s" >}
#+ QBE資料查詢
PRIVATE FUNCTION azzi910_construct() RETURNS ()   #200213-00032
   #add-point:cs段define(客製用) name="cs.define_customerization"
   
   #end add-point
   DEFINE ls_return      STRING
   DEFINE ls_result      STRING 
   DEFINE ls_wc          STRING 
   #(ver:53) ---add start---
   DEFINE la_wc       DYNAMIC ARRAY OF RECORD
          tableid     STRING,
          wc          STRING
          END RECORD
   DEFINE li_idx      LIKE type_t.num10
   DEFINE lp_str      STRING   #201109-00009
   #(ver:53) --- add end ---
   #add-point:cs段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="cs.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="cs.pre_function"
   
   #end add-point
   
   #清空畫面&資料初始化
   CLEAR FORM
   INITIALIZE g_gzzz_m.* TO NULL
   INITIALIZE g_wc TO NULL
   LET g_current_row = 1
 
   LET g_qryparam.state = "c"
 
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
   
      #螢幕上取條件
      CONSTRUCT BY NAME g_wc ON gzzz001,gzzz002,gzzal003,gzzal005,gzzal004,gzzz003,gzzz004,gzzz005,gzzz010,gzzz006,gzzzstus,gzzz007,gzzz008,gzzzownid,gzzzowndp,gzzzcrtid,gzzzcrtdp,gzzzcrtdt,gzzzmodid,gzzzmoddt
      
         BEFORE CONSTRUCT                                    
            #add-point:cs段more_construct name="cs.before_construct"
            
            #end add-point             
      
         #公用欄位開窗相關處理
         #應用 a11 樣板自動產生(Version:3)
         #共用欄位查詢處理  
         ##----<<gzzzcrtdt>>----
         AFTER FIELD gzzzcrtdt
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               IF NOT cl_chk_date_symbol(ls_result) THEN
                  LET ls_result = cl_add_date_extra_cond(ls_result)
               END IF
            END IF
            CALL FGL_DIALOG_SETBUFFER(ls_result)
 
         #----<<gzzzmoddt>>----
         AFTER FIELD gzzzmoddt
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               IF NOT cl_chk_date_symbol(ls_result) THEN
                  LET ls_result = cl_add_date_extra_cond(ls_result)
               END IF
            END IF
            CALL FGL_DIALOG_SETBUFFER(ls_result)
         
         #----<<gzzzcnfdt>>----
         
         #----<<gzzzpstdt>>----
 
 
 
      
         #一般欄位
                  #Ctrlp:construct.c.gzzz001
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzzz001
            #add-point:ON ACTION controlp INFIELD gzzz001 name="construct.c.gzzz001"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.reqry = FALSE
            CALL q_gzzz001_1()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzzz001  #顯示到畫面上

            NEXT FIELD gzzz001                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz001
            #add-point:BEFORE FIELD gzzz001 name="construct.b.gzzz001"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz001
            
            #add-point:AFTER FIELD gzzz001 name="construct.a.gzzz001"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzz002
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzzz002
            #add-point:ON ACTION controlp INFIELD gzzz002 name="construct.c.gzzz002"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.reqry = FALSE
            CALL q_gzza001_3()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzzz002  #顯示到畫面上

            NEXT FIELD gzzz002                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz002
            #add-point:BEFORE FIELD gzzz002 name="construct.b.gzzz002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz002
            
            #add-point:AFTER FIELD gzzz002 name="construct.a.gzzz002"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzal003
            #add-point:BEFORE FIELD gzzal003 name="construct.b.gzzal003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzal003
            
            #add-point:AFTER FIELD gzzal003 name="construct.a.gzzal003"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzal003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzal003
            #add-point:ON ACTION controlp INFIELD gzzal003 name="construct.c.gzzal003"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzal005
            #add-point:BEFORE FIELD gzzal005 name="construct.b.gzzal005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzal005
            
            #add-point:AFTER FIELD gzzal005 name="construct.a.gzzal005"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzal005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzal005
            #add-point:ON ACTION controlp INFIELD gzzal005 name="construct.c.gzzal005"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzal004
            #add-point:BEFORE FIELD gzzal004 name="construct.b.gzzal004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzal004
            
            #add-point:AFTER FIELD gzzal004 name="construct.a.gzzal004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzal004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzal004
            #add-point:ON ACTION controlp INFIELD gzzal004 name="construct.c.gzzal004"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz003
            #add-point:BEFORE FIELD gzzz003 name="construct.b.gzzz003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz003
            
            #add-point:AFTER FIELD gzzz003 name="construct.a.gzzz003"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzzz003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz003
            #add-point:ON ACTION controlp INFIELD gzzz003 name="construct.c.gzzz003"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz004
            #add-point:BEFORE FIELD gzzz004 name="construct.b.gzzz004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz004
            
            #add-point:AFTER FIELD gzzz004 name="construct.a.gzzz004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzz004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz004
            #add-point:ON ACTION controlp INFIELD gzzz004 name="construct.c.gzzz004"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz005
            #add-point:BEFORE FIELD gzzz005 name="construct.b.gzzz005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz005
            
            #add-point:AFTER FIELD gzzz005 name="construct.a.gzzz005"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzzz005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz005
            #add-point:ON ACTION controlp INFIELD gzzz005 name="construct.c.gzzz005"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz010
            #add-point:BEFORE FIELD gzzz010 name="construct.b.gzzz010"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz010
            
            #add-point:AFTER FIELD gzzz010 name="construct.a.gzzz010"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzzz010
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz010
            #add-point:ON ACTION controlp INFIELD gzzz010 name="construct.c.gzzz010"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz006
            #add-point:BEFORE FIELD gzzz006 name="construct.b.gzzz006"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz006
            
            #add-point:AFTER FIELD gzzz006 name="construct.a.gzzz006"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzzz006
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz006
            #add-point:ON ACTION controlp INFIELD gzzz006 name="construct.c.gzzz006"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzstus
            #add-point:BEFORE FIELD gzzzstus name="construct.b.gzzzstus"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzzstus
            
            #add-point:AFTER FIELD gzzzstus name="construct.a.gzzzstus"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzzzstus
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzzstus
            #add-point:ON ACTION controlp INFIELD gzzzstus name="construct.c.gzzzstus"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz007
            #add-point:BEFORE FIELD gzzz007 name="construct.b.gzzz007"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz007
            
            #add-point:AFTER FIELD gzzz007 name="construct.a.gzzz007"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzzz007
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz007
            #add-point:ON ACTION controlp INFIELD gzzz007 name="construct.c.gzzz007"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz008
            #add-point:BEFORE FIELD gzzz008 name="construct.b.gzzz008"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz008
            
            #add-point:AFTER FIELD gzzz008 name="construct.a.gzzz008"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzzz008
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz008
            #add-point:ON ACTION controlp INFIELD gzzz008 name="construct.c.gzzz008"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzownid
            #add-point:BEFORE FIELD gzzzownid name="construct.b.gzzzownid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzzownid
            
            #add-point:AFTER FIELD gzzzownid name="construct.a.gzzzownid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzzownid
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzzownid
            #add-point:ON ACTION controlp INFIELD gzzzownid name="construct.c.gzzzownid"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzowndp
            #add-point:BEFORE FIELD gzzzowndp name="construct.b.gzzzowndp"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzzowndp
            
            #add-point:AFTER FIELD gzzzowndp name="construct.a.gzzzowndp"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzzowndp
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzzowndp
            #add-point:ON ACTION controlp INFIELD gzzzowndp name="construct.c.gzzzowndp"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzcrtid
            #add-point:BEFORE FIELD gzzzcrtid name="construct.b.gzzzcrtid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzzcrtid
            
            #add-point:AFTER FIELD gzzzcrtid name="construct.a.gzzzcrtid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzzcrtid
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzzcrtid
            #add-point:ON ACTION controlp INFIELD gzzzcrtid name="construct.c.gzzzcrtid"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzcrtdp
            #add-point:BEFORE FIELD gzzzcrtdp name="construct.b.gzzzcrtdp"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzzcrtdp
            
            #add-point:AFTER FIELD gzzzcrtdp name="construct.a.gzzzcrtdp"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzzcrtdp
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzzcrtdp
            #add-point:ON ACTION controlp INFIELD gzzzcrtdp name="construct.c.gzzzcrtdp"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzcrtdt
            #add-point:BEFORE FIELD gzzzcrtdt name="construct.b.gzzzcrtdt"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzmodid
            #add-point:BEFORE FIELD gzzzmodid name="construct.b.gzzzmodid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzzmodid
            
            #add-point:AFTER FIELD gzzzmodid name="construct.a.gzzzmodid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzzzmodid
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzzmodid
            #add-point:ON ACTION controlp INFIELD gzzzmodid name="construct.c.gzzzmodid"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzmoddt
            #add-point:BEFORE FIELD gzzzmoddt name="construct.b.gzzzmoddt"
            
            #END add-point
 
 
 
           
      END CONSTRUCT
      
      #add-point:cs段more_construct name="cs.more_construct"
      
      #end add-point   
      
      BEFORE DIALOG
         CALL cl_qbe_init()
         #add-point:cs段b_dialog name="cs.b_dialog"
         
         #end add-point  
      
      ON ACTION accept
         CALL cl_qbe_auto_save() #180530-00049#1
         ACCEPT DIALOG
 
      ON ACTION cancel
         LET INT_FLAG = 1
         EXIT DIALOG
 
      #查詢方案列表
      ON ACTION qbe_select
         LET ls_wc = ""
         CLEAR FORM #200326-00032#1
         CALL cl_qbe_list("c") RETURNING ls_wc
         #(ver:53) ---add start---
         IF NOT cl_null(ls_wc) THEN
            CALL util.JSON.parse(ls_wc, la_wc)
            INITIALIZE g_wc TO NULL
            FOR li_idx = 1 TO la_wc.getLength()
               CASE
                  WHEN la_wc[li_idx].tableid = "gzzz_t"
                     LET g_wc = la_wc[li_idx].wc
               END CASE
            END FOR
         END IF
         #(ver:53) --- add end ---
    
      #條件儲存為方案
      ON ACTION qbe_save
         CALL cl_qbe_save()
 
      #交談指令共用ACTION
      &include "common_action.4gl"
         CONTINUE DIALOG
   END DIALOG
  
   #add-point:cs段after_construct name="cs.after_construct"
   
   #end add-point
  
END FUNCTION
 
{</section>}
 
{<section id="azzi910.filter" type="s" >}
#應用 a50 樣板自動產生(Version:12)
#+ filter過濾功能
PRIVATE FUNCTION azzi910_filter() RETURNS ()   #200213-00032
   #add-point:filter段define name="filter.define_customerization"
   
   #end add-point   
   DEFINE lp_str     STRING   #201109-00009#2
   #add-point:filter段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="filter.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="filter.pre_function"
   
   #end add-point
   
   #切換畫面
   IF NOT g_main_hidden THEN
      CALL gfrm_curr.setElementHidden("mainlayout",1)
      CALL gfrm_curr.setElementHidden("worksheet",0)
      LET g_main_hidden = 1
   END IF   
 
   LET INT_FLAG = 0
 
   LET g_qryparam.state = 'c'
 
   LET g_wc_filter_t = g_wc_filter.trim()
   LET g_wc_t = g_wc
 
   LET g_wc = cl_replace_str(g_wc, g_wc_filter_t, '')
 
   #使用DIALOG包住 單頭CONSTRUCT及單身CONSTRUCT
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
 
      #單頭
      CONSTRUCT g_wc_filter ON gzzz001,gzzz002,gzzz005
                          FROM s_browse[1].b_gzzz001,s_browse[1].b_gzzz002,s_browse[1].b_gzzz005
 
         BEFORE CONSTRUCT
               DISPLAY azzi910_filter_parser('gzzz001') TO s_browse[1].b_gzzz001
            DISPLAY azzi910_filter_parser('gzzz002') TO s_browse[1].b_gzzz002
            DISPLAY azzi910_filter_parser('gzzz005') TO s_browse[1].b_gzzz005
   
         AFTER FIELD b_gzzz001
            #add-point:AFTER FIELD b_gzzz001 name="construct.filter.af.b_gzzz001"
            
            #END add-point
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
         AFTER FIELD b_gzzz002
            #add-point:AFTER FIELD b_gzzz002 name="construct.filter.af.b_gzzz002"
            
            #END add-point
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
         AFTER FIELD b_gzzz005
            #add-point:AFTER FIELD b_gzzz005 name="construct.filter.af.b_gzzz005"
            
            #END add-point
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
   #201109-00009#2
      
         #add-point:filter段cs_ctrl name="filter.cs_ctrl"
         
         #end add-point
      
      END CONSTRUCT
 
      #add-point:filter段add_cs name="filter.add_cs"
      
      #end add-point
 
      BEFORE DIALOG
         #add-point:filter段b_dialog name="filter.b_dialog"
         
         #end add-point  
      
      ON ACTION accept
         ACCEPT DIALOG
 
      ON ACTION cancel
         LET INT_FLAG = 1
         EXIT DIALOG 
 
      #交談指令共用ACTION
      &include "common_action.4gl" 
         CONTINUE DIALOG
   
   END DIALOG
 
   IF NOT INT_FLAG THEN
      IF NOT g_wc.getIndexOf(g_wc_filter,1) THEN   #200828-00027檢查後進入,避免條件重複 (代追單)
         LET g_wc_filter = "   AND   ", g_wc_filter, "   "
         LET g_wc = g_wc , g_wc_filter   #200917-00047
      END IF   #200828-00027
   ELSE
      LET g_wc_filter = g_wc_filter_t
      LET g_wc = g_wc_t
   END IF
 
      CALL azzi910_filter_show('gzzz001')
   CALL azzi910_filter_show('gzzz002')
   CALL azzi910_filter_show('gzzz005')
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.filter_parser" type="s" >}
#+ filter過濾功能
PRIVATE FUNCTION azzi910_filter_parser(ps_field) RETURNS (STRING)   #200213-00032
   #add-point:filter段define name="filter_parser.define_customerization"
   
   #end add-point    
   DEFINE ps_field   STRING
   DEFINE ls_tmp     STRING
   DEFINE li_tmp     LIKE type_t.num10
   DEFINE li_tmp2    LIKE type_t.num10
   DEFINE ls_var     STRING
   #add-point:filter段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="filter_parser.define"
   
   #end add-point    
   
   #一般條件解析
   LET ls_tmp = ps_field, "='"
   LET li_tmp = g_wc_filter.getIndexOf(ls_tmp,1)
   IF li_tmp > 0 THEN
      LET li_tmp = ls_tmp.getLength() + li_tmp
      LET li_tmp2 = g_wc_filter.getIndexOf("'",li_tmp + 1) - 1
      LET ls_var = g_wc_filter.subString(li_tmp,li_tmp2)
   END IF
 
   #模糊條件解析
   LET ls_tmp = ps_field, " like '"
   LET li_tmp = g_wc_filter.getIndexOf(ls_tmp,1)
   IF li_tmp > 0 THEN
      LET li_tmp = ls_tmp.getLength() + li_tmp
      LET li_tmp2 = g_wc_filter.getIndexOf("'",li_tmp + 1) - 1
      LET ls_var = g_wc_filter.subString(li_tmp,li_tmp2)
      LET ls_var = cl_replace_str(ls_var,'%','*')
   END IF
 
   RETURN ls_var
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.filter_show" type="s" >}
#+ 顯示過濾條件
PRIVATE FUNCTION azzi910_filter_show(ps_field) RETURNS ()   #200213-00032
   DEFINE ps_field         STRING
   DEFINE lnode_item       om.DomNode
   DEFINE ls_title         STRING
   DEFINE ls_name          STRING
   DEFINE ls_condition     STRING
 
   LET ls_name = "formonly.b_", ps_field
   LET lnode_item = gfrm_curr.findNode("TableColumn", ls_name)
   LET ls_title = lnode_item.getAttribute("text")
   IF ls_title.getIndexOf('※',1) > 0 THEN
      LET ls_title = ls_title.subString(1,ls_title.getIndexOf('※',1)-1)
   END IF
 
   #顯示資料組合
   LET ls_condition = azzi910_filter_parser(ps_field)
   IF NOT cl_null(ls_condition) THEN
      LET ls_title = ls_title, '※', ls_condition, '※'
   END IF
 
   #將資料顯示回去
   CALL lnode_item.setAttribute("text",ls_title)
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.query" type="s" >}
#+ 資料查詢QBE功能準備
PRIVATE FUNCTION azzi910_query() RETURNS ()   #200213-00032
   #add-point:query段define(客製用) name="query.define_customerization"
   
   #end add-point
   DEFINE ls_wc STRING
   #add-point:query段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="query.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="query.pre_function"
   
   #end add-point
   
   LET INT_FLAG = 0
   LET ls_wc = g_wc
   
   #切換畫面
   IF g_main_hidden THEN
      CALL gfrm_curr.setElementHidden("mainlayout",0)
      CALL gfrm_curr.setElementHidden("worksheet",1)
      LET g_main_hidden = 0
   END IF
 
   CALL g_browser.clear() 
 
   #browser panel折疊
   IF g_worksheet_hidden THEN
      CALL gfrm_curr.setElementHidden("worksheet_vbox",0)
      CALL gfrm_curr.setElementImage("worksheethidden","worksheethidden-24.png")
      LET g_worksheet_hidden = 0
   END IF
   
   #單頭折疊
   IF g_header_hidden THEN
      CALL gfrm_curr.setElementHidden("vb_master",0)
      CALL gfrm_curr.setElementImage("controls","headerhidden-24")
      LET g_header_hidden = 0
   END IF
  
   INITIALIZE g_gzzz_m.* TO NULL
   ERROR ""
 
   DISPLAY " " TO FORMONLY.b_count
   DISPLAY " " TO FORMONLY.h_count
   CALL azzi910_construct()
 
   IF INT_FLAG THEN
      #取消查詢
      LET INT_FLAG = 0
      #LET g_wc = ls_wc
      LET g_wc = " 1=2"
      CALL azzi910_browser_fill(g_wc,"F")
      CALL azzi910_fetch("")
      RETURN
   ELSE
      LET g_current_row = 1
      LET g_current_cnt = 0
   END IF
   
   #根據條件從新抓取資料
   LET g_error_show = 1
   CALL azzi910_browser_fill(g_wc,"F")   # 移到第一頁
   
   #儲存WC資訊
   CALL cl_dlg_save_user_latestqry("("||g_wc||")")
   
   #備份搜尋條件
   LET ls_wc = g_wc
   
   IF g_browser.getLength() = 0 THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "-100" 
      LET g_errparam.popup = TRUE 
      CALL cl_err()
   ELSE
      CALL azzi910_fetch("F") 
   END IF
   
   LET g_wc_filter = ""
   
END FUNCTION
 
{</section>}
 
{<section id="azzi910.fetch" type="s" >}
#+ 指定PK後抓取單頭其他資料
PRIVATE FUNCTION azzi910_fetch(p_fl) RETURNS ()   #200213-00032
   #add-point:fetch段define(客製用) name="fetch.define_customerization"
   
   #end add-point
   DEFINE p_fl       LIKE type_t.chr1
   DEFINE ls_msg     STRING
   #add-point:fetch段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="fetch.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="fetch.pre_function"
   
   #end add-point
   
   #根據傳入的條件決定抓取的資料
   CASE p_fl
      WHEN "F" 
         LET g_current_idx = 1
      WHEN "P"
         IF g_current_idx > 1 THEN               
            LET g_current_idx = g_current_idx - 1
         END IF 
      WHEN "N"
         IF g_current_idx < g_header_cnt THEN
            LET g_current_idx =  g_current_idx + 1
         END IF        
      WHEN "L" 
         #LET g_current_idx = g_header_cnt        
         LET g_current_idx = g_browser.getLength()    
      WHEN "/"
         #詢問要指定的筆數
         IF (NOT g_no_ask) THEN      
            CALL cl_getmsg("fetch", g_lang) RETURNING ls_msg
            LET INT_FLAG = 0
 
            PROMPT ls_msg CLIPPED,": " FOR g_jump
               #交談指令共用ACTION
               &include "common_action.4gl"
            END PROMPT
            
            IF INT_FLAG THEN
               LET INT_FLAG = 0
               EXIT CASE  
            END IF           
         END IF
         IF g_jump > 0 THEN
            LET g_current_idx = g_jump
         END IF
         LET g_no_ask = FALSE     
   END CASE
 
   #筆數顯示
   LET g_browser_idx = g_current_idx 
   IF g_browser_cnt > 0 THEN
      DISPLAY g_browser_idx TO FORMONLY.b_index #當下筆數
      DISPLAY g_browser_cnt TO FORMONLY.b_count #總筆數
      DISPLAY g_browser_idx TO FORMONLY.h_index #當下筆數
      DISPLAY g_browser_cnt TO FORMONLY.h_count #總筆數
   ELSE
      DISPLAY '' TO FORMONLY.b_index #當下筆數
      DISPLAY '' TO FORMONLY.b_count #總筆數
      DISPLAY '' TO FORMONLY.h_index #當下筆數
      DISPLAY '' TO FORMONLY.h_count #總筆數
   END IF
   
   
   
   #避免超出browser資料筆數上限
   IF g_current_idx > g_browser.getLength() THEN
      LET g_browser_idx = g_browser.getLength()
      LET g_current_idx = g_browser.getLength() 
   END IF
   
   # 設定browse索引
   CALL g_curr_diag.setCurrentRow("s_browse", g_current_idx)
   CALL cl_navigator_setting(g_browser_idx, g_browser_cnt) 
 
   #代表沒有資料, 無需做後續資料撈取之動作
   IF g_current_idx = 0 THEN
      RETURN
   END IF
 
   #根據選定的筆數給予key欄位值
   LET g_gzzz_m.gzzz001 = g_browser[g_current_idx].b_gzzz001
 
                       
   #讀取單頭所有欄位資料
   EXECUTE azzi910_master_referesh USING g_gzzz_m.gzzz001 INTO g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp, 
       g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzmodid_desc
   
   #遮罩相關處理
   LET g_gzzz_m_mask_o.* =  g_gzzz_m.*
   CALL azzi910_gzzz_t_mask()
   LET g_gzzz_m_mask_n.* =  g_gzzz_m.*
   
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,delete,reproduce", TRUE)
   CALL azzi910_set_act_visible()
   CALL azzi910_set_act_no_visible()
 
   #add-point:fetch段action控制 name="fetch.action_control"
   #211125-00008 ---start---
   #在<HOST_A>與<HOST_B>環境不允許異動資料
   LET lm_tmp = FGL_GETENV("FGLASIP")
   IF lm_tmp.getIndexOf("<HOST_A>",1) OR lm_tmp.getIndexOf("<HOST_B>",1) THEN
      CALL cl_set_act_visible("insert,modify,delete,reproduce,statechange", FALSE)
   END IF
   #211125-00008 --- end ---
   #end add-point  
   
   
   
   #保存單頭舊值
   LET g_gzzz_m_t.* = g_gzzz_m.*
   LET g_gzzz_m_o.* = g_gzzz_m.*
   
   LET g_data_owner = g_gzzz_m.gzzzownid      
   LET g_data_dept  = g_gzzz_m.gzzzowndp
   LET g_data_crtid = g_gzzz_m.gzzzcrtid   #180201-00054
   LET g_data_crtdp = g_gzzz_m.gzzzcrtdp   #180201-00054
   
   #重新顯示
   CALL azzi910_show()
   
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.insert" type="s" >}
#+ 資料新增
PRIVATE FUNCTION azzi910_insert() RETURNS ()   #200213-00032
   #add-point:insert段define(客製用) name="insert.define_customerization"
   
   #end add-point
   #add-point:insert段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="insert.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="insert.pre_function"
   
   #end add-point
   
   CLEAR FORM #清畫面欄位內容
   INITIALIZE g_gzzz_m.* TO NULL             #DEFAULT 設定
   LET g_gzzz001_t = NULL
 
   
   #add-point:insert段before name="insert.before"
   
   #end add-point    
   
   CALL s_transaction_begin()
   
   WHILE TRUE
      
      #公用欄位給值
      #應用 a14 樣板自動產生(Version:5)    
      #公用欄位新增給值  
      LET g_gzzz_m.gzzzownid = g_user
      LET g_gzzz_m.gzzzowndp = g_dept
      LET g_gzzz_m.gzzzcrtid = g_user
      LET g_gzzz_m.gzzzcrtdp = g_dept 
      LET g_gzzz_m.gzzzcrtdt = cl_get_current()
      LET g_gzzz_m.gzzzmodid = g_user
      LET g_gzzz_m.gzzzmoddt = cl_get_current()
      LET g_gzzz_m.gzzzstus = 'Y'
 
 
 
 
      #append欄位給值
      
     
      #一般欄位給值
            LET g_gzzz_m.gzzz010 = "sd"
      LET g_gzzz_m.gzzzstus = "Y"
 
 
      #add-point:單頭預設值 name="insert.default"
      LET g_gzzz_m.gzzz003 = "0"
      #CALL cl_set_comp_required('gzzz006',FALSE)   #require 設定成false
      #end add-point   
     
      #顯示狀態(stus)圖片
            #應用 a21 樣板自動產生(Version:3)
	  #根據當下狀態碼顯示圖片
      CASE g_gzzz_m.gzzzstus 
         WHEN "N"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
         WHEN "Y"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
         
      END CASE
 
 
 
     
      #資料輸入
      CALL azzi910_input("a")
      
      #add-point:單頭輸入後 name="insert.after_insert"
      
      #end add-point
      
      IF INT_FLAG THEN
         #取消
         LET INT_FLAG = 0
         DISPLAY g_current_cnt TO FORMONLY.h_count     #總筆數
         DISPLAY g_current_idx TO FORMONLY.h_index     #當下筆數
         INITIALIZE g_gzzz_m.* TO NULL
         CALL azzi910_show()
      #  CALL s_transaction_end('N','0')   #(ver:51)
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "" 
         LET g_errparam.code = 9001 
         LET g_errparam.popup = FALSE 
         CALL s_transaction_end('N','0')   #(ver:51)
         CALL cl_err()
         RETURN
      END IF
 
      LET g_rec_b = 0
      EXIT WHILE
   END WHILE
   
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,delete,reproduce", TRUE)
   CALL azzi910_set_act_visible()
   CALL azzi910_set_act_no_visible()
 
   #將新增的資料併入搜尋條件中
   LET g_state = "insert"
   
   LET g_gzzz001_t = g_gzzz_m.gzzz001
 
   
   #組合新增資料的條件
   LET g_add_browse = " ",
                      " gzzz001 = '", g_gzzz_m.gzzz001, "' "
 
   #填到最後面
   LET g_current_idx = g_browser.getLength() + 1
   CALL azzi910_browser_fill("","")
   
   DISPLAY g_browser_cnt TO FORMONLY.h_count    #總筆數
   DISPLAY g_current_idx TO FORMONLY.h_index    #當下筆數
   CALL cl_navigator_setting(g_current_idx, g_browser_cnt)
 
   #撈取異動後的資料(主要是帶出reference)
   EXECUTE azzi910_master_referesh USING g_gzzz_m.gzzz001 INTO g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp, 
       g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzmodid_desc
   
   
   #遮罩相關處理
   LET g_gzzz_m_mask_o.* =  g_gzzz_m.*
   CALL azzi910_gzzz_t_mask()
   LET g_gzzz_m_mask_n.* =  g_gzzz_m.*
   
   #將資料顯示到畫面上
   DISPLAY BY NAME g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzal003,g_gzzz_m.gzzal005,g_gzzz_m.gzzal004,g_gzzz_m.gzzz003,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid, 
       g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmodid_desc,g_gzzz_m.gzzzmoddt
 
   #add-point:新增結束後 name="insert.after"
   
   #end add-point 
 
   LET g_data_owner = g_gzzz_m.gzzzownid      
   LET g_data_dept  = g_gzzz_m.gzzzowndp
   LET g_data_crtid = g_gzzz_m.gzzzcrtid   #180201-00054
   LET g_data_crtdp = g_gzzz_m.gzzzcrtdp   #180201-00054
 
   #功能已完成,通報訊息中心
   CALL azzi910_msgcentre_notify('insert')
   
END FUNCTION
 
{</section>}
 
{<section id="azzi910.modify" type="s" >}
#+ 資料修改
PRIVATE FUNCTION azzi910_modify() RETURNS ()   #200213-00032
   #add-point:modify段define(客製用) name="modify.define_customerization"
   
   #end add-point
   DEFINE lp_cnt       LIKE type_t.num5   #190806-00019
   #add-point:modify段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="modify.define"
   
   #end add-point
   
   #add-point:Function前置處理 name="modify.pre_function"
   
   #end add-point
   
   #先確定key值無遺漏
   IF g_gzzz_m.gzzz001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF 
 
   ERROR ""
  
   #備份key值
   LET g_gzzz001_t = g_gzzz_m.gzzz001
 
   
   CALL s_transaction_begin()
   
   #191101-00032 ---modify start---
   #190806-00019 ---start---
   #修改前須先確認資料是否存在
   IF g_action_choice = "modify" OR g_action_choice = "modify_detail" THEN   #191114-00036
      LET lp_cnt = 0
      EXECUTE azzi910_chk_data_exist_pre INTO lp_cnt USING g_gzzz_m.gzzz001
      IF cl_null(lp_cnt) OR lp_cnt = 0 THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ""
         LET g_errparam.code = "-100"
         LET g_errparam.popup = TRUE
         CLOSE azzi910_cl
         CALL s_transaction_end('N','0')
         CALL cl_err()
         RETURN
      END IF
   END IF
   #190806-00019 --- end ---
   #191101-00032 --- modify end ---
 
   #先lock資料
   OPEN azzi910_cl USING g_gzzz_m.gzzz001
   IF SQLCA.SQLCODE THEN    #(ver:49)
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "OPEN azzi910_cl:",SQLERRMESSAGE 
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE 
      CLOSE azzi910_cl
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
 
   #200804-00006 ---start---
   FETCH azzi910_cl
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = "FETCH azzi910_cl:",SQLERRMESSAGE
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CLOSE azzi910_cl
      #PostgreSQL需額外重新開啟, 無論主程式子程式都須關閉
      CALL s_transaction_end('N','0')
      CALL s_transaction_begin()
      CALL cl_err()
      RETURN
   END IF
   #200804-00006 --- end ---
 
   #顯示最新的資料
   EXECUTE azzi910_master_referesh USING g_gzzz_m.gzzz001 INTO g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp, 
       g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzmodid_desc
 
   #檢查是否允許此動作
   IF NOT azzi910_action_chk() THEN
      CALL s_transaction_end('N','0')
      RETURN
   END IF
 
   #遮罩相關處理
   LET g_gzzz_m_mask_o.* =  g_gzzz_m.*
   CALL azzi910_gzzz_t_mask()
   LET g_gzzz_m_mask_n.* =  g_gzzz_m.*
   
   
 
   #顯示資料
   CALL azzi910_show()
   
   WHILE TRUE
      LET g_gzzz_m.gzzz001 = g_gzzz001_t
 
      
      #寫入修改者/修改日期資訊
      LET g_gzzz_m.gzzzmodid = g_user 
LET g_gzzz_m.gzzzmoddt = cl_get_current()
LET g_gzzz_m.gzzzmodid_desc = cl_get_username(g_gzzz_m.gzzzmodid)
      
      #add-point:modify段修改前 name="modify.before_input"
      
      #end add-point
 
      #資料輸入
      CALL azzi910_input("u")     
 
      #add-point:modify段修改後 name="modify.after_input"
      
      #end add-point
      
      IF INT_FLAG THEN
      #  CALL s_transaction_end('N','0')   #(ver:51)
         LET INT_FLAG = 0
         LET g_gzzz_m.* = g_gzzz_m_t.*
         CALL azzi910_show()
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "" 
         LET g_errparam.code = 9001 
         LET g_errparam.popup = FALSE 
         CALL s_transaction_end('N','0')   #(ver:51)
         CALL cl_err()
         EXIT WHILE
      END IF
 
      #若有modid跟moddt則進行update
      UPDATE gzzz_t SET (gzzzstus,gzzzmodid,gzzzmoddt) = (g_gzzz_m.gzzzstus,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt)
       WHERE  gzzz001 = g_gzzz001_t
 
 
      EXIT WHILE
      
   END WHILE
 
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,delete,reproduce", TRUE)
   CALL azzi910_set_act_visible()
   CALL azzi910_set_act_no_visible()
 
   #組合新增資料的條件
   LET g_add_browse = " ",
                      " gzzz001 = '", g_gzzz_m.gzzz001, "' "
 
   #填到對應位置
   CALL azzi910_browser_fill(g_wc,"")
 
   CLOSE azzi910_cl
   CALL s_transaction_end('Y','0')
 
   #功能已完成,通報訊息中心
   CALL azzi910_msgcentre_notify('modify')
   
   LET g_worksheet_hidden = 0
   
END FUNCTION   
 
{</section>}
 
{<section id="azzi910.input" type="s" >}
#+ 資料輸入
PRIVATE FUNCTION azzi910_input(p_cmd) RETURNS ()   #200213-00032
   #add-point:input段define(客製用) name="input.define_customerization"
   
   #end add-point
   DEFINE p_cmd           LIKE type_t.chr1
   DEFINE l_ac_t          LIKE type_t.num10       #未取消的ARRAY CNT 
   DEFINE l_n             LIKE type_t.num10       #檢查重複用  
   DEFINE l_cnt           LIKE type_t.num10       #檢查重複用  
   DEFINE l_lock_sw       LIKE type_t.chr1        #單身鎖住否  
   DEFINE l_allow_insert  LIKE type_t.num5        #可新增否 
   DEFINE l_allow_delete  LIKE type_t.num5        #可刪除否  
   DEFINE l_count         LIKE type_t.num10
   DEFINE l_i             LIKE type_t.num10
   DEFINE l_insert        LIKE type_t.num10
   DEFINE ls_return       STRING
   DEFINE l_var_keys      DYNAMIC ARRAY OF STRING
   DEFINE l_var_keys_bak  DYNAMIC ARRAY OF STRING
   DEFINE l_field_keys    DYNAMIC ARRAY OF STRING
   DEFINE l_vars          DYNAMIC ARRAY OF STRING
   DEFINE l_fields        DYNAMIC ARRAY OF STRING
   DEFINE ls_mdl_str      STRING   #180411-00062
   DEFINE lp_js           STRING   #190412-00022
   #add-point:input段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="input.define"
   DEFINE ld_arr DYNAMIC ARRAY OF RECORD 
       lc_gzzc002  LIKE gzzc_t.gzzc002,     #參數序號
       lc_value    LIKE type_t.chr20,       #參數數值
       li_entry    LIKE type_t.num5,        #是否可以輸入
       li_return   LIKE type_t.num5         #是否需要回傳
   END RECORD  
   DEFINE ls_str STRING
   DEFINE li_rtn LIKE type_t.num5
   DEFINE l_gzzz008   LIKE gzzz_t.gzzz008   #色調編號
   DEFINE ls_progtype STRING
   DEFINE ls_gzyb001  LIKE gzyb_t.gzyb001   #職能角色編號   #190424-00003#1
   #end add-point
   
   #add-point:Function前置處理  name="input.pre_function"
   
   #end add-point
   
   #切換至輸入畫面
   IF g_main_hidden THEN
      CALL gfrm_curr.setElementHidden("mainlayout",0)
      CALL gfrm_curr.setElementHidden("worksheet",1)
      LET g_main_hidden = 0
   END IF
   
   #將資料輸出到畫面上
   DISPLAY BY NAME g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzal003,g_gzzz_m.gzzal005,g_gzzz_m.gzzal004,g_gzzz_m.gzzz003,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid, 
       g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmodid_desc,g_gzzz_m.gzzzmoddt
   
   CALL cl_set_head_visible("","YES")  
   
   #a-新增,r-複製,u-修改
   IF p_cmd = 'r' THEN
      #此段落的r動作等同於a
      LET p_cmd = 'a'
   END IF
 
   LET l_insert = FALSE
   LET g_action_choice = ""
 
   LET g_qryparam.state = "i"
   
   #控制key欄位可否輸入
   CALL azzi910_set_entry(p_cmd)
   #add-point:set_entry後 name="input.after_set_entry"
   
   #end add-point
   CALL azzi910_set_no_entry(p_cmd)
   
   #關閉被遮罩相關欄位輸入, 無法確定USER是否會需要輸入此欄位
   #因此先行關閉, 若有需要可於下方add-point中自行開啟
   CALL cl_mask_set_no_entry()
   #add-point:資料輸入前 name="input.before_input"
   
   #end add-point
   
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
   
      #單頭段
      INPUT BY NAME g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzal003,g_gzzz_m.gzzal005,g_gzzz_m.gzzal004,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008 
         ATTRIBUTE(WITHOUT DEFAULTS)
         
         #自訂ACTION(master_input)
         
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION update_item
            LET g_action_choice="update_item"
            IF cl_auth_chk_act("update_item") THEN
               
               #add-point:ON ACTION update_item name="input.master_input.update_item"
                IF  NOT cl_null(g_gzzz_m.gzzz001) THEN
                    CALL n_gzzal(g_gzzz_m.gzzz001) 
                    INITIALIZE g_ref_fields TO NULL
                    LET g_ref_fields[1] = g_gzzz_m.gzzz001
                    CALL ap_ref_array2(g_ref_fields," SELECT gzzal003,gzzal004 FROM gzzal_t WHERE gzzal001 = ? AND gzzal002 = '"||g_lang||"'","") RETURNING g_rtn_fields
                    LET g_gzzz_m.gzzal003 = g_rtn_fields[1]
                    LET g_gzzz_m.gzzal004 = g_rtn_fields[2]
                    DISPLAY BY NAME g_gzzz_m.gzzal003
                    DISPLAY BY NAME g_gzzz_m.gzzal004
               END IF 
               #END add-point
            END IF
 
 
 
 
         
         BEFORE INPUT
            IF s_transaction_chk("N",0) THEN
               CALL s_transaction_begin()
            END IF
            #其他table資料備份(確定是否更改用)
            LET g_master_multi_table_t.gzzal001 = g_gzzz_m.gzzz001
LET g_master_multi_table_t.gzzal003 = g_gzzz_m.gzzal003
LET g_master_multi_table_t.gzzal005 = g_gzzz_m.gzzal005
LET g_master_multi_table_t.gzzal004 = g_gzzz_m.gzzal004
 
            #add-point:input開始前 name="input.before.input"
            CALL s_azzi030_cb_gzhc002("gzzz008",g_gzzz_m.gzzz007) RETURNING l_gzzz008  #色調編號ComboBox
            CALL cl_set_comp_required('gzzz006',FALSE)   #require 設定成false
            #end add-point
   
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz001
            #add-point:BEFORE FIELD gzzz001 name="input.b.gzzz001"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz001
            
            #add-point:AFTER FIELD gzzz001 name="input.a.gzzz001"
            #此段落由子樣板a05產生
            IF  NOT cl_null(g_gzzz_m.gzzz001) THEN 
               IF p_cmd = 'a' OR ( p_cmd = 'u' AND (g_gzzz_m.gzzz001 != g_gzzz001_t )) THEN 
                  IF NOT ap_chk_notDup("","SELECT COUNT(*) FROM gzzz_t WHERE "||"gzzz001 = '"||g_gzzz_m.gzzz001 ||"'",'std-00004',0) THEN 
                     NEXT FIELD CURRENT
                  END IF
                  CALL azzi910_chk_gzzz001()

                  #181001-00021#1--start--
                  IF p_cmd = 'a' THEN 
                     LET g_gzzz_m.gzzal003 = ""
                     DISPLAY BY NAME g_gzzz_m.gzzal003
                  END IF 
                  #程式名稱=作業名稱
                  IF g_gzzz_m.gzzz001 = g_gzzz_m.gzzz002 THEN
                     IF cl_null(g_gzzz_m.gzzal003) THEN 
                        INITIALIZE g_ref_fields TO NULL
                        LET g_ref_fields[1] = g_gzzz_m.gzzz002
                        CALL ap_ref_array2(g_ref_fields,"SELECT gzzal003 FROM gzzal_t WHERE gzzal001=? AND gzzal002='"||g_lang||"'","") RETURNING g_rtn_fields
                        LET g_gzzz_m.gzzz002_desc = g_rtn_fields[1]
                        LET g_gzzz_m.gzzal003 = g_rtn_fields[1]
                        DISPLAY BY NAME g_gzzz_m.gzzal003
                     END IF
                  END IF 
                  #181001-00021#1--end--
               END IF
            END IF



            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz001
            #add-point:ON CHANGE gzzz001 name="input.g.gzzz001"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_gzzz_m.gzzz001
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'gzzz001',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz002
            
            #add-point:AFTER FIELD gzzz002 name="input.a.gzzz002"
            #此段落由子樣板a25產生
            #有輸入資料才做查詢
            IF NOT cl_null(g_gzzz_m.gzzz002) THEN
               INITIALIZE g_rtn_fields TO NULL
               CALL cl_mnemonic('gzzal_t',g_gzzz_m.gzzz002,"gzzal002='"||g_dlang||"'",'gzzal001,gzzal004') RETURNING g_rtn_fields, g_chk
               IF g_chk THEN
                  LET g_gzzz_m.gzzz002 = g_rtn_fields[1] 
               END IF
               DISPLAY BY NAME g_gzzz_m.gzzz002
            END IF 
            IF cl_null(g_gzzz_m.gzzz002) THEN
               INITIALIZE g_errparam TO NULL
               LET g_errparam.code = "lib-050"
               LET g_errparam.extend = ""
               LET g_errparam.popup = FALSE
               CALL cl_err()
 
               NEXT FIELD gzzz002
            ELSE
               IF NOT azzi910_chk_naming_rule()  THEN
                     LET g_gzzz_m.gzzz002_desc = ""
                     DISPLAY BY NAME g_gzzz_m.gzzz002_desc
                     NEXT FIELD gzzz002
               END IF
            END IF 
            #帶出程式名稱
            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzzz_m.gzzz002
            CALL ap_ref_array2(g_ref_fields,"SELECT gzzal003 FROM gzzal_t WHERE gzzal001=? AND gzzal002='"||g_lang||"'","") RETURNING g_rtn_fields
            LET g_gzzz_m.gzzz002_desc = g_rtn_fields[1] 
            DISPLAY BY NAME g_gzzz_m.gzzz002_desc
            #程式名稱=作業名稱
            IF g_gzzz_m.gzzz001 = g_gzzz_m.gzzz002 THEN
               LET g_gzzz_m.gzzal003 = g_rtn_fields[1]
               DISPLAY BY NAME g_gzzz_m.gzzal003
            END IF
            #新增時 gzzal003 由程式名稱給 修改時不給值
            #171016-00029#1 --start--
            IF p_cmd = 'a' THEN 
               IF cl_null(g_gzzz_m.gzzal003) THEN
                  LET g_gzzz_m.gzzal003 = g_rtn_fields[1]
                  DISPLAY BY NAME g_gzzz_m.gzzal003
               END IF
            END IF 
            #171016-00029#1 --end--

            CALL azzi910_combox_gzzz003()  
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz002
            #add-point:BEFORE FIELD gzzz002 name="input.b.gzzz002"
            CALL cl_set_comp_required('gzzz006',FALSE) 
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz002
            #add-point:ON CHANGE gzzz002 name="input.g.gzzz002"
             IF g_gzzz_m.gzzz001 = g_gzzz_m.gzzz002 THEN 
               CALL cl_set_comp_entry("gzzz003,gzzal003,gzzal004",FALSE)
               LET g_gzzz_m.gzzz003 = "0"
            ELSE 
               CALL cl_set_comp_entry("gzzz003,gzzal003,gzzal004",TRUE)
            END IF
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzal003
            
            #add-point:AFTER FIELD gzzal003 name="input.a.gzzal003"
            IF NOT cl_null(g_gzzz_m.gzzal003) THEN
               IF NOT cl_chk_tworcn(g_lang,g_gzzz_m.gzzal003,20) THEN
                  NEXT FIELD gzzal003
               END IF
            END IF
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzal003
            #add-point:BEFORE FIELD gzzal003 name="input.b.gzzal003"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzal003
            #add-point:ON CHANGE gzzal003 name="input.g.gzzal003"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzal005
            
            #add-point:AFTER FIELD gzzal005 name="input.a.gzzal005"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzal005
            #add-point:BEFORE FIELD gzzal005 name="input.b.gzzal005"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzal005
            #add-point:ON CHANGE gzzal005 name="input.g.gzzal005"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzal004
            
            #add-point:AFTER FIELD gzzal004 name="input.a.gzzal004"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzal004
            #add-point:BEFORE FIELD gzzal004 name="input.b.gzzal004"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzal004
            #add-point:ON CHANGE gzzal004 name="input.g.gzzal004"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz003
            
            #add-point:AFTER FIELD gzzz003 name="input.a.gzzz003"
            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzzz_m.gzzz002
            LET g_ref_fields[2] = g_gzzz_m.gzzz003
            CALL ap_ref_array2(g_ref_fields,"SELECT gzzk004 FROM gzzk_t WHERE gzzk001=? AND gzzk002=? ","") RETURNING g_rtn_fields
            LET g_gzzz_m.gzzz003_desc = g_rtn_fields[1] 
            DISPLAY BY NAME g_gzzz_m.gzzz003_desc

            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz003
            #add-point:BEFORE FIELD gzzz003 name="input.b.gzzz003"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz003
            #add-point:ON CHANGE gzzz003 name="input.g.gzzz003"
             CALL azzi910_change_gzzz004()
             DISPLAY BY NAME g_gzzz_m.gzzz004 
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz004
            #add-point:BEFORE FIELD gzzz004 name="input.b.gzzz004"
            CALL ld_arr.clear()
            #橫向參數轉成縱向參數 
            CALL s_azzi900_app_param_token(ld_arr,g_gzzz_m.gzzz004) RETURNING ld_arr             
            IF g_gzzz_m.gzzz003 = "0" THEN              
            ELSE 
                #本身參數和(azzi900)前面設定參數進行比對 
                CALL s_azzi900_app_param_compare(ld_arr,g_gzzz_m.gzzz002,"azzi900",g_gzzz_m.gzzz003) RETURNING ld_arr 
            END IF 
            CALL azzi900_02(g_gzzz_m.gzzz002,ld_arr) RETURNING ls_str,li_rtn
            IF li_rtn THEN 
               LET g_gzzz_m.gzzz004 = ls_str  
            END IF 
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz004
            
            #add-point:AFTER FIELD gzzz004 name="input.a.gzzz004"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz004
            #add-point:ON CHANGE gzzz004 name="input.g.gzzz004"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz005
            #add-point:BEFORE FIELD gzzz005 name="input.b.gzzz005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz005
            
            #add-point:AFTER FIELD gzzz005 name="input.a.gzzz005"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz005
            #add-point:ON CHANGE gzzz005 name="input.g.gzzz005"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz010
            #add-point:BEFORE FIELD gzzz010 name="input.b.gzzz010"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz010
            
            #add-point:AFTER FIELD gzzz010 name="input.a.gzzz010"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz010
            #add-point:ON CHANGE gzzz010 name="input.g.gzzz010"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz006
            #add-point:BEFORE FIELD gzzz006 name="input.b.gzzz006"
                 
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz006
            
            #add-point:AFTER FIELD gzzz006 name="input.a.gzzz006"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz006
            #add-point:ON CHANGE gzzz006 name="input.g.gzzz006"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzzstus
            #add-point:BEFORE FIELD gzzzstus name="input.b.gzzzstus"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzzstus
            
            #add-point:AFTER FIELD gzzzstus name="input.a.gzzzstus"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzzstus
            #add-point:ON CHANGE gzzzstus name="input.g.gzzzstus"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz007
            #add-point:BEFORE FIELD gzzz007 name="input.b.gzzz007"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz007
            
            #add-point:AFTER FIELD gzzz007 name="input.a.gzzz007"
            IF NOT s_azzi030_gzha001gzhc002_chk(g_gzzz_m.gzzz007,g_gzzz_m.gzzz008) THEN
               NEXT FIELD gzzz008
            END IF
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz007
            #add-point:ON CHANGE gzzz007 name="input.g.gzzz007"
            CALL s_azzi030_cb_gzhc002("gzzz008",g_gzzz_m.gzzz007) RETURNING g_gzzz_m.gzzz008  #色調編號ComboBox
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzzz008
            #add-point:BEFORE FIELD gzzz008 name="input.b.gzzz008"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzzz008
            
            #add-point:AFTER FIELD gzzz008 name="input.a.gzzz008"
            IF NOT s_azzi030_gzha001gzhc002_chk(g_gzzz_m.gzzz007,g_gzzz_m.gzzz008) THEN
               NEXT FIELD gzzz008
            END IF
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzzz008
            #add-point:ON CHANGE gzzz008 name="input.g.gzzz008"
            
            #END add-point 
 
 
 #欄位檢查
                  #Ctrlp:input.c.gzzz001
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz001
            #add-point:ON ACTION controlp INFIELD gzzz001 name="input.c.gzzz001"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz002
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzzz002
            #add-point:ON ACTION controlp INFIELD gzzz002 name="input.c.gzzz002"
#此段落由子樣板a07產生            
            #開窗i段
            LET g_qryparam.reqry = FALSE

            LET g_qryparam.default1 = g_gzzz_m.gzzz002             #給予default值

            #給予arg

            CALL q_gzza001_3()                                #呼叫開窗

            LET g_gzzz_m.gzzz002 = g_qryparam.return1              #將開窗取得的值回傳到變數

            DISPLAY g_gzzz_m.gzzz002 TO gzzz002              #顯示到畫面上

            NEXT FIELD gzzz002                          #返回原欄位


            #END add-point
 
 
         #Ctrlp:input.c.gzzal003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzal003
            #add-point:ON ACTION controlp INFIELD gzzal003 name="input.c.gzzal003"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzal005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzal005
            #add-point:ON ACTION controlp INFIELD gzzal005 name="input.c.gzzal005"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzal004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzal004
            #add-point:ON ACTION controlp INFIELD gzzal004 name="input.c.gzzal004"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz003
            #add-point:ON ACTION controlp INFIELD gzzz003 name="input.c.gzzz003"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz004
            #add-point:ON ACTION controlp INFIELD gzzz004 name="input.c.gzzz004"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz005
            #add-point:ON ACTION controlp INFIELD gzzz005 name="input.c.gzzz005"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz010
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz010
            #add-point:ON ACTION controlp INFIELD gzzz010 name="input.c.gzzz010"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz006
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz006
            #add-point:ON ACTION controlp INFIELD gzzz006 name="input.c.gzzz006"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzzstus
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzzstus
            #add-point:ON ACTION controlp INFIELD gzzzstus name="input.c.gzzzstus"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz007
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz007
            #add-point:ON ACTION controlp INFIELD gzzz007 name="input.c.gzzz007"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzzz008
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzzz008
            #add-point:ON ACTION controlp INFIELD gzzz008 name="input.c.gzzz008"
            
            #END add-point
 
 
 #欄位開窗
 
         AFTER INPUT
            #若點選cancel則離開dialog
            IF INT_FLAG THEN
               EXIT DIALOG
            END IF
            
            #錯誤訊息統整顯示
            #CALL cl_err_collect_show()
            #CALL cl_showmsg()
  
            IF p_cmd <> "u" THEN
               #當p_cmd不為u代表為新增/複製
               LET l_count = 1  
 
               #確定新增的資料不存在(不重複)
               SELECT COUNT(1) INTO l_count FROM gzzz_t
                WHERE  gzzz001 = g_gzzz_m.gzzz001
 
               IF l_count = 0 THEN
               
                  #add-point:單頭新增前 name="input.head.b_insert"
                  #離開前檢查，若當 gzzz001 <> gzzz002 時，而該 gzzz001 存在於 gzza001 時，把gzzz002蓋掉(用gzzz001) 
                  # NEXT FIELD gzzz002 (告訴使用者 先到azzi900 刪除此筆作業編號後，在回來這調整程式編號)
                    IF g_gzzz_m.gzzz001 <> g_gzzz_m.gzzz002 THEN 
                       IF azzi910_cnt_gzza001() THEN 
                          LET g_gzzz_m.gzzz002 = g_gzzz_m.gzzz001
                           INITIALIZE g_errparam TO NULL
                           LET g_errparam.code = "azz-00337"
                           LET g_errparam.extend = ""
                           LET g_errparam.popup = TRUE 
                           CALL cl_err()
                           NEXT FIELD gzzz002 
                       END IF 
                        
                    END IF 
                  #end add-point
               
                  #190412-00022 ---start---
                  #資料所有者與資料所有部門改為呼叫FUNCTION取得
                  LET lp_js = util.JSON.stringify(g_gzzz_m)
                  CALL cl_auth_belong_data(lp_js,"gzzz_t") RETURNING g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp
                  #190412-00022 --- end ---
 
                  #將新增的單頭資料寫入資料庫
                  INSERT INTO gzzz_t (gzzz001,gzzz002,gzzz003,gzzz004,gzzz005,gzzz010,gzzz006,gzzzstus,gzzz007,gzzz008,gzzzownid,gzzzowndp,gzzzcrtid,gzzzcrtdp,gzzzcrtdt,gzzzmodid,gzzzmoddt)
                  VALUES (g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp,g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid, 
                      g_gzzz_m.gzzzmoddt) 
                  
                  #add-point:單頭新增中 name="input.head.m_insert"
 
                  #end add-point
                  
                  #若寫入錯誤則提示錯誤訊息並返回輸入頁面
                  IF SQLCA.SQLCODE THEN
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "gzzz_t:",SQLERRMESSAGE 
                     LET g_errparam.code = SQLCA.SQLCODE
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')   #161130-00056
                     CALL cl_err()
                     NEXT FIELD CURRENT
                  END IF
                  
                  
                  
                  #資料多語言用-增/改
                           INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_gzzz_m.gzzz001 = g_master_multi_table_t.gzzal001 AND
         g_gzzz_m.gzzal003 = g_master_multi_table_t.gzzal003 AND 
         g_gzzz_m.gzzal005 = g_master_multi_table_t.gzzal005 AND 
         g_gzzz_m.gzzal004 = g_master_multi_table_t.gzzal004  THEN
         ELSE 
            LET l_var_keys[01] = g_gzzz_m.gzzz001
            LET l_field_keys[01] = 'gzzal001'
            LET l_var_keys_bak[01] = g_master_multi_table_t.gzzal001
            LET l_var_keys[02] = g_dlang
            LET l_field_keys[02] = 'gzzal002'
            LET l_var_keys_bak[02] = g_dlang
            LET l_vars[01] = g_gzzz_m.gzzal003
            LET l_fields[01] = 'gzzal003'
            LET l_vars[02] = g_gzzz_m.gzzal005
            LET l_fields[02] = 'gzzal005'
            LET l_vars[03] = g_gzzz_m.gzzal004
            LET l_fields[03] = 'gzzal004'
            #161130-00056 ---modify start---
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'gzzal_t')
            IF NOT cl_null(g_errparam.code) THEN
               LET g_err_rec = 'Y'
            END IF
            #161130-00056 --- modify end ---
         END IF 
 
                              #161130-00056 ---start---
            IF g_err_rec = 'Y' THEN
               CALL s_transaction_end('N','0')
               LET g_err_rec = 'N'
               NEXT FIELD CURRENT
            END IF
            #161130-00056 --- end ---   #161130-00056
                  
                  #add-point:單頭新增後 name="input.head.a_insert"
                  CALL s_azzi030_createxcf_app(g_gzzz_m.gzzz001,TRUE)   #產生作業xcf
                  #LET g_status_sw =  TRUE
                  
                  #190424-00003#1 --start--
                  #比對查看一下 admin 與 admin-01 的gzyb_t 資料是否存在
                  FOR l_i = 1 TO 2
                     IF l_i = 1 THEN
                        LET ls_gzyb001 = "admin"
                     ELSE
                        LET ls_gzyb001 = "admin-01"
                     END IF
                     
                     LET l_count = 0
                     SELECT COUNT(1) INTO l_count FROM gzyb_t
                     WHERE gzybent = g_enterprise
                       AND gzyb001 = ls_gzyb001
                       AND gzyb002 = g_gzzz_m.gzzz001
                     IF l_count = 0 THEN
                        LET ls_str = "r.r azzp185 ",ls_gzyb001 ,g_gzzz_m.gzzz001 ,1 SPACE ,g_enterprise
                        IF g_t100debug >= 6 THEN
                           DISPLAY ls_str
                        END IF
                        RUN ls_str
                     END IF
                  END FOR
                  #190424-00003#1 --end--
                   #240621-00021#5 add(s)
                   IF cl_get_para(g_enterprise,"","E-SYS-0751") = "Y" THEN                   
                       LET g_param.gzzz001 = g_gzzz_m.gzzz001
                       LET g_param.p_cmd = p_cmd
                       LET g_param.p_lang = g_dlang 
                       LET g_param.gzzal003 = g_gzzz_m.gzzal003
                       LET lp_js = util.JSON.stringify(g_param) 

                       LET g_run_param.prog = "awsp701" CLIPPED
                       LET g_run_param.param[1] = lp_js CLIPPED
                       LET lp_js = util.JSON.stringify(g_run_param)                      
                       CALL cl_cmdrun(lp_js)                         
                   END IF 
                   #240621-00021#5 add(e)                   
                  #end add-point
                  
                  CALL s_transaction_end('Y','0')
               ELSE
               #  CALL s_transaction_end('N','0')   #(ver:51)
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = g_gzzz_m.gzzz001
                  LET g_errparam.code = "std-00006" 
                  LET g_errparam.popup = TRUE 
                  CALL s_transaction_end('N','0')   #(ver:51)
                  CALL cl_err()
               END IF 
            ELSE
               #add-point:單頭修改前 name="input.head.b_update"

               LET ls_progtype = DOWNSHIFT(g_gzzz_m.gzzz002[4,4])
               IF ls_progtype = 't' THEN 
                  CALL cl_set_comp_required('gzzz006',TRUE)
               END IF
               #離開前檢查，若當 gzzz001 <> gzzz002 時，而該 gzzz001 存在於 gzza001 時，把gzzz002蓋掉(用gzzz001) 
               # NEXT FIELD gzzz002 (告訴使用者 先到azzi900 刪除此筆作業編號後，在回來這調整程式編號)
               IF g_gzzz_m.gzzz001 <> g_gzzz_m.gzzz002 THEN 
                  IF azzi910_cnt_gzza001() THEN 
                     LET g_gzzz_m.gzzz002 = g_gzzz_m.gzzz001
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code = "azz-00337"
                     LET g_errparam.extend = ""
                     LET g_errparam.popup = TRUE 
                     CALL cl_err()
                     NEXT FIELD gzzz002 
                  END IF 
               END IF 
               #end add-point
               
               #將遮罩欄位還原
               CALL azzi910_gzzz_t_mask_restore('restore_mask_o')
               
               UPDATE gzzz_t SET (gzzz001,gzzz002,gzzz003,gzzz004,gzzz005,gzzz010,gzzz006,gzzzstus,gzzz007,gzzz008,gzzzownid,gzzzowndp,gzzzcrtid,gzzzcrtdp,gzzzcrtdt,gzzzmodid,gzzzmoddt) = (g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006, 
                   g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp,g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt)
                WHERE  gzzz001 = g_gzzz001_t #
 
               #add-point:單頭修改中 name="input.head.m_update"
               
               #end add-point
               CASE
                  WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
                  #  CALL s_transaction_end('N','0')   #(ver:51)
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "gzzz_t" 
                     LET g_errparam.code = "std-00009" 
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')   #(ver:51)
                     CALL cl_err()
                     NEXT FIELD CURRENT
 
                  WHEN SQLCA.SQLCODE #其他錯誤
                  #  CALL s_transaction_end('N','0')   #(ver:51)
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "gzzz_t:",SQLERRMESSAGE 
                     LET g_errparam.code = SQLCA.SQLCODE
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')   #(ver:51)
                     CALL cl_err()
                     NEXT FIELD CURRENT
 
                  OTHERWISE
                     
                     #資料多語言用-增/改
                              INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_gzzz_m.gzzz001 = g_master_multi_table_t.gzzal001 AND
         g_gzzz_m.gzzal003 = g_master_multi_table_t.gzzal003 AND 
         g_gzzz_m.gzzal005 = g_master_multi_table_t.gzzal005 AND 
         g_gzzz_m.gzzal004 = g_master_multi_table_t.gzzal004  THEN
         ELSE 
            LET l_var_keys[01] = g_gzzz_m.gzzz001
            LET l_field_keys[01] = 'gzzal001'
            LET l_var_keys_bak[01] = g_master_multi_table_t.gzzal001
            LET l_var_keys[02] = g_dlang
            LET l_field_keys[02] = 'gzzal002'
            LET l_var_keys_bak[02] = g_dlang
            LET l_vars[01] = g_gzzz_m.gzzal003
            LET l_fields[01] = 'gzzal003'
            LET l_vars[02] = g_gzzz_m.gzzal005
            LET l_fields[02] = 'gzzal005'
            LET l_vars[03] = g_gzzz_m.gzzal004
            LET l_fields[03] = 'gzzal004'
            #161130-00056 ---modify start---
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'gzzal_t')
            IF NOT cl_null(g_errparam.code) THEN
               LET g_err_rec = 'Y'
            END IF
            #161130-00056 --- modify end ---
         END IF 
 
                                 #161130-00056 ---start---
            IF g_err_rec = 'Y' THEN
               CALL s_transaction_end('N','0')
               LET g_err_rec = 'N'
               NEXT FIELD CURRENT
            END IF
            #161130-00056 --- end ---   #161130-00056
                     
                     #將遮罩欄位進行遮蔽
                     CALL azzi910_gzzz_t_mask_restore('restore_mask_n')
                     
                     #add-point:單頭修改後 name="input.head.a_update"
                     CALL s_azzi030_createxcf_app(g_gzzz_m.gzzz001,TRUE)   #產生作業xcf
                     #LET g_status_sw =  TRUE
                     #240621-00021#5 add(s)
                     IF cl_get_para(g_enterprise,"","E-SYS-0751") = "Y" THEN                   
                        LET g_param.gzzz001 = g_gzzz_m.gzzz001
                        LET g_param.p_cmd = p_cmd
                        LET g_param.p_lang = g_dlang 
                        LET g_param.gzzal003 = g_gzzz_m.gzzal003
                        LET lp_js = util.JSON.stringify(g_param)

                       LET g_run_param.prog = "awsp701" CLIPPED
                       LET g_run_param.param[1] = lp_js CLIPPED
                       LET lp_js = util.JSON.stringify(g_run_param)                        
                       CALL cl_cmdrun(lp_js)    
                     END IF 
                     #240621-00021#5 add(e)                     
                     #end add-point
                     #修改歷程記錄(單頭修改)
                     LET g_log1 = util.JSON.stringify(g_gzzz_m_t)
                     LET g_log2 = util.JSON.stringify(g_gzzz_m)
                     IF NOT cl_log_modified_record(g_log1,g_log2) THEN 
                        CALL s_transaction_end('N','0')
                     ELSE
                        CALL s_transaction_end('Y','0')
                     END IF
               END CASE
               
            END IF
           #controlp
      END INPUT
      
      #add-point:input段more input  name="input.more_input"
      
      #end add-point
    
      BEFORE DIALOG
         #CALL cl_err_collect_init()
         #add-point:input段before_dialog  name="input.before_dialog"
         
         #end add-point
          
      ON ACTION controlf
         CALL cl_set_focus_form(ui.Interface.getRootNode()) RETURNING g_fld_name,g_frm_name
         CALL cl_fldhelp(g_frm_name, g_fld_name, g_lang)
 
      ON ACTION controlr
         CALL cl_show_req_fields()
 
      ON ACTION controls
         IF g_header_hidden THEN
            CALL gfrm_curr.setElementHidden("vb_master",0)
            CALL gfrm_curr.setElementImage("controls","small/arr-u.png")
            LET g_header_hidden = 0     #visible
         ELSE
            CALL gfrm_curr.setElementHidden("vb_master",1)
            CALL gfrm_curr.setElementImage("controls","small/arr-d.png")
            LET g_header_hidden = 1     #hidden     
         END IF
 
      ON ACTION accept
         ACCEPT DIALOG
         
      #放棄輸入
      ON ACTION cancel
         LET g_action_choice=""
         LET INT_FLAG = TRUE 
         EXIT DIALOG
 
      #在dialog 右上角 (X)
      ON ACTION close 
         LET INT_FLAG = TRUE 
         EXIT DIALOG
    
      #toolbar 離開
      ON ACTION exit
         LET INT_FLAG = TRUE 
         EXIT DIALOG
   
      #交談指令共用ACTION
      &include "common_action.4gl" 
         CONTINUE DIALOG 
   END DIALOG
    
   #add-point:input段after input  name="input.after_input"
   CALL cl_set_comp_required('gzzz006',FALSE)   #require 設定成false
   IF NOT INT_FLAG THEN 
      CALL azzi910_regen_42s()
   END IF 
   #end add-point    
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.reproduce" type="s" >}
#+ 資料複製
PRIVATE FUNCTION azzi910_reproduce() RETURNS ()   #200213-00032
   #add-point:reproduce段define(客製用) name="reproduce.define_customerization"
   
   #end add-point
   DEFINE l_newno     LIKE gzzz_t.gzzz001 
   DEFINE l_oldno     LIKE gzzz_t.gzzz001 
 
   DEFINE l_master    RECORD LIKE gzzz_t.* #此變數樣板目前無使用
   DEFINE l_cnt       LIKE type_t.num10
   #add-point:reproduce段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="reproduce.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="reproduce.pre_function"
   
   #end add-point
   
   #切換畫面
   IF g_main_hidden THEN
      CALL gfrm_curr.setElementHidden("mainlayout",0)
      CALL gfrm_curr.setElementHidden("worksheet",1)
      LET g_main_hidden = 0
   END IF
   
   #先確定key值無遺漏
   IF g_gzzz_m.gzzz001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF
   
   #備份key值
   LET g_gzzz001_t = g_gzzz_m.gzzz001
 
   
   #清空key值
   LET g_gzzz_m.gzzz001 = ""
 
    
   CALL azzi910_set_entry("a")
   CALL azzi910_set_no_entry("a")
   
   #公用欄位給予預設值
   #應用 a14 樣板自動產生(Version:5)    
      #公用欄位新增給值  
      LET g_gzzz_m.gzzzownid = g_user
      LET g_gzzz_m.gzzzowndp = g_dept
      LET g_gzzz_m.gzzzcrtid = g_user
      LET g_gzzz_m.gzzzcrtdp = g_dept 
      LET g_gzzz_m.gzzzcrtdt = cl_get_current()
      LET g_gzzz_m.gzzzmodid = g_user
      LET g_gzzz_m.gzzzmoddt = cl_get_current()
      LET g_gzzz_m.gzzzstus = 'Y'
 
 
 
   
   CALL s_transaction_begin()
   
   #add-point:複製輸入前 name="reproduce.head.b_input"
   LET g_gzzz_m.gzzzstus = "Y"
   #end add-point
   
   #顯示狀態(stus)圖片
         #應用 a21 樣板自動產生(Version:3)
	  #根據當下狀態碼顯示圖片
      CASE g_gzzz_m.gzzzstus 
         WHEN "N"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
         WHEN "Y"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
         
      END CASE
 
 
 
   
   #清空key欄位的desc
   
   
   #資料輸入
   CALL azzi910_input("r")
   
   IF INT_FLAG THEN
      #取消
      INITIALIZE g_gzzz_m.* TO NULL
      CALL azzi910_show()
   #  CALL s_transaction_end('N','0')   #(ver:51)
      LET INT_FLAG = 0
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = 9001 
      LET g_errparam.popup = FALSE 
      CALL s_transaction_end('N','0')   #(ver:51)
      CALL cl_err()
      RETURN
   END IF
   
   CALL s_transaction_begin()
   
   #add-point:單頭複製前 name="reproduce.head.b_insert"
   
   #end add-point
   
   #add-point:單頭複製中 name="reproduce.head.m_insert"
   
   #end add-point
   
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "gzzz_t:",SQLERRMESSAGE 
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE 
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
   
   #add-point:單頭複製後 name="reproduce.head.a_insert"
   
   #end add-point
   
   CALL s_transaction_end('Y','0')
   
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,delete,reproduce", TRUE)
   CALL azzi910_set_act_visible()
   CALL azzi910_set_act_no_visible()
 
   #將新增的資料併入搜尋條件中
   LET g_state = "insert"
   
   LET g_gzzz001_t = g_gzzz_m.gzzz001
 
   
   #組合新增資料的條件
   LET g_add_browse = " ",
                      " gzzz001 = '", g_gzzz_m.gzzz001, "' "
 
   #填到最後面
   LET g_current_idx = g_browser.getLength() + 1
   CALL azzi910_browser_fill("","")
   
   DISPLAY g_browser_cnt TO FORMONLY.h_count    #總筆數
   DISPLAY g_current_idx TO FORMONLY.h_index    #當下筆數
   CALL cl_navigator_setting(g_current_idx, g_browser_cnt)
   
   #add-point:完成複製段落後 name="reproduce.after_reproduce"
   
   #end add-point
              
   LET g_data_owner = g_gzzz_m.gzzzownid      
   LET g_data_dept  = g_gzzz_m.gzzzowndp
   LET g_data_crtid = g_gzzz_m.gzzzcrtid   #180201-00054
   LET g_data_crtdp = g_gzzz_m.gzzzcrtdp   #180201-00054
              
   #功能已完成,通報訊息中心
   CALL azzi910_msgcentre_notify('reproduce')
                 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.show" type="s" >}
#+ 資料顯示 
PRIVATE FUNCTION azzi910_show() RETURNS ()   #200213-00032
   #add-point:show段define(客製用) name="show.define_customerization"
   
   #end add-point
   #add-point:show段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="show.define"
   
   #end add-point  
   
   #add-point:show段Function前置處理  name="show.before"
   CALL s_azzi900_param_brfore_chk(g_gzzz_m.gzzz004) RETURNING g_gzzz_m.gzzz004
   #end add-point
   
   
   
   #帶出公用欄位reference值
   #應用 a12 樣板自動產生(Version:4)
 
 
 
    
   #顯示followup圖示
   #應用 a48 樣板自動產生(Version:3)
   CALL azzi910_set_pk_array()
   #add-point:ON ACTION agendum name="show.follow_pic"
   
   #END add-point
   CALL cl_user_overview_set_follow_pic()
  
 
 
 
   
   #讀入ref值(單頭)
   #add-point:show段reference name="show.head.reference"
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = g_gzzz_m.gzzz001
   CALL ap_ref_array2(g_ref_fields," SELECT gzzal003,gzzal004 FROM gzzal_t WHERE gzzal001 = ? AND gzzal002 = '"||g_dlang||"'","") RETURNING g_rtn_fields 
   LET g_gzzz_m.gzzal003 = g_rtn_fields[1] 
   LET g_gzzz_m.gzzal004 = g_rtn_fields[2] 
   DISPLAY BY NAME g_gzzz_m.gzzal003,g_gzzz_m.gzzal004
            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzzz_m.gzzz002
            CALL ap_ref_array2(g_ref_fields,"SELECT gzzal003 FROM gzzal_t WHERE gzzal001=? AND gzzal002='"||g_lang||"'","") RETURNING g_rtn_fields
            LET g_gzzz_m.gzzz002_desc = g_rtn_fields[1] 
            DISPLAY BY NAME g_gzzz_m.gzzz002_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzzz_m.gzzz002
            LET g_ref_fields[2] = g_gzzz_m.gzzz003
            CALL ap_ref_array2(g_ref_fields,"SELECT gzzk004 FROM gzzk_t WHERE gzzk001=? AND gzzk002=? ","") RETURNING g_rtn_fields
            LET g_gzzz_m.gzzz003_desc = g_rtn_fields[1] 
            DISPLAY BY NAME g_gzzz_m.gzzz003_desc

            
   CALL  azzi910_combox_gzzz003()
   #end add-point
 
   #將資料輸出到畫面上
   DISPLAY BY NAME g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzal003,g_gzzz_m.gzzal005,g_gzzz_m.gzzal004,g_gzzz_m.gzzz003,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid, 
       g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmodid_desc,g_gzzz_m.gzzzmoddt
   
   #儲存PK
   LET l_ac = g_current_idx
   CALL azzi910_set_pk_array()
   
   #顯示狀態(stus)圖片
         #應用 a21 樣板自動產生(Version:3)
	  #根據當下狀態碼顯示圖片
      CASE g_gzzz_m.gzzzstus 
         WHEN "N"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
         WHEN "Y"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
         
      END CASE
 
 
 
 
   #顯示有特殊格式設定的欄位或說明
   CALL cl_show_fld_cont()
 
   #add-point:show段之後 name="show.after"
      
   #end add-point
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.delete" type="s" >}
#+ 資料刪除 
PRIVATE FUNCTION azzi910_delete() RETURNS ()   #200213-00032
   #add-point:delete段define(客製用) name="delete.define_customerization"
   
   #end add-point
   DEFINE  l_var_keys      DYNAMIC ARRAY OF STRING
   DEFINE  l_field_keys    DYNAMIC ARRAY OF STRING
   DEFINE  l_vars          DYNAMIC ARRAY OF STRING
   DEFINE  l_fields        DYNAMIC ARRAY OF STRING
   DEFINE  l_var_keys_bak  DYNAMIC ARRAY OF STRING
   #add-point:delete段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="delete.define"
   DEFINE lp_js            STRING             #240621-00021#5 add(s)
   DEFINE ls_str           STRING             #240621-00021#5 add(s)
   DEFINE ls_cmd           LIKE type_t.chr1   #240621-00021#5 add(s)
   #end add-point  
   
   #add-point:Function前置處理  name="delete.pre_function"
   
   #end add-point
   
   #先確定key值無遺漏
   IF g_gzzz_m.gzzz001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF
 
   CALL s_transaction_begin()
    
   LET g_gzzz001_t = g_gzzz_m.gzzz001
 
   
   LET g_master_multi_table_t.gzzal001 = g_gzzz_m.gzzz001
LET g_master_multi_table_t.gzzal003 = g_gzzz_m.gzzal003
LET g_master_multi_table_t.gzzal005 = g_gzzz_m.gzzal005
LET g_master_multi_table_t.gzzal004 = g_gzzz_m.gzzal004
 
 
   OPEN azzi910_cl USING g_gzzz_m.gzzz001
   IF SQLCA.SQLCODE THEN    #(ver:49)
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "OPEN azzi910_cl:",SQLERRMESSAGE 
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE 
      CLOSE azzi910_cl
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
 
   #200804-00006 ---start---
   FETCH azzi910_cl
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = "FETCH azzi910_cl:",SQLERRMESSAGE
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CLOSE azzi910_cl
      #PostgreSQL需額外重新開啟, 無論主程式子程式都須關閉
      CALL s_transaction_end('N','0')
      CALL s_transaction_begin()
      CALL cl_err()
      RETURN
   END IF
   #200804-00006 --- end ---
 
   #顯示最新的資料
   EXECUTE azzi910_master_referesh USING g_gzzz_m.gzzz001 INTO g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp, 
       g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzmodid_desc
   
   
   #檢查是否允許此動作
   IF NOT azzi910_action_chk() THEN
      CALL s_transaction_end('N','0')
      RETURN
   END IF
   
   #遮罩相關處理
   LET g_gzzz_m_mask_o.* =  g_gzzz_m.*
   CALL azzi910_gzzz_t_mask()
   LET g_gzzz_m_mask_n.* =  g_gzzz_m.*
   
   #將最新資料顯示到畫面上
   CALL azzi910_show()
   
   IF cl_ask_delete() THEN
 
      #add-point:單頭刪除前 name="delete.head.b_delete"
      
      #end add-point
 
      #應用 a47 樣板自動產生(Version:4)
      #刪除相關文件
      CALL azzi910_set_pk_array()
      #add-point:相關文件刪除前 name="delete.befroe.related_document_remove"
      
      #end add-point   
      CALL cl_doc_remove()  
 
 
 
 
 
      DELETE FROM gzzz_t 
       WHERE  gzzz001 = g_gzzz_m.gzzz001 
 
 
      #add-point:單頭刪除中 name="delete.head.m_delete"
    
      IF SQLCA.sqlcode THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = SQLCA.sqlcode
         LET g_errparam.extend = "gzzz_t"
         LET g_errparam.popup = FALSE
         CALL cl_err()

         CALL s_transaction_end('N','0')
      END IF
  #這支作業名稱 = 程式名稱, 則多語言不可刪除 如果不相等，才可以刪除    
  IF g_gzzz_m.gzzz001 <> g_gzzz_m.gzzz002 THEN     
      #end add-point
         
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "gzzz_t:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE
         LET g_errparam.popup = FALSE 
         CALL s_transaction_end('N','0')
         CALL cl_err()
         RETURN   #161130-00056
      END IF
  
      INITIALIZE l_var_keys_bak TO NULL 
   INITIALIZE l_field_keys   TO NULL 
   INITIALIZE g_errparam TO NULL   #161130-00056
   LET l_var_keys_bak[01] = g_master_multi_table_t.gzzal001
   LET l_field_keys[01] = 'gzzal001'
   CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'gzzal_t')
   #161130-00056 ---start---
   IF NOT cl_null(g_errparam.code) THEN
      LET g_err_rec = 'Y'
   END IF
   #161130-00056 --- end ---
 
               #161130-00056 ---start---
         IF g_err_rec = 'Y' THEN
            CALL s_transaction_end('N','0')
            LET g_err_rec = 'N'
            RETURN
         END IF
         #161130-00056 --- end ---   #161130-00056
      
      #add-point:單頭刪除後 name="delete.head.a_delete"
 END IF 
 
   #160720-00010 #1 start
   #刪除azzi800 設定的作業功能權限
   DELETE FROM gzxb_t 
    WHERE gzxb003 = g_gzzz_m.gzzz001  

   #刪除azzi800 設定的作業功能權限的可拜訪據點
   DELETE FROM gzxc_t 
    WHERE  gzxc003 = g_gzzz_m.gzzz001 

   #刪除azzi850 設定的職能角色權限的可使用的作業
   DELETE FROM gzyb_t 
    WHERE gzyb002 = g_gzzz_m.gzzz001  

   #刪除azzi850 設定的職能角色權限的可使用功能及資料授權
   DELETE FROM gzyc_t 
    WHERE gzyc002 = g_gzzz_m.gzzz001
   #160720-00010 #1 end 

   #240621-00021#5 add(s)
   IF cl_get_para(g_enterprise,"","E-SYS-0751") = "Y" THEN                   
       LET g_param.gzzz001 = g_gzzz_m.gzzz001
       LET ls_cmd = 'd'
       LET g_param.p_cmd = ls_cmd
       LET g_param.p_lang = g_dlang 
       LET g_param.gzzal003 = g_gzzz_m.gzzal003
       LET lp_js = util.JSON.stringify(g_param) 

       LET g_run_param.prog = "awsp701" CLIPPED
       LET g_run_param.param[1] = lp_js CLIPPED
       LET lp_js = util.JSON.stringify(g_run_param)        
       CALL cl_cmdrun(lp_js)         
   END IF 
   #240621-00021#5 add(e)

      #end add-point
      
       
 
      #修改歷程記錄(刪除)
      LET g_log1 = util.JSON.stringify(g_gzzz_m)   #(ver:49)
      IF NOT cl_log_modified_record(g_log1,'') THEN    #(ver:49)
         CLOSE azzi910_cl
         CALL s_transaction_end('N','0')
         RETURN
      END IF
      
      CLEAR FORM
      CALL azzi910_ui_browser_refresh()
      
      #清空單頭資料
      INITIALIZE g_gzzz_m.* TO NULL   #180420-00043
 
      #確保畫面上保有資料
      IF g_browser_cnt > 0 THEN
         #CALL azzi910_browser_fill(g_wc,"")
         CALL azzi910_fetch("P")
      ELSE
         CLEAR FORM
      END IF
      CALL s_transaction_end('Y','0')
   ELSE    
      CALL s_transaction_end('N','0')
   END IF
 
   CLOSE azzi910_cl
 
   #功能已完成,通報訊息中心
   CALL azzi910_msgcentre_notify('delete')
 
   #add-point:單頭刪除完成後 name="delete.a_delete"
   
   #end add-point
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.ui_browser_refresh" type="s" >}
#+ 瀏覽頁簽資料重新顯示
PRIVATE FUNCTION azzi910_ui_browser_refresh() RETURNS ()   #200213-00032
   #add-point:ui_browser_refresh段define(客製用) name="ui_browser_refresh.define_customerization"
   
   #end add-point
   DEFINE l_i  LIKE type_t.num10
   #add-point:ui_browser_refresh段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_browser_refresh.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="ui_browser_refresh.pre_function"
   
   #end add-point
   
   LET g_browser_cnt = g_browser.getLength()
   LET g_header_cnt  = g_browser.getLength()
   FOR l_i =1 TO g_browser.getLength()
      IF g_browser[l_i].b_gzzz001 = g_gzzz_m.gzzz001
 
         THEN
         CALL g_browser.deleteElement(l_i)
       END IF
   END FOR
   LET g_browser_cnt = g_browser_cnt - 1
   LET g_header_cnt = g_header_cnt - 1
   
   DISPLAY g_browser_cnt TO FORMONLY.b_count     #page count
   DISPLAY g_header_cnt  TO FORMONLY.h_count     #page count
  
   #若無資料則關閉相關功能
   IF g_browser_cnt = 0 THEN
      CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce,mainhidden", FALSE)
      CALL cl_navigator_setting(0,0)
      CLEAR FORM
   ELSE
      CALL cl_set_act_visible("mainhidden", TRUE)
   END IF
  
END FUNCTION
 
{</section>}
 
{<section id="azzi910.set_entry" type="s" >}
#+ 單頭欄位開啟設定
PRIVATE FUNCTION azzi910_set_entry(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_entry段define(客製用) name="set_entry.define_customerization" 
   
   #end add-point
   DEFINE p_cmd LIKE type_t.chr1
   #add-point:set_entry段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_entry.define"
   
   #end add-point     
    
   #add-point:Function前置處理 name="set_entry.pre_function"
   
   #end add-point
   
   IF p_cmd = "a" THEN
      CALL cl_set_comp_entry("gzzz001",TRUE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,TRUE)
      END IF
      #add-point:set_entry段欄位控制 name="set_entry.field_control"
      #CALL cl_set_comp_entry("gzzz003,gzzal003,gzzal004",TRUE)            #181011-00002#1  mark 
      CALL cl_set_comp_entry("gzzz003,gzzal003,gzzal004,gzzz005",TRUE)     #181011-00002#1  add
      #end add-point 
   END IF
   
   #add-point:set_entry段欄位控制後 name="set_entry.after_control"
   
   #end add-point 
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.set_no_entry" type="s" >}
#+ 單頭欄位關閉設定
PRIVATE FUNCTION azzi910_set_no_entry(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_no_entry段define(客製用) name="set_no_entry.define_customerization"
   
   #end add-point
   DEFINE p_cmd LIKE type_t.chr1
   #add-point:set_no_entry段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_no_entry.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="set_no_entry.pre_function"
   
   #end add-point
   
   IF p_cmd = 'u' AND g_chkey = 'N' THEN
      CALL cl_set_comp_entry("gzzz001",FALSE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,FALSE)
      END IF
      #add-point:set_no_entry段欄位控制 name="set_no_entry.field_control"
      IF NOT cl_null(g_gzzz_m.gzzz002) OR NOT cl_null(g_gzzz_m.gzzz001) THEN 
         #作業編號 = 程式編號 不能修改
         IF g_gzzz_m.gzzz001 = g_gzzz_m.gzzz002 THEN 
            CALL cl_set_comp_entry("gzzz003,gzzal003,gzzal004",FALSE)
            LET g_gzzz_m.gzzz003 = "0"
         ELSE 
            CALL cl_set_comp_entry("gzzz003,gzzal003,gzzal004",TRUE)
         END IF 
      END IF
      #end add-point 
   END IF
   
   #add-point:set_no_entry段欄位控制後 name="set_no_entry.after_control"
   
   #end add-point 
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.set_act_visible" type="s" >}
#+ 單頭權限開啟
PRIVATE FUNCTION azzi910_set_act_visible() RETURNS ()   #200213-00032
   #add-point:set_act_visible段define(客製用) name="set_act_visible.define_customerization" 
   
   #end add-point  
   #add-point:set_act_visible段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_act_visible.define"
   
   #end add-point
   #add-point:set_act_visible段 name="set_act_visible.set_act_visible"
   
   #end add-point
END FUNCTION
 
{</section>}
 
{<section id="azzi910.set_act_no_visible" type="s" >}
#+ 單頭權限關閉
PRIVATE FUNCTION azzi910_set_act_no_visible() RETURNS ()   #200213-00032
   #add-point:set_act_no_visible段define(客製用) name="set_act_no_visible.define_customerization"
   
   #end add-point
   #add-point:set_act_no_visible段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_act_no_visible.define"
   
   #end add-point
   #add-point:set_act_no_visible段 name="set_act_no_visible.set_act_no_visible"
   
   #end add-point
END FUNCTION
 
{</section>}
 
{<section id="azzi910.default_search" type="s" >}
#+ 外部參數搜尋
PRIVATE FUNCTION azzi910_default_search() RETURNS ()   #200213-00032
   #add-point:default_search段define(客製用) name="default_search.define_customerization" 
   
   #end add-point
   DEFINE li_idx  LIKE type_t.num10
   DEFINE li_cnt  LIKE type_t.num10
   DEFINE ls_wc   STRING
   #add-point:default_search段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="default_search.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="default_search.pre_function"
   
   #end add-point
   
   IF cl_null(g_order) THEN
      LET g_order = "ASC"
   END IF
   
   #add-point:default_search段開始前 name="default_search.before"
   
   #end add-point  
   
   #根據外部參數(g_argv)組合wc
   IF NOT cl_null(g_argv[01]) THEN
      LET ls_wc = ls_wc, " gzzz001 = '", g_argv[01], "' AND "
   END IF
   
 
   
   #add-point:default_search段after sql name="default_search.after_sql"
   
   #end add-point  
   
   #200330-00044 ---start---
   IF NOT cl_null(g_default_wc) THEN
      LET g_wc = g_default_wc
      LET g_default = TRUE
   ELSE
   #200330-00044 --- end ---
      IF NOT cl_null(ls_wc) THEN
         #若有外部參數則根據該參數組合
         LET g_wc = ls_wc.subString(1,ls_wc.getLength()-5)
         LET g_default = TRUE
      ELSE
         #若無外部參數則預設為1=2
         LET g_default = FALSE
         #預設查詢條件
         LET g_wc = cl_qbe_get_default_qryplan()
         IF cl_null(g_wc) THEN
            LET g_wc = " 1=2"
         END IF
      END IF
   END IF   #200330-00044
   
   #add-point:default_search段結束前 name="default_search.after"
   
   #end add-point  
   
   #181128-00048 ---start---
   #若有外部串查條件,則以該條件為主
   IF NOT cl_null(g_default_wc) THEN
      LET g_wc = g_default_wc
   END IF
   #181128-00048 --- end ---
 
   IF g_wc.getIndexOf(" 1=2", 1) THEN
      LET g_default = TRUE
   END IF
 
 
END FUNCTION
 
{</section>}
 
{<section id="azzi910.mask_functions" type="s" >}
&include "erp/azz/azzi910_mask.4gl"
 
{</section>}
 
{<section id="azzi910.state_change" type="s" >}
   #應用 a09 樣板自動產生(Version:26)
#+ 確認碼變更 
PRIVATE FUNCTION azzi910_statechange() RETURNS ()   #200213-00032
   #add-point:statechange段define(客製用) name="statechange.define_customerization"
   
   #end add-point  
   DEFINE lc_state LIKE type_t.chr5
   #add-point:statechange段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="statechange.define"
   
   #end add-point  
   
   #add-point:Function前置處理 name="statechange.before"
   
   #end add-point  
   
   ERROR ""     #清空畫面右下側ERROR區塊
 
   #180130-00006 ---start---
   #保存單頭舊值
   LET g_gzzz_m_t.* = g_gzzz_m.*
   LET g_gzzz_m_o.* = g_gzzz_m.*
   #180130-00006 --- end ---
 
   IF g_gzzz_m.gzzz001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code   = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF
 
   CALL s_transaction_begin()
   
   OPEN azzi910_cl USING g_gzzz_m.gzzz001
   IF SQLCA.SQLCODE THEN
   #  CLOSE azzi910_cl
   #  CALL s_transaction_end('N','0')   #(ver:19)
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "OPEN azzi910_cl:",SQLERRMESSAGE
      LET g_errparam.code   = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE 
      CLOSE azzi910_cl
      CALL s_transaction_end('N','0')   #(ver:19)
      CALL cl_err()
      RETURN
   END IF
 
   #241107-00025 ---start---
   FETCH azzi910_cl
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = "FETCH azzi910_cl:",SQLERRMESSAGE
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CLOSE azzi910_cl
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
   #241107-00025 --- end ---
   
   #顯示最新的資料
   EXECUTE azzi910_master_referesh USING g_gzzz_m.gzzz001 INTO g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp, 
       g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzmodid_desc
   
 
   #檢查是否允許此動作
   IF NOT azzi910_action_chk() THEN
      CLOSE azzi910_cl
      CALL s_transaction_end('N','0')
      RETURN
   END IF
 
   #將資料顯示到畫面上
   DISPLAY BY NAME g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzal003,g_gzzz_m.gzzal005,g_gzzz_m.gzzal004,g_gzzz_m.gzzz003,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid, 
       g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmodid_desc,g_gzzz_m.gzzzmoddt
 
   CASE g_gzzz_m.gzzzstus
      WHEN "N"
         CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
      WHEN "Y"
         CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
      
   END CASE
 
   #add-point:資料刷新後 name="statechange.after_refresh"
   
   #end add-point
 
   MENU "" ATTRIBUTES (STYLE="popup")
      BEFORE MENU
         HIDE OPTION "approved"
         HIDE OPTION "rejection"
         CASE g_gzzz_m.gzzzstus
            
            WHEN "N"
               HIDE OPTION "inactive"
            WHEN "Y"
               HIDE OPTION "active"
         END CASE
     
         #181128-00048 ---start---
         #181211 SA說暫時先mark此段功能
      #  #BPM功能
      #  CALL cl_set_act_visible("reunconfirmed",FALSE)
      #  CASE g_gzzz_m.gzzzstus
      #      WHEN "A"
      #         CALL cl_set_act_visible("reunconfirmed",TRUE)
      #      WHEN "D"
      #         CALL cl_set_act_visible("reunconfirmed",TRUE)
      #      WHEN "R"
      #         CALL cl_set_act_visible("reunconfirmed",TRUE)
      #  END CASE
         #181128-00048 --- end ---
 
      #add-point:menu前 name="statechange.before_menu"
      
      #end add-point
      
      
	  
      ON ACTION inactive
         IF cl_auth_chk_act("inactive") THEN
            LET lc_state = "N"
            #add-point:action控制 name="statechange.inactive"
            
            #end add-point
         END IF
         EXIT MENU
      ON ACTION active
         IF cl_auth_chk_act("active") THEN
            LET lc_state = "Y"
            #add-point:action控制 name="statechange.active"
            
            #end add-point
         END IF
         EXIT MENU
 
      #add-point:stus控制 name="statechange.more_control"
      
      #end add-point
      
   END MENU
   LET INT_FLAG=FALSE  #(ver.18)
   
   #確認被選取的狀態碼在清單中
   IF (lc_state <> "N" 
      AND lc_state <> "Y"
      ) OR 
      g_gzzz_m.gzzzstus = lc_state OR cl_null(lc_state) THEN
      CLOSE azzi910_cl
      CALL s_transaction_end('N','0')
      RETURN
   END IF
   
   #add-point:stus修改前 name="statechange.b_update"
   
   #end add-point
   
   LET g_gzzz_m.gzzzmodid = g_user
   LET g_gzzz_m.gzzzmoddt = cl_get_current()
   LET g_gzzz_m.gzzzstus = lc_state
   
   #異動狀態碼欄位/修改人/修改日期
   UPDATE gzzz_t 
      SET (gzzzstus,gzzzmodid,gzzzmoddt) 
        = (g_gzzz_m.gzzzstus,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt)     
    WHERE  gzzz001 = g_gzzz_m.gzzz001
 
    
   IF SQLCA.SQLCODE THEN
   #241107-00025 ---mark start---
   #  #171011-00030 ---start---
   #  CLOSE azzi910_cl
   #  CALL s_transaction_end('N','0')
   #  #171011-00030 --- end ---
   #241107-00025 --- mark end ---
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = SQLCA.SQLCODE 
      LET g_errparam.popup = FALSE 
      CLOSE azzi910_cl   #241107-00025
      CALL s_transaction_end('N','0')   #241107-00025
      CALL cl_err()
      #170801-00033 ---start---
   #  CLOSE azzi910_cl   #171011-00030 mark
   #  CALL s_transaction_end('N','0')   #171011-00030 mark
      RETURN
      #170801-00033 --- end ---
   ELSE
      CASE lc_state
         WHEN "N"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
         WHEN "Y"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
         
      END CASE
 
      #180130-00006 ---start---
      #修改歷程記錄(狀態碼修改)
      LET g_log1 = util.JSON.stringify(g_gzzz_m_t)
      LET g_log2 = util.JSON.stringify(g_gzzz_m)
      IF NOT cl_log_modified_record(g_log1,g_log2) THEN
         CALL s_transaction_end('N','0')
         RETURN
      END IF
      #180130-00006 --- end ---
    
      #撈取異動後的資料
      EXECUTE azzi910_master_referesh USING g_gzzz_m.gzzz001 INTO g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz003,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtdp, 
          g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmoddt,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzmodid_desc
      
      #將資料顯示到畫面上
      DISPLAY BY NAME g_gzzz_m.gzzz001,g_gzzz_m.gzzz002,g_gzzz_m.gzzz002_desc,g_gzzz_m.gzzal003,g_gzzz_m.gzzal005,g_gzzz_m.gzzal004,g_gzzz_m.gzzz003,g_gzzz_m.gzzz003_desc,g_gzzz_m.gzzz004,g_gzzz_m.gzzz005,g_gzzz_m.gzzz010,g_gzzz_m.gzzz006,g_gzzz_m.gzzzstus,g_gzzz_m.gzzz007,g_gzzz_m.gzzz008,g_gzzz_m.gzzzownid, 
          g_gzzz_m.gzzzownid_desc,g_gzzz_m.gzzzowndp,g_gzzz_m.gzzzowndp_desc,g_gzzz_m.gzzzcrtid,g_gzzz_m.gzzzcrtid_desc,g_gzzz_m.gzzzcrtdp,g_gzzz_m.gzzzcrtdp_desc,g_gzzz_m.gzzzcrtdt,g_gzzz_m.gzzzmodid,g_gzzz_m.gzzzmodid_desc,g_gzzz_m.gzzzmoddt
   END IF
 
   #add-point:stus修改後 name="statechange.a_update"
   
   #end add-point
 
   #add-point:statechange段結束前 name="statechange.after"
   
   #end add-point  
 
   CLOSE azzi910_cl
   CALL s_transaction_end('Y','0')
   
   #(ver:20) ---start---
   #add-point:transaction結束後 name="statechange.transaction_after"
   
   #end add-point  
   #(ver:20) --- end --- 
 
   #功能已完成,通報訊息中心
   CALL azzi910_msgcentre_notify('statechange:'||lc_state)
   
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi910.signature" type="s" >}
   
 
{</section>}
 
{<section id="azzi910.set_pk_array" type="s" >}
   #應用 a51 樣板自動產生(Version:11)
#+ 給予pk_array內容
PRIVATE FUNCTION azzi910_set_pk_array() RETURNS ()   #200213-00032
   #add-point:set_pk_array段define name="set_pk_array.define_customerization"
   
   #end add-point
   #add-point:set_pk_array段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_pk_array.define"
   
   #end add-point
   
   #add-point:Function前置處理 name="set_pk_array.before"
   
   #end add-point  
 
 
   #181105-00036 ---modify start---  
   #210120-00006 ---modify start---
   CALL g_pk_array.clear()
 
   #應檢查單頭是否有資料
   IF cl_null(g_gzzz_m.gzzz001) THEN
      RETURN
   END IF
   #210120-00006 --- modify end ---
   #181105-00036 --- modify end ---
   
   LET g_pk_array[1].values = g_gzzz_m.gzzz001
   LET g_pk_array[1].column = 'gzzz001'
 
   
   #add-point:set_pk_array段之後 name="set_pk_array.after"
   
   #end add-point  
   
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi910.other_dialog" readonly="Y" type="s" >}
 
 
{</section>}
 
{<section id="azzi910.msgcentre_notify" type="s" >}
#應用 a66 樣板自動產生(Version:7)
PRIVATE FUNCTION azzi910_msgcentre_notify(lc_state) RETURNS ()   #200213-00032
   #add-point:msgcentre_notify段define name="msgcentre_notify.define_customerization"
   
   #end add-point   
   DEFINE lc_state LIKE type_t.chr80
   #add-point:msgcentre_notify段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="msgcentre_notify.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="msgcentre_notify.pre_function"
   
   #end add-point
   
   INITIALIZE g_msgparam TO NULL
 
   #action-id與狀態填寫
   LET g_msgparam.state = lc_state
 
   #PK資料填寫
   CALL azzi910_set_pk_array()
   #單頭資料填寫
   LET g_msgparam.data[1] = util.JSON.stringify(g_gzzz_m)
 
   #add-point:msgcentre其他通知 name="msgcentre_notify.process"
   
   #end add-point
 
   #呼叫訊息中心傳遞本關完成訊息
   CALL cl_msgcentre_notify()
 
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi910.action_chk" type="s" >}
#+ 修改/刪除前行為檢查(是否可允許此動作), 若有其他行為須管控也可透過此段落
PRIVATE FUNCTION azzi910_action_chk() RETURNS (INT)   #200213-00032
   #add-point:action_chk段define(客製用) name="action_chk.define_customerization" 
   
   #end add-point
   #add-point:action_chk段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="action_chk.define"
   
   #end add-point
   
   #add-point:action_chk段action_chk name="action_chk.action_chk"
   
   #end add-point
   
   RETURN TRUE
   
END FUNCTION
 
{</section>}
 
{<section id="azzi910.other_function" readonly="Y" type="s" >}
#+ 檢核命名規則
#+ xxxxxxx 要符合命名規則(3碼模組名稱+1碼程式類別+3碼流水號)
#+ xxxxxxx_xx 要符合命名規則(3碼模組名稱+1碼程式類別+3碼流水號+_2碼行業別代碼)
PRIVATE FUNCTION azzi910_chk_naming_rule()
   DEFINE ls_prog STRING 
   DEFINE ls_module STRING 
   DEFINE ls_progtype STRING 
   DEFINE ls_serial_num STRING 
   DEFINE li_chk LIKE type_t.num5
   DEFINE ls_environment  STRING
   
   LET ls_prog = g_gzzz_m.gzzz002   #程式編號
   IF ls_prog.getLength() != 7 THEN 
      IF ls_prog.getLength() < 7 THEN
         #程式編號要符合命名規則(3碼模組名稱+1碼程式類別+3碼流水號)
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = "azz-00001"
         LET g_errparam.extend = ""
         LET g_errparam.popup = FALSE
         CALL cl_err()

          RETURN FALSE
       ELSE
          #程式編號 > 7個字元
          IF ls_prog.subString(8,8) = "_" THEN  
             #程式編號要符合命名規則(3碼模組名稱+1碼程式類別+3碼流水號+_2碼行業別代碼)
          #   IF cl_chk_industry(ls_prog.subString(9,ls_prog.getLength())) THEN   #210201-00028 mark
             IF s_azzi900_chk_industry(ls_prog.subString(9,ls_prog.getLength())) THEN   #210201-00028
                INITIALIZE g_errparam TO NULL
                LET g_errparam.code = "azz-00022"
                LET g_errparam.extend = ""
                LET g_errparam.popup = FALSE
                CALL cl_err()

                RETURN FALSE
             END IF
             
             #16/02/15 start
             #檢查行業代碼不可以為sd
             IF ls_prog.subString(9,ls_prog.getLength()) = "sd" THEN 
                INITIALIZE g_errparam TO NULL
                LET g_errparam.code = "azz-00179"
                LET g_errparam.extend = ""               
                LET g_errparam.popup = FALSE
                CALL cl_err()
                RETURN FALSE  
             END IF

             #檢查在指定區域才可以設置指定的行業編號
             IF NOT cl_chk_in_industry(ls_prog.subString(9,ls_prog.getLength())) THEN
                INITIALIZE g_errparam TO NULL
                LET g_errparam.code = "azz-00378"
                LET g_errparam.extend = ""
                LET g_errparam.replace[1] = ls_prog.subString(9,ls_prog.getLength())
                LET g_errparam.replace[2] = FGL_GETENV("TOPIND")
                LET g_errparam.popup = TRUE
                CALL cl_err()
                RETURN FALSE
             END IF
             #16/02/15 end 
             #210201-00028 ---modify start---
             #ux環境視為標準環境
             IF ls_prog.subString(9,ls_prog.getLength()) = "ux" THEN
                LET g_gzzz_m.gzzz010 = "sd"
             ELSE
                #160419-00008 #1 start
                LET g_gzzz_m.gzzz010 = ls_prog.subString(9,ls_prog.getLength())
                #160419-00008 #1 end
             END IF 
             #210201-00028 --- modify end ---
          ELSE 
             INITIALIZE g_errparam TO NULL
             LET g_errparam.code = "azz-00001"
             LET g_errparam.extend = ""
             LET g_errparam.popup = FALSE
             CALL cl_err()

             RETURN FALSE
          END IF 
       END IF  
   ELSE #程式編號為7碼
#160524-00047 #1 start    
#      #16/02/16 start 加入行業主機環境判規則
#      --LET ls_environment = FGL_GETENV("DGENV")
#      #(標準環境，DGENV= s ) 
#      --IF ls_environment IS NOT NULL AND ls_environment = "s" THEN
#         --LET ls_environment = FGL_GETENV("TOPIND") #行業環境變數
#         --IF ls_environment IS NULL OR ls_environment = "sd" THEN  
#         --ELSE
#            --INITIALIZE g_errparam TO NULL
#            --LET g_errparam.code = "azz-00378"
#            --LET g_errparam.extend = ""
#            --LET g_errparam.replace[1] = g_gzzz_m.gzzz002
#            --LET g_errparam.replace[2] = FGL_GETENV("TOPIND")
#            --LET g_errparam.popup = TRUE
#            --CALL cl_err() 
#            --RETURN FALSE
#         --END IF  
#      --END IF
#160524-00047 #1 end
   END IF 
   
   #檢核模組名稱
   LET ls_module =  ls_prog.subString(1,3)
   IF NOT s_azzi900_chk_gzzj(UPSHIFT(ls_module)) THEN
      LET li_chk = FALSE 
      IF ls_prog.subString(1,1) = 'b' THEN 
         LET ls_module =  'a',ls_prog.subString(2,3)
         LET li_chk = s_azzi900_chk_gzzj(UPSHIFT(ls_module))  
       
      END IF 
      IF NOT li_chk THEN 
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = "azz-00004"
         LET g_errparam.extend = ""
         LET g_errparam.popup = FALSE
         CALL cl_err()

          RETURN FALSE 
      END IF 
   END IF
   #160419-00008 #1 start
   IF ls_prog.subString(1,1) MATCHES "[bd]" THEN 
      IF NOT cl_chk_industry(ls_prog.subString(2,3)) THEN
         LET g_gzzz_m.gzzz010 = ls_prog.subString(2,3)
      END IF
   END IF
   #160419-00008 #1 end 
   
   IF cl_null(g_gzzz_m.gzzz005) THEN 
      LET g_gzzz_m.gzzz005 = UPSHIFT(ls_module)
   END IF 
   #LET g_gzzz_m.gzzz005 = UPSHIFT(ls_module)
   IF cl_chk_module(UPSHIFT(ls_module)) THEN
      INITIALIZE g_errparam TO NULL
         LET g_errparam.code = "azz-00004"
         LET g_errparam.extend = ""
         LET g_errparam.popup = FALSE
         CALL cl_err()

      RETURN FALSE 
   END IF 
   LET g_gzzz_m.gzzz005 = UPSHIFT(ls_module)
   #181011-00002#1--start--
   IF g_gzzz_m.gzzz002 = "azzi310" THEN 
      LET g_gzzz_m.gzzz005 = "AZZ" 
      CALL cl_set_comp_entry("gzzz005",FALSE)
   ELSE
      CALL cl_set_comp_entry("gzzz005",TRUE)   
   END IF
   #181011-00002#1--end--   

   #檢核程式類別
   LET ls_progtype = ls_prog.subString(4,4)
   IF cl_chk_progtype(UPSHIFT(ls_progtype)) THEN
      INITIALIZE g_errparam TO NULL
          LET g_errparam.code = "azz-00219"
          LET g_errparam.extend = ""
          LET g_errparam.popup = FALSE
          CALL cl_err()

      RETURN FALSE 
   END IF 
   LET ls_progtype =  ls_progtype.toLowerCase()
   #當是程式類別是吃t類 要把 gzzz006(預設單據性質) 設定成require
   IF ls_progtype = 't' THEN 
      CALL cl_set_comp_required('gzzz006',TRUE)
   END IF
#170313-00024 start  
#   #檢核程式編號後3碼流水號
#   LET ls_serial_num = ls_prog.subString(5,7)  
#   IF NOT ls_serial_num MATCHES '[0-9][0-9][0-9]' THEN
#      INITIALIZE g_errparam TO NULL
#          LET g_errparam.code = "azz-00001"
#          LET g_errparam.extend = ""
#          LET g_errparam.popup = FALSE
#          CALL cl_err()
#
#      RETURN FALSE 
#   END IF 
#170313-00024 end 
   LET g_gzzz_m.gzzz002 = ls_prog.toLowerCase()    #程式編號   

   #檢核程式編號
   IF NOT s_azzi900_chk_gzza001(g_gzzz_m.gzzz002) THEN 
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = "azz-00044"
      LET g_errparam.extend = ""
      LET g_errparam.popup = TRUE 
      CALL cl_err()

      RETURN FALSE 
   END IF 
   RETURN TRUE
END FUNCTION
#+組應用參數組編號下拉式選單
PRIVATE FUNCTION azzi910_combox_gzzz003()
 DEFINE ls_sql STRING
   DEFINE lc_gzzk002 LIKE gzzk_t.gzzk002
   DEFINE lc_gzzk003 LIKE gzzk_t.gzzk003
   DEFINE ls_gzzk002 STRING 
   DEFINE ls_values  STRING 
   DEFINE ls_items   STRING 
   DEFINE li_cnt LIKE type_t.num5 
   DEFINE lc_gzzd005 LIKE gzzd_t.gzzd005 

   SELECT gzzd005 INTO lc_gzzd005 FROM gzzd_t
    WHERE gzzd001 = 'azzi910'
     AND gzzd002 = g_dlang
     AND gzzd003 = 'cbo_param.0'
     AND gzzd004 = 's'
   
   #T100 一開始先給 0 不管有沒有值 
   LET ls_values = ls_values, "0", ',' #值
   LET ls_items = ls_items, "0", ':', lc_gzzd005 CLIPPED, ',' #items 
   
   LET ls_sql = "SELECT gzzk002,gzzk003 FROM gzzk_t ", 
                    "WHERE gzzk001= ? "
   PREPARE azzi910_combox_pre FROM ls_sql
   DECLARE azzi910_combox_cs CURSOR FOR azzi910_combox_pre
   OPEN azzi910_combox_cs USING  g_gzzz_m.gzzz002
   #T6
   FOREACH azzi910_combox_cs INTO lc_gzzk002,lc_gzzk003
      LET ls_gzzk002 = lc_gzzk002 #項目
      LET ls_values = ls_values, ls_gzzk002, ',' #值
      LET ls_items = ls_items, ls_gzzk002, ':', lc_gzzk003 CLIPPED, ',' #items
   END FOREACH

   LET ls_values = ls_values.subString(1, ls_values.getLength() - 1)
   LET ls_items = ls_items.subString(1, ls_items.getLength() - 1)

   CALL cl_set_combo_items("gzzz003", ls_values, ls_items)
   FREE azzi910_combox_pre
   CLOSE azzi910_combox_cs
END FUNCTION
################################################################################
# Descriptions...: 改變gzzz004
# Memo...........:
# Usage..........: CALL azzi910_change_gzzz004()
#                  RETURNING 
# Input parameter: 
# Return code....: 
# Date & Author..: 2014/12/27 By <人员>
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi910_change_gzzz004()
   DEFINE lc_gzzz004 LIKE gzzz_t.gzzz004

   SELECT gzzz004 INTO lc_gzzz004 FROM gzzz_t 
    WHERE gzzz002 = g_gzzz_m.gzzz002 
     AND gzzz003 = g_gzzz_m.gzzz003
   LET g_gzzz_m.gzzz004 = lc_gzzz004 
END FUNCTION

################################################################################
# Descriptions...: 重產42s
# Memo...........:
# Usage..........: CALL azzi910_regen_42s()
# Input parameter: 
# Return code....: 
# Date & Author..: 2014/12/27 By <人员>
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi910_regen_42s()
   DEFINE ld_lng_type   DYNAMIC ARRAY OF RECORD
      gzzy001 LIKE gzzy_t.gzzy001
             END RECORD 
   DEFINE la_param      RECORD
             prog       STRING,
             actionid   STRING,
             param      DYNAMIC ARRAY OF STRING
             END RECORD
   DEFINE li_cnt        LIKE type_t.num5
   DEFINE ls_js         STRING
   DEFINE ls_sql        STRING 
   DEFINE li_count      LIKE type_t.num5

   IF cl_ask_confirm("azz-00099") THEN
      LET ld_lng_type = s_azzi070_get_gzzy()
      CALL cl_progress_bar(ld_lng_type.getLength())
      FOR li_cnt = 1 TO  ld_lng_type.getLength() 
          CALL cl_progress_ing("Building:"||ld_lng_type[li_cnt].gzzy001 || " str、42s")
          LET la_param.prog = "azzp191"
          LET la_param.param[1] = g_gzzz_m.gzzz001
          LET la_param.param[2] = ld_lng_type[li_cnt].gzzy001
          LET ls_js = util.JSON.stringify(la_param)
          CALL cl_cmdrun_wait(ls_js)
      END FOR  
   END IF
END FUNCTION

################################################################################
# Descriptions...: 批次更新職能角色權限
# Memo...........:
# Usage..........: CALL azzi910_upd_auth_all()
#                  RETURNING 回传参数
# Input parameter: 
# Return code....: 
# Date & Author..: 2015/03/16 By <人员>
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi910_upd_auth_all()
   DEFINE ls_auth  STRING
   DEFINE l_token  base.StringTokenizer
   DEFINE ls_token STRING
   DEFINE li_cnt   LIKE type_t.num5

   LET ls_auth = g_qryparam.return1

   LET l_token = base.StringTokenizer.create(ls_auth, "|")
   LET li_cnt = l_token.countTokens()
   IF li_cnt <> 0  THEN
      CALL cl_progress_bar(li_cnt)
      WHILE l_token.hasMoreTokens()
         LET ls_token = l_token.nextToken()
         CALL cl_progress_ing("r.r azzp185 " || ls_token || " " || g_gzzz_m.gzzz001)
         RUN "r.r azzp185 " || ls_token || " " || g_gzzz_m.gzzz001
      END WHILE

      INITIALIZE g_errparam TO NULL
      LET g_errparam.code   = "azz-00278" #本支程式%1，加入到這職能群組%2
      LET g_errparam.popup  = TRUE
      LET g_errparam.replace[1] = g_gzzz_m.gzzz001
      LET g_errparam.replace[2] = ls_auth
      CALL cl_err()
   END IF
END FUNCTION

################################################################################
# Descriptions...: 給gzzz005 歸屬模組預設值
# Memo...........:
# Usage..........: CALL azzi910_chk_gzzz001()
#                  RETURNING 
# Input parameter: 
# Return code....: 
# Date & Author..: 2015/03/23 By <人员>
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi910_chk_gzzz001()
   DEFINE li_cnt LIKE type_t.num5
   DEFINE lc_gzzj001 LIKE gzzj_t.gzzj001
   IF cl_null(g_gzzz_m.gzzz005) THEN
      LET lc_gzzj001 = UPSHIFT(g_gzzz_m.gzzz001[1,3]) 
      
      SELECT COUNT(*) INTO li_cnt FROM gzzj_t 
       WHERE gzzj001 = lc_gzzj001 
      IF li_cnt > 0 THEN 
         LET g_gzzz_m.gzzz005 = lc_gzzj001 
      END IF  
   END IF 

   IF azzi910_cnt_gzza001() THEN 
      LET g_gzzz_m.gzzz002 = g_gzzz_m.gzzz001
   END IF  
END FUNCTION

################################################################################
# Descriptions...: count gzza001
# Memo...........:
# Usage..........: CALL azzi910_cnt_gzza001()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
# Return code....: 回传参数变量1   回传参数变量说明1
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi910_cnt_gzza001()
   DEFINE li_cnt LIKE type_t.num5
   #輸入後檢查，如果 gzzz001存在於 gzza001中，則幫忙把 gzzz002 填入 (值等同於gzzz001)
   SELECT COUNT(*) INTO li_cnt FROM gzza_t
    WHERE gzza001 = g_gzzz_m.gzzz001
   IF li_cnt > 0 THEN 
      RETURN TRUE 
   END IF 
   RETURN FALSE 
END FUNCTION

 
{</section>}
 
