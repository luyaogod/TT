#該程式未解開Section, 採用最新樣板產出!
#該程式非freestyle程式!
{<section id="azzi600.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0011(2022-09-30 10:55:14), PR版次:0011(2022-09-30 11:03:04)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 001010
#+ Filename...: azzi600
#+ Description: 系統分類碼維護作業(SCC)
#+ Creator....: 00845(2013-06-01 00:00:00)
#+ Modifier...: 16584 -SD/PR- 16584
 
{</section>}
 
{<section id="azzi600.global" type="s" >}
#應用 t01 樣板自動產生(Version:123)
#add-point:填寫註解說明 name="global.memo" 
#160516-00008#1  2016/05/16 by jrg542 調整系統分類碼是否有落在模組標定的範圍區間內判斷方法
#160615-00035#1  2016/06/15 by jrg542 把狀態碼資料同步功能拿掉及調整系統分類碼azzi600_gzca004_def_gzca001()
#171011-00013#1  2017/11/10 by 10042  FUNCTION azzi600_scc_use_chk()判斷若沒有grep到任何使用中程式,也要增加顯示"無任何程式使用"訊息
#171025-00007#1  2017/11/20 by 10042  gzcbl006顯隱那段mark掉，讓應用說明全部都能顯示
#190401-00028#1  2019/04/01 by 05423  行业别命名规则调整:按照gzcl_t设定的范围进行带值、检核
#200406-00010#27 2022/09/30 by 16584  隱藏助記碼欄位
#end add-point
#add-point:填寫註解說明(客製用) name="global.memo_customerization"

#end add-point
#(ver:86) ---start---
#add-point:填寫註解說明(行業用) name="global.memo_industry"

#end add-point
#(ver:86) --- end ---
 
IMPORT os
IMPORT util
IMPORT FGL lib_cl_dlg
IMPORT JAVA com.fourjs.fgl.lang.FglRecord   #(ver:87) add
#add-point:增加匯入項目 name="global.import" 

#end add-point 
 
SCHEMA ds 
 
GLOBALS "../../cfg/top_global.inc"
#(ver:87) ---add start---
GLOBALS
#單身匯excel POI變數
TYPE rec_arr_type           ARRAY [] OF com.fourjs.fgl.lang.FglRecord
DEFINE g_export_tag         DYNAMIC ARRAY OF rec_arr_type                 #畫面欄位數
DEFINE g_export_tabname     DYNAMIC ARRAY OF STRING                       #畫面名稱
END GLOBALS
#(ver:87) --- add end ---
 
#add-point:增加匯入變數檔 name="global.inc"

#end add-point
 
#單頭 type 宣告
PRIVATE type type_g_gzca_m        RECORD
       gzca004 LIKE gzca_t.gzca004, 
   gzca001 LIKE gzca_t.gzca001, 
   gzcal003 LIKE gzcal_t.gzcal003, 
   gzcal004 LIKE gzcal_t.gzcal004, 
   gzca002 LIKE gzca_t.gzca002, 
   gzca003 LIKE gzca_t.gzca003, 
   gzcastus LIKE gzca_t.gzcastus, 
   gzcaownid LIKE gzca_t.gzcaownid, 
   gzcaownid_desc LIKE ooag_t.ooag011, 
   gzcaowndp LIKE gzca_t.gzcaowndp, 
   gzcaowndp_desc LIKE ooefl_t.ooefl003, 
   gzcacrtid LIKE gzca_t.gzcacrtid, 
   gzcacrtid_desc LIKE ooag_t.ooag011, 
   gzcacrtdp LIKE gzca_t.gzcacrtdp, 
   gzcacrtdp_desc LIKE ooefl_t.ooefl003, 
   gzcacrtdt LIKE gzca_t.gzcacrtdt, 
   gzcamodid LIKE gzca_t.gzcamodid, 
   gzcamodid_desc LIKE ooag_t.ooag011, 
   gzcamoddt LIKE gzca_t.gzcamoddt
       END RECORD
 
#單身 type 宣告
PRIVATE TYPE type_g_gzcb_d        RECORD
       gzcb002 LIKE gzcb_t.gzcb002, 
   gzcbl004 LIKE gzcbl_t.gzcbl004, 
   gzcbl005 LIKE gzcbl_t.gzcbl005, 
   gzcbl006 LIKE gzcbl_t.gzcbl006, 
   gzcb013 LIKE gzcb_t.gzcb013, 
   gzcb012 LIKE gzcb_t.gzcb012, 
   gzcb015 LIKE gzcb_t.gzcb015, 
   gzcb003 LIKE gzcb_t.gzcb003, 
   gzcb004 LIKE gzcb_t.gzcb004, 
   gzcb005 LIKE gzcb_t.gzcb005, 
   gzcb006 LIKE gzcb_t.gzcb006, 
   gzcb007 LIKE gzcb_t.gzcb007, 
   gzcb008 LIKE gzcb_t.gzcb008, 
   gzcb009 LIKE gzcb_t.gzcb009, 
   gzcb010 LIKE gzcb_t.gzcb010, 
   gzcb011 LIKE gzcb_t.gzcb011, 
   gzcb014 LIKE gzcb_t.gzcb014
       END RECORD
 
 
PRIVATE TYPE type_browser RECORD
         b_statepic     LIKE type_t.chr50,
            b_gzca001 LIKE gzca_t.gzca001,
   b_gzca001_desc LIKE type_t.chr200,
      b_gzca002 LIKE gzca_t.gzca002
       END RECORD
       
#add-point:自定義模組變數(Module Variable) (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="global.variable"
DEFINE g_dgenv               LIKE type_t.chr1              #客製標示:s-標準, c-客製
DEFINE g_topind              LIKE type_t.chr20             #行业别代号:sd-标准 ph-医药 fb-烘焙... #190401-00028#1 add
#end add-point
       
#模組變數(Module Variables)
DEFINE g_gzca_m          type_g_gzca_m
DEFINE g_gzca_m_t        type_g_gzca_m
DEFINE g_gzca_m_o        type_g_gzca_m
DEFINE g_gzca_m_mask_o   type_g_gzca_m #轉換遮罩前資料
DEFINE g_gzca_m_mask_n   type_g_gzca_m #轉換遮罩後資料
 
   DEFINE g_gzca001_t LIKE gzca_t.gzca001
 
 
DEFINE g_gzcb_d          DYNAMIC ARRAY OF type_g_gzcb_d
DEFINE g_gzcb_d_t        type_g_gzcb_d
DEFINE g_gzcb_d_o        type_g_gzcb_d
DEFINE g_gzcb_d_pas      DYNAMIC ARRAY OF type_g_gzcb_d
DEFINE g_gzcb_d_mask_o   DYNAMIC ARRAY OF type_g_gzcb_d #轉換遮罩前資料
DEFINE g_gzcb_d_mask_n   DYNAMIC ARRAY OF type_g_gzcb_d #轉換遮罩後資料
 
 
DEFINE g_browser         DYNAMIC ARRAY OF type_browser
DEFINE g_browser_f       DYNAMIC ARRAY OF type_browser
 
DEFINE g_master_multi_table_t    RECORD
      gzcal001 LIKE gzcal_t.gzcal001,
      gzcal003 LIKE gzcal_t.gzcal003,
      gzcal004 LIKE gzcal_t.gzcal004
      END RECORD
DEFINE g_detail_multi_table_t    RECORD
      gzcbl001 LIKE gzcbl_t.gzcbl001,
      gzcbl002 LIKE gzcbl_t.gzcbl002,
      gzcbl003 LIKE gzcbl_t.gzcbl003,
      gzcbl004 LIKE gzcbl_t.gzcbl004,
      gzcbl005 LIKE gzcbl_t.gzcbl005,
      gzcbl006 LIKE gzcbl_t.gzcbl006
      END RECORD
 
DEFINE g_wc                  STRING
DEFINE g_wc_t                STRING
DEFINE g_wc2                 STRING                          #單身CONSTRUCT結果
DEFINE g_wc2_table1          STRING
 
 
DEFINE g_wc2_extend          STRING
DEFINE g_wc_filter           STRING
DEFINE g_wc_filter_t         STRING
 
DEFINE g_sql                 STRING
DEFINE g_forupd_sql          STRING
DEFINE g_cnt                 LIKE type_t.num10
DEFINE g_current_idx         LIKE type_t.num10     
DEFINE g_jump                LIKE type_t.num10        
DEFINE g_no_ask              LIKE type_t.num5        
DEFINE g_rec_b               LIKE type_t.num10           
DEFINE l_ac                  LIKE type_t.num10    
DEFINE g_curr_diag           ui.Dialog                         #Current Dialog
                                                               
DEFINE g_pagestart           LIKE type_t.num10                 
DEFINE gwin_curr             ui.Window                         #Current Window
DEFINE gfrm_curr             ui.Form                           #Current Form
DEFINE g_page_action         STRING                            #page action
DEFINE g_header_hidden       LIKE type_t.num5                  #隱藏單頭
DEFINE g_worksheet_hidden    LIKE type_t.num5                  #隱藏工作Panel
DEFINE g_page                STRING                            #第幾頁
DEFINE g_state               STRING       
DEFINE g_header_cnt          LIKE type_t.num10
DEFINE g_detail_cnt          LIKE type_t.num10                  #單身總筆數
DEFINE g_detail_idx          LIKE type_t.num10                  #單身目前所在筆數
DEFINE g_detail_idx_tmp      LIKE type_t.num10                  #單身目前所在筆數
DEFINE g_detail_idx2         LIKE type_t.num10                  #單身2目前所在筆數
DEFINE g_detail_idx_list     DYNAMIC ARRAY OF LIKE type_t.num10 #單身2目前所在筆數
DEFINE g_browser_cnt         LIKE type_t.num10                  #Browser總筆數
DEFINE g_browser_idx         LIKE type_t.num10                  #Browser目前所在筆數
DEFINE g_temp_idx            LIKE type_t.num10                  #Browser目前所在筆數(暫存用)
DEFINE g_order               STRING                             #查詢排序欄位
                                                        
DEFINE g_current_row         LIKE type_t.num10                  #Browser所在筆數
DEFINE g_current_sw          BOOLEAN                            #Browser所在筆數用開關
DEFINE g_current_page        LIKE type_t.num10                  #目前所在頁數
DEFINE g_insert              LIKE type_t.chr5                   #是否導到其他page
 
DEFINE g_ref_fields          DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_ref_vars            DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_rtn_fields          DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE gs_keys               DYNAMIC ARRAY OF VARCHAR(500) #同步資料用陣列
DEFINE gs_keys_bak           DYNAMIC ARRAY OF VARCHAR(500) #同步資料用陣列
DEFINE g_bfill               LIKE type_t.chr5              #是否刷新單身
DEFINE g_error_show          LIKE type_t.num5              #是否顯示筆數提示訊息
DEFINE g_master_insert       BOOLEAN                       #確認單頭資料是否寫入
 
DEFINE g_wc_frozen           STRING                        #凍結欄位使用
DEFINE g_chk                 BOOLEAN                       #助記碼判斷用
DEFINE g_aw                  STRING                        #確定當下點擊的單身
DEFINE g_default             BOOLEAN                       #是否有外部參數查詢
DEFINE g_log1                STRING                        #log用
DEFINE g_log2                STRING                        #log用
DEFINE g_loc                 LIKE type_t.chr5              #判斷游標所在位置
DEFINE g_add_browse          STRING                        #新增填充用WC
DEFINE g_update              BOOLEAN                       #確定單頭/身是否異動過
DEFINE g_idx_group           om.SaxAttributes              #頁籤群組
DEFINE g_master_commit       LIKE type_t.chr1              #確認單頭是否修改過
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
 
{<section id="azzi600.main" type="s" >}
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
   LET g_forupd_sql = " SELECT gzca004,gzca001,'','',gzca002,gzca003,gzcastus,gzcaownid,'',gzcaowndp,'',gzcacrtid,'',gzcacrtdp,'',gzcacrtdt,gzcamodid,'',gzcamoddt", 
                      " FROM gzca_t",
                      " WHERE gzca001=? FOR UPDATE"
   #add-point:SQL_define name="main.after_define_sql"
   
   #end add-point
   LET g_forupd_sql = cl_sql_forupd(g_forupd_sql)                #轉換不同資料庫語法
   LET g_forupd_sql = cl_sql_add_mask(g_forupd_sql)              #遮蔽特定資料
   DECLARE azzi600_cl CURSOR FROM g_forupd_sql                 # LOCK CURSOR
   CALL azzi600_chk_data_exist(g_forupd_sql)   #190806-00019
 
   LET g_sql = " SELECT DISTINCT t0.gzca004,t0.gzca001,t0.gzca002,t0.gzca003,t0.gzcastus,t0.gzcaownid,t0.gzcaowndp,t0.gzcacrtid,t0.gzcacrtdp,t0.gzcacrtdt,t0.gzcamodid,t0.gzcamoddt,t1.ooag011 ,t2.ooefl003 ,t3.ooag011 ,t4.ooefl003 ,t5.ooag011",
               " FROM gzca_t t0",
                              " LEFT JOIN ooag_t t1 ON t1.ooagent="||g_enterprise||" AND t1.ooag001=t0.gzcaownid  ",
               " LEFT JOIN ooefl_t t2 ON t2.ooeflent="||g_enterprise||" AND t2.ooefl001=t0.gzcaowndp AND t2.ooefl002='"||g_dlang||"' ",
               " LEFT JOIN ooag_t t3 ON t3.ooagent="||g_enterprise||" AND t3.ooag001=t0.gzcacrtid  ",
               " LEFT JOIN ooefl_t t4 ON t4.ooeflent="||g_enterprise||" AND t4.ooefl001=t0.gzcacrtdp AND t4.ooefl002='"||g_dlang||"' ",
               " LEFT JOIN ooag_t t5 ON t5.ooagent="||g_enterprise||" AND t5.ooag001=t0.gzcamodid  ",
 
               " WHERE  t0.gzca001 = ?"
   LET g_sql = cl_sql_add_mask(g_sql)              #遮蔽特定資料
   #add-point:SQL_define name="main.after_refresh_sql"
   
   #end add-point
   PREPARE azzi600_master_referesh FROM g_sql
 
    
 
 
   #190108-00038 ---start---
   
   #190108-00038 --- end ---
  
   IF g_bgjob = "Y" THEN
      #add-point:Service Call name="main.servicecall"
      
      #end add-point
   ELSE
      #畫面開啟 (identifier)
      #190108-00038 ---modify start---
      OPEN WINDOW w_azzi600 WITH FORM cl_ap_formpath('azz',g_code)
      #190108-00038 --- modify end ---   
 
      #瀏覽頁簽資料初始化
      CALL cl_ui_init()
   
      #程式初始化
      CALL azzi600_init()   
 
      #進入選單 Menu (="N")
      CALL azzi600_ui_dialog() 
      
      #add-point:畫面關閉前 name="main.before_close"
      
      #end add-point
 
      #畫面關閉
      CLOSE WINDOW w_azzi600
      
   END IF 
   
   CLOSE azzi600_cl
   
   
 
   #add-point:作業離開前 name="main.exit"
   
   #end add-point
 
   #離開作業
   CALL cl_ap_exitprogram("0")
END MAIN
 
 
 
 
{</section>}
 
{<section id="azzi600.init" type="s" >}
#+ 瀏覽頁簽資料初始化
PRIVATE FUNCTION azzi600_init() RETURNS ()   #200213-00032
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
   #add-point:init段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="init.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="init.pre_function"
   
   #end add-point
   
   LET g_bfill       = "Y"
   LET g_detail_idx  = 1 #第一層單身指標
   LET g_detail_idx2 = 1 #第二層單身指標
   
   #各個page指標
   LET g_detail_idx_list[1] = 1 
 
   LET g_error_show  = 1
   LET l_ac = 1 #單身指標
   LET g_err_rec = "N"   #161130-00056
      CALL cl_set_combo_scc_part('gzcastus','17','N,Y')
 
      CALL cl_set_combo_scc('gzca004','4') 
   CALL cl_set_combo_scc('gzcb015','200') 
 
   LET gwin_curr = ui.Window.getCurrent()  #取得現行畫面
   LET gfrm_curr = gwin_curr.getForm()     #取出物件化後的畫面物件
   LET g_wc2_extend = " 1=1" #清空查詢方案條件 #190730-00003#4 add
   
   #page群組
   LET g_idx_group = om.SaxAttributes.create()
   CALL g_idx_group.addAttribute("'1',","1")
 
 
   #190108-00038 ---start---
   CALL gfrm_curr.setElementHidden('ui_change',1)   #隱藏畫面切換action
   #190108-00038 --- end ---
 
   #add-point:畫面資料初始化 name="init.init"
   IF cl_null(g_dgenv) THEN
      LET g_dgenv = FGL_GETENV("DGENV")     #"s":標準; "c":客製
   END IF
   #190401-00028#1 add-S
   IF cl_null(g_topind) THEN
      LET g_topind = FGL_GETENV("TOPIND")
   END IF
   #190401-00028#1 add-E
   #end add-point
   
   #第一次進入init段時才跑default_search()，以避免後續作畫面轉換時因為重複執行init()段而導致g_wc條件值被異動
   IF cl_null(gs_first_time) OR gs_first_time <> "N" THEN   #190108-00038
      #初始化搜尋條件
      CALL azzi600_default_search()
   END IF   #190108-00038
    
END FUNCTION
 
{</section>}
 
{<section id="azzi600.chk_data_exist" type="s" >}
#+ 異動前先確認該筆資料是否存在
PRIVATE FUNCTION azzi600_chk_data_exist(ps_sql) RETURNS ()   #200213-00032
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
   PREPARE azzi600_chk_data_exist_pre FROM ls_sql
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = 'PREPARE azzi600_chk_data_exist_pre ERROR'
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CALL cl_err()
   END IF
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.ui_dialog" type="s" >}
#+ 功能選單
PRIVATE FUNCTION azzi600_ui_dialog() RETURNS ()   #200213-00032
   #add-point:ui_dialog段define(客製用) name="ui_dialog.define_customerization"
   
   #end add-point
   DEFINE li_idx     LIKE type_t.num10
   DEFINE ls_wc      STRING
   DEFINE lb_first   BOOLEAN
   DEFINE la_wc      DYNAMIC ARRAY OF RECORD
          tableid    STRING,
          wc         STRING
          END RECORD
   DEFINE la_param   RECORD
          prog       STRING,
          actionid   STRING,
          background LIKE type_t.chr1,
          param      DYNAMIC ARRAY OF STRING
          END RECORD
   DEFINE ls_js      STRING
   DEFINE la_output  DYNAMIC ARRAY OF STRING   #報表元件鬆耦合使用
   DEFINE  l_cmd_token           base.StringTokenizer   #報表作業cmdrun使用 
   DEFINE  l_cmd_next            STRING                 #報表作業cmdrun使用
   DEFINE  l_cmd_cnt             LIKE type_t.num5       #報表作業cmdrun使用
   DEFINE  l_cmd_prog_arg        STRING                 #報表作業cmdrun使用
   DEFINE  l_cmd_arg             STRING                 #報表作業cmdrun使用
   #(ver:87) ---add start---
   DEFINE l_arr_len       INTEGER
   DEFINE l_arr_cnt       INTEGER
   DEFINE lb_get_type     LIKE type_t.chr20
   #(ver:87) --- add end ---
   #add-point:ui_dialog段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_dialog.define"
   DEFINE l_success   LIKE type_t.num5
   #end add-point
   
   #add-point:Function前置處理  name="ui_dialog.pre_function"
   
   #end add-point
   
   CALL cl_set_act_visible("accept,cancel", FALSE)
 
   #因應查詢方案進行處理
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
            CALL azzi600_insert()
            #add-point:ON ACTION insert name="menu.default.insert"
            
            #END add-point
         END IF
 
      #add-point:action default自訂 name="ui_dialog.action_default"
      
      #end add-point
      OTHERWISE
   END CASE
 
 
 
   
   LET lb_first = TRUE
   
   #add-point:ui_dialog段before dialog  name="ui_dialog.before_dialog"
   
   #end add-point
   
   WHILE TRUE 
   
      IF g_action_choice = "logistics" THEN
         #清除畫面及相關資料
         CLEAR FORM
         CALL g_browser.clear()       
         INITIALIZE g_gzca_m.* TO NULL
         CALL g_gzcb_d.clear()
 
         LET g_wc  = ' 1=2'
         LET g_wc2 = ' 1=1'
         LET g_action_choice = ""
         CALL azzi600_init()
      END IF
   
      #190108-00038 ---start---
      
      #190108-00038 --- end ---
 
      CALL lib_cl_dlg.cl_dlg_before_display()
            
      DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
 
         #左側瀏覽頁簽
         DISPLAY ARRAY g_browser TO s_browse.* ATTRIBUTES(COUNT=g_header_cnt)
            BEFORE ROW
               #回歸舊筆數位置 (回到當時異動的筆數)
               LET g_current_idx = DIALOG.getCurrentRow("s_browse")
               IF g_current_row > 1 AND g_current_idx = 1 AND g_current_sw = FALSE THEN
                  CALL DIALOG.setCurrentRow("s_browse",g_current_row)
                  LET g_current_idx = g_current_row
               END IF
               LET g_current_row = g_current_idx #目前指標
               LET g_current_sw = TRUE
         
               IF g_current_idx > g_browser.getLength() THEN
                  LET g_current_idx = g_browser.getLength()
               END IF 
               
               CALL azzi600_fetch('') # reload data
               LET l_ac = 1
               CALL azzi600_ui_detailshow() #Setting the current row 
         
               CALL azzi600_idx_chk()
               #NEXT FIELD gzcb002
         
               ON ACTION qbefield_user   #欄位隱藏設定 
                  LET g_action_choice="qbefield_user"
                  CALL cl_ui_qbefield_user()
         END DISPLAY
    
         DISPLAY ARRAY g_gzcb_d TO s_detail1.* ATTRIBUTES(COUNT=g_rec_b) #page1  
    
            BEFORE ROW
               #顯示單身筆數
               CALL azzi600_idx_chk()
               #確定當下選擇的筆數
               LET l_ac = DIALOG.getCurrentRow("s_detail1")
               LET g_detail_idx = l_ac
               LET g_detail_idx_list[1] = l_ac
               CALL g_idx_group.addAttribute("'1',",l_ac)
               
               #add-point:page1, before row動作 name="ui_dialog.page1.before_row"
               
               #end add-point
               
            BEFORE DISPLAY
               #如果一直都在單身1則控制筆數位置
               IF g_loc = 'm' THEN
                  CALL FGL_SET_ARR_CURR(g_idx_group.getValue("'1',"))
               END IF
               LET g_loc = 'm'
               LET l_ac = DIALOG.getCurrentRow("s_detail1")
               LET g_current_page = 1
               #顯示單身筆數
               CALL azzi600_idx_chk()
               #add-point:page1自定義行為 name="ui_dialog.page1.before_display"
               
               #end add-point
               
            #自訂ACTION(detail_show,page_1)
            
               
            #add-point:page1自定義行為 name="ui_dialog.page1.action"
            
            #end add-point
               
         END DISPLAY
        
 
         
 
         
         #add-point:ui_dialog段自定義display array name="ui_dialog.more_displayarray"
         
         #end add-point
         
         SUBDIALOG lib_cl_dlg.cl_dlg_qryplan
         SUBDIALOG lib_cl_dlg.cl_dlg_relateapps
      
         BEFORE DIALOG
            CALL cl_ap_code_set_action() #171110-00013#1 
            #先填充browser資料
            #190108-00038 ---modify start---
         #  CALL azzi600_browser_fill("")   #190114-00003 mark
         #  IF g_action_choice <> "ui_change" THEN   #190114-00003
            IF g_action_choice = "ui_change" THEN
               DISPLAY g_browser_idx TO FORMONLY.b_index   #當下筆數
               DISPLAY g_browser_cnt TO FORMONLY.b_count   #總筆數
               DISPLAY g_browser_idx TO FORMONLY.h_index   #當下筆數
               DISPLAY g_browser_cnt TO FORMONLY.h_count   #總筆數
               DISPLAY g_detail_idx  TO FORMONLY.idx       #單身當下筆數
               DISPLAY g_detail_cnt  TO FORMONLY.cnt       #單身總筆數
            ELSE
               CALL azzi600_browser_fill("")
            END IF
            #190108-00038 --- modify end ---
            CALL cl_notice()
            CALL cl_navigator_setting(g_current_idx, g_detail_cnt)
            LET g_curr_diag = ui.DIALOG.getCurrent()
            LET g_current_sw = FALSE
            #回歸舊筆數位置 (回到當時異動的筆數)
            LET g_current_idx = DIALOG.getCurrentRow("s_browse")
            IF g_current_row > 1 AND g_current_idx = 1 AND g_current_sw = FALSE THEN
               CALL DIALOG.setCurrentRow("s_browse",g_current_row)
               LET g_current_idx = g_current_row
            END IF
            
            #確保g_current_idx位於正常區間內
            #小於,等於0則指到第1筆
            IF g_current_idx <= 0 THEN
               LET g_current_idx = 1
            END IF
            #超過最大筆數則指到最後1筆
            IF g_current_idx > g_browser.getLength() THEN
               LEt g_current_idx = g_browser.getLength()
            END IF 
            
            LET g_current_sw = TRUE
            LET g_current_row = g_current_idx #目前指標
            
            #有資料才進行fetch
            IF g_current_idx <> 0 THEN
               CALL azzi600_fetch('') # reload data
            END IF
            #LET g_detail_idx = 1
            CALL azzi600_ui_detailshow() #Setting the current row 
            
            #筆數顯示
            LET g_current_page = 1
            CALL azzi600_idx_chk()
            CALL cl_ap_performance_cal()
            #add-point:ui_dialog段before_dialog2 name="ui_dialog.before_dialog2"
            
            #end add-point
 
         #add-point:ui_dialog段more_action name="ui_dialog.more_action"
         
         #end add-point
 
         #狀態碼切換
         ON ACTION statechange
            LET g_action_choice = "statechange"
            CALL azzi600_statechange()
            #根據資料狀態切換action狀態
            CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce", TRUE)
            CALL azzi600_set_act_visible()   
            CALL azzi600_set_act_no_visible()
            IF NOT (g_gzca_m.gzca001 IS NULL
 
              ) THEN
               #組合條件
               LET g_add_browse = " ",
                                  " gzca001 = '", g_gzca_m.gzca001, "' "
 
               #填到對應位置
               CALL azzi600_browser_fill("")
            END IF
         
          
         #查詢方案選擇 
         ON ACTION queryplansel
            LET g_action_choice = "queryplan" #ver:81
            CALL cl_dlg_qryplan_select() RETURNING ls_wc
            #不是空條件才寫入g_wc跟重新找資料
            IF NOT cl_null(ls_wc) THEN
               CALL util.JSON.parse(ls_wc, la_wc)
               INITIALIZE g_wc, g_wc2,g_wc2_table1,g_wc2_extend TO NULL
               LET g_wc2_extend = " 1=1" #190730-00003#4 add
 
               FOR li_idx = 1 TO la_wc.getLength()
                  CASE
                     WHEN la_wc[li_idx].tableid = "gzca_t" 
                        LET g_wc = la_wc[li_idx].wc
                     WHEN la_wc[li_idx].tableid = "gzcb_t" 
                        LET g_wc2_table1 = la_wc[li_idx].wc
 
                     WHEN la_wc[li_idx].tableid = "EXTENDWC"
                        LET g_wc2_extend = la_wc[li_idx].wc
                  END CASE
               END FOR
               IF NOT cl_null(g_wc) OR NOT cl_null(g_wc2_table1) 
 
                  OR NOT cl_null(g_wc2_extend)
                  THEN
                  #組合g_wc2
                  IF g_wc2_table1 <> " 1=1" AND NOT cl_null(g_wc2_table1) THEN
                     LET g_wc2 = g_wc2_table1
                  END IF
 
                  IF g_wc2_extend <> " 1=1" AND NOT cl_null(g_wc2_extend)
                                            AND NOT g_wc2.getIndexOf(g_wc2_extend,1) THEN   #200828-00027檢查後補入,避免g_wc2重複增加 (代追單)
                     LET g_wc2 = g_wc2 ," AND ", g_wc2_extend   #200917-00047
                  END IF
 
                  #LET g_wc2 = g_wc2_extend  #190730-00003#4 add
 
                  IF g_wc2.subString(1,5) = " AND " THEN
                     LET g_wc2 = g_wc2.subString(6,g_wc2.getLength())
                  END IF
                  
                  #190730-00003#4 -S-
                  IF g_wc2.subString(1,4) = " OR " THEN
                     LET g_wc2 = g_wc2.subString(5,g_wc2.getLength())
                  END IF 
                  #190730-00003#4 -E-
                  
               END IF
               CALL azzi600_browser_fill("F")   #browser_fill()會將notice區塊清空
               CALL cl_notice()   #重新顯示,此處不可用EXIT DIALOG, SUBDIALOG重讀會導致部分變數消失
               LET g_wc2_extend = " 1=1" #190730-00003#4 add
            END IF
         
         #查詢方案選擇
         ON ACTION qbe_select
            LET g_action_choice = "queryplan" #ver:81
            CALL cl_qbe_list("m") RETURNING ls_wc
            IF NOT cl_null(ls_wc) THEN
               CALL util.JSON.parse(ls_wc, la_wc)
               INITIALIZE g_wc, g_wc2,g_wc2_table1,g_wc2_extend TO NULL
               LET g_wc2_extend = " 1=1" #190730-00003#4 add
 
               FOR li_idx = 1 TO la_wc.getLength()
                  CASE   
                     WHEN la_wc[li_idx].tableid = "gzca_t"                   
                        LET g_wc = la_wc[li_idx].wc
                     WHEN la_wc[li_idx].tableid = "gzcb_t" 
                        LET g_wc2_table1 = la_wc[li_idx].wc
 
                     WHEN la_wc[li_idx].tableid = "EXTENDWC"
                        LET g_wc2_extend = la_wc[li_idx].wc
                  END CASE
               END FOR
               IF NOT cl_null(g_wc) OR NOT cl_null(g_wc2_table1)
 
                  OR NOT cl_null(g_wc2_extend)
                  THEN
                  
                  IF g_wc2_table1 <> " 1=1" AND NOT cl_null(g_wc2_table1) THEN
                     LET g_wc2 = g_wc2_table1
                  END IF
 
                  IF g_wc2_extend <> " 1=1" AND NOT cl_null(g_wc2_extend)
                                            AND NOT g_wc2.getIndexOf(g_wc2_extend,1) THEN   #200828-00027檢查後補入,避免g_wc2重複增加 (代追單)
                     LET g_wc2 = g_wc2 ," AND ", g_wc2_extend   #200917-00047
                  END IF
                  IF g_wc2.subString(1,5) = " AND " THEN
                     LET g_wc2 = g_wc2.subString(6,g_wc2.getLength())
                  END IF
                  #取得條件後需要重查、跳到結果第一筆資料的功能程式段
                  CALL azzi600_browser_fill("F")
                  IF g_browser_cnt = 0 THEN
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "" 
                     LET g_errparam.code = "-100" 
                     LET g_errparam.popup = TRUE 
                     CALL cl_err()
                     CLEAR FORM
                  ELSE
                     CALL azzi600_fetch("F")
                  END IF
                  LET g_wc2_extend = " 1=1" #190730-00003#4 add
               END IF
            END IF
            #重新搜尋會將notice區塊清空,此處不可用EXIT DIALOG, SUBDIALOG重讀會導致部分變數消失
            CALL cl_notice()
          
         #應用 a49 樣板自動產生(Version:4)
            #過濾瀏覽頁資料
            ON ACTION filter
               LET g_action_choice = "fetch"
               #add-point:filter action name="ui_dialog.action.filter"
               
               #end add-point
               CALL azzi600_filter()
               EXIT DIALOG
 
 
 
         
         ON ACTION first
            LET g_action_choice = "fetch"
            CALL azzi600_fetch('F')
            LET g_current_row = g_current_idx
            LET g_curr_diag = ui.DIALOG.getCurrent()
            CALL azzi600_idx_chk()
            
         ON ACTION previous
            LET g_action_choice = "fetch"
            CALL azzi600_fetch('P')
            LET g_current_row = g_current_idx
            LET g_curr_diag = ui.DIALOG.getCurrent()
            CALL azzi600_idx_chk()
            
         ON ACTION jump
            LET g_action_choice = "fetch"
            CALL azzi600_fetch('/')
            LET g_current_row = g_current_idx
            LET g_curr_diag = ui.DIALOG.getCurrent()
            CALL azzi600_idx_chk()
            
         ON ACTION next
            LET g_action_choice = "fetch"
            CALL azzi600_fetch('N')
            LET g_current_row = g_current_idx
            LET g_curr_diag = ui.DIALOG.getCurrent()
            CALL azzi600_idx_chk()
            
         ON ACTION last
            LET g_action_choice = "fetch"
            CALL azzi600_fetch('L')
            LET g_current_row = g_current_idx
            LET g_curr_diag = ui.DIALOG.getCurrent()
            CALL azzi600_idx_chk()
          
         #excel匯出功能          
         ON ACTION exporttoexcel
            LET g_action_choice="exporttoexcel"
            IF cl_auth_chk_act("exporttoexcel") THEN
               #(ver:87) ---start---
               #因應匯出excel規則調整，需同時符合新舊做法
               LET lb_get_type = cl_get_exporttoexcel_type()
               #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_type_change"
               
               #END add-point
               DISPLAY "lb_get_type:",lb_get_type
             
               CASE
                  WHEN lb_get_type = "poi"   #使用poi樣板
                     #browser
                     CALL g_export_node.clear()
                     IF g_main_hidden = 1 THEN
                        LET l_arr_len = g_browser.getLength()
                        LET g_export_tabname[1] = "s_browse"
                        LET g_export_tag[1] = rec_arr_type.create(l_arr_len)
                        FOR l_arr_cnt = 1 TO l_arr_len
                           LET g_export_tag[1][l_arr_cnt] = g_browser[l_arr_cnt]
                        END FOR
 
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_browser_poi"
                        
                        #END add-point
                        CALL cl_export_poi()
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_browser_after_poi"
                        
                        #END add-point
                     #非browser
                     ELSE
                        LET l_arr_len = g_gzcb_d.getLength()
                        LET g_export_tag[1] = rec_arr_type.create(l_arr_len)
                        LET g_export_tabname[1] = "s_detail1"
                        FOR l_arr_cnt = 1 TO l_arr_len
                           LET g_export_tag[1][l_arr_cnt] = g_gzcb_d[l_arr_cnt]
                        END FOR
 
 
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_poi"
                        
                        #END add-point
                        CALL cl_export_to_excel_getpage()
                        CALL cl_export_poi()
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_after_poi"
                        
                        #END add-point
                     END IF
 
                  OTHERWISE   #使用原始樣板
               #(ver:87) --- end ---
               
                     #browser
                     CALL g_export_node.clear()
                     IF g_main_hidden = 1 THEN
                        LET g_export_node[1] = base.typeInfo.create(g_browser)
                        LET g_export_id[1]   = "s_browse"
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_browser"   #(ver:80)
                        
                        #END add-point
                        CALL cl_export_to_excel()
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_browser_after"   #(ver:80)
                        
                        #END add-point
                     #非browser
                     ELSE
                        LET g_export_node[1] = base.typeInfo.create(g_gzcb_d)
                        LET g_export_id[1]   = "s_detail1"
 
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel"
                        
                        #END add-point
                        CALL cl_export_to_excel_getpage()
                        CALL cl_export_to_excel()
                        #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_after"   #(ver:80)
                        
                        #END add-point
                     END IF
               END CASE   #(ver:87) add
            END IF
        
         ON ACTION close
            LET INT_FLAG = FALSE
            LET g_action_choice = "exit"
            EXIT DIALOG
          
         ON ACTION exit
            LET g_action_choice = "exit"
            EXIT DIALOG
 
         #180226-00040 ---modify start---
         #主頁摺疊
         ON ACTION mainhidden       
            #(ver:85) ---start---
            #add-point:ui_dialog段 mainhidden name="ui_dialog.mainhidden"
            
            #end add-point
            #(ver:85) --- end ---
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
         #180226-00040 --- modify end ---
            
         #瀏覽頁折疊
         ON ACTION worksheethidden   
            #(ver:85) ---start---
            #add-point:ui_dialog段 worksheethidden name="ui_dialog.worksheethidden"
            
            #end add-point
            #(ver:85) --- end ---
            IF g_main_hidden THEN
               CALL gfrm_curr.setElementHidden("mainlayout",0)
               CALL gfrm_curr.setElementHidden("worksheet",1)
               LET g_main_hidden = 0
            ELSE
               CALL gfrm_curr.setElementHidden("mainlayout",1)
               CALL gfrm_curr.setElementHidden("worksheet",0)
               LET g_main_hidden = 1
            END IF
            IF lb_first THEN
               LET lb_first = FALSE
               NEXT FIELD gzcb002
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
    
         
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION delete
            LET g_action_choice="delete"
            IF cl_auth_chk_act("delete") THEN
               CALL azzi600_delete()
               #add-point:ON ACTION delete name="menu.delete"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION insert
            LET g_action_choice="insert"
            IF cl_auth_chk_act("insert") THEN
               CALL azzi600_insert()
               #add-point:ON ACTION insert name="menu.insert"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION modify
            LET g_action_choice="modify"
            IF cl_auth_chk_act("modify") THEN
               LET g_aw = ''
               CALL azzi600_modify()
               #add-point:ON ACTION modify name="menu.modify"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION modify_detail
            LET g_action_choice="modify_detail"
            IF cl_auth_chk_act("modify") THEN
               LET g_aw = g_curr_diag.getCurrentItem()
               CALL azzi600_modify()
               #add-point:ON ACTION modify_detail name="menu.modify_detail"
               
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
               CALL azzi600_query()
               #add-point:ON ACTION query name="menu.query"
               
               #END add-point
               #應用 a59 樣板自動產生(Version:3)  
               CALL g_curr_diag.setCurrentRow("s_detail1",1)
 
 
 
 
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION reproduce
            LET g_action_choice="reproduce"
            IF cl_auth_chk_act("reproduce") THEN
               CALL azzi600_reproduce()
               #add-point:ON ACTION reproduce name="menu.reproduce"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION syn_status
            LET g_action_choice="syn_status"
            IF cl_auth_chk_act("syn_status") THEN
               
               #add-point:ON ACTION syn_status name="menu.syn_status"
               CALL azzi600_01_synchro_status()
               #END add-point
               
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION using_list
            LET g_action_choice="using_list"
            IF cl_auth_chk_act("using_list") THEN
               
               #add-point:ON ACTION using_list name="menu.using_list"
               CALL azzi600_scc_use_chk('a',g_gzca_m.gzca001,'') RETURNING l_success
               #END add-point
               
            END IF
 
 
 
 
 
            #180611-00048
         
         #應用 a46 樣板自動產生(Version:3)
         #新增相關文件
         ON ACTION related_document
            CALL azzi600_set_pk_array()
            IF cl_auth_chk_act("related_document") THEN
               #add-point:ON ACTION related_document name="ui_dialog.dialog.related_document"
               
               #END add-point
               CALL cl_doc()
            END IF
            
         ON ACTION agendum
            CALL azzi600_set_pk_array()
            #add-point:ON ACTION agendum name="ui_dialog.dialog.agendum"
            
            #END add-point
            CALL cl_user_overview()
            CALL cl_user_overview_set_follow_pic()
         
         ON ACTION followup
            CALL azzi600_set_pk_array()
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
            CONTINUE DIALOG
      END DIALOG
 
      #(ver:79) ---add start---
      #add-point:ui_dialog段 after dialog name="ui_dialog.exit_dialog"
      
      #end add-point
      #(ver:79) --- add end ---
    
      IF g_action_choice = "exit" AND NOT cl_null(g_action_choice) THEN
         #add-point:ui_dialog段離開dialog前 name="ui_dialog.b_exit"
         
         #end add-point
         EXIT WHILE
      END IF
    
   END WHILE    
      
   CALL cl_set_act_visible("accept,cancel", TRUE)
    
END FUNCTION
 
{</section>}
 
{<section id="azzi600.browser_fill" type="s" >}
#+ 瀏覽頁簽資料填充
PRIVATE FUNCTION azzi600_browser_fill(ps_page_action) RETURNS ()   #200213-00032
   #add-point:browser_fill段define(客製用) name="browser_fill.define_customerization"
   
   #end add-point  
   DEFINE ps_page_action    STRING
   DEFINE l_wc              STRING
   DEFINE l_wc2             STRING
   DEFINE l_sql             STRING
   DEFINE l_sub_sql         STRING
   DEFINE l_sql_rank        STRING
   #add-point:browser_fill段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="browser_fill.define"
   
   #end add-point    
   
   #add-point:Function前置處理 name="browser_fill.before_browser_fill"
   
   #end add-point
   
   IF cl_null(g_wc) THEN
      LET g_wc = " 1=1"
   END IF
   IF cl_null(g_wc2) THEN
      LET g_wc2 = " 1=1"
   END IF
   LET l_wc  = g_wc.trim() 
   LET l_wc2 = g_wc2.trim()
 
   #add-point:browser_fill,foreach前 name="browser_fill.before_foreach"
   
   #end add-point
   
   IF g_wc2 <> " 1=1" THEN
      #單身有輸入搜尋條件                      
      LET l_sub_sql = " SELECT DISTINCT gzca001 ",
                      " FROM gzca_t ",
                      " ",
                      " LEFT JOIN gzcb_t ON gzca001 = gzcb001 ", "  ",
                      #add-point:browser_fill段sql(gzcb_t1) name="browser_fill.cnt.join.}"
                      
                      #end add-point
 
 
                      " LEFT JOIN gzcal_t ON gzca001 = gzcal001 AND gzcal002 = '",g_dlang,"' ", 
                      " LEFT JOIN gzcbl_t ON gzca001 = gzcbl001 AND gzcb002 = gzcbl002 AND gzcbl003 = '",g_dlang,"' ", 
 
 
                      " WHERE   ",l_wc, " AND ", l_wc2, cl_sql_add_filter("gzca_t") 
                      ," AND ", g_wc2_extend #190730-00003#4 add
 
  ELSE
      #單身未輸入搜尋條件
      LET l_sub_sql = " SELECT DISTINCT gzca001 ",
                      " FROM gzca_t ", 
                      "  ",
                      "  LEFT JOIN gzcal_t ON gzca001 = gzcal001 AND gzcal002 = '",g_dlang,"' ",
                      " WHERE  ",l_wc CLIPPED, cl_sql_add_filter("gzca_t")
   END IF
   
   #add-point:browser_fill,cnt wc name="browser_fill.cnt_sqlwc"
   
   #end add-point
   
#  LET g_sql = " SELECT COUNT(1) FROM (",l_sub_sql,")"   #200804-00006 mark
   LET g_sql = " SELECT COUNT(1) FROM (",l_sub_sql,") PGS_A01 "   #200804-00006
   
   #add-point:browser_fill,count前 name="browser_fill.before_count"
   
   #end add-point
   
   IF g_sql.getIndexOf(" 1=2",1) THEN
      DISPLAY "INFO: 1=2 jumped!"
   ELSE
      PREPARE header_cnt_pre FROM g_sql
      EXECUTE header_cnt_pre INTO g_browser_cnt   #總筆數
      FREE header_cnt_pre
   END IF
    
   IF g_browser_cnt > g_max_browse THEN
      #若是因為切換畫面的話，不用再次顯示超過最大顯示筆數的訊息
      IF cl_null(g_action_choice) OR g_action_choice <> "ui_change" THEN   #190108-00038
         IF g_error_show = 1 THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = g_browser_cnt
            LET g_errparam.code = 9035 
            LET g_errparam.popup = TRUE 
            CALL cl_err()
         END IF
      END IF   #190108-00038
      LET g_browser_cnt = g_max_browse
   END IF
   
   DISPLAY g_browser_cnt TO FORMONLY.b_count   #總筆數的顯示
   DISPLAY g_browser_cnt TO FORMONLY.h_count   #總筆數的顯示
 
   #根據行為確定資料填充位置及WC
   IF cl_null(g_add_browse) THEN
      #清除畫面
      CLEAR FORM                
      INITIALIZE g_gzca_m.* TO NULL
      CALL g_gzcb_d.clear()        
 
      #add-point:browser_fill g_add_browse段額外處理 name="browser_fill.add_browse.other"
      
      #end add-point   
      CALL g_browser.clear()
      LET g_cnt = 1
   ELSE
      LET l_wc  = g_add_browse
      LET l_wc2 = " 1=1" 
      LET g_cnt = g_current_idx
   END IF
 
   #依照t0.gzca001,t0.gzca002 Browser欄位定義(取代原本bs_sql功能)
   #考量到單身可能下條件, 所以此處需join單身所有table
   #DISTINCT是為了避免在join時出現重複的資料(如果不加DISTINCT則須在程式中過濾)
   IF g_wc2 <> " 1=1" THEN
      #單身有輸入搜尋條件   
      LET g_sql = " SELECT DISTINCT t0.gzcastus,t0.gzca001,t0.gzca002,t1.gzcal003 ",
                  " FROM gzca_t t0",
                  "  ",
                  "  LEFT JOIN gzcb_t ON gzca001 = gzcb001 ", "  ", 
                  #add-point:browser_fill段sql(gzcb_t1) name="browser_fill.join.gzcb_t1"
                  
                  #end add-point
 
 
                  " LEFT JOIN gzcbl_t ON gzca001 = gzcbl001 AND gzcb002 = gzcbl002 AND gzcbl003 = '",g_dlang,"' ", 
 
 
                                 " LEFT JOIN gzcal_t t1 ON t1.gzcal001=t0.gzca001 AND t1.gzcal002='"||g_lang||"' ",
 
                  " WHERE  ",l_wc," AND ",l_wc2, cl_sql_add_filter("gzca_t")
                  ," AND ",g_wc2_extend #190730-00003#4 add 
   ELSE
      #單身無輸入搜尋條件   
      LET g_sql = " SELECT DISTINCT t0.gzcastus,t0.gzca001,t0.gzca002,t1.gzcal003 ",
                  " FROM gzca_t t0",
                  "  ",
                                 " LEFT JOIN gzcal_t t1 ON t1.gzcal001=t0.gzca001 AND t1.gzcal002='"||g_lang||"' ",
 
                  " WHERE  ",l_wc, cl_sql_add_filter("gzca_t")
   END IF
   #add-point:browser_fill,sql wc name="browser_fill.fill_sqlwc"
   
   #end add-point
   LET g_sql = g_sql, " ORDER BY gzca001 ",g_order   #200917-00047 mark   #201005-00006 remark
#  LET g_sql = " SELECT * FROM (",g_sql,") t01_eff ORDER BY gzca001 ",g_order   #200917-00047   #201005-00006 mark
 
   #add-point:browser_fill,before_prepare name="browser_fill.before_prepare"
   
   #end add-point
        
   #LET g_sql = cl_sql_add_tabid(g_sql,"gzca_t") #WC重組
   LET g_sql = cl_sql_add_mask(g_sql) #遮蔽特定資料
   
   IF g_sql.getIndexOf(" 1=2",1) THEN
      DISPLAY "INFO: 1=2 jumped!"
   ELSE
      PREPARE browse_pre FROM g_sql
      display "g_sql:",g_sql
      DECLARE browse_cur CURSOR FOR browse_pre
      display 'SQL:',g_sql
      #add-point:browser_fill段open cursor name="browser_fill.open"
      
      #end add-point
      
      FOREACH browse_cur INTO g_browser[g_cnt].b_statepic,g_browser[g_cnt].b_gzca001,g_browser[g_cnt].b_gzca002,g_browser[g_cnt].b_gzca001_desc
         IF SQLCA.SQLCODE THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "Foreach:",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE 
            LET g_errparam.popup = TRUE 
            CALL cl_err()
            EXIT FOREACH
         END IF
      
         #add-point:browser_fill段reference name="browser_fill.reference"
         
         #end add-point
      
         #遮罩相關處理
         CALL azzi600_browser_mask()
      
               #應用 a24 樣板自動產生(Version:3)
      #browser顯示圖片
      CASE g_browser[g_cnt].b_statepic
         WHEN "N"
            LET g_browser[g_cnt].b_statepic = "stus/16/inactive.png"
         WHEN "Y"
            LET g_browser[g_cnt].b_statepic = "stus/16/active.png"
         
      END CASE
 
 
 
         LET g_cnt = g_cnt + 1
         IF g_cnt > g_max_browse THEN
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
   
   IF cl_null(g_browser[g_cnt].b_gzca001) THEN
      CALL g_browser.deleteElement(g_cnt)
   END IF
   
   LET g_header_cnt  = g_browser.getLength()
   LET g_browser_cnt = g_browser.getLength()
   
   #筆數顯示
   IF g_browser_cnt > 0 THEN
      DISPLAY g_browser_idx TO FORMONLY.b_index #當下筆數
      DISPLAY g_browser_cnt TO FORMONLY.b_count #總筆數
      DISPLAY g_browser_idx TO FORMONLY.h_index #當下筆數
      DISPLAY g_browser_cnt TO FORMONLY.h_count #總筆數
      DISPLAY g_detail_idx  TO FORMONLY.idx     #單身當下筆數
      DISPLAY g_detail_cnt  TO FORMONLY.cnt     #單身總筆數
   ELSE
      DISPLAY '' TO FORMONLY.b_index #當下筆數
      DISPLAY '' TO FORMONLY.b_count #總筆數
      DISPLAY '' TO FORMONLY.h_index #當下筆數
      DISPLAY '' TO FORMONLY.h_count #總筆數
      DISPLAY '' TO FORMONLY.idx     #單身當下筆數
      DISPLAY '' TO FORMONLY.cnt     #單身總筆數
   END IF
 
   LET g_rec_b = g_cnt - 1
   LET g_detail_cnt = g_rec_b
   LET g_cnt = 0
 
   #若無資料則關閉相關功能
   IF g_browser_cnt = 0 THEN
      CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce,mainhidden", FALSE)
      CALL cl_navigator_setting(0,0)
   ELSE
      CALL cl_set_act_visible("mainhidden", TRUE)
   END IF
                  
   
   #add-point:browser_fill段結束前 name="browser_fill.after"
   
   #end add-point   
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.ui_headershow" type="s" >}
#+ 單頭資料重新顯示
PRIVATE FUNCTION azzi600_ui_headershow() RETURNS ()   #200213-00032
   #add-point:ui_headershow段define(客製用) name="ui_headershow.define_customerization"
   
   #end add-point  
   #add-point:ui_headershow段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_headershow.define"
   
   #end add-point      
   
   #add-point:Function前置處理  name="ui_headershow.pre_function"
   
   #end add-point
 
   IF g_browser.getLength() > 0 AND g_current_idx > 0 THEN   #200828-00027檢查後進入,避免資料溢位 (代追單)
      LET g_gzca_m.gzca001 = g_browser[g_current_idx].b_gzca001   
 
      EXECUTE azzi600_master_referesh USING g_gzca_m.gzca001 INTO g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt,g_gzca_m.gzcaownid_desc, 
          g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp_desc,g_gzca_m.gzcamodid_desc
      
      CALL azzi600_gzca_t_mask()
      CALL azzi600_show()
   END IF   #200828-00027
      
END FUNCTION
 
{</section>}
 
{<section id="azzi600.ui_detailshow" type="s" >}
#+ 單身資料重新顯示
PRIVATE FUNCTION azzi600_ui_detailshow() RETURNS ()   #200213-00032
   #add-point:ui_detailshow段define(客製用) name="ui_detailshow.define_customerization"
   
   #end add-point    
   #add-point:ui_detailshow段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_detailshow.define"
   
   #end add-point    
 
   #add-point:Function前置處理 name="ui_detailshow.before"
   
   #end add-point    
   
   IF g_curr_diag IS NOT NULL THEN
      CALL g_curr_diag.setCurrentRow("s_detail1",g_detail_idx)      
 
   END IF
   
   #add-point:ui_detailshow段after name="ui_detailshow.after"
   
   #end add-point    
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.ui_browser_refresh" type="s" >}
#+ 瀏覽頁簽資料重新顯示
PRIVATE FUNCTION azzi600_ui_browser_refresh() RETURNS ()   #200213-00032
   #add-point:ui_browser_refresh段define(客製用) name="ui_browser_refresh.define_customerization"
   
   #end add-point    
   DEFINE l_i  LIKE type_t.num10
   #add-point:ui_browser_refresh段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_browser_refresh.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="ui_browser_refresh.pre_function"
   
   #end add-point
   
   LET g_browser_cnt = g_browser.getLength()
   LET g_header_cnt  = g_browser.getLength()
   FOR l_i =1 TO g_browser.getLength()
      IF g_browser[l_i].b_gzca001 = g_gzca_m.gzca001 
 
         THEN
         CALL g_browser.deleteElement(l_i)
         EXIT FOR
      END IF
   END FOR
   LET g_browser_cnt = g_browser_cnt - 1
   LET g_header_cnt = g_header_cnt - 1
    
   #若無資料則關閉相關功能
   IF g_browser_cnt = 0 THEN
      CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce,mainhidden", FALSE)
      CALL cl_navigator_setting(0,0)
      CLEAR FORM
   ELSE
      CALL cl_set_act_visible("mainhidden", TRUE)
   END IF
   
   #add-point:ui_browser_refresh段after name="ui_browser_refresh.after"
   
   #end add-point    
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.construct" type="s" >}
#+ QBE資料查詢
PRIVATE FUNCTION azzi600_construct() RETURNS ()   #200213-00032
   #add-point:cs段define(客製用) name="cs.define_customerization"
   
   #end add-point    
   DEFINE ls_return   STRING
   DEFINE ls_result   STRING 
   DEFINE ls_wc       STRING 
   DEFINE la_wc       DYNAMIC ARRAY OF RECORD
          tableid     STRING,
          wc          STRING
          END RECORD
   DEFINE li_idx      LIKE type_t.num10
   DEFINE lp_str      STRING   #201109-00009
   #add-point:cs段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="cs.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="cs.pre_function"
   
   #end add-point
    
   #清除畫面
   CLEAR FORM                
   INITIALIZE g_gzca_m.* TO NULL
   CALL g_gzcb_d.clear()        
 
   
   LET g_action_choice = ""
    
   INITIALIZE g_wc TO NULL
   INITIALIZE g_wc2 TO NULL
   
   INITIALIZE g_wc2_table1 TO NULL
 
    
   LET g_qryparam.state = 'c'
   
   #add-point:cs段開始前 name="cs.before_construct"
   
   #end add-point 
   
   #使用DIALOG包住 單頭CONSTRUCT及單身CONSTRUCT
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
      
      #單頭
      CONSTRUCT BY NAME g_wc ON gzca004,gzca001,gzcal003,gzcal004,gzca002,gzca003,gzcastus,gzcaownid,gzcaowndp,gzcacrtid,gzcacrtdp,gzcacrtdt,gzcamodid,gzcamoddt
 
         BEFORE CONSTRUCT
            #add-point:cs段before_construct name="cs.head.before_construct"
            
            #end add-point 
            
         #公用欄位開窗相關處理
         #應用 a11 樣板自動產生(Version:3)
         #共用欄位查詢處理  
         ##----<<gzcacrtdt>>----
         AFTER FIELD gzcacrtdt
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               IF NOT cl_chk_date_symbol(ls_result) THEN
                  LET ls_result = cl_add_date_extra_cond(ls_result)
               END IF
            END IF
            CALL FGL_DIALOG_SETBUFFER(ls_result)
 
         #----<<gzcamoddt>>----
         AFTER FIELD gzcamoddt
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               IF NOT cl_chk_date_symbol(ls_result) THEN
                  LET ls_result = cl_add_date_extra_cond(ls_result)
               END IF
            END IF
            CALL FGL_DIALOG_SETBUFFER(ls_result)
         
         #----<<gzcacnfdt>>----
         
         #----<<gzcapstdt>>----
 
 
 
            
         #一般欄位開窗相關處理    
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca004
            #add-point:BEFORE FIELD gzca004 name="construct.b.gzca004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca004
            
            #add-point:AFTER FIELD gzca004 name="construct.a.gzca004"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzca004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzca004
            #add-point:ON ACTION controlp INFIELD gzca004 name="construct.c.gzca004"
            
            #END add-point
 
 
         #Ctrlp:construct.c.gzca001
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzca001
            #add-point:ON ACTION controlp INFIELD gzca001 name="construct.c.gzca001"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.state = 'c'
            LET g_qryparam.reqry = FALSE
            CALL q_gzca001()                       #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzca001  #顯示到畫面上
            NEXT FIELD gzca001                     #返回原欄位
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca001
            #add-point:BEFORE FIELD gzca001 name="construct.b.gzca001"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca001
            
            #add-point:AFTER FIELD gzca001 name="construct.a.gzca001"
            
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcal003
            #add-point:BEFORE FIELD gzcal003 name="construct.b.gzcal003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcal003
            
            #add-point:AFTER FIELD gzcal003 name="construct.a.gzcal003"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzcal003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcal003
            #add-point:ON ACTION controlp INFIELD gzcal003 name="construct.c.gzcal003"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcal004
            #add-point:BEFORE FIELD gzcal004 name="construct.b.gzcal004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcal004
            
            #add-point:AFTER FIELD gzcal004 name="construct.a.gzcal004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzcal004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcal004
            #add-point:ON ACTION controlp INFIELD gzcal004 name="construct.c.gzcal004"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca002
            #add-point:BEFORE FIELD gzca002 name="construct.b.gzca002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca002
            
            #add-point:AFTER FIELD gzca002 name="construct.a.gzca002"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzca002
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzca002
            #add-point:ON ACTION controlp INFIELD gzca002 name="construct.c.gzca002"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca003
            #add-point:BEFORE FIELD gzca003 name="construct.b.gzca003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca003
            
            #add-point:AFTER FIELD gzca003 name="construct.a.gzca003"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzca003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzca003
            #add-point:ON ACTION controlp INFIELD gzca003 name="construct.c.gzca003"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcastus
            #add-point:BEFORE FIELD gzcastus name="construct.b.gzcastus"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcastus
            
            #add-point:AFTER FIELD gzcastus name="construct.a.gzcastus"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.gzcastus
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcastus
            #add-point:ON ACTION controlp INFIELD gzcastus name="construct.c.gzcastus"
            
            #END add-point
 
 
         #Ctrlp:construct.c.gzcaownid
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzcaownid
            #add-point:ON ACTION controlp INFIELD gzcaownid name="construct.c.gzcaownid"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.state = 'c'
            LET g_qryparam.reqry = FALSE
            CALL q_ooag001()                         #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzcaownid  #顯示到畫面上
            NEXT FIELD gzcaownid                     #返回原欄位
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcaownid
            #add-point:BEFORE FIELD gzcaownid name="construct.b.gzcaownid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcaownid
            
            #add-point:AFTER FIELD gzcaownid name="construct.a.gzcaownid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzcaowndp
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzcaowndp
            #add-point:ON ACTION controlp INFIELD gzcaowndp name="construct.c.gzcaowndp"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.state = 'c'
            LET g_qryparam.reqry = FALSE
            CALL q_ooeg001_9()                       #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzcaowndp  #顯示到畫面上
            NEXT FIELD gzcaowndp                     #返回原欄位
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcaowndp
            #add-point:BEFORE FIELD gzcaowndp name="construct.b.gzcaowndp"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcaowndp
            
            #add-point:AFTER FIELD gzcaowndp name="construct.a.gzcaowndp"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzcacrtid
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzcacrtid
            #add-point:ON ACTION controlp INFIELD gzcacrtid name="construct.c.gzcacrtid"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.state = 'c'
            LET g_qryparam.reqry = FALSE
            CALL q_ooag001()                         #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzcacrtid  #顯示到畫面上
            NEXT FIELD gzcacrtid                     #返回原欄位
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcacrtid
            #add-point:BEFORE FIELD gzcacrtid name="construct.b.gzcacrtid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcacrtid
            
            #add-point:AFTER FIELD gzcacrtid name="construct.a.gzcacrtid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.gzcacrtdp
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzcacrtdp
            #add-point:ON ACTION controlp INFIELD gzcacrtdp name="construct.c.gzcacrtdp"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.state = 'c'
            LET g_qryparam.reqry = FALSE
            CALL q_ooeg001_9()                       #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzcacrtdp  #顯示到畫面上
            NEXT FIELD gzcacrtdp                     #返回原欄位
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcacrtdp
            #add-point:BEFORE FIELD gzcacrtdp name="construct.b.gzcacrtdp"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcacrtdp
            
            #add-point:AFTER FIELD gzcacrtdp name="construct.a.gzcacrtdp"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcacrtdt
            #add-point:BEFORE FIELD gzcacrtdt name="construct.b.gzcacrtdt"
            
            #END add-point
 
 
         #Ctrlp:construct.c.gzcamodid
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD gzcamodid
            #add-point:ON ACTION controlp INFIELD gzcamodid name="construct.c.gzcamodid"
            #此段落由子樣板a08產生
            #開窗c段
            LET g_qryparam.state = 'c'
            LET g_qryparam.reqry = FALSE
            CALL q_ooag001()                         #呼叫開窗
            DISPLAY g_qryparam.return1 TO gzcamodid  #顯示到畫面上
            NEXT FIELD gzcamodid                     #返回原欄位
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcamodid
            #add-point:BEFORE FIELD gzcamodid name="construct.b.gzcamodid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcamodid
            
            #add-point:AFTER FIELD gzcamodid name="construct.a.gzcamodid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcamoddt
            #add-point:BEFORE FIELD gzcamoddt name="construct.b.gzcamoddt"
            
            #END add-point
 
 
 
         
      END CONSTRUCT
 
      #單身根據table分拆construct
      CONSTRUCT g_wc2_table1 ON gzcb002,gzcbl004,gzcbl005,gzcbl006,gzcb013,gzcb012,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb014
           FROM s_detail1[1].gzcb002,s_detail1[1].gzcbl004,s_detail1[1].gzcbl005,s_detail1[1].gzcbl006,s_detail1[1].gzcb013,s_detail1[1].gzcb012,s_detail1[1].gzcb003,s_detail1[1].gzcb004,s_detail1[1].gzcb005,s_detail1[1].gzcb006,s_detail1[1].gzcb007,s_detail1[1].gzcb008,s_detail1[1].gzcb009,s_detail1[1].gzcb010, 
               s_detail1[1].gzcb011,s_detail1[1].gzcb014
                      
         BEFORE CONSTRUCT
            #add-point:cs段before_construct name="cs.body.before_construct"
            
            #end add-point 
            
       #單身公用欄位開窗相關處理
       
         
       #單身一般欄位開窗相關處理
                #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb002
            #add-point:BEFORE FIELD gzcb002 name="construct.b.page1.gzcb002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb002
            
            #add-point:AFTER FIELD gzcb002 name="construct.a.page1.gzcb002"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb002
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb002
            #add-point:ON ACTION controlp INFIELD gzcb002 name="construct.c.page1.gzcb002"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcbl004
            #add-point:BEFORE FIELD gzcbl004 name="construct.b.page1.gzcbl004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcbl004
            
            #add-point:AFTER FIELD gzcbl004 name="construct.a.page1.gzcbl004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcbl004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcbl004
            #add-point:ON ACTION controlp INFIELD gzcbl004 name="construct.c.page1.gzcbl004"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcbl005
            #add-point:BEFORE FIELD gzcbl005 name="construct.b.page1.gzcbl005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcbl005
            
            #add-point:AFTER FIELD gzcbl005 name="construct.a.page1.gzcbl005"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcbl005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcbl005
            #add-point:ON ACTION controlp INFIELD gzcbl005 name="construct.c.page1.gzcbl005"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcbl006
            #add-point:BEFORE FIELD gzcbl006 name="construct.b.page1.gzcbl006"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcbl006
            
            #add-point:AFTER FIELD gzcbl006 name="construct.a.page1.gzcbl006"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcbl006
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcbl006
            #add-point:ON ACTION controlp INFIELD gzcbl006 name="construct.c.page1.gzcbl006"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb013
            #add-point:BEFORE FIELD gzcb013 name="construct.b.page1.gzcb013"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb013
            
            #add-point:AFTER FIELD gzcb013 name="construct.a.page1.gzcb013"
            
            #END add-point
            
 
            
 
         #Ctrlp:construct.c.page1.gzcb013
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb013
            #add-point:ON ACTION controlp INFIELD gzcb013 name="construct.c.page1.gzcb013"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb012
            #add-point:BEFORE FIELD gzcb012 name="construct.b.page1.gzcb012"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb012
            
            #add-point:AFTER FIELD gzcb012 name="construct.a.page1.gzcb012"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb012
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb012
            #add-point:ON ACTION controlp INFIELD gzcb012 name="construct.c.page1.gzcb012"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb003
            #add-point:BEFORE FIELD gzcb003 name="construct.b.page1.gzcb003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb003
            
            #add-point:AFTER FIELD gzcb003 name="construct.a.page1.gzcb003"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb003
            #add-point:ON ACTION controlp INFIELD gzcb003 name="construct.c.page1.gzcb003"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb004
            #add-point:BEFORE FIELD gzcb004 name="construct.b.page1.gzcb004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb004
            
            #add-point:AFTER FIELD gzcb004 name="construct.a.page1.gzcb004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb004
            #add-point:ON ACTION controlp INFIELD gzcb004 name="construct.c.page1.gzcb004"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb005
            #add-point:BEFORE FIELD gzcb005 name="construct.b.page1.gzcb005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb005
            
            #add-point:AFTER FIELD gzcb005 name="construct.a.page1.gzcb005"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb005
            #add-point:ON ACTION controlp INFIELD gzcb005 name="construct.c.page1.gzcb005"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb006
            #add-point:BEFORE FIELD gzcb006 name="construct.b.page1.gzcb006"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb006
            
            #add-point:AFTER FIELD gzcb006 name="construct.a.page1.gzcb006"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb006
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb006
            #add-point:ON ACTION controlp INFIELD gzcb006 name="construct.c.page1.gzcb006"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb007
            #add-point:BEFORE FIELD gzcb007 name="construct.b.page1.gzcb007"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb007
            
            #add-point:AFTER FIELD gzcb007 name="construct.a.page1.gzcb007"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb007
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb007
            #add-point:ON ACTION controlp INFIELD gzcb007 name="construct.c.page1.gzcb007"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb008
            #add-point:BEFORE FIELD gzcb008 name="construct.b.page1.gzcb008"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb008
            
            #add-point:AFTER FIELD gzcb008 name="construct.a.page1.gzcb008"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb008
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb008
            #add-point:ON ACTION controlp INFIELD gzcb008 name="construct.c.page1.gzcb008"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb009
            #add-point:BEFORE FIELD gzcb009 name="construct.b.page1.gzcb009"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb009
            
            #add-point:AFTER FIELD gzcb009 name="construct.a.page1.gzcb009"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb009
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb009
            #add-point:ON ACTION controlp INFIELD gzcb009 name="construct.c.page1.gzcb009"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb010
            #add-point:BEFORE FIELD gzcb010 name="construct.b.page1.gzcb010"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb010
            
            #add-point:AFTER FIELD gzcb010 name="construct.a.page1.gzcb010"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb010
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb010
            #add-point:ON ACTION controlp INFIELD gzcb010 name="construct.c.page1.gzcb010"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb011
            #add-point:BEFORE FIELD gzcb011 name="construct.b.page1.gzcb011"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb011
            
            #add-point:AFTER FIELD gzcb011 name="construct.a.page1.gzcb011"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb011
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb011
            #add-point:ON ACTION controlp INFIELD gzcb011 name="construct.c.page1.gzcb011"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb014
            #add-point:BEFORE FIELD gzcb014 name="construct.b.page1.gzcb014"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb014
            
            #add-point:AFTER FIELD gzcb014 name="construct.a.page1.gzcb014"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page1.gzcb014
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb014
            #add-point:ON ACTION controlp INFIELD gzcb014 name="construct.c.page1.gzcb014"
            
            #END add-point
 
 
   
       
      END CONSTRUCT
      
 
      
 
      
      #add-point:cs段add_cs(本段內只能出現新的CONSTRUCT指令) name="cs.add_cs"
      
      #end add-point
 
      BEFORE DIALOG
         CALL cl_qbe_init()
         #add-point:cs段b_dialog name="cs.b_dialog"
         
         #end add-point  
 
      #查詢方案列表
      ON ACTION qbe_select
         LET ls_wc = ""
         CLEAR FORM #200326-00032#1
         CALL cl_qbe_list("c") RETURNING ls_wc
         IF NOT cl_null(ls_wc) THEN
            CALL util.JSON.parse(ls_wc, la_wc)
            INITIALIZE g_wc, g_wc2, g_wc2_table1, g_wc2_extend TO NULL
            LET g_wc2_extend = " 1=1" #190730-00003#4 add
 
            FOR li_idx = 1 TO la_wc.getLength()
               CASE
                  WHEN la_wc[li_idx].tableid = "gzca_t" 
                     LET g_wc = la_wc[li_idx].wc
                  WHEN la_wc[li_idx].tableid = "gzcb_t" 
                     LET g_wc2_table1 = la_wc[li_idx].wc
 
               END CASE
            END FOR
         END IF
    
      #條件儲存為方案
      ON ACTION qbe_save
         CALL cl_qbe_save()
 
      ON ACTION accept
         CALL cl_qbe_auto_save() #180530-00049#1
         ACCEPT DIALOG
 
      ON ACTION cancel
         LET INT_FLAG = 1
         EXIT DIALOG 
 
      #交談指令共用ACTION
      &include "common_action.4gl" 
         CONTINUE DIALOG
   END DIALOG
   
   #組合g_wc2
   LET g_wc2 = g_wc2_table1
 
 
 
   
   #add-point:cs段結束前 name="cs.after_construct"
   
   #end add-point    
 
   IF INT_FLAG THEN
      RETURN
   END IF
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.filter" type="s" >}
#應用 a50 樣板自動產生(Version:12)
#+ filter過濾功能
PRIVATE FUNCTION azzi600_filter() RETURNS ()   #200213-00032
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
      CONSTRUCT g_wc_filter ON gzca001,gzca002
                          FROM s_browse[1].b_gzca001,s_browse[1].b_gzca002
 
         BEFORE CONSTRUCT
               DISPLAY azzi600_filter_parser('gzca001') TO s_browse[1].b_gzca001
            DISPLAY azzi600_filter_parser('gzca002') TO s_browse[1].b_gzca002
   
         AFTER FIELD b_gzca002
            #add-point:AFTER FIELD b_gzca002 name="construct.filter.af.b_gzca002"
            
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
 
      CALL azzi600_filter_show('gzca001')
   CALL azzi600_filter_show('gzca002')
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.filter_parser" type="s" >}
#+ filter過濾功能
PRIVATE FUNCTION azzi600_filter_parser(ps_field) RETURNS (STRING)   #200213-00032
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
 
{<section id="azzi600.filter_show" type="s" >}
#+ 顯示過濾條件
PRIVATE FUNCTION azzi600_filter_show(ps_field) RETURNS ()   #200213-00032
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
   LET ls_condition = azzi600_filter_parser(ps_field)
   IF NOT cl_null(ls_condition) THEN
      LET ls_title = ls_title, '※', ls_condition, '※'
   END IF
 
   #將資料顯示回去
   CALL lnode_item.setAttribute("text",ls_title)
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.query" type="s" >}
#+ 資料查詢QBE功能準備
PRIVATE FUNCTION azzi600_query() RETURNS ()   #200213-00032
   #add-point:query段define(客製用) name="query.define_customerization"
   
   #end add-point   
   DEFINE ls_wc STRING
   #add-point:query段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="query.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="query.pre_function"
   
   #end add-point
   
   #切換畫面
   IF g_main_hidden THEN
      CALL gfrm_curr.setElementHidden("mainlayout",0)
      CALL gfrm_curr.setElementHidden("worksheet",1)
      LET g_main_hidden = 0
   END IF   
   
   LET ls_wc = g_wc
   
   LET INT_FLAG = 0
   CALL cl_navigator_setting( g_current_idx, g_detail_cnt )
   ERROR ""
   
   #清除畫面及相關資料
   CLEAR FORM
   CALL g_browser.clear()       
   CALL g_gzcb_d.clear()
 
   
   #add-point:query段other name="query.other"
   
   #end add-point   
   
   DISPLAY '' TO FORMONLY.idx
   DISPLAY '' TO FORMONLY.cnt
   DISPLAY '' TO FORMONLY.b_index
   DISPLAY '' TO FORMONLY.b_count
   DISPLAY '' TO FORMONLY.h_index 
   DISPLAY '' TO FORMONLY.h_count
   
   LET g_wc2_extend = " 1=1" #清空查詢方案條件 #190730-00003#4 add
   
   CALL azzi600_construct()
 
   IF INT_FLAG THEN
      #取消查詢
      LET INT_FLAG = 0
      #LET g_wc = ls_wc
      LET g_wc = " 1=2"
      CALL azzi600_browser_fill("")
      CALL azzi600_fetch("")
      RETURN
   END IF
   
   #儲存WC資訊
   CALL cl_dlg_save_user_latestqry("("||g_wc||") AND ("||g_wc2||")")
   
   #搜尋後資料初始化 
   LET g_detail_cnt  = 0
   LET g_current_idx = 1
   LET g_current_row = 0
   LET g_detail_idx  = 1
   LET g_detail_idx2 = 1
   LET g_detail_idx_list[1] = 1
 
   LET g_error_show  = 1
   LET g_wc_filter   = ""
   LET l_ac = 1
   CALL FGL_SET_ARR_CURR(1)
      CALL azzi600_filter_show('gzca001')
   CALL azzi600_filter_show('gzca002')
   CALL azzi600_browser_fill("F")
         
   IF g_browser_cnt = 0 THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "-100" 
      LET g_errparam.popup = TRUE 
      CALL cl_err()
   ELSE
      CALL azzi600_fetch("F") 
      #顯示單身筆數
      CALL azzi600_idx_chk()
   END IF
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.fetch" type="s" >}
#+ 指定PK後抓取單頭其他資料
PRIVATE FUNCTION azzi600_fetch(p_flag) RETURNS ()   #200213-00032
   #add-point:fetch段define(客製用) name="fetch.define_customerization"
   
   #end add-point    
   DEFINE p_flag     LIKE type_t.chr1
   DEFINE ls_msg     STRING
   #add-point:fetch段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="fetch.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="fetch.pre_function"
   
   #end add-point
   
   IF g_browser_cnt = 0 THEN
      RETURN
   END IF
 
   #清空第二階單身
 
   
   CALL cl_ap_performance_next_start()
   CASE p_flag
      WHEN 'F' 
         LET g_current_idx = 1
      WHEN 'L'  
         LET g_current_idx = g_browser.getLength()              
      WHEN 'P'
         IF g_current_idx > 1 THEN               
            LET g_current_idx = g_current_idx - 1
         END IF 
      WHEN 'N'
         IF g_current_idx < g_header_cnt THEN
            LET g_current_idx =  g_current_idx + 1
         END IF        
      WHEN '/'
         IF (NOT g_no_ask) THEN    
            CALL cl_set_act_visible("accept,cancel", TRUE)    
            CALL cl_getmsg('fetch',g_lang) RETURNING ls_msg
            LET INT_FLAG = 0
 
            PROMPT ls_msg CLIPPED,':' FOR g_jump
               #交談指令共用ACTION
               &include "common_action.4gl" 
            END PROMPT
 
            CALL cl_set_act_visible("accept,cancel", FALSE)    
            IF INT_FLAG THEN
                LET INT_FLAG = 0
                EXIT CASE  
            END IF           
         END IF
         
         IF g_jump > 0 AND g_jump <= g_browser.getLength() THEN
             LET g_current_idx = g_jump
         END IF
         LET g_no_ask = FALSE  
   END CASE 
 
   CALL g_curr_diag.setCurrentRow("s_browse", g_current_idx) #設定browse 索引
   
   LET g_current_row = g_current_idx
   LET g_detail_cnt = g_header_cnt                  
   
   #單身總筆數顯示
   IF g_detail_cnt > 0 THEN
      #若單身有資料時, idx至少為1
      IF g_detail_idx <= 0 THEN
         LET g_detail_idx = 1
      END IF
      DISPLAY g_detail_idx TO FORMONLY.idx  
   ELSE
      LET g_detail_idx = 0
      DISPLAY '' TO FORMONLY.idx    
   END IF
   
   #瀏覽頁筆數顯示
   LET g_browser_idx = g_pagestart+g_current_idx-1
   DISPLAY g_browser_idx TO FORMONLY.b_index   #當下筆數
   DISPLAY g_browser_idx TO FORMONLY.h_index   #當下筆數
   
   CALL cl_navigator_setting( g_current_idx, g_browser_cnt )
 
   #代表沒有資料
   IF g_current_idx = 0 OR g_browser.getLength() = 0 THEN
      RETURN
   END IF
   
   #避免超出browser資料筆數上限
   IF g_current_idx > g_browser.getLength() THEN
      LET g_browser_idx = g_browser.getLength()
      LET g_current_idx = g_browser.getLength()
   END IF
   
   LET g_gzca_m.gzca001 = g_browser[g_current_idx].b_gzca001
 
   
   #重讀DB,因TEMP有不被更新特性
   EXECUTE azzi600_master_referesh USING g_gzca_m.gzca001 INTO g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt,g_gzca_m.gzcaownid_desc, 
       g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp_desc,g_gzca_m.gzcamodid_desc
   
   #遮罩相關處理
   LET g_gzca_m_mask_o.* =  g_gzca_m.*
   CALL azzi600_gzca_t_mask()
   LET g_gzca_m_mask_n.* =  g_gzca_m.*
   
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce", TRUE)
   CALL azzi600_set_act_visible()   
   CALL azzi600_set_act_no_visible()
   
   #add-point:fetch段action控制 name="fetch.action_control"
   
   #end add-point  
   
   
   
   #add-point:fetch結束前 name="fetch.after"
  #171025-00007#1 -S mark
  #IF g_gzca_m.gzca001 = '100' OR g_gzca_m.gzca001 = '104' THEN 
  #   CALL cl_set_comp_visible("gzcbl006",TRUE)
  #ELSE
  #   CALL cl_set_comp_visible("gzcbl006",FALSE)   
  #END IF
  #171025-00007#1 -E mark
   IF g_gzca_m.gzca001 = '24' THEN
      CALL cl_set_comp_visible("gzcb015",TRUE)
   ELSE
      CALL cl_set_comp_visible("gzcb015",FALSE)   
   END IF
   #end add-point
   
   #保存單頭舊值
   LET g_gzca_m_t.* = g_gzca_m.*
   LET g_gzca_m_o.* = g_gzca_m.*
   
   LET g_data_owner = g_gzca_m.gzcaownid      
   LET g_data_dept  = g_gzca_m.gzcaowndp
   LET g_data_crtid = g_gzca_m.gzcacrtid   #180201-00054
   LET g_data_crtdp = g_gzca_m.gzcacrtdp   #180201-00054
   
   #重新顯示   
   CALL azzi600_show()
 
   
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.insert" type="s" >}
#+ 資料新增
PRIVATE FUNCTION azzi600_insert() RETURNS ()   #200213-00032
   #add-point:insert段define(客製用) name="insert.define_customerization"
   
   #end add-point    
   #add-point:insert段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="insert.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="insert.pre_function"
   
   #end add-point
   
   #清畫面欄位內容
   CLEAR FORM                    
   CALL g_gzcb_d.clear()   
 
 
   INITIALIZE g_gzca_m.* TO NULL             #DEFAULT 設定
   
   LET g_gzca001_t = NULL
 
   
   LET g_master_insert = FALSE
   
   #add-point:insert段before name="insert.before"
   
   #end add-point    
   
   CALL s_transaction_begin()
   WHILE TRUE
      #公用欄位給值(單頭)
      #應用 a14 樣板自動產生(Version:5)    
      #公用欄位新增給值  
      LET g_gzca_m.gzcaownid = g_user
      LET g_gzca_m.gzcaowndp = g_dept
      LET g_gzca_m.gzcacrtid = g_user
      LET g_gzca_m.gzcacrtdp = g_dept 
      LET g_gzca_m.gzcacrtdt = cl_get_current()
      LET g_gzca_m.gzcamodid = g_user
      LET g_gzca_m.gzcamoddt = cl_get_current()
      LET g_gzca_m.gzcastus = 'Y'
 
 
 
 
      #append欄位給值
      
     
      #一般欄位給值
            LET g_gzca_m.gzca002 = "Y"
 
  
      #add-point:單頭預設值 name="insert.default"
      LET g_gzca_m.gzcastus = "Y"
      IF g_dgenv ='s' THEN
         LET g_gzca_m.gzca002 = 'Y'
      ELSE
         LET g_gzca_m.gzca002 = 'N'
         LET g_gzca_m.gzca004 = '7'   #7.User自定
      END IF
      #end add-point 
      
      #保存單頭舊值(用於資料輸入錯誤還原預設值時使用)
      LET g_gzca_m_t.* = g_gzca_m.*
      LET g_gzca_m_o.* = g_gzca_m.*
      
      #顯示狀態(stus)圖片
            #應用 a21 樣板自動產生(Version:3)
	  #根據當下狀態碼顯示圖片
      CASE g_gzca_m.gzcastus 
         WHEN "N"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
         WHEN "Y"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
         
      END CASE
 
 
 
    
      CALL azzi600_input("a")
      
      #add-point:單頭輸入後 name="insert.after_insert"
      
      #end add-point
      
      IF INT_FLAG THEN
         LET INT_FLAG = 0
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = '' 
         LET g_errparam.code = 9001 
         LET g_errparam.popup = FALSE 
         CALL s_transaction_end('N','0')
         CALL cl_err()
      END IF
      
      IF NOT g_master_insert THEN
         DISPLAY g_detail_cnt  TO FORMONLY.h_count    #總筆數
         DISPLAY g_current_idx TO FORMONLY.h_index    #當下筆數
         INITIALIZE g_gzca_m.* TO NULL
         INITIALIZE g_gzcb_d TO NULL
 
         #add-point:取消新增後 name="insert.cancel"
         
         #end add-point 
         CALL azzi600_show()
         CALL azzi600_idx_chk()   #(ver:83)
         RETURN
      END IF
      
      LET INT_FLAG = 0
      #CALL g_gzcb_d.clear()
 
 
      LET g_rec_b = 0
      CALL s_transaction_end('Y','0')
      EXIT WHILE
        
   END WHILE
   
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce", TRUE)
   CALL azzi600_set_act_visible()   
   CALL azzi600_set_act_no_visible()
   
   #將新增的資料併入搜尋條件中
   LET g_gzca001_t = g_gzca_m.gzca001
 
   
   #組合新增資料的條件
   LET g_add_browse = " ",
                      " gzca001 = '", g_gzca_m.gzca001, "' "
 
                      
   #add-point:組合新增資料的條件後 name="insert.after.add_browse"
   
   #end add-point
      
   #填到最後面
   LET g_current_idx = g_browser.getLength() + 1
   LET g_current_row = g_browser.getLength() + 1 #190108-00038 add
   CALL azzi600_browser_fill("")
   
   DISPLAY g_browser_cnt TO FORMONLY.h_count    #總筆數
   DISPLAY g_current_idx TO FORMONLY.h_index    #當下筆數
   CALL cl_navigator_setting(g_current_idx, g_browser_cnt)
   
   CLOSE azzi600_cl
   
   CALL azzi600_idx_chk()
   
   #撈取異動後的資料(主要是帶出reference)
   EXECUTE azzi600_master_referesh USING g_gzca_m.gzca001 INTO g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt,g_gzca_m.gzcaownid_desc, 
       g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp_desc,g_gzca_m.gzcamodid_desc
   
   
   #遮罩相關處理
   LET g_gzca_m_mask_o.* =  g_gzca_m.*
   CALL azzi600_gzca_t_mask()
   LET g_gzca_m_mask_n.* =  g_gzca_m.*
   
   #將資料顯示到畫面上
   DISPLAY BY NAME g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzcal003,g_gzca_m.gzcal004,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaownid_desc,g_gzca_m.gzcaowndp,g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdp_desc, 
       g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamodid_desc,g_gzca_m.gzcamoddt
   
   #add-point:新增結束後 name="insert.after"
   
   #end add-point 
   
   LET g_data_owner = g_gzca_m.gzcaownid      
   LET g_data_dept  = g_gzca_m.gzcaowndp
   LET g_data_crtid = g_gzca_m.gzcacrtid   #180201-00054
   LET g_data_crtdp = g_gzca_m.gzcacrtdp   #180201-00054
   
   
   #功能已完成,通報訊息中心
   CALL azzi600_msgcentre_notify('insert')
   
   CALL azzi600_idx_chk()   #(ver:83)
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.modify" type="s" >}
#+ 資料修改
PRIVATE FUNCTION azzi600_modify() RETURNS ()   #200213-00032
   #add-point:modify段define(客製用) name="modify.define_customerization"
   
   #end add-point    
   DEFINE l_new_key    DYNAMIC ARRAY OF STRING
   DEFINE l_old_key    DYNAMIC ARRAY OF STRING
   DEFINE l_field_key  DYNAMIC ARRAY OF STRING
   DEFINE l_wc2_table1          STRING
   DEFINE lp_cnt       LIKE type_t.num5   #190806-00019
 
 
   #add-point:modify段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="modify.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="modify.pre_function"
   
   #end add-point
   
   #保存單頭舊值
   LET g_gzca_m_t.* = g_gzca_m.*
   LET g_gzca_m_o.* = g_gzca_m.*
   
   IF g_gzca_m.gzca001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF
 
   ERROR ""
  
   LET g_gzca001_t = g_gzca_m.gzca001
 
   CALL s_transaction_begin()
   
   #191101-00032 ---modify start---
   #190806-00019 ---start---
   #修改前須先確認資料是否存在
   IF g_action_choice = "modify" OR g_action_choice = "modify_detail" THEN   #191114-00036
      LET lp_cnt = 0
      EXECUTE azzi600_chk_data_exist_pre INTO lp_cnt USING g_gzca_m.gzca001
      IF cl_null(lp_cnt) OR lp_cnt = 0 THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ""
         LET g_errparam.code = "-100"
         LET g_errparam.popup = TRUE
         CLOSE azzi600_cl
         CALL s_transaction_end('N','0')
         CALL cl_err()
         RETURN
      END IF
   END IF
   #190806-00019 --- end ---
   #191101-00032 --- modify end ---
 
   OPEN azzi600_cl USING g_gzca_m.gzca001
   IF SQLCA.SQLCODE THEN   #(ver:78)
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "OPEN azzi600_cl:",SQLERRMESSAGE 
      LET g_errparam.code = SQLCA.SQLCODE   #(ver:78)
      LET g_errparam.popup = TRUE 
      CLOSE azzi600_cl
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
 
   #200804-00006 ---start---
   FETCH azzi600_cl
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = "FETCH azzi600_cl:",SQLERRMESSAGE
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CLOSE azzi600_cl
      #PostgreSQL需額外重新開啟, 無論主程式子程式都須關閉
      CALL s_transaction_end('N','0')
      CALL s_transaction_begin()
      CALL cl_err()
      RETURN
   END IF
   #200804-00006 --- end ---
 
   #顯示最新的資料
   EXECUTE azzi600_master_referesh USING g_gzca_m.gzca001 INTO g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt,g_gzca_m.gzcaownid_desc, 
       g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp_desc,g_gzca_m.gzcamodid_desc
   
   #檢查是否允許此動作
   IF NOT azzi600_action_chk() THEN
      CALL s_transaction_end('N','0')
      RETURN
   END IF
   
   #遮罩相關處理
   LET g_gzca_m_mask_o.* =  g_gzca_m.*
   CALL azzi600_gzca_t_mask()
   LET g_gzca_m_mask_n.* =  g_gzca_m.*
   
   
   
   #add-point:modify段show之前 name="modify.before_show"
   
   #end add-point  
   
   #LET l_wc2_table1 = g_wc2_table1
   #LET g_wc2_table1 = " 1=1"
 
 
   
   CALL azzi600_show()
   #add-point:modify段show之後 name="modify.after_show"
   
   #end add-point
   
   #LET g_wc2_table1 = l_wc2_table1
 
 
    
   WHILE TRUE
      LET g_gzca001_t = g_gzca_m.gzca001
 
      
      #寫入修改者/修改日期資訊(單頭)
      LET g_gzca_m.gzcamodid = g_user 
LET g_gzca_m.gzcamoddt = cl_get_current()
LET g_gzca_m.gzcamodid_desc = cl_get_username(g_gzca_m.gzcamodid)
      
      #add-point:modify段修改前 name="modify.before_input"
   
      #end add-point
      
      #欄位更改
      LET g_loc = 'n'
      LET g_update = FALSE
      LET g_master_commit = "N"
      CALL azzi600_input("u")
      LET g_loc = 'n'
 
      #add-point:modify段修改後 name="modify.after_input"
      
      #end add-point
      
      IF g_update OR NOT INT_FLAG THEN
         #若有modid跟moddt則進行update
         UPDATE gzca_t SET (gzcastus,gzcamodid,gzcamoddt) = (g_gzca_m.gzcastus,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt)
          WHERE  gzca001 = g_gzca001_t
 
      END IF
    
      IF INT_FLAG THEN
         CALL s_transaction_end('N','0')
         LET INT_FLAG = 0
         #若單頭無commit則還原
         IF g_master_commit = "N" THEN
            LET g_gzca_m.* = g_gzca_m_t.*
         #  CALL azzi600_show()   #(ver:83)
         END IF
         CALL azzi600_show()   #(ver:83)
         CALL azzi600_idx_chk()   #(ver:83)
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = '' 
         LET g_errparam.code = 9001 
         LET g_errparam.popup = FALSE 
         CALL cl_err()
         RETURN
      END IF 
                  
      #若單頭key欄位有變更
      IF g_gzca_m.gzca001 != g_gzca_m_t.gzca001
 
      THEN
         CALL s_transaction_begin()
         
         #add-point:單身fk修改前 name="modify.body.b_fk_update"
         
         #end add-point
         
         #更新單身key值
         UPDATE gzcb_t SET gzcb001 = g_gzca_m.gzca001
 
          WHERE  gzcb001 = g_gzca_m_t.gzca001
 
            
         #add-point:單身fk修改中 name="modify.body.m_fk_update"
         
         #end add-point
 
         CASE
            WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
            #   INITIALIZE g_errparam TO NULL 
            #   LET g_errparam.extend = "gzcb_t" 
            #   LET g_errparam.code = "std-00009" 
            #   LET g_errparam.popup = TRUE 
            #   CALL cl_err()
            #   CALL s_transaction_end('N','0')
            #   CONTINUE WHILE
            WHEN SQLCA.SQLCODE #其他錯誤
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = "gzcb_t:",SQLERRMESSAGE 
               LET g_errparam.code = SQLCA.SQLCODE 
               LET g_errparam.popup = TRUE 
               CALL s_transaction_end('N','0')
               CALL cl_err()
               CONTINUE WHILE
         END CASE
         
         #add-point:單身fk修改後 name="modify.body.a_fk_update"
         
         #end add-point
         
 
         
 
         
         #UPDATE 多語言table key值
         LET l_new_key[01] = g_gzca_m.gzca001
LET l_old_key[01] = g_gzca001_t
LET l_field_key[01] = 'gzcbl001'
INITIALIZE g_errparam TO NULL #161130-00056
CALL cl_multitable_key_upd(l_new_key, l_old_key, l_field_key, 'gzcbl_t')
#161130-00056 ---start---
IF NOT cl_null(g_errparam.code) THEN
   LET g_err_rec = 'Y'
END IF
#161130-00056 --- end ---
         #161130-00056 ---start---
IF g_err_rec = 'Y' THEN
   CALL s_transaction_end('N','0')
   LET g_err_rec = 'N'
   CONTINUE WHILE
END IF
#161130-00056 --- end ---   #161130-00056 add
 
         CALL s_transaction_end('Y','0')
      END IF
    
      EXIT WHILE
   END WHILE
 
   #180720-00009 ---start---
   #add-point:modify段修改後 name="modify.after"
   
   #end add-point
   #180720-00009 --- end ---
 
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce", TRUE)
   CALL azzi600_set_act_visible()   
   CALL azzi600_set_act_no_visible()
 
   #組合新增資料的條件
   LET g_add_browse = " ",
                      " gzca001 = '", g_gzca_m.gzca001, "' "
 
   #填到對應位置
   CALL azzi600_browser_fill("")
 
   CLOSE azzi600_cl
   
   CALL s_transaction_end('Y','0')
 
   #180720-00009 ---start---
   #add-point:modify段結束前 name="modify.before_end"
   
   #end add-point
   #180720-00009 --- end ---
 
   #功能已完成,通報訊息中心
   CALL azzi600_msgcentre_notify('modify')
   
   CALL azzi600_idx_chk() #ver:83
 
END FUNCTION 
 
{</section>}
 
{<section id="azzi600.input" type="s" >}
#+ 資料輸入
PRIVATE FUNCTION azzi600_input(p_cmd) RETURNS ()   #200213-00032
   #add-point:input段define(客製用) name="input.define_customerization"
   
   #end add-point  
   DEFINE  p_cmd                 LIKE type_t.chr1
   DEFINE  l_cmd_t               LIKE type_t.chr1
   DEFINE  l_cmd                 LIKE type_t.chr1
   DEFINE  l_n                   LIKE type_t.num10                #檢查重複用  
   DEFINE  l_cnt                 LIKE type_t.num10                #檢查重複用  
   DEFINE  l_lock_sw             LIKE type_t.chr1                #單身鎖住否  
   DEFINE  l_allow_insert        LIKE type_t.num5                #可新增否 
   DEFINE  l_allow_delete        LIKE type_t.num5                #可刪除否  
   DEFINE  l_count               LIKE type_t.num10
   DEFINE  l_i                   LIKE type_t.num10
   DEFINE  l_ac_t                LIKE type_t.num10
   DEFINE  l_insert              BOOLEAN
   DEFINE  ls_return             STRING
   DEFINE  l_var_keys            DYNAMIC ARRAY OF STRING
   DEFINE  l_field_keys          DYNAMIC ARRAY OF STRING
   DEFINE  l_vars                DYNAMIC ARRAY OF STRING
   DEFINE  l_fields              DYNAMIC ARRAY OF STRING
   DEFINE  l_var_keys_bak        DYNAMIC ARRAY OF STRING
   DEFINE  lb_reproduce          BOOLEAN
   DEFINE  li_reproduce          LIKE type_t.num10
   DEFINE  li_reproduce_target   LIKE type_t.num10
   DEFINE  ls_keys               DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE  ls_mdl_str            STRING   #180411-00062
   DEFINE  lp_js                 STRING   #190412-00022
   #add-point:input段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="input.define"
   DEFINE  l_gzcb_max      LIKE gzcb_t.gzcb012
   #end add-point  
   
   #add-point:Function前置處理  name="input.pre_function"
   
   #end add-point
   
   #先做狀態判定
   IF p_cmd = 'r' THEN
      LET l_cmd_t = 'r'
      LET p_cmd   = 'a'
   ELSE
      LET l_cmd_t = p_cmd
   END IF   
   
   #將資料輸出到畫面上
   DISPLAY BY NAME g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzcal003,g_gzca_m.gzcal004,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaownid_desc,g_gzca_m.gzcaowndp,g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdp_desc, 
       g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamodid_desc,g_gzca_m.gzcamoddt
   
   #ver:82
   #清空單身條件
   LET g_wc2 = " 1=1"
   LET g_wc2_table1 = " 1=1 "
 
   #CALL azzi600_b_fill()
   #ver:82
   
   #切換畫面
   IF g_main_hidden THEN
      CALL gfrm_curr.setElementHidden("mainlayout",0)
      CALL gfrm_curr.setElementHidden("worksheet",1)
      LET g_main_hidden = 0
   END IF
 
   CALL cl_set_head_visible("","YES")  
 
   LET l_insert = FALSE
   LET g_action_choice = ""
 
   #add-point:input段define_sql name="input.define_sql"
   
   #end add-point 
   LET g_forupd_sql = "SELECT gzcb002,gzcb013,gzcb012,gzcb015,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb014 FROM gzcb_t WHERE gzcb001=? AND gzcb002=? FOR UPDATE"
   #add-point:input段define_sql name="input.after_define_sql"
   
   #end add-point 
   LET g_forupd_sql = cl_sql_forupd(g_forupd_sql)
   LET g_forupd_sql = cl_sql_add_mask(g_forupd_sql)              #遮蔽特定資料
   DECLARE azzi600_bcl CURSOR FROM g_forupd_sql
   
 
   
 
 
   #add-point:input段define_sql name="input.other_sql"
   
   #end add-point 
 
   LET l_allow_insert = cl_auth_detail_input("insert")
   LET l_allow_delete = cl_auth_detail_input("delete")
   LET g_qryparam.state = 'i'
   
   #控制key欄位可否輸入
   CALL azzi600_set_entry(p_cmd)
   #add-point:set_entry後 name="input.after_set_entry"
   
   #end add-point
   CALL azzi600_set_no_entry(p_cmd)
 
   DISPLAY BY NAME g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzcal003,g_gzca_m.gzcal004,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus
   
   LET lb_reproduce = FALSE
   LET l_ac_t = 1
   
   #關閉被遮罩相關欄位輸入, 無法確定USER是否會需要輸入此欄位
   #因此先行關閉, 若有需要可於下方add-point中自行開啟
   CALL cl_mask_set_no_entry()
   
   #add-point:資料輸入前 name="input.before_input"
   
   #end add-point
   
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
 
{</section>}
 
{<section id="azzi600.input.head" type="s" >}
      #單頭段
      INPUT BY NAME g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzcal003,g_gzca_m.gzcal004,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus 
         ATTRIBUTE(WITHOUT DEFAULTS)
         
         #自訂ACTION(master_input)
         
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION update_item
            LET g_action_choice="update_item"
            IF cl_auth_chk_act("update_item") THEN
               
               #add-point:ON ACTION update_item name="input.master_input.update_item"
               IF  NOT cl_null(g_gzca_m.gzca001) THEN 
                   CALL n_gzcal(g_gzca_m.gzca001)
                   INITIALIZE g_ref_fields TO NULL
                   LET g_ref_fields[1] = g_gzca_m.gzca001
                   CALL ap_ref_array2(g_ref_fields,"SELECT gzcal003,gzcal004 FROM gzcal_t WHERE gzcal001=? AND gzcal002='"||g_lang||"'","") RETURNING g_rtn_fields
                   LET g_gzca_m.gzcal003 = g_rtn_fields[1]
                   LET g_gzca_m.gzcal004 = g_rtn_fields[2]
                   DISPLAY BY NAME g_gzca_m.gzcal003
                END IF
               #END add-point
            END IF
 
 
 
 
     
         BEFORE INPUT
            IF s_transaction_chk("N",0) THEN
               CALL s_transaction_begin()
            END IF
            OPEN azzi600_cl USING g_gzca_m.gzca001
            IF SQLCA.SQLCODE THEN   #(ver:78)
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = "OPEN azzi600_cl:",SQLERRMESSAGE 
               LET g_errparam.code = SQLCA.SQLCODE   #(ver:78)
               LET g_errparam.popup = TRUE 
               CLOSE azzi600_cl
               CALL s_transaction_end('N','0')
               CALL cl_err()
               RETURN
            END IF
 
            #200804-00006 ---start---
            FETCH azzi600_cl
            IF SQLCA.SQLCODE AND SQLCA.SQLCODE <> 100 THEN
               INITIALIZE g_errparam TO NULL
               LET g_errparam.extend = "FETCH azzi600_cl:",SQLERRMESSAGE
               LET g_errparam.code = SQLCA.SQLCODE
               LET g_errparam.popup = TRUE
               CLOSE azzi600_cl
               #PostgreSQL需額外重新開啟, 無論主程式子程式都須關閉
               CALL s_transaction_end('N','0')
               CALL s_transaction_begin()
               CALL cl_err()
               RETURN
            END IF
            #200804-00006 --- end ---
 
            LET g_master_multi_table_t.gzcal001 = g_gzca_m.gzca001
LET g_master_multi_table_t.gzcal003 = g_gzca_m.gzcal003
LET g_master_multi_table_t.gzcal004 = g_gzca_m.gzcal004
 
            IF l_cmd_t = 'r' THEN
               LET g_master_multi_table_t.gzcal001 = ''
LET g_master_multi_table_t.gzcal003 = ''
LET g_master_multi_table_t.gzcal004 = ''
 
            END IF
            #因應離開單頭後已寫入資料庫, 若重新回到單頭則視為修改
            #因此需於此處開啟/關閉欄位
            CALL azzi600_set_entry(p_cmd)
            #add-point:資料輸入前 name="input.m.before_input"
            CALL azzi600_set_no_entry(p_cmd)
            #190401-00028#1 add-S
            IF p_cmd = 'a' AND NOT cl_null(g_topind) AND g_topind <> 'sd' AND g_dgenv = 's' THEN
               LET g_gzca_m.gzca004 = '8'
               CALL azzi600_gzca004_def_gzca001(g_gzca_m.gzca004)
                  RETURNING g_gzca_m.gzca001 
               DISPLAY BY NAME g_gzca_m.gzca001
               CALL azzi600_set_no_entry(p_cmd)
               NEXT FIELD gzcal003
            END IF
            #190401-00028#1 add-E
            IF g_dgenv ='c' AND g_gzca_m.gzca004 = '7' THEN
               NEXT FIELD gzca001
            ELSE
               NEXT FIELD gzca004
            END IF
            #end add-point
            CALL azzi600_set_no_entry(p_cmd)
    
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca004
            #add-point:BEFORE FIELD gzca004 name="input.b.gzca004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca004
            
            #add-point:AFTER FIELD gzca004 name="input.a.gzca004"
            IF p_cmd = 'a'  THEN
               IF g_dgenv = 's' AND g_gzca_m.gzca004 = '7' THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "azz-00251"   #標準情況下不可以新增User自訂的系統分類碼！
                  LET g_errparam.popup  = TRUE
                  CALL cl_err()

                  NEXT FIELD gzca004
               END IF
               IF g_dgenv = 'c' AND g_gzca_m.gzca004 <> '7' THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "azz-00750"   #此為客製資料，不可修改或刪除！
                  LET g_errparam.popup  = TRUE
                  CALL cl_err()

                  NEXT FIELD gzca004
               END IF
               #190401-00028#1 add-S
               IF g_dgenv = 's' AND (cl_null(g_topind) OR g_topind = 'sd') AND g_gzca_m.gzca004 = '8' THEN
                  #标准情况下，不可以新增行业别的系统分类码
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "azz-11138"   #标准环境下，不可新增行业别的系统分类码。
                  LET g_errparam.popup  = TRUE
                  CALL cl_err()

                  NEXT FIELD gzca004
               END IF
               CALL azzi600_set_entry(p_cmd)
               CALL azzi600_set_no_entry(p_cmd)
               #190401-00028#1 add-E
               
               CALL azzi600_gzca004_def_gzca001(g_gzca_m.gzca004)
                  RETURNING g_gzca_m.gzca001 
               DISPLAY BY NAME g_gzca_m.gzca001
            END IF             
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzca004
            #add-point:ON CHANGE gzca004 name="input.g.gzca004"
            IF p_cmd = 'a' THEN
               CALL azzi600_gzca004_def_gzca001(g_gzca_m.gzca004)
                  RETURNING g_gzca_m.gzca001 
               DISPLAY BY NAME g_gzca_m.gzca001
            END IF            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca001
            #應用 a15 樣板自動產生(Version:3)
            #確認欄位值在特定區間內
            IF NOT cl_ap_chk_range(g_gzca_m.gzca001,"1","1","50000","1","azz-00087",1) THEN
               NEXT FIELD gzca001
            END IF 
 
 
 
            #add-point:AFTER FIELD gzca001 name="input.a.gzca001"
            #此段落由子樣板a05產生
            IF  NOT cl_null(g_gzca_m.gzca001) THEN 
               IF p_cmd = 'a' OR ( p_cmd = 'u' AND ( p_cmd = 'u' AND (g_gzca_m.gzca001 != g_gzca001_t ))) THEN 
                  IF NOT ap_chk_notDup("","SELECT COUNT(*) FROM gzca_t WHERE "||"gzca001 = '"||g_gzca_m.gzca001 ||"'",'std-00004',0) THEN 
                     NEXT FIELD CURRENT
                  END IF
                  IF NOT azzi600_chk_gzca001(g_gzca_m.gzca001,g_gzca_m.gzca004) THEN
                     NEXT FIELD CURRENT
                  END IF
               END IF
            END IF


            IF NOT cl_null(g_gzca_m.gzca001) THEN 
            END IF 

            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca001
            #add-point:BEFORE FIELD gzca001 name="input.b.gzca001"
            IF p_cmd = 'a' AND cl_null(g_gzca_m.gzca001) THEN
               CALL azzi600_gzca004_def_gzca001(g_gzca_m.gzca004)
                  RETURNING g_gzca_m.gzca001 
               DISPLAY BY NAME g_gzca_m.gzca001
            END IF  
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzca001
            #add-point:ON CHANGE gzca001 name="input.g.gzca001"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_gzca_m.gzca001
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'gzca001',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcal003
            
            #add-point:AFTER FIELD gzcal003 name="input.a.gzcal003"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcal003
            #add-point:BEFORE FIELD gzcal003 name="input.b.gzcal003"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcal003
            #add-point:ON CHANGE gzcal003 name="input.g.gzcal003"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcal004
            
            #add-point:AFTER FIELD gzcal004 name="input.a.gzcal004"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcal004
            #add-point:BEFORE FIELD gzcal004 name="input.b.gzcal004"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcal004
            #add-point:ON CHANGE gzcal004 name="input.g.gzcal004"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca002
            #add-point:BEFORE FIELD gzca002 name="input.b.gzca002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca002
            
            #add-point:AFTER FIELD gzca002 name="input.a.gzca002"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzca002
            #add-point:ON CHANGE gzca002 name="input.g.gzca002"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzca003
            #add-point:BEFORE FIELD gzca003 name="input.b.gzca003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzca003
            
            #add-point:AFTER FIELD gzca003 name="input.a.gzca003"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzca003
            #add-point:ON CHANGE gzca003 name="input.g.gzca003"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcastus
            #add-point:BEFORE FIELD gzcastus name="input.b.gzcastus"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcastus
            
            #add-point:AFTER FIELD gzcastus name="input.a.gzcastus"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcastus
            #add-point:ON CHANGE gzcastus name="input.g.gzcastus"
            
            #END add-point 
 
 
 #欄位檢查
                  #Ctrlp:input.c.gzca004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzca004
            #add-point:ON ACTION controlp INFIELD gzca004 name="input.c.gzca004"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzca001
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzca001
            #add-point:ON ACTION controlp INFIELD gzca001 name="input.c.gzca001"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzcal003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcal003
            #add-point:ON ACTION controlp INFIELD gzcal003 name="input.c.gzcal003"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzcal004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcal004
            #add-point:ON ACTION controlp INFIELD gzcal004 name="input.c.gzcal004"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzca002
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzca002
            #add-point:ON ACTION controlp INFIELD gzca002 name="input.c.gzca002"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzca003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzca003
            #add-point:ON ACTION controlp INFIELD gzca003 name="input.c.gzca003"
            
            #END add-point
 
 
         #Ctrlp:input.c.gzcastus
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcastus
            #add-point:ON ACTION controlp INFIELD gzcastus name="input.c.gzcastus"
            
            #END add-point
 
 
 #欄位開窗
            
         AFTER INPUT
            IF INT_FLAG THEN
               EXIT DIALOG
            END IF
 
            #CALL cl_err_collect_show()      #錯誤訊息統整顯示
            #CALL cl_showmsg()
            DISPLAY BY NAME g_gzca_m.gzca001
                        
            #add-point:單頭INPUT後 name="input.head.after_input"
            
            #end add-point
                        
            IF p_cmd <> 'u' THEN
    
               CALL s_transaction_begin()
               
               #add-point:單頭新增前 name="input.head.b_insert"
               
               #end add-point
               
               #190412-00022 ---start---
               #資料所有者與資料所有部門改為呼叫FUNCTION取得
               LET lp_js = util.JSON.stringify(g_gzca_m)
               CALL cl_auth_belong_data(lp_js,"gzca_t") RETURNING g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp
               #190412-00022 --- end ---
 
               INSERT INTO gzca_t (gzca004,gzca001,gzca002,gzca003,gzcastus,gzcaownid,gzcaowndp,gzcacrtid,gzcacrtdp,gzcacrtdt,gzcamodid,gzcamoddt)
               VALUES (g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt) 
               IF SQLCA.SQLCODE THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = "g_gzca_m:",SQLERRMESSAGE 
                  LET g_errparam.code = SQLCA.SQLCODE 
                  LET g_errparam.popup = TRUE 
                  CALL s_transaction_end('N','0')
                  CALL cl_err()
                  NEXT FIELD CURRENT
               END IF
               
               #add-point:單頭新增中 name="input.head.m_insert"
               
               #end add-point
               
               
                        INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_gzca_m.gzca001 = g_master_multi_table_t.gzcal001 AND
         g_gzca_m.gzcal003 = g_master_multi_table_t.gzcal003 AND 
         g_gzca_m.gzcal004 = g_master_multi_table_t.gzcal004  THEN
         ELSE 
            LET l_var_keys[01] = g_gzca_m.gzca001
            LET l_field_keys[01] = 'gzcal001'
            LET l_var_keys_bak[01] = g_master_multi_table_t.gzcal001
            LET l_var_keys[02] = g_dlang
            LET l_field_keys[02] = 'gzcal002'
            LET l_var_keys_bak[02] = g_dlang
            LET l_vars[01] = g_gzca_m.gzcal003
            LET l_fields[01] = 'gzcal003'
            LET l_vars[02] = g_gzca_m.gzcal004
            LET l_fields[02] = 'gzcal004'
            #161130-00056 ---modify start---
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'gzcal_t')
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
               
               #end add-point
               CALL s_transaction_end('Y','0') 
               
               IF l_cmd_t = 'r' AND p_cmd = 'a' THEN
                  CALL azzi600_detail_reproduce()
                  #因應特定程式需求, 重新刷新單身資料
                  CALL azzi600_b_fill()
                  CALL azzi600_b_fill2('0')
               END IF
               
               #add-point:單頭新增後 name="input.head.a_insert2"
               
               #end add-point
               
               LET g_master_insert = TRUE
               
               LET p_cmd = 'u'
            ELSE
               CALL s_transaction_begin()
            
               #add-point:單頭修改前 name="input.head.b_update"
               
               #end add-point
               
               #將遮罩欄位還原
               CALL azzi600_gzca_t_mask_restore('restore_mask_o')
               
               UPDATE gzca_t SET (gzca004,gzca001,gzca002,gzca003,gzcastus,gzcaownid,gzcaowndp,gzcacrtid,gzcacrtdp,gzcacrtdt,gzcamodid,gzcamoddt) = (g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp, 
                   g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt)
                WHERE  gzca001 = g_gzca001_t
 
               IF SQLCA.SQLCODE THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = "gzca_t:",SQLERRMESSAGE 
                  LET g_errparam.code = SQLCA.SQLCODE 
                  LET g_errparam.popup = TRUE 
                  CALL s_transaction_end('N','0')
                  CALL cl_err()
                  NEXT FIELD CURRENT
               END IF
               
               #add-point:單頭修改中 name="input.head.m_update"
               
               #end add-point
               
               
                        INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_gzca_m.gzca001 = g_master_multi_table_t.gzcal001 AND
         g_gzca_m.gzcal003 = g_master_multi_table_t.gzcal003 AND 
         g_gzca_m.gzcal004 = g_master_multi_table_t.gzcal004  THEN
         ELSE 
            LET l_var_keys[01] = g_gzca_m.gzca001
            LET l_field_keys[01] = 'gzcal001'
            LET l_var_keys_bak[01] = g_master_multi_table_t.gzcal001
            LET l_var_keys[02] = g_dlang
            LET l_field_keys[02] = 'gzcal002'
            LET l_var_keys_bak[02] = g_dlang
            LET l_vars[01] = g_gzca_m.gzcal003
            LET l_fields[01] = 'gzcal003'
            LET l_vars[02] = g_gzca_m.gzcal004
            LET l_fields[02] = 'gzcal004'
            #161130-00056 ---modify start---
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'gzcal_t')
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
               CALL azzi600_gzca_t_mask_restore('restore_mask_n')
               
               #修改歷程記錄(單頭修改)
               LET g_log1 = util.JSON.stringify(g_gzca_m_t)
               LET g_log2 = util.JSON.stringify(g_gzca_m)
               IF NOT cl_log_modified_record(g_log1,g_log2) THEN 
                  CALL s_transaction_end('N','0')
               ELSE
                  CALL s_transaction_end('Y','0')
               END IF
               
               #add-point:單頭修改後 name="input.head.a_update"
               
               #end add-point
            END IF
            
            LET g_master_commit = "Y"
            LET g_gzca001_t = g_gzca_m.gzca001
 
            
      END INPUT
   
 
{</section>}
 
{<section id="azzi600.input.body" type="s" >}
   
      #Page1 預設值產生於此處
      INPUT ARRAY g_gzcb_d FROM s_detail1.*
          ATTRIBUTE(COUNT = g_rec_b,WITHOUT DEFAULTS, #MAXCOUNT = g_max_rec,
                  INSERT ROW = l_allow_insert, 
                  DELETE ROW = l_allow_delete,
                  APPEND ROW = l_allow_insert)
 
         #自訂ACTION(detail_input,page_1)
         
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION update_item
            LET g_action_choice="update_item"
            IF cl_auth_chk_act("update_item") THEN
               
               #add-point:ON ACTION update_item name="input.detail_input.page1.update_item"
               IF azzi600_detail_modify_chk(g_gzcb_d[l_ac].gzcb002,g_gzcb_d[l_ac].gzcb013) THEN
                  IF  NOT cl_null(g_gzca_m.gzca001) AND NOT cl_null(g_gzcb_d[l_ac].gzcb002) THEN 
                      CALL n_gzcbl(g_gzca_m.gzca001,g_gzcb_d[l_ac].gzcb002)
                      INITIALIZE g_ref_fields TO NULL 
                      LET g_ref_fields[1] = g_gzca_m.gzca001
                      LET g_ref_fields[2] = g_gzcb_d[l_ac].gzcb002
                      CALL ap_ref_array2(g_ref_fields," SELECT gzcbl004,gzcbl005,gzcbl006 FROM gzcbl_t WHERE gzcbl001 = ? AND gzcbl002 = ? AND gzcbl003 = '"||g_dlang||"'","") RETURNING g_rtn_fields 
                      LET g_gzcb_d[l_ac].gzcbl004 = g_rtn_fields[1] 
                      LET g_gzcb_d[l_ac].gzcbl005 = g_rtn_fields[2]
                      LET g_gzcb_d[l_ac].gzcbl006 = g_rtn_fields[3]                    
                      DISPLAY BY NAME g_gzcb_d[l_ac].gzcbl004,g_gzcb_d[l_ac].gzcbl005,g_gzcb_d[l_ac].gzcbl006    
                  END IF
               END IF 
               #END add-point
            END IF
 
 
 
 
         
         BEFORE INPUT
            #add-point:資料輸入前 name="input.body.before_input2"
            
            #end add-point
            IF g_insert = 'Y' AND NOT cl_null(g_insert) THEN 
              CALL FGL_SET_ARR_CURR(g_gzcb_d.getLength()+1) 
              LET g_insert = 'N' 
           END IF 
 
            CALL azzi600_b_fill() #ver:82
            #如果一直都在單身1則控制筆數位置
            IF g_loc = 'm' AND g_rec_b != 0 THEN
               CALL FGL_SET_ARR_CURR(g_idx_group.getValue("'1',"))
            END IF
            LET g_loc = 'm'
            LET g_rec_b = g_gzcb_d.getLength()
            #add-point:資料輸入前 name="input.d.before_input"
            
            #end add-point
         
         BEFORE ROW
            #add-point:modify段before row2 name="input.body.before_row2"
            
            #end add-point  
            LET l_insert = FALSE
            LET l_cmd = ''
            LET l_ac_t = l_ac 
            LET l_ac = ARR_CURR()
            LET g_detail_idx = l_ac
            LET g_detail_idx_list[1] = l_ac
            LET g_current_page = 1
            
            LET l_lock_sw = 'N'            #DEFAULT
            LET l_n = ARR_COUNT()
            DISPLAY l_ac TO FORMONLY.idx
         
            CALL s_transaction_begin()
            OPEN azzi600_cl USING g_gzca_m.gzca001
            IF SQLCA.SQLCODE THEN   #(ver:78)
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = "OPEN azzi600_cl:",SQLERRMESSAGE 
               LET g_errparam.code = SQLCA.SQLCODE   #(ver:78)
               LET g_errparam.popup = TRUE 
               CLOSE azzi600_cl
               CALL s_transaction_end('N','0')
               CALL cl_err()
               RETURN
            END IF
 
            #200804-00006 ---start---
            FETCH azzi600_cl
            IF SQLCA.SQLCODE AND SQLCA.SQLCODE <> 100 THEN
               INITIALIZE g_errparam TO NULL
               LET g_errparam.extend = "FETCH azzi600_cl:",SQLERRMESSAGE
               LET g_errparam.code = SQLCA.SQLCODE
               LET g_errparam.popup = TRUE
               CLOSE azzi600_cl
               #PostgreSQL需額外重新開啟, 無論主程式子程式都須關閉
               CALL s_transaction_end('N','0')
               CALL s_transaction_begin()
               CALL cl_err()
               RETURN
            END IF
            #200804-00006 --- end ---
            
            LET g_rec_b = g_gzcb_d.getLength()
            
            IF g_rec_b >= l_ac 
               AND g_gzcb_d[l_ac].gzcb002 IS NOT NULL
 
            THEN
               LET l_cmd='u'
               LET g_gzcb_d_t.* = g_gzcb_d[l_ac].*  #BACKUP
               LET g_gzcb_d_o.* = g_gzcb_d[l_ac].*  #BACKUP
               CALL azzi600_set_entry_b(l_cmd)
               #add-point:modify段after_set_entry_b name="input.body.after_set_entry_b"
               
               #end add-point  
               CALL azzi600_set_no_entry_b(l_cmd)
               IF NOT azzi600_lock_b("gzcb_t","'1'") THEN
                  LET l_lock_sw='Y'
               ELSE
                  FETCH azzi600_bcl INTO g_gzcb_d[l_ac].gzcb002,g_gzcb_d[l_ac].gzcb013,g_gzcb_d[l_ac].gzcb012,g_gzcb_d[l_ac].gzcb015,g_gzcb_d[l_ac].gzcb003,g_gzcb_d[l_ac].gzcb004,g_gzcb_d[l_ac].gzcb005,g_gzcb_d[l_ac].gzcb006,g_gzcb_d[l_ac].gzcb007,g_gzcb_d[l_ac].gzcb008,g_gzcb_d[l_ac].gzcb009,g_gzcb_d[l_ac].gzcb010, 
                      g_gzcb_d[l_ac].gzcb011,g_gzcb_d[l_ac].gzcb014
                  IF SQLCA.SQLCODE THEN
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = g_gzcb_d_t.gzcb002,":",SQLERRMESSAGE 
                     LET g_errparam.code = SQLCA.SQLCODE 
                     LET g_errparam.popup = TRUE 
                     CALL cl_err()
                     LET l_lock_sw = "Y"
                  END IF
                  
                  #遮罩相關處理
                  LET g_gzcb_d_mask_o[l_ac].* =  g_gzcb_d[l_ac].*
                  CALL azzi600_gzcb_t_mask()
                  LET g_gzcb_d_mask_n[l_ac].* =  g_gzcb_d[l_ac].*
                  
                  LET g_bfill = "N"
                  CALL azzi600_show()
                  LET g_bfill = "Y"
                  
                  CALL cl_show_fld_cont()
               END IF
            ELSE
               LET l_cmd='a'
            END IF
            #add-point:modify段before row name="input.body.before_row"
             IF l_cmd = 'u' THEN
                INITIALIZE g_ref_fields TO NULL
                LET g_ref_fields[1] = g_gzca_m.gzca001
                LET g_ref_fields[2] = g_gzcb_d[l_ac].gzcb002
                CALL ap_ref_array2(g_ref_fields," SELECT gzcbl004,gzcbl005 FROM gzcbl_t WHERE gzcbl001 = ? AND gzcbl002 = ? AND gzcbl003 = '"||g_dlang||"'","") RETURNING g_rtn_fields
                LET g_gzcb_d[l_ac].gzcbl004 = g_rtn_fields[1]
                LET g_gzcb_d[l_ac].gzcbl005 = g_rtn_fields[2]
                DISPLAY BY NAME g_gzcb_d[l_ac].gzcbl004
                DISPLAY BY NAME g_gzcb_d[l_ac].gzcbl005
             END IF  
             
            IF g_gzca_m.gzca001=13 OR g_gzca_m.gzca001=17 OR g_gzca_m.gzca001=50 THEN
               LET g_gzcb_d[l_ac].gzcb005=azzi600_get_gzzq004(g_gzcb_d[l_ac].gzcb004)               
            END IF
            #end add-point  
            #其他table資料備份(確定是否更改用)
            
LET g_detail_multi_table_t.gzcbl001 = g_gzca_m.gzca001
LET g_detail_multi_table_t.gzcbl002 = g_gzcb_d[l_ac].gzcb002
LET g_detail_multi_table_t.gzcbl003 = g_dlang
LET g_detail_multi_table_t.gzcbl004 = g_gzcb_d[l_ac].gzcbl004
LET g_detail_multi_table_t.gzcbl005 = g_gzcb_d[l_ac].gzcbl005
LET g_detail_multi_table_t.gzcbl006 = g_gzcb_d[l_ac].gzcbl006
 
            #其他table進行lock
            
            INITIALIZE l_var_keys TO NULL 
            INITIALIZE l_field_keys TO NULL 
            INITIALIZE g_errparam TO NULL   #161130-00056
            LET l_field_keys[01] = 'gzcbl001'
            LET l_var_keys[01] = g_gzca_m.gzca001
            LET l_field_keys[02] = 'gzcbl002'
            LET l_var_keys[02] = g_gzcb_d[l_ac].gzcb002
            LET l_field_keys[03] = 'gzcbl003'
            LET l_var_keys[03] = g_dlang
            IF NOT cl_multitable_lock(l_var_keys,l_field_keys,'gzcbl_t') THEN
               RETURN 
            END IF 
 
            CALL azzi600_idx_chk()   #(ver:83)
        
         BEFORE INSERT  
            
            IF s_transaction_chk("N",0) THEN
               CALL s_transaction_begin()
            END IF
            #241107-00025 ---start---
            TRY
               OPEN azzi600_cl USING g_gzca_m.gzca001
            CATCH
            END TRY
            TRY
               #鎖住將被更改或取消的資料
               FETCH azzi600_cl
            CATCH
            END TRY
            #241107-00025 --- end ---
            LET l_insert = TRUE
            LET l_n = ARR_COUNT()
            LET l_cmd = 'a'
            CALL azzi600_idx_chk()   #(ver:83)
            INITIALIZE g_gzcb_d[l_ac].* TO NULL 
            INITIALIZE g_gzcb_d_t.* TO NULL 
            INITIALIZE g_gzcb_d_o.* TO NULL 
            #公用欄位給值(單身)
            
            #自定義預設值
                  LET g_gzcb_d[l_ac].gzcb013 = "s"
 
            #add-point:modify段before備份 name="input.body.insert.before_bak"
            
            #end add-point
            LET g_gzcb_d_t.* = g_gzcb_d[l_ac].*     #新輸入資料
            LET g_gzcb_d_o.* = g_gzcb_d[l_ac].*     #新輸入資料
            CALL cl_show_fld_cont()
            CALL azzi600_set_entry_b(l_cmd)
            #add-point:modify段after_set_entry_b name="input.body.insert.after_set_entry_b"
            
            #end add-point
            CALL azzi600_set_no_entry_b(l_cmd)
            IF lb_reproduce THEN
               LET lb_reproduce = FALSE
               LET g_gzcb_d[li_reproduce_target].* = g_gzcb_d[li_reproduce].*
 
               LET g_gzcb_d[li_reproduce_target].gzcb002 = NULL
 
            END IF
            
LET g_detail_multi_table_t.gzcbl001 = g_gzca_m.gzca001
LET g_detail_multi_table_t.gzcbl002 = g_gzcb_d[l_ac].gzcb002
LET g_detail_multi_table_t.gzcbl003 = g_dlang
LET g_detail_multi_table_t.gzcbl004 = g_gzcb_d[l_ac].gzcbl004
LET g_detail_multi_table_t.gzcbl005 = g_gzcb_d[l_ac].gzcbl005
LET g_detail_multi_table_t.gzcbl006 = g_gzcb_d[l_ac].gzcbl006
 
            #add-point:modify段before insert name="input.body.before_insert"
            IF g_dgenv ='c' THEN
               LET g_gzcb_d[l_ac].gzcb013 = "c"
            END IF 
            SELECT MAX(gzcb012)+10 INTO g_gzcb_d[l_ac].gzcb012
              FROM gzcb_t
             WHERE gzcb001 = g_gzca_m.gzca001
            IF cl_null(g_gzcb_d[l_ac].gzcb012) THEN LET g_gzcb_d[l_ac].gzcb012 = 10 END IF
            LET  g_gzcb_d[l_ac].gzcb012 = g_gzcb_d[l_ac].gzcb012 USING "&&&&"
            #end add-point  
  
         AFTER INSERT
            LET l_insert = FALSE
            IF INT_FLAG THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CALL cl_err()
               LET INT_FLAG = 0
               CANCEL INSERT
            END IF
               
            #add-point:單身新增 name="input.body.b_a_insert"
            
            #end add-point
               
            LET l_count = 1  
            SELECT COUNT(1) INTO l_count FROM gzcb_t 
             WHERE  gzcb001 = g_gzca_m.gzca001
 
               AND gzcb002 = g_gzcb_d[l_ac].gzcb002
 
                
            #資料未重複, 插入新增資料
            IF l_count = 0 THEN 
               #add-point:單身新增前 name="input.body.b_insert"
               
               #end add-point
            
               #同步新增到同層的table
                              INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_gzca_m.gzca001
               LET gs_keys[2] = g_gzcb_d[g_detail_idx].gzcb002
               CALL azzi600_insert_b('gzcb_t',gs_keys,"'1'")
                           
               #add-point:單身新增後 name="input.body.a_insert"
               
               #end add-point
            ELSE    
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = 'INSERT' 
               LET g_errparam.code = "std-00006" 
               LET g_errparam.popup = TRUE 
               INITIALIZE g_gzcb_d[l_ac].* TO NULL
               CALL s_transaction_end('N','0')
               CALL cl_err()
               CANCEL INSERT
            END IF
 
            IF SQLCA.SQLCODE THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = "gzcb_t:",SQLERRMESSAGE 
               LET g_errparam.code = SQLCA.SQLCODE 
               LET g_errparam.popup = TRUE 
               CALL s_transaction_end('N','0')                    
               CALL cl_err()
               CANCEL INSERT
            ELSE
               #先刷新資料
               #CALL azzi600_b_fill()
               #資料多語言用-增/改
                        INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE l_var_keys_bak TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_gzca_m.gzca001 = g_detail_multi_table_t.gzcbl001 AND
         g_gzcb_d[l_ac].gzcb002 = g_detail_multi_table_t.gzcbl002 AND
         g_gzcb_d[l_ac].gzcbl004 = g_detail_multi_table_t.gzcbl004 AND
         g_gzcb_d[l_ac].gzcbl005 = g_detail_multi_table_t.gzcbl005 AND
         g_gzcb_d[l_ac].gzcbl006 = g_detail_multi_table_t.gzcbl006 THEN
         ELSE 
            LET l_var_keys[01] = g_gzca_m.gzca001
            LET l_field_keys[01] = 'gzcbl001'
            LET l_var_keys_bak[01] = g_detail_multi_table_t.gzcbl001
            LET l_var_keys[02] = g_gzcb_d[l_ac].gzcb002
            LET l_field_keys[02] = 'gzcbl002'
            LET l_var_keys_bak[02] = g_detail_multi_table_t.gzcbl002
            LET l_var_keys[03] = g_dlang
            LET l_field_keys[03] = 'gzcbl003'
            LET l_var_keys_bak[03] = g_detail_multi_table_t.gzcbl003
            LET l_vars[01] = g_gzcb_d[l_ac].gzcbl004
            LET l_fields[01] = 'gzcbl004'
            LET l_vars[02] = g_gzcb_d[l_ac].gzcbl005
            LET l_fields[02] = 'gzcbl005'
            LET l_vars[03] = g_gzcb_d[l_ac].gzcbl006
            LET l_fields[03] = 'gzcbl006'
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'gzcbl_t')
            #161130-00056 ---start---
            IF NOT cl_null(g_errparam.code) THEN
               LET g_err_rec = 'Y'
            END IF
            #161130-00056 --- end ---
         END IF 
 
               #161130-00056 ---start---
         IF g_err_rec = 'Y' THEN
            CALL s_transaction_end('N','0')
            LET g_err_rec = 'N'
            CANCEL INSERT
         END IF
         #161130-00056 --- end ---   #161130-00056 add
               #add-point:input段-after_insert name="input.body.a_insert2"
               INSERT INTO gzcbl_t VALUES(g_gzca_m.gzca001,g_gzcb_d[l_ac].gzcb002,g_dlang,g_gzcb_d[l_ac].gzcbl004,g_gzcb_d[l_ac].gzcbl005)
               #end add-point
               CALL s_transaction_end('Y','0')
               #ERROR 'INSERT O.K'
               LET g_rec_b = g_rec_b + 1
            END IF
              
         BEFORE DELETE                            #是否取消單身
            IF l_cmd = 'a' THEN
               LET l_cmd='d'
               #add-point:單身刪除後(=d) name="input.body.after_delete_d"
               
               #end add-point
            ELSE
               #add-point:單身刪除前 name="input.body.b_delete_ask"
               
               #end add-point 
               IF NOT cl_ask_del_detail() THEN
                  CANCEL DELETE
               END IF
               IF l_lock_sw = "Y" THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = "" 
                  LET g_errparam.code = -263 
                  LET g_errparam.popup = TRUE 
                  CALL cl_err()
                  CANCEL DELETE
               END IF
               
               #add-point:單身刪除前 name="input.body.b_delete"
               IF g_dgenv ='c'  AND g_gzcb_d[l_ac].gzcb013 = 's' THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = "" 
                  LET g_errparam.code   = "azz-00051"
                  LET g_errparam.popup  = TRUE 
                  CALL cl_err()
 
                  CANCEL DELETE
               END IF               
              #15/07/15 Sarah add 
               IF g_dgenv ='s'  AND g_gzcb_d[l_ac].gzcb013 = 'c' THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "azz-00750"
                  LET g_errparam.popup  = TRUE
                  CALL cl_err()

                  CANCEL DELETE
               END IF
              #15/07/15 Sarah add
              
              #設定g_chkparam.*的參數前，先將其初始化，避免之前設定遺留的參數值造成影響。
                  INITIALIZE g_chkparam.* TO NULL
                  #設定g_chkparam.*的參數
                  LET g_chkparam.arg1 = g_gzca_m.gzca001
                  LET g_chkparam.arg2 = g_gzcb_d_t.gzcb002
                  #呼叫檢查存在並帶值的library
                  IF cl_chk_exist("v_dzep011") THEN
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code = "azz-00283" #因預設值已使用不可以修改或刪除，如果要修改或刪除，請取消預設值設定
                     LET g_errparam.extend = ""
                     LET g_errparam.popup = TRUE
                     CALL cl_err()
                     CANCEL DELETE                   
                  END IF
#               #若SCC已經有使用,則不可刪除
#               IF NOT azzi600_scc_use_chk('d',g_gzca_m.gzca001,g_gzcb_d_t.gzcb002) THEN
#                  CANCEL DELETE
#               END IF
               #end add-point 
               
               #取得該筆資料key值
               INITIALIZE gs_keys TO NULL
               LET gs_keys[01] = g_gzca_m.gzca001
 
               LET gs_keys[gs_keys.getLength()+1] = g_gzcb_d_t.gzcb002
 
            
               #刪除同層單身
               IF NOT azzi600_delete_b('gzcb_t',gs_keys,"'1'") THEN
                  CALL s_transaction_end('N','0')
                  CLOSE azzi600_bcl
                  CANCEL DELETE
               END IF
    
               #刪除下層單身
               IF NOT azzi600_key_delete_b(gs_keys,'gzcb_t') THEN
                  CALL s_transaction_end('N','0')
                  CLOSE azzi600_bcl
                  CANCEL DELETE
               END IF
               
               #刪除多語言
               
                  INITIALIZE l_var_keys_bak TO NULL 
                  INITIALIZE l_field_keys TO NULL 
                  INITIALIZE g_errparam TO NULL    #161130-00056
                  LET l_field_keys[01] = 'gzcbl001'
                  LET l_var_keys_bak[01] = g_detail_multi_table_t.gzcbl001
                  LET l_field_keys[02] = 'gzcbl002'
                  LET l_var_keys_bak[02] = g_detail_multi_table_t.gzcbl002
                  CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'gzcbl_t')
                  #161130-00056 ---start---
                  IF NOT cl_null(g_errparam.code) THEN
                     LET g_err_rec = 'Y'
                  END IF
                  #161130-00056 --- end ---
 
               
                  #161130-00056 ---start---
                  IF g_err_rec = 'Y' THEN
                     CALL s_transaction_end('N','0')
                     CLOSE azzi600_bcl
                     LET g_err_rec = 'N'
                     CANCEL DELETE
                  END IF
                  #161130-00056 --- end ---   #161130-00056 add
               
               #add-point:單身刪除中 name="input.body.m_delete"
               
               #end add-point 
               
               CALL s_transaction_end('Y','0')
               CLOSE azzi600_bcl
            
               LET g_rec_b = g_rec_b-1
               #add-point:單身刪除後 name="input.body.a_delete"
               
               #end add-point
               LET l_count = g_gzcb_d.getLength()
               
               #add-point:單身刪除後(<>d) name="input.body.after_delete"
               
               #end add-point
            END IF
 
         AFTER DELETE
            #如果是最後一筆
            IF l_ac = (g_gzcb_d.getLength() + 1) THEN
               CALL FGL_SET_ARR_CURR(l_ac-1)
            END IF
 
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb002
            #add-point:BEFORE FIELD gzcb002 name="input.b.page1.gzcb002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb002
            
            #add-point:AFTER FIELD gzcb002 name="input.a.page1.gzcb002"
            #此段落由子樣板a05產生
            IF  NOT cl_null(g_gzca_m.gzca001) AND NOT cl_null(g_gzcb_d[l_ac].gzcb002) THEN 
               IF l_cmd = 'a' OR ( l_cmd = 'u' AND ( l_cmd = 'u' AND (g_gzca_m.gzca001 != g_gzca001_t OR g_gzcb_d[l_ac].gzcb002 != g_gzcb_d_t.gzcb002))) THEN 
                  IF NOT ap_chk_notDup("","SELECT COUNT(*) FROM gzcb_t WHERE "||"gzcb001 = '"||g_gzca_m.gzca001 ||"' AND "|| "gzcb002 = '"||g_gzcb_d[l_ac].gzcb002 ||"'",'std-00004',0) THEN 
                     NEXT FIELD CURRENT
                  END IF
                  
                  IF l_cmd = 'u' AND (g_gzca_m.gzca001 != g_gzca001_t OR g_gzcb_d[l_ac].gzcb002 != g_gzcb_d_t.gzcb002) THEN 
                     #設定g_chkparam.*的參數前，先將其初始化，避免之前設定遺留的參數值造成影響。
                     INITIALIZE g_chkparam.* TO NULL
                     #設定g_chkparam.*的參數
                     LET g_chkparam.arg1 = g_gzca_m.gzca001
                     LET g_chkparam.arg2 = g_gzcb_d_t.gzcb002
                     #呼叫檢查存在並帶值的library
                     IF cl_chk_exist("v_dzep011") THEN
                        INITIALIZE g_errparam TO NULL
                        LET g_errparam.code = "azz-00283" #因預設值已使用不可以修改或刪除，如果要修改或刪除，請取消預設值設定
                        LET g_errparam.extend = ""
                        LET g_errparam.popup = TRUE
                        CALL cl_err()
                        NEXT FIELD CURRENT                     
                     END IF
                  END IF 
               END IF
            END IF


            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb002
            #add-point:ON CHANGE gzcb002 name="input.g.page1.gzcb002"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcbl004
            
            #add-point:AFTER FIELD gzcbl004 name="input.a.page1.gzcbl004"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcbl004
            #add-point:BEFORE FIELD gzcbl004 name="input.b.page1.gzcbl004"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcbl004
            #add-point:ON CHANGE gzcbl004 name="input.g.page1.gzcbl004"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcbl005
            
            #add-point:AFTER FIELD gzcbl005 name="input.a.page1.gzcbl005"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcbl005
            #add-point:BEFORE FIELD gzcbl005 name="input.b.page1.gzcbl005"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcbl005
            #add-point:ON CHANGE gzcbl005 name="input.g.page1.gzcbl005"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcbl006
            
            #add-point:AFTER FIELD gzcbl006 name="input.a.page1.gzcbl006"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcbl006
            #add-point:BEFORE FIELD gzcbl006 name="input.b.page1.gzcbl006"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcbl006
            #add-point:ON CHANGE gzcbl006 name="input.g.page1.gzcbl006"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb013
            #add-point:BEFORE FIELD gzcb013 name="input.b.page1.gzcb013"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb013
            
            #add-point:AFTER FIELD gzcb013 name="input.a.page1.gzcb013"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb013
            #add-point:ON CHANGE gzcb013 name="input.g.page1.gzcb013"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb012
            #add-point:BEFORE FIELD gzcb012 name="input.b.page1.gzcb012"
 
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb012
            
            #add-point:AFTER FIELD gzcb012 name="input.a.page1.gzcb012"
            IF NOT cl_null(g_gzcb_d[l_ac].gzcb012) THEN 
               IF l_cmd = 'a' OR ( l_cmd = 'u' AND ( l_cmd = 'u' AND (g_gzcb_d[l_ac].gzcb012 <> g_gzcb_d_t.gzcb012))) THEN 
                  LET l_cnt = 0
                  SELECT COUNT(*) INTO l_cnt FROM gzcb_t WHERE gzcb001 =g_gzca_m.gzca001 AND gzcb012 = g_gzcb_d[l_ac].gzcb012
                  IF l_cnt > 0 THEN 
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code = 'std-00004'
                     LET g_errparam.extend = g_gzcb_d[l_ac].gzcb012
                     LET g_errparam.popup = FALSE
                     CALL cl_err()

                     LET g_gzcb_d[l_ac].gzcb012 = g_gzcb_d_t.gzcb012
                     NEXT FIELD CURRENT
                  END IF
               END IF
            END IF
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb012
            #add-point:ON CHANGE gzcb012 name="input.g.page1.gzcb012"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb003
            #add-point:BEFORE FIELD gzcb003 name="input.b.page1.gzcb003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb003
            
            #add-point:AFTER FIELD gzcb003 name="input.a.page1.gzcb003"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb003
            #add-point:ON CHANGE gzcb003 name="input.g.page1.gzcb003"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb004
            #add-point:BEFORE FIELD gzcb004 name="input.b.page1.gzcb004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb004
            
            #add-point:AFTER FIELD gzcb004 name="input.a.page1.gzcb004"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb004
            #add-point:ON CHANGE gzcb004 name="input.g.page1.gzcb004"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb005
            #add-point:BEFORE FIELD gzcb005 name="input.b.page1.gzcb005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb005
            
            #add-point:AFTER FIELD gzcb005 name="input.a.page1.gzcb005"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb005
            #add-point:ON CHANGE gzcb005 name="input.g.page1.gzcb005"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb006
            #add-point:BEFORE FIELD gzcb006 name="input.b.page1.gzcb006"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb006
            
            #add-point:AFTER FIELD gzcb006 name="input.a.page1.gzcb006"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb006
            #add-point:ON CHANGE gzcb006 name="input.g.page1.gzcb006"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb007
            #add-point:BEFORE FIELD gzcb007 name="input.b.page1.gzcb007"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb007
            
            #add-point:AFTER FIELD gzcb007 name="input.a.page1.gzcb007"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb007
            #add-point:ON CHANGE gzcb007 name="input.g.page1.gzcb007"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb008
            #add-point:BEFORE FIELD gzcb008 name="input.b.page1.gzcb008"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb008
            
            #add-point:AFTER FIELD gzcb008 name="input.a.page1.gzcb008"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb008
            #add-point:ON CHANGE gzcb008 name="input.g.page1.gzcb008"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb009
            #add-point:BEFORE FIELD gzcb009 name="input.b.page1.gzcb009"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb009
            
            #add-point:AFTER FIELD gzcb009 name="input.a.page1.gzcb009"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb009
            #add-point:ON CHANGE gzcb009 name="input.g.page1.gzcb009"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb010
            #add-point:BEFORE FIELD gzcb010 name="input.b.page1.gzcb010"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb010
            
            #add-point:AFTER FIELD gzcb010 name="input.a.page1.gzcb010"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb010
            #add-point:ON CHANGE gzcb010 name="input.g.page1.gzcb010"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb011
            #add-point:BEFORE FIELD gzcb011 name="input.b.page1.gzcb011"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb011
            
            #add-point:AFTER FIELD gzcb011 name="input.a.page1.gzcb011"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb011
            #add-point:ON CHANGE gzcb011 name="input.g.page1.gzcb011"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD gzcb014
            #add-point:BEFORE FIELD gzcb014 name="input.b.page1.gzcb014"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD gzcb014
            
            #add-point:AFTER FIELD gzcb014 name="input.a.page1.gzcb014"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE gzcb014
            #add-point:ON CHANGE gzcb014 name="input.g.page1.gzcb014"
            
            #END add-point 
 
 
 
                  #Ctrlp:input.c.page1.gzcb002
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb002
            #add-point:ON ACTION controlp INFIELD gzcb002 name="input.c.page1.gzcb002"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcbl004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcbl004
            #add-point:ON ACTION controlp INFIELD gzcbl004 name="input.c.page1.gzcbl004"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcbl005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcbl005
            #add-point:ON ACTION controlp INFIELD gzcbl005 name="input.c.page1.gzcbl005"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcbl006
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcbl006
            #add-point:ON ACTION controlp INFIELD gzcbl006 name="input.c.page1.gzcbl006"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb013
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb013
            #add-point:ON ACTION controlp INFIELD gzcb013 name="input.c.page1.gzcb013"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb012
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb012
            #add-point:ON ACTION controlp INFIELD gzcb012 name="input.c.page1.gzcb012"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb003
            #add-point:ON ACTION controlp INFIELD gzcb003 name="input.c.page1.gzcb003"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb004
            #add-point:ON ACTION controlp INFIELD gzcb004 name="input.c.page1.gzcb004"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb005
            #add-point:ON ACTION controlp INFIELD gzcb005 name="input.c.page1.gzcb005"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb006
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb006
            #add-point:ON ACTION controlp INFIELD gzcb006 name="input.c.page1.gzcb006"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb007
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb007
            #add-point:ON ACTION controlp INFIELD gzcb007 name="input.c.page1.gzcb007"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb008
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb008
            #add-point:ON ACTION controlp INFIELD gzcb008 name="input.c.page1.gzcb008"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb009
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb009
            #add-point:ON ACTION controlp INFIELD gzcb009 name="input.c.page1.gzcb009"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb010
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb010
            #add-point:ON ACTION controlp INFIELD gzcb010 name="input.c.page1.gzcb010"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb011
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb011
            #add-point:ON ACTION controlp INFIELD gzcb011 name="input.c.page1.gzcb011"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.gzcb014
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD gzcb014
            #add-point:ON ACTION controlp INFIELD gzcb014 name="input.c.page1.gzcb014"
            
            #END add-point
 
 
 
 
         ON ROW CHANGE
            IF INT_FLAG THEN
               LET INT_FLAG = 0
               LET g_gzcb_d[l_ac].* = g_gzcb_d_t.*
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CLOSE azzi600_bcl
               CALL s_transaction_end('N','0')
               CALL cl_err()
               EXIT DIALOG 
            END IF
              
            IF l_lock_sw = 'Y' THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = g_gzcb_d[l_ac].gzcb002 
               LET g_errparam.code = -263 
               LET g_errparam.popup = TRUE 
               CALL cl_err()
               LET g_gzcb_d[l_ac].* = g_gzcb_d_t.*
               EXIT DIALOG   #210416-00007
            ELSE
            
               #add-point:單身修改前 name="input.body.b_update"
               
               #end add-point
               
               #寫入修改者/修改日期資訊(單身)
               
      
               #將遮罩欄位還原
               CALL azzi600_gzcb_t_mask_restore('restore_mask_o')
      
               UPDATE gzcb_t SET (gzcb001,gzcb002,gzcb013,gzcb012,gzcb015,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb014) = (g_gzca_m.gzca001,g_gzcb_d[l_ac].gzcb002,g_gzcb_d[l_ac].gzcb013,g_gzcb_d[l_ac].gzcb012,g_gzcb_d[l_ac].gzcb015,g_gzcb_d[l_ac].gzcb003,g_gzcb_d[l_ac].gzcb004, 
                   g_gzcb_d[l_ac].gzcb005,g_gzcb_d[l_ac].gzcb006,g_gzcb_d[l_ac].gzcb007,g_gzcb_d[l_ac].gzcb008,g_gzcb_d[l_ac].gzcb009,g_gzcb_d[l_ac].gzcb010,g_gzcb_d[l_ac].gzcb011,g_gzcb_d[l_ac].gzcb014)
                WHERE  gzcb001 = g_gzca_m.gzca001 
 
                  AND gzcb002 = g_gzcb_d_t.gzcb002 #項次   
 
                  
               #add-point:單身修改中 name="input.body.m_update"
               
               #end add-point
               CASE
                  WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
                     LET g_gzcb_d[l_ac].* = g_gzcb_d_t.*
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "gzcb_t" 
                     LET g_errparam.code = "std-00009" 
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')
                     CALL cl_err()
                     EXIT DIALOG   #210416-00007
                     
                  WHEN SQLCA.SQLCODE #其他錯誤
                     LET g_gzcb_d[l_ac].* = g_gzcb_d_t.*  
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "gzcb_t:",SQLERRMESSAGE 
                     LET g_errparam.code = SQLCA.SQLCODE 
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')
                     CALL cl_err()                   
                     EXIT DIALOG   #210416-00007
                     
                  OTHERWISE
                     #資料多語言用-增/改
                              INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE l_var_keys_bak TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_gzca_m.gzca001 = g_detail_multi_table_t.gzcbl001 AND
         g_gzcb_d[l_ac].gzcb002 = g_detail_multi_table_t.gzcbl002 AND
         g_gzcb_d[l_ac].gzcbl004 = g_detail_multi_table_t.gzcbl004 AND
         g_gzcb_d[l_ac].gzcbl005 = g_detail_multi_table_t.gzcbl005 AND
         g_gzcb_d[l_ac].gzcbl006 = g_detail_multi_table_t.gzcbl006 THEN
         ELSE 
            LET l_var_keys[01] = g_gzca_m.gzca001
            LET l_field_keys[01] = 'gzcbl001'
            LET l_var_keys_bak[01] = g_detail_multi_table_t.gzcbl001
            LET l_var_keys[02] = g_gzcb_d[l_ac].gzcb002
            LET l_field_keys[02] = 'gzcbl002'
            LET l_var_keys_bak[02] = g_detail_multi_table_t.gzcbl002
            LET l_var_keys[03] = g_dlang
            LET l_field_keys[03] = 'gzcbl003'
            LET l_var_keys_bak[03] = g_detail_multi_table_t.gzcbl003
            LET l_vars[01] = g_gzcb_d[l_ac].gzcbl004
            LET l_fields[01] = 'gzcbl004'
            LET l_vars[02] = g_gzcb_d[l_ac].gzcbl005
            LET l_fields[02] = 'gzcbl005'
            LET l_vars[03] = g_gzcb_d[l_ac].gzcbl006
            LET l_fields[03] = 'gzcbl006'
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'gzcbl_t')
            #161130-00056 ---start---
            IF NOT cl_null(g_errparam.code) THEN
               LET g_err_rec = 'Y'
            END IF
            #161130-00056 --- end ---
         END IF 
 
                     #161130-00056 ---start---
         IF g_err_rec = 'Y' THEN
            LET g_gzcb_d[l_ac].* = g_gzcb_d_t.*
            CALL s_transaction_end('N','0')
            LET g_err_rec = 'N'
            EXIT DIALOG   #210416-00007
         END IF
         #161130-00056 --- end ---   #161130-00056 add
                                    INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_gzca_m.gzca001
               LET gs_keys_bak[1] = g_gzca001_t
               LET gs_keys[2] = g_gzcb_d[g_detail_idx].gzcb002
               LET gs_keys_bak[2] = g_gzcb_d_t.gzcb002
               CALL azzi600_update_b('gzcb_t',gs_keys,gs_keys_bak,"'1'")
               END CASE
 
                #210416-00007 樣板新增add-point ---start---
                #add-point:單身修改後，遮罩還原前 name="input.body.a_update_b_mask"
                
                #end add-point
                #210416-00007 樣板新增add-point --- end ---
 
               #將遮罩欄位進行遮蔽
               CALL azzi600_gzcb_t_mask_restore('restore_mask_n')
               
               #判斷key是否有改變
               INITIALIZE gs_keys TO NULL
               IF NOT(g_gzcb_d[g_detail_idx].gzcb002 = g_gzcb_d_t.gzcb002 
 
                  ) THEN
                  LET gs_keys[01] = g_gzca_m.gzca001
 
                  LET gs_keys[gs_keys.getLength()+1] = g_gzcb_d_t.gzcb002
 
                  CALL azzi600_key_update_b(gs_keys,'gzcb_t')
               END IF
               
               #修改歷程記錄(單身修改)
               LET g_log1 = util.JSON.stringify(g_gzca_m),util.JSON.stringify(g_gzcb_d_t)
               LET g_log2 = util.JSON.stringify(g_gzca_m),util.JSON.stringify(g_gzcb_d[l_ac])
               IF NOT cl_log_modified_record_d(g_log1,g_log2) THEN 
                  CALL s_transaction_end('N','0')
                  EXIT DIALOG   #210416-00007
               END IF
               
               #add-point:單身修改後 name="input.body.a_update"
                
               #end add-point
 
            END IF
            
         AFTER ROW
            #add-point:單身after_row name="input.body.after_row"
            
            #end add-point
            CALL azzi600_unlock_b("gzcb_t","'1'")
            CALL s_transaction_end('Y','0')
            #其他table進行unlock
            #add-point:單身after_row2 name="input.body.after_row2"
            
            #end add-point
              
         AFTER INPUT
            #add-point:input段after input  name="input.body.after_input"
            
            #end add-point
 
         ON ACTION cut_and_paste
            ERROR "IN CUT AND PASTE MODE!"
            START DIALOG azzi600_control_list1   #241203-00009 modify
            WHILE fgl_eventLoop()
            END WHILE
            ERROR ""
 
         ON ACTION controlo    
            IF l_insert THEN
               #170920-00028 ---modify start---
               #新增判斷是否有上一筆資料可供複製
               IF l_ac_t <= 0 OR l_ac_t IS NULL THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "adz-01032"
                  LET g_errparam.popup  = TRUE
                  CALL cl_err()
               ELSE
                  LET li_reproduce = l_ac_t
                  LET li_reproduce_target = l_ac
                  LET g_gzcb_d[li_reproduce_target].* = g_gzcb_d[li_reproduce].*
 
                  LET g_gzcb_d[li_reproduce_target].gzcb002 = NULL
 
               END IF
               #170920-00028 --- modify end ---
            ELSE
               CALL FGL_SET_ARR_CURR(g_gzcb_d.getLength()+1)
               LET lb_reproduce = TRUE
               LET li_reproduce = l_ac
               LET li_reproduce_target = g_gzcb_d.getLength()+1
            END IF
            #(ver:84) ---start---
            #add-point:input段單身複製  name="input.body.controlo"
            
            #end add-point
            #(ver:84) --- end ---
            
         #ON ACTION cancel
         #   LET INT_FLAG = 1
         #   LET g_detail_idx = 1
         #   EXIT DIALOG 
 
      END INPUT
      
 
      
 
 
 
 
{</section>}
 
{<section id="azzi600.input.other" type="s" >}
      
      #add-point:自定義input name="input.more_input"
      
      #end add-point
    
      BEFORE DIALOG 
         #CALL cl_err_collect_init()    
         #add-point:input段before dialog name="input.before_dialog"
         
         #end add-point    
         #重新導回資料到正確位置上
         CALL DIALOG.setCurrentRow("s_detail1",g_idx_group.getValue("'1',"))      
 
         #新增時強制從單頭開始填
         IF p_cmd = 'a' THEN
            #add-point:input段next_field name="input.next_field"
            
            #end add-point  
            NEXT FIELD gzca001 #170906-00011#1
         ELSE
            CASE g_aw
               WHEN "s_detail1"
                  NEXT FIELD gzcb002 #170906-00011#1
 
               #add-point:input段modify_detail  name="input.modify_detail.other"
               
               #end add-point  
            END CASE
         END IF
      
      AFTER DIALOG
         #add-point:input段after_dialog name="input.after_dialog"
         
         #end add-point    
         
      ON ACTION controlf
         CALL cl_set_focus_form(ui.Interface.getRootNode()) RETURNING g_fld_name,g_frm_name
         CALL cl_fldhelp(g_frm_name,g_fld_name,g_lang)
 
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
         #add-point:input段accept  name="input.accept"
         
         #end add-point    
         ACCEPT DIALOG
        
      ON ACTION cancel      #在dialog button (放棄)
         #add-point:input段cancel name="input.cancel"
         
         #end add-point  
         LET INT_FLAG = TRUE 
         LET g_detail_idx  = 1
         LET g_detail_idx2 = 1
         #各個page指標
         LET g_detail_idx_list[1] = 1 
 
         CALL g_curr_diag.setCurrentRow("s_detail1",1)    
 
         EXIT DIALOG
 
      ON ACTION close       #在dialog 右上角 (X)
         #add-point:input段close name="input.close"
         
         #end add-point  
         LET INT_FLAG = TRUE 
         EXIT DIALOG
 
      ON ACTION exit        #toolbar 離開
         #add-point:input段exit name="input.exit"
         
         #end add-point
         LET INT_FLAG = TRUE 
         LET g_detail_idx  = 1
         LET g_detail_idx2 = 1
         #各個page指標
         LET g_detail_idx_list[1] = 1 
 
         CALL g_curr_diag.setCurrentRow("s_detail1",1)    
 
         EXIT DIALOG
 
      #交談指令共用ACTION
      &include "common_action.4gl" 
         CONTINUE DIALOG 
   END DIALOG
    
   #add-point:input段after input  name="input.after_input"
   
   #end add-point    
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.show" type="s" >}
#+ 單頭資料重新顯示及單身資料重抓
PRIVATE FUNCTION azzi600_show() RETURNS ()   #200213-00032
   #add-point:show段define(客製用) name="show.define_customerization"
   
   #end add-point  
   DEFINE l_ac_t    LIKE type_t.num10
   #add-point:show段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="show.define"
   
   #end add-point  
   
   #add-point:Function前置處理 name="show.before"
   
   #end add-point
   
   
   
   IF g_bfill = "Y" THEN
      CALL azzi600_b_fill() #單身填充
      CALL azzi600_b_fill2('0') #單身填充
   END IF
     
   #帶出公用欄位reference值
   #應用 a12 樣板自動產生(Version:4)
 
 
 
   
   #顯示followup圖示
   #應用 a48 樣板自動產生(Version:3)
   CALL azzi600_set_pk_array()
   #add-point:ON ACTION agendum name="show.follow_pic"
   
   #END add-point
   CALL cl_user_overview_set_follow_pic()
  
 
 
 
   
   LET l_ac_t = l_ac
   
   #讀入ref值(單頭)
   #add-point:show段reference name="show.head.reference"
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = g_gzca_m.gzca001
   CALL ap_ref_array2(g_ref_fields," SELECT gzcal003,gzcal004 FROM gzcal_t WHERE gzcal001 = ? AND gzcal002 = '"||g_dlang||"'","") RETURNING g_rtn_fields 
   LET g_gzca_m.gzcal003 = g_rtn_fields[1] 
   LET g_gzca_m.gzcal004 = g_rtn_fields[2] 
   DISPLAY BY NAME g_gzca_m.gzcal003,g_gzca_m.gzcal004
            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzca_m.gzcaownid
            CALL ap_ref_array2(g_ref_fields,"SELECT ooag011 FROM ooag_t WHERE ooagent='"||g_enterprise||"' AND ooag001=? ","") RETURNING g_rtn_fields
            LET g_gzca_m.gzcaownid_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_gzca_m.gzcaownid_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzca_m.gzcaowndp
            CALL ap_ref_array2(g_ref_fields,"SELECT ooefl003 FROM ooefl_t WHERE ooeflent='"||g_enterprise||"' AND ooefl001=? AND ooefl002='"||g_dlang||"'","") RETURNING g_rtn_fields
            LET g_gzca_m.gzcaowndp_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_gzca_m.gzcaowndp_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzca_m.gzcacrtid
            CALL ap_ref_array2(g_ref_fields,"SELECT ooag011 FROM ooag_t WHERE ooagent='"||g_enterprise||"' AND ooag001=? ","") RETURNING g_rtn_fields
            LET g_gzca_m.gzcacrtid_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_gzca_m.gzcacrtid_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzca_m.gzcacrtdp
            CALL ap_ref_array2(g_ref_fields,"SELECT ooefl003 FROM ooefl_t WHERE ooeflent='"||g_enterprise||"' AND ooefl001=? AND ooefl002='"||g_dlang||"'","") RETURNING g_rtn_fields
            LET g_gzca_m.gzcacrtdp_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_gzca_m.gzcacrtdp_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_gzca_m.gzcamodid
            CALL ap_ref_array2(g_ref_fields,"SELECT ooag011 FROM ooag_t WHERE ooagent='"||g_enterprise||"' AND ooag001=? ","") RETURNING g_rtn_fields
            LET g_gzca_m.gzcamodid_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_gzca_m.gzcamodid_desc

   #end add-point
   
   #遮罩相關處理
   LET g_gzca_m_mask_o.* =  g_gzca_m.*
   CALL azzi600_gzca_t_mask()
   LET g_gzca_m_mask_n.* =  g_gzca_m.*
   
   #將資料輸出到畫面上
   DISPLAY BY NAME g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzcal003,g_gzca_m.gzcal004,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaownid_desc,g_gzca_m.gzcaowndp,g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdp_desc, 
       g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamodid_desc,g_gzca_m.gzcamoddt
   
   #顯示狀態(stus)圖片
         #應用 a21 樣板自動產生(Version:3)
	  #根據當下狀態碼顯示圖片
      CASE g_gzca_m.gzcastus 
         WHEN "N"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
         WHEN "Y"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
         
      END CASE
 
 
 
   
   #讀入ref值(單身)
   FOR l_ac = 1 TO g_gzcb_d.getLength()
      #add-point:show段單身reference name="show.body.reference"
   INITIALIZE g_ref_fields TO NULL 
   LET g_ref_fields[1] = g_gzca_m.gzca001
   LET g_ref_fields[2] = g_gzcb_d[l_ac].gzcb002
   CALL ap_ref_array2(g_ref_fields," SELECT gzcbl004,gzcbl005,gzcbl006 FROM gzcbl_t WHERE gzcbl001 = ? AND gzcbl002 = ? AND gzcbl003 = '"||g_dlang||"'","") RETURNING g_rtn_fields 
   LET g_gzcb_d[l_ac].gzcbl004 = g_rtn_fields[1] 
   LET g_gzcb_d[l_ac].gzcbl005 = g_rtn_fields[2]
   LET g_gzcb_d[l_ac].gzcbl006 = g_rtn_fields[3]   
   DISPLAY BY NAME g_gzcb_d[l_ac].gzcbl004,g_gzcb_d[l_ac].gzcbl005,g_gzcb_d[l_ac].gzcbl006
      #end add-point
   END FOR
   
 
   
    
   
   #add-point:show段other name="show.other"
   
   #end add-point  
   
   LET l_ac = l_ac_t
   
   #移動上下筆可以連動切換資料
   CALL cl_show_fld_cont()     
 
   CALL azzi600_detail_show()
 
   #add-point:show段之後 name="show.after"
   
   #end add-point
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.detail_show" type="s" >}
#+ 第二階單身reference
PRIVATE FUNCTION azzi600_detail_show() RETURNS ()   #200213-00032
   #add-point:detail_show段define(客製用) name="detail_show.define_customerization"
   
   #end add-point  
   #add-point:detail_show段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="detail_show.define"
   
   #end add-point  
   
   #add-point:Function前置處理 name="detail_show.before"
   
   #end add-point
   
   #add-point:detail_show段之後 name="detail_show.after"
   
   #end add-point
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.reproduce" type="s" >}
#+ 資料複製
PRIVATE FUNCTION azzi600_reproduce() RETURNS ()   #200213-00032
   #add-point:reproduce段define(客製用) name="reproduce.define_customerization"
   
   #end add-point   
   DEFINE l_newno     LIKE gzca_t.gzca001 
   DEFINE l_oldno     LIKE gzca_t.gzca001 
 
   DEFINE l_master    RECORD LIKE gzca_t.* #此變數樣板目前無使用
   DEFINE l_detail    RECORD LIKE gzcb_t.* #此變數樣板目前無使用
 
 
   DEFINE l_cnt       LIKE type_t.num10
   #add-point:reproduce段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="reproduce.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="reproduce.pre_function"
   
   #end add-point
   
   #切換畫面
   IF g_main_hidden THEN
      CALL gfrm_curr.setElementHidden("mainlayout",0)
      CALL gfrm_curr.setElementHidden("worksheet",1)
      LET g_main_hidden = 0
   END IF
   
   LET g_master_insert = FALSE
   
   IF g_gzca_m.gzca001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF
    
   LET g_gzca001_t = g_gzca_m.gzca001
 
    
   LET g_gzca_m.gzca001 = ""
 
 
   CALL cl_set_head_visible("","YES")
 
   #公用欄位給予預設值
   #應用 a14 樣板自動產生(Version:5)    
      #公用欄位新增給值  
      LET g_gzca_m.gzcaownid = g_user
      LET g_gzca_m.gzcaowndp = g_dept
      LET g_gzca_m.gzcacrtid = g_user
      LET g_gzca_m.gzcacrtdp = g_dept 
      LET g_gzca_m.gzcacrtdt = cl_get_current()
      LET g_gzca_m.gzcamodid = g_user
      LET g_gzca_m.gzcamoddt = cl_get_current()
      LET g_gzca_m.gzcastus = 'Y'
 
 
 
   
   CALL s_transaction_begin()
   
   #add-point:複製輸入前 name="reproduce.head.b_input"
   LET g_gzca_m.gzcastus = "Y"
   IF g_dgenv ='s' THEN
      LET g_gzca_m.gzca002 = 'Y'
   ELSE
      LET g_gzca_m.gzca002 = 'N'
      LET g_gzca_m.gzca004 = '7'   #7.User自定
   END IF
   #end add-point
   
   #顯示狀態(stus)圖片
         #應用 a21 樣板自動產生(Version:3)
	  #根據當下狀態碼顯示圖片
      CASE g_gzca_m.gzcastus 
         WHEN "N"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/inactive.png")
         WHEN "Y"
            CALL gfrm_curr.setElementImage("statechange", "stus/32/active.png")
         
      END CASE
 
 
 
   
   #清空key欄位的desc
   
   
   CALL azzi600_input("r")
   
   IF INT_FLAG AND NOT g_master_insert THEN
      LET INT_FLAG = 0
      DISPLAY g_detail_cnt  TO FORMONLY.h_count    #總筆數
      DISPLAY g_current_idx TO FORMONLY.h_index    #當下筆數
      LET INT_FLAG = 0
      INITIALIZE g_gzca_m.* TO NULL
      INITIALIZE g_gzcb_d TO NULL
 
      #add-point:複製取消後 name="reproduce.cancel"
      
      #end add-point
      CALL azzi600_show()
      CALL azzi600_idx_chk()   #(ver:83)
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = '' 
      LET g_errparam.code = 9001 
      LET g_errparam.popup = FALSE 
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
   
   #根據資料狀態切換action狀態
   CALL cl_set_act_visible("statechange,modify,modify_detail,delete,reproduce", TRUE)
   CALL azzi600_set_act_visible()   
   CALL azzi600_set_act_no_visible()
   
   #將新增的資料併入搜尋條件中
   LET g_gzca001_t = g_gzca_m.gzca001
 
   
   #組合新增資料的條件
   LET g_add_browse = " ",
                      " gzca001 = '", g_gzca_m.gzca001, "' "
 
   #填到最後面
   LET g_current_idx = g_browser.getLength() + 1
   CALL azzi600_browser_fill("")
   
   DISPLAY g_browser_cnt TO FORMONLY.h_count    #總筆數
   DISPLAY g_current_idx TO FORMONLY.h_index    #當下筆數
   CALL cl_navigator_setting(g_current_idx, g_browser_cnt)
   
   #add-point:完成複製段落後 name="reproduce.after_reproduce"
   
   #end add-point
   
   CALL azzi600_idx_chk()
   
   LET g_data_owner = g_gzca_m.gzcaownid      
   LET g_data_dept  = g_gzca_m.gzcaowndp
   LET g_data_crtid = g_gzca_m.gzcacrtid   #180201-00054
   LET g_data_crtdp = g_gzca_m.gzcacrtdp   #180201-00054
   
   #功能已完成,通報訊息中心
   CALL azzi600_msgcentre_notify('reproduce')
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.detail_reproduce" type="s" >}
#+ 單身自動複製
PRIVATE FUNCTION azzi600_detail_reproduce() RETURNS ()   #200213-00032
   #add-point:delete段define(客製用) name="detail_reproduce.define_customerization"
   
   #end add-point    
   DEFINE ls_sql      STRING
   DEFINE ld_date     DATETIME YEAR TO SECOND
   DEFINE l_detail    RECORD LIKE gzcb_t.* #此變數樣板目前無使用
 
 
   #add-point:delete段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="detail_reproduce.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="detail_reproduce.pre_function"
   
   #end add-point
   
   CALL s_transaction_begin()
   
   LET ld_date = cl_get_current()
   
   DROP TABLE azzi600_detail
   
   #add-point:單身複製前1 name="detail_reproduce.body.table1.b_insert"
   
   #end add-point
   
   #CREATE TEMP TABLE
   SELECT * FROM gzcb_t
    WHERE  gzcb001 = g_gzca001_t
 
    INTO TEMP azzi600_detail
 
   #將key修正為調整後   
   UPDATE azzi600_detail 
      #更新key欄位
      SET gzcb001 = g_gzca_m.gzca001
 
      #更新共用欄位
      
 
   #add-point:單身修改前 name="detail_reproduce.body.table1.b_update"
   IF g_dgenv = 'c' THEN
      UPDATE azzi600_detail
         SET gzcb013 = 'c'
   END IF
   #end add-point                                       
  
   #將資料塞回原table   
   INSERT INTO gzcb_t SELECT * FROM azzi600_detail
   
   IF SQLCA.SQLCODE THEN
      #180110-00034 ---start---
      #add-point:錯誤時處理 name="detail_reproduce.body.table1.rollback"
      
      #end add-point
      CALL s_transaction_end('N','0')
      #180110-00034 --- end ---
 
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "reproduce:",SQLERRMESSAGE 
      LET g_errparam.code = SQLCA.SQLCODE 
      LET g_errparam.popup = TRUE 
      CALL cl_err()
      RETURN
   END IF
   
   #add-point:單身複製中1 name="detail_reproduce.body.table1.m_insert"
   
   #end add-point
   
   #刪除TEMP TABLE
   DROP TABLE azzi600_detail
   
   #add-point:單身複製後1 name="detail_reproduce.body.table1.a_insert"
   
   #end add-point
 
 
   
 
   
   #多語言複製段落
      #應用 a38 樣板自動產生(Version:8)
   #單身多語言複製
   DROP TABLE azzi600_detail_lang
   
   #add-point:單身複製前1 name="detail_reproduce.body.lang0.b_insert"
   
   #end add-point
   
   #CREATE TEMP TABLE & INSERT 
   SELECT * FROM gzcbl_t 
    WHERE  gzcbl001 = g_gzca001_t
 
     INTO TEMP azzi600_detail_lang
 
   #將key修正為調整後   
   UPDATE azzi600_detail_lang 
      #更新key欄位
      SET gzcbl001 = g_gzca_m.gzca001
 
  
   #add-point:單身修改前 name="detail_reproduce.body.lang0.b_update"
   
   #end add-point   
 
   #避免因殘留的新key資料影響寫入, 先進行刪除動作 
   DELETE FROM gzcbl_t
    WHERE  gzcbl001 = g_gzca_m.gzca001
 
 
   #將資料塞回原table   
   INSERT INTO gzcbl_t SELECT * FROM azzi600_detail_lang
   
   IF SQLCA.sqlcode THEN
      #180110-00034 ---start---
      #add-point:錯誤時處理 name="detail_reproduce.body.lang0.rollback"
      
      #end add-point
 
      CALL s_transaction_end('N','0')
      #180110-00034 --- end ---
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "reproduce" 
      LET g_errparam.code   = SQLCA.sqlcode 
      LET g_errparam.popup  = TRUE 
      CALL cl_err()
 
      RETURN
   END IF
   
   #add-point:單身複製中1 name="detail_reproduce.lang0.table1.m_insert"
   
   #end add-point
   
   #刪除TEMP TABLE
   DROP TABLE azzi600_detail_lang
   
   #add-point:單身複製後1 name="detail_reproduce.lang0.table1.a_insert"
   
   #end add-point
 
 
 
   
   CALL s_transaction_end('Y','0')
   
   #已新增完, 調整資料內容(修改時使用)
   LET g_gzca001_t = g_gzca_m.gzca001
 
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.delete" type="s" >}
#+ 資料刪除
PRIVATE FUNCTION azzi600_delete() RETURNS ()   #200213-00032
   #add-point:delete段define(客製用) name="delete.define_customerization"
   
   #end add-point     
   DEFINE  l_var_keys      DYNAMIC ARRAY OF STRING
   DEFINE  l_field_keys    DYNAMIC ARRAY OF STRING
   DEFINE  l_vars          DYNAMIC ARRAY OF STRING
   DEFINE  l_fields        DYNAMIC ARRAY OF STRING
   DEFINE  l_var_keys_bak  DYNAMIC ARRAY OF STRING
   #add-point:delete段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="delete.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="delete.pre_function"
   
   #end add-point
   
   IF g_gzca_m.gzca001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF
   
   LET g_master_multi_table_t.gzcal001 = g_gzca_m.gzca001
LET g_master_multi_table_t.gzcal003 = g_gzca_m.gzcal003
LET g_master_multi_table_t.gzcal004 = g_gzca_m.gzcal004
 
   
   CALL s_transaction_begin()
 
   OPEN azzi600_cl USING g_gzca_m.gzca001
   IF SQLCA.SQLCODE THEN   #(ver:78)
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "OPEN azzi600_cl:",SQLERRMESSAGE 
      LET g_errparam.code = SQLCA.SQLCODE   #(ver:78)
      LET g_errparam.popup = TRUE 
      CLOSE azzi600_cl
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
 
   #241107-00025 ---start---
   FETCH azzi600_cl
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = "FETCH azzi600_cl:",SQLERRMESSAGE
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CLOSE azzi600_cl
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
   #241107-00025 --- end ---
 
   #顯示最新的資料
   EXECUTE azzi600_master_referesh USING g_gzca_m.gzca001 INTO g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt,g_gzca_m.gzcaownid_desc, 
       g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp_desc,g_gzca_m.gzcamodid_desc
   
   
   #檢查是否允許此動作
   IF NOT azzi600_action_chk() THEN
      CALL s_transaction_end('N','0')
      RETURN
   END IF
   
   #遮罩相關處理
   LET g_gzca_m_mask_o.* =  g_gzca_m.*
   CALL azzi600_gzca_t_mask()
   LET g_gzca_m_mask_n.* =  g_gzca_m.*
   
   CALL azzi600_show()
   
   #add-point:delete段before ask name="delete.before_ask"
   #若SCC已經有使用,則不可刪除
   IF NOT azzi600_scc_use_chk('d',g_gzca_m.gzca001,'') THEN
      CALL s_transaction_end('N','0')
      RETURN
   END IF
   #end add-point 
 
   IF cl_ask_del_master() THEN              #確認一下
   
      #add-point:單頭刪除前 name="delete.head.b_delete"
      IF g_dgenv ='c' THEN
         IF g_gzca_m.gzca002 = 'Y' THEN
            INITIALIZE g_errparam TO NULL
            LET g_errparam.code = 'azz-00050'
            LET g_errparam.extend = ''
            LET g_errparam.popup = TRUE
            CALL cl_err()

            RETURN
         END IF
      END IF
      #end add-point   
      
      #應用 a47 樣板自動產生(Version:4)
      #刪除相關文件
      CALL azzi600_set_pk_array()
      #add-point:相關文件刪除前 name="delete.befroe.related_document_remove"
      
      #end add-point   
      CALL cl_doc_remove()  
 
 
 
  
  
      #資料備份
      LET g_gzca001_t = g_gzca_m.gzca001
 
 
      DELETE FROM gzca_t
       WHERE  gzca001 = g_gzca_m.gzca001
 
       
      #add-point:單頭刪除中 name="delete.head.m_delete"
      
      #end add-point
       
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = g_gzca_m.gzca001,":",SQLERRMESSAGE  
         LET g_errparam.code = SQLCA.SQLCODE 
         LET g_errparam.popup = FALSE 
         CALL s_transaction_end('N','0')
         CALL cl_err()
         RETURN
      END IF
      
      #add-point:單頭刪除後 name="delete.head.a_delete"
      DELETE FROM gzcal_t
       WHERE gzcal001=g_gzca_m.gzca001
      IF SQLCA.sqlcode THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = SQLCA.sqlcode
         LET g_errparam.extend = "gzcal_t"
         LET g_errparam.popup = FALSE
         CALL cl_err()
 
         CALL s_transaction_end('N','0')
         RETURN
      END IF
      #end add-point
  
      #add-point:單身刪除前 name="delete.body.b_delete"
      
      #end add-point
      
      DELETE FROM gzcb_t
       WHERE  gzcb001 = g_gzca_m.gzca001
 
 
      #add-point:單身刪除中 name="delete.body.m_delete"
      
      #end add-point
         
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "gzcb_t:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE 
         LET g_errparam.popup = FALSE 
         CALL s_transaction_end('N','0')
         CALL cl_err()
         RETURN
      END IF    
 
      #add-point:單身刪除後 name="delete.body.a_delete"
      DELETE FROM gzcbl_t
       WHERE gzcbl001=g_gzca_m.gzca001
      IF SQLCA.sqlcode THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = SQLCA.sqlcode
         LET g_errparam.extend = "gzcbl_t"
         LET g_errparam.popup = FALSE
         CALL cl_err()
 
         CALL s_transaction_end('N','0')
         RETURN
      END IF
      #end add-point
      
            
                                                               
 
 
 
      
      #修改歷程記錄(刪除)
      LET g_log1 = util.JSON.stringify(g_gzca_m)   #(ver:78)
      IF NOT cl_log_modified_record(g_log1,'') THEN    #(ver:78)
         CLOSE azzi600_cl
         CALL s_transaction_end('N','0')
         RETURN
      END IF
             
      CLEAR FORM
      CALL g_gzcb_d.clear() 
 
     
      CALL azzi600_ui_browser_refresh()  
      #CALL azzi600_ui_headershow()  
      #CALL azzi600_ui_detailshow()
 
      #add-point:多語言刪除 name="delete.lang.before_delete"
      
      #end add-point
      
      #單頭多語言刪除
      INITIALIZE l_var_keys_bak TO NULL 
   INITIALIZE l_field_keys   TO NULL 
   INITIALIZE g_errparam TO NULL   #161130-00056
   LET l_var_keys_bak[01] = g_master_multi_table_t.gzcal001
   LET l_field_keys[01] = 'gzcal001'
   CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'gzcal_t')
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
         #161130-00056 --- end ---   #161130-00056 add
      
      #單身多語言刪除
               INITIALIZE l_var_keys_bak TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE g_errparam TO NULL   #161130-00056
         LET l_field_keys[01] = 'gzcbl001'
         LET l_var_keys_bak[01] = g_gzca_m.gzca001
         CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'gzcbl_t')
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
         #161130-00056 --- end ---
   #161130-00056 add
 
   
      #add-point:多語言刪除 name="delete.lang.delete"
      
      #end add-point
      
      #清空單頭資料
      INITIALIZE g_gzca_m.* TO NULL   #180420-00043
 
      IF g_browser_cnt > 0 THEN 
         #CALL azzi600_browser_fill("")
         CALL azzi600_fetch('P')
         DISPLAY g_browser_cnt TO FORMONLY.h_count   #總筆數的顯示
         DISPLAY g_browser_cnt TO FORMONLY.b_count   #總筆數的顯示
      ELSE
         CLEAR FORM
      END IF
      
      CALL s_transaction_end('Y','0')
   ELSE
      CALL s_transaction_end('N','0')
   END IF
 
   CLOSE azzi600_cl
 
   #功能已完成,通報訊息中心
   CALL azzi600_msgcentre_notify('delete')
    
END FUNCTION
 
{</section>}
 
{<section id="azzi600.b_fill" type="s" >}
#+ 單身陣列填充
PRIVATE FUNCTION azzi600_b_fill() RETURNS ()   #200213-00032
   #add-point:b_fill段define(客製用) name="b_fill.define_customerization"
   
   #end add-point     
   DEFINE p_wc2      STRING
   DEFINE li_idx     LIKE type_t.num10
   #add-point:b_fill段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="b_fill.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="b_fill.pre_function"
   
   #end add-point
   
   #清空第一階單身
   CALL g_gzcb_d.clear()
 
 
   #add-point:b_fill段sql_before name="b_fill.sql_before"
 
   #end add-point
   
   #判斷是否填充
   IF azzi600_fill_chk(1) THEN
      #切換上下筆時不重組SQL
      #若有觸發條件(g_wc2)異動的任何行為都需添加在下方條件中,避免條件無正常刷新 ver:81
      IF (g_action_choice = "query" OR cl_null(g_action_choice) OR g_action_choice = "queryplan" OR 
          g_action_choice = "insert" OR g_action_choice = "modify" OR g_action_choice = "reproduce" ) #ver:81 #ver:82
      #add-point:b_fill段long_sql_if name="b_fill.long_sql_if"
      
      #end add-point
      THEN
         LET g_sql = "SELECT  DISTINCT gzcb002,gzcb013,gzcb012,gzcb015,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb014  FROM gzcb_t",   
                     " INNER JOIN gzca_t ON  gzca001 = gzcb001 ",
 
                     #" LEFT JOIN gzcbl_t ON gzca001 = gzcbl001 AND gzcb002 = gzcbl002 AND gzcbl003 = '",g_dlang,"'",
                     
                     " LEFT JOIN gzcbl_t ON gzca001 = gzcbl001 AND gzcb002 = gzcbl002 AND gzcbl003 = '",g_dlang,"'",
                     #下層單身所需的join條件
 
                     
                     " WHERE gzcb001=?"
         LET g_sql = cl_sql_add_mask(g_sql)              #遮蔽特定資料
         #add-point:b_fill段sql_before name="b_fill.body.fill_sql"
         
         #end add-point
         IF NOT cl_null(g_wc2_table1) THEN
            LET g_sql = g_sql CLIPPED, " AND ", g_wc2_table1 CLIPPED
         END IF
         
         #子單身的WC
         
         
         LET g_sql = g_sql, " ORDER BY gzcb_t.gzcb002"
         
         #add-point:單身填充控制 name="b_fill.sql"
      LET g_sql = "SELECT  DISTINCT gzcb002,gzcb013,gzcb012,gzcb015,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,",
                  "        gzcb008,gzcb009,gzcb010,gzcb011,gzcb014",
                  "  FROM gzcb_t",   
                  " INNER JOIN gzca_t ON gzca001 = gzcb001 ",
                  " LEFT JOIN gzcbl_t ON gzca001 = gzcbl001 AND gzcb002 = gzcbl002 AND gzcbl003 = '",g_lang,"'",
                  " WHERE gzcb001=?"
 
      IF NOT cl_null(g_wc2_table1) THEN
         LET g_sql = g_sql CLIPPED, " AND ", g_wc2_table1 CLIPPED
      END IF
    


      LET g_sql = g_sql, " ORDER BY gzcb_t.gzcb012" #ODI-ORA#

         #end add-point
         
         LET g_sql = cl_sql_add_mask(g_sql)              #遮蔽特定資料
         PREPARE azzi600_pb FROM g_sql
         DECLARE b_fill_cs CURSOR FOR azzi600_pb
      END IF
      
      LET g_cnt = l_ac
      LET l_ac = 1
      
   #  OPEN b_fill_cs USING g_gzca_m.gzca001   #(ver:78)
                                               
      FOREACH b_fill_cs USING g_gzca_m.gzca001 INTO g_gzcb_d[l_ac].gzcb002,g_gzcb_d[l_ac].gzcb013,g_gzcb_d[l_ac].gzcb012,g_gzcb_d[l_ac].gzcb015,g_gzcb_d[l_ac].gzcb003,g_gzcb_d[l_ac].gzcb004,g_gzcb_d[l_ac].gzcb005,g_gzcb_d[l_ac].gzcb006,g_gzcb_d[l_ac].gzcb007,g_gzcb_d[l_ac].gzcb008,g_gzcb_d[l_ac].gzcb009, 
          g_gzcb_d[l_ac].gzcb010,g_gzcb_d[l_ac].gzcb011,g_gzcb_d[l_ac].gzcb014   #(ver:78)
         IF SQLCA.SQLCODE THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "FOREACH:",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE 
            LET g_errparam.popup = TRUE 
            CALL cl_err()
            EXIT FOREACH
         END IF
        
         #add-point:b_fill段資料填充 name="b_fill.fill"
         INITIALIZE g_ref_fields TO NULL
         LET g_ref_fields[1] = g_gzca_m.gzca001
         LET g_ref_fields[2] = g_gzcb_d[l_ac].gzcb002
         CALL ap_ref_array2(g_ref_fields," SELECT gzcbl004,gzcbl005 FROM gzcbl_t WHERE gzcbl001 = ? AND gzcbl002 = ? AND gzcbl003 = '"||g_dlang||"'","") RETURNING g_rtn_fields
         LET g_gzcb_d[l_ac].gzcbl004 = g_rtn_fields[1]
         LET g_gzcb_d[l_ac].gzcbl005 = g_rtn_fields[2]
         DISPLAY BY NAME g_gzcb_d[l_ac].gzcbl004
         DISPLAY BY NAME g_gzcb_d[l_ac].gzcbl005
         #抓取點擊狀態圖示時出現的popmenu上的ACTION動詞顯示在系統應用欄位三
         IF g_gzca_m.gzca001=13 OR g_gzca_m.gzca001=17 OR g_gzca_m.gzca001=50 THEN
            LET g_gzcb_d[l_ac].gzcb005=azzi600_get_gzzq004(g_gzcb_d[l_ac].gzcb004)            
         END IF
         #end add-point
      
         IF l_ac > g_max_rec THEN
            #若是因為切換畫面的話，不用再次顯示超過最大顯示筆數的訊息
            IF cl_null(g_action_choice) OR g_action_choice <> "ui_change" THEN   #190108-00038
               IF g_error_show = 1 THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = l_ac
                  LET g_errparam.code = 9035 
                  LET g_errparam.popup = TRUE 
                  CALL cl_err()
               END IF
            END IF   #190108-00038
            EXIT FOREACH
         END IF
         
         LET l_ac = l_ac + 1
      END FOREACH
      LET g_error_show = 0
   
   END IF
    
 
   
   #add-point:browser_fill段其他table處理 name="browser_fill.other_fill"
   
   #end add-point
   
   CALL g_gzcb_d.deleteElement(g_gzcb_d.getLength())
 
   
 
   LET l_ac = g_cnt
   LET g_cnt = 0  
   
   FREE azzi600_pb
 
   
   LET li_idx = l_ac
   
   #遮罩相關處理
   FOR l_ac = 1 TO g_gzcb_d.getLength()
      LET g_gzcb_d_mask_o[l_ac].* =  g_gzcb_d[l_ac].*
      CALL azzi600_gzcb_t_mask()
      LET g_gzcb_d_mask_n[l_ac].* =  g_gzcb_d[l_ac].*
   END FOR
   
 
   
   LET l_ac = li_idx
   
   CALL cl_ap_performance_next_end()
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.delete_b" type="s" >}
#+ 刪除單身後其他table連動
PRIVATE FUNCTION azzi600_delete_b(ps_table,ps_keys_bak,ps_page) RETURNS (INT)   #200213-00032
   #add-point:delete_b段define(客製用) name="delete_b.define_customerization"
   
   #end add-point     
   DEFINE ps_table    STRING
   DEFINE ps_page     STRING
   DEFINE ps_keys_bak DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group    STRING
   DEFINE li_idx      LIKE type_t.num10
   #add-point:delete_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="delete_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="delete_b.pre_function"
   
   #end add-point
   
#  LET g_update = TRUE  #200610-00021 mark
   
   #判斷是否是同一群組的table
   LET ls_group = "'1',"
   IF ls_group.getIndexOf(ps_page,1) > 0 THEN
      #add-point:delete_b段刪除前 name="delete_b.b_delete"
      
      #end add-point    
      DELETE FROM gzcb_t
       WHERE 
         gzcb001 = ps_keys_bak[1] AND gzcb002 = ps_keys_bak[2]
      #add-point:delete_b段刪除中 name="delete_b.m_delete"
      
      #end add-point    
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = ":",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE 
         LET g_errparam.popup = FALSE 
         CALL cl_err()
         RETURN FALSE
      END IF
      LET li_idx = g_detail_idx
      IF ps_page <> "'1'" THEN 
         CALL g_gzcb_d.deleteElement(li_idx) 
      END IF 
 
   END IF
   
 
   
 
   
   #add-point:delete_b段other name="delete_b.other"
   
   #end add-point  
   
   LET g_update = TRUE  #200610-00021
 
   RETURN TRUE
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.insert_b" type="s" >}
#+ 新增單身後其他table連動
PRIVATE FUNCTION azzi600_insert_b(ps_table,ps_keys,ps_page) RETURNS ()   #200213-00032
   #add-point:insert_b段define(客製用) name="insert_b.define_customerization"
   
   #end add-point     
   DEFINE ps_table    STRING
   DEFINE ps_page     STRING
   DEFINE ps_keys     DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group    STRING
   DEFINE ls_page     STRING
   DEFINE li_idx      LIKE type_t.num10
   #add-point:insert_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="insert_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="insert_b.pre_function"
   
   #end add-point
   
#  LET g_update = TRUE   #200610-00021 mark
   
   #判斷是否是同一群組的table
   LET ls_group = "'1',"
   IF ls_group.getIndexOf(ps_page,1) > 0 THEN
      #add-point:insert_b段資料新增前 name="insert_b.before_insert"
      
      #end add-point 
      INSERT INTO gzcb_t
                  (
                   gzcb001,
                   gzcb002
                   ,gzcb013,gzcb012,gzcb015,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb014) 
            VALUES(
                   ps_keys[1],ps_keys[2]
                   ,g_gzcb_d[g_detail_idx].gzcb013,g_gzcb_d[g_detail_idx].gzcb012,g_gzcb_d[g_detail_idx].gzcb015,g_gzcb_d[g_detail_idx].gzcb003,g_gzcb_d[g_detail_idx].gzcb004,g_gzcb_d[g_detail_idx].gzcb005,g_gzcb_d[g_detail_idx].gzcb006,g_gzcb_d[g_detail_idx].gzcb007,g_gzcb_d[g_detail_idx].gzcb008,g_gzcb_d[g_detail_idx].gzcb009, 
                       g_gzcb_d[g_detail_idx].gzcb010,g_gzcb_d[g_detail_idx].gzcb011,g_gzcb_d[g_detail_idx].gzcb014)
      #add-point:insert_b段資料新增中 name="insert_b.m_insert"
      
      #end add-point 
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "gzcb_t:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE 
         LET g_errparam.popup = FALSE 
         CALL cl_err()
      END IF
      
      LET li_idx = g_detail_idx
      IF ps_page <> "'1'" THEN 
         CALL g_gzcb_d.insertElement(li_idx) 
      END IF 
 
      #add-point:insert_b段資料新增後 name="insert_b.after_insert"
      
      #end add-point 
   END IF
   
 
   
 
   
   #add-point:insert_b段other name="insert_b.other"
   
   #end add-point     
   
   LET g_update = TRUE   #200610-00021
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.update_b" type="s" >}
#+ 修改單身後其他table連動
PRIVATE FUNCTION azzi600_update_b(ps_table,ps_keys,ps_keys_bak,ps_page) RETURNS ()   #200213-00032
   #add-point:update_b段define(客製用) name="update_b.define_customerization"
   
   #end add-point   
   DEFINE ps_table         STRING
   DEFINE ps_page          STRING
   DEFINE ps_keys          DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ps_keys_bak      DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group         STRING
   DEFINE li_idx           LIKE type_t.num10 
   DEFINE lb_chk           BOOLEAN
   DEFINE l_new_key        DYNAMIC ARRAY OF STRING
   DEFINE l_old_key        DYNAMIC ARRAY OF STRING
   DEFINE l_field_key      DYNAMIC ARRAY OF STRING
   #add-point:update_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="update_b.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="update_b.pre_function"
   
   #end add-point
   
#  LET g_update = TRUE   #200610-00021 mark
   
   #判斷key是否有改變
   LET lb_chk = TRUE
   FOR li_idx = 1 TO ps_keys.getLength()
      IF ps_keys[li_idx] <> ps_keys_bak[li_idx] THEN
         LET lb_chk = FALSE
         EXIT FOR
      END IF
   END FOR
   
   #不需要做處理
   IF lb_chk THEN
      RETURN
   END IF
   
   #判斷是否是同一群組的table
   LET ls_group = "'1',"
   IF ls_group.getIndexOf(ps_page,1) > 0 AND ps_table <> "gzcb_t" THEN
      #add-point:update_b段修改前 name="update_b.before_update"
      
      #end add-point 
      
      #將遮罩欄位還原
      CALL azzi600_gzcb_t_mask_restore('restore_mask_o')
               
      UPDATE gzcb_t 
         SET (gzcb001,
              gzcb002
              ,gzcb013,gzcb012,gzcb015,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb014) 
              = 
             (ps_keys[1],ps_keys[2]
              ,g_gzcb_d[g_detail_idx].gzcb013,g_gzcb_d[g_detail_idx].gzcb012,g_gzcb_d[g_detail_idx].gzcb015,g_gzcb_d[g_detail_idx].gzcb003,g_gzcb_d[g_detail_idx].gzcb004,g_gzcb_d[g_detail_idx].gzcb005,g_gzcb_d[g_detail_idx].gzcb006,g_gzcb_d[g_detail_idx].gzcb007,g_gzcb_d[g_detail_idx].gzcb008,g_gzcb_d[g_detail_idx].gzcb009, 
                  g_gzcb_d[g_detail_idx].gzcb010,g_gzcb_d[g_detail_idx].gzcb011,g_gzcb_d[g_detail_idx].gzcb014) 
         WHERE  gzcb001 = ps_keys_bak[1] AND gzcb002 = ps_keys_bak[2]
      #add-point:update_b段修改中 name="update_b.m_update"
      
      #end add-point   
      CASE
         WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "gzcb_t" 
            LET g_errparam.code = "std-00009" 
            LET g_errparam.popup = TRUE 
            CALL s_transaction_end('N','0')
            CALL cl_err()
            
         WHEN SQLCA.SQLCODE #其他錯誤
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "gzcb_t:",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE 
            LET g_errparam.popup = TRUE 
            CALL s_transaction_end('N','0')
            CALL cl_err()
            
         OTHERWISE
 
      END CASE
      
      #將遮罩欄位進行遮蔽
      CALL azzi600_gzcb_t_mask_restore('restore_mask_n')
               
      #add-point:update_b段修改後 name="update_b.after_update"
      
      #end add-point  
   END IF
   
   #子表處理
   IF ls_group.getIndexOf(ps_page,1) > 0 THEN
      LET l_new_key[01] = ps_keys[1] 
LET l_old_key[01] = ps_keys_bak[1] 
LET l_field_key[01] = 'gzcbl001'
LET l_new_key[02] = ps_keys[2] 
LET l_old_key[02] = ps_keys_bak[2] 
LET l_field_key[02] = 'gzcbl002'
LET l_new_key[03] = g_dlang 
LET l_old_key[03] = g_dlang 
LET l_field_key[03] = 'gzcbl003'
INITIALIZE g_errparam TO NULL   #161130-00056
CALL cl_multitable_key_upd(l_new_key, l_old_key, l_field_key, 'gzcbl_t')
#161130-00056 ---start---
IF NOT cl_null(g_errparam.code) THEN
   LET g_err_rec = 'Y'
END IF
#161130-00056 --- end ---
#161130-00056 ---start---
IF g_err_rec = 'Y' THEN
   CALL s_transaction_end('N','0')
   LET g_err_rec = 'N'
END IF
#161130-00056 --- end ---
   END IF
   
   
 
   
 
   
   #add-point:update_b段other name="update_b.other"
   
   #end add-point  
   
   LET g_update = TRUE   #200610-00021
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.key_update_b" type="s" >}
#+ 上層單身key欄位變動後, 連帶修正下層單身key欄位
PRIVATE FUNCTION azzi600_key_update_b(ps_keys_bak,ps_table) RETURNS ()   #200213-00032
   #add-point:update_b段define(客製用) name="key_update_b.define_customerization"
   
   #end add-point
   DEFINE ps_keys_bak       DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ps_table          STRING
   DEFINE l_field_key       DYNAMIC ARRAY OF STRING
   DEFINE l_var_keys_bak    DYNAMIC ARRAY OF STRING
   DEFINE l_new_key         DYNAMIC ARRAY OF STRING
   DEFINE l_old_key         DYNAMIC ARRAY OF STRING
   #add-point:update_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="key_update_b.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="key_update_b.pre_function"
   
   #end add-point
   
 
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.key_delete_b" type="s" >}
#+ 上層單身刪除後, 連帶刪除下層單身key欄位
PRIVATE FUNCTION azzi600_key_delete_b(ps_keys_bak,ps_table) RETURNS (INT)   #200213-00032
   #add-point:delete_b段define(客製用) name="key_delete_b.define_customerization"
   
   #end add-point
   DEFINE ps_keys_bak       DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ps_table          STRING
   DEFINE l_field_keys      DYNAMIC ARRAY OF STRING
   DEFINE l_var_keys_bak    DYNAMIC ARRAY OF STRING
   DEFINE l_new_key         DYNAMIC ARRAY OF STRING
   DEFINE l_old_key         DYNAMIC ARRAY OF STRING
   #add-point:delete_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="key_delete_b.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="key_delete_b.pre_function"
   
   #end add-point
   
 
   
   RETURN TRUE
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.lock_b" type="s" >}
#+ 連動lock其他單身table資料
PRIVATE FUNCTION azzi600_lock_b(ps_table,ps_page) RETURNS (INT)   #200213-00032
   #add-point:lock_b段define(客製用) name="lock_b.define_customerization"
   
   #end add-point   
   DEFINE ps_page     STRING
   DEFINE ps_table    STRING
   DEFINE ls_group    STRING
   #add-point:lock_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="lock_b.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="lock_b.pre_function"
   
   #end add-point
    
   #先刷新資料
   #CALL azzi600_b_fill()
   
   #鎖定整組table
   #LET ls_group = "'1',"
   #僅鎖定自身table
   LET ls_group = "gzcb_t"
   
   IF ls_group.getIndexOf(ps_table,1) THEN
      OPEN azzi600_bcl USING 
                                       g_gzca_m.gzca001,g_gzcb_d[g_detail_idx].gzcb002     
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "azzi600_bcl:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE 
         LET g_errparam.popup = TRUE 
         CALL cl_err()
         RETURN FALSE
      END IF
   END IF
                                    
 
   
 
   
   #add-point:lock_b段other name="lock_b.other"
   
   #end add-point  
   
   RETURN TRUE
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.unlock_b" type="s" >}
#+ 連動unlock其他單身table資料
PRIVATE FUNCTION azzi600_unlock_b(ps_table,ps_page) RETURNS ()   #200213-00032
   #add-point:unlock_b段define(客製用) name="unlock_b.define_customerization"
   
   #end add-point  
   DEFINE ps_page     STRING
   DEFINE ps_table    STRING
   DEFINE ls_group    STRING
   #add-point:unlock_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="unlock_b.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="unlock_b.pre_function"
   
   #end add-point
    
   LET ls_group = "'1',"
   
   IF ls_group.getIndexOf(ps_page,1) THEN
      CLOSE azzi600_bcl
   END IF
   
 
   
 
 
   #add-point:unlock_b段other name="unlock_b.other"
   
   #end add-point  
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_entry" type="s" >}
#+ 單頭欄位開啟設定
PRIVATE FUNCTION azzi600_set_entry(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_entry段define(客製用) name="set_entry.define_customerization"
   
   #end add-point       
   DEFINE p_cmd   LIKE type_t.chr1  
   #add-point:set_entry段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_entry.define"
   
   #end add-point       
   
   #add-point:Function前置處理  name="set_entry.pre_function"
   
   #end add-point
   
   CALL cl_set_comp_entry("",TRUE)
   
   IF p_cmd = 'a' THEN
      CALL cl_set_comp_entry("gzca001",TRUE)
      CALL cl_set_comp_entry("",TRUE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,TRUE)
      END IF
      #add-point:set_entry段欄位控制 name="set_entry.field_control"
      
      #end add-point  
   END IF
   
   #add-point:set_entry段欄位控制後 name="set_entry.after_control"
   
   CALL cl_set_comp_entry("gzca001,gzca002,gzca004",TRUE)
   #end add-point 
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_no_entry" type="s" >}
#+ 單頭欄位關閉設定
PRIVATE FUNCTION azzi600_set_no_entry(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_no_entry段define(客製用) name="set_no_entry.define_customerization"
   
   #end add-point     
   DEFINE p_cmd   LIKE type_t.chr1   
   #add-point:set_no_entry段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_no_entry.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="set_no_entry.pre_function"
   
   #end add-point
   
   IF p_cmd = 'u' AND g_chkey = 'N' THEN
      CALL cl_set_comp_entry("gzca001",FALSE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,FALSE)
      END IF
      #add-point:set_no_entry段欄位控制 name="set_no_entry.field_control"
      
      #end add-point 
   END IF 
   
   IF p_cmd = 'u' THEN  #docno,ld欄位確認是絕對關閉
      CALL cl_set_comp_entry("",FALSE)
   END IF 
 
#  IF p_cmd = 'u' THEN  #docdt欄位依照設定關閉(FALSE則為設定不同意修正) #(ver:78)
      IF NOT cl_chk_update_docdt() THEN
         CALL cl_set_comp_entry("",FALSE)
      END IF
#  END IF 
   
   #add-point:set_no_entry段欄位控制後 name="set_no_entry.after_control"
   IF g_dgenv ='c' THEN
      IF g_gzca_m.gzca004 <> '7' THEN
         CALL cl_set_comp_entry("gzca001",FALSE)
      END IF
      CALL cl_set_comp_entry("gzca002,gzca004",FALSE)
   END IF
   #190401-00028#1 add-S
   IF NOT cl_null(g_topind) AND g_topind <> 'sd' AND g_gzca_m.gzca004 = '8' AND g_dgenv <> 'c' THEN #行业别
      CALL cl_set_comp_entry('gzca001,gzca004',FALSE)
   END IF   
   #190401-00028#1 add-E
   #end add-point 
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_entry_b" type="s" >}
#+ 單身欄位開啟設定
PRIVATE FUNCTION azzi600_set_entry_b(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_entry_b段define(客製用) name="set_entry_b.define_customerization"
   
   #end add-point     
   DEFINE p_cmd   LIKE type_t.chr1   
   #add-point:set_entry_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_entry_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="set_entry_b.pre_function"
   
   #end add-point
    
   IF p_cmd = 'a' THEN
      CALL cl_set_comp_entry("",TRUE)
      #add-point:set_entry段欄位控制 name="set_entry_b.field_control"
      
      #end add-point  
   END IF
   
   #add-point:set_entry_b段 name="set_entry_b.set_entry_b"
   CALL cl_set_comp_entry("gzcb005",TRUE)
   CALL cl_set_comp_entry("gzcb002,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb012,gzcb014,gzcbl004",TRUE)
   #end add-point  
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_no_entry_b" type="s" >}
#+ 單身欄位關閉設定
PRIVATE FUNCTION azzi600_set_no_entry_b(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_no_entry_b段define(客製用) name="set_no_entry_b.define_customerization"
   
   #end add-point    
   DEFINE p_cmd   LIKE type_t.chr1   
   #add-point:set_no_entry_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_no_entry_b.define"
   
   #end add-point    
   
   #add-point:Function前置處理  name="set_no_entry_b.pre_function"
   
   #end add-point
   
   IF p_cmd = 'u' AND g_chkey = 'N' THEN
      CALL cl_set_comp_entry("",FALSE)
      #add-point:set_no_entry_b段欄位控制 name="set_no_entry_b.field_control"
      
      #end add-point 
   END IF 
   
   #add-point:set_no_entry_b段 name="set_no_entry_b.set_no_entry_b"
   IF g_gzca_m.gzca001=13 OR g_gzca_m.gzca001=17 OR g_gzca_m.gzca001=50 THEN
      CALL cl_set_comp_entry("gzcb005",FALSE)
   END IF
   
   IF g_dgenv = 'c' AND p_cmd = 'u' THEN
      IF g_gzcb_d[l_ac].gzcb013 <> 'c' THEN
         CALL cl_set_comp_entry("gzcb002,gzcb003,gzcb004,gzcb005,gzcb006,gzcb007,gzcb008,gzcb009,gzcb010,gzcb011,gzcb012,gzcb014,gzcbl004",FALSE)   
      END IF
   END IF
   CALL cl_set_comp_entry("gzcb013",FALSE)
   #end add-point     
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_act_visible" type="s" >}
#+ 單頭權限開啟
PRIVATE FUNCTION azzi600_set_act_visible() RETURNS ()   #200213-00032
   #add-point:set_act_visible段define(客製用) name="set_act_visible.define_customerization"
   
   #end add-point   
   #add-point:set_act_visible段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_act_visible.define"
   
   #end add-point   
   #add-point:set_act_visible段 name="set_act_visible.set_act_visible"
   
   #end add-point   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_act_no_visible" type="s" >}
#+ 單頭權限關閉
PRIVATE FUNCTION azzi600_set_act_no_visible() RETURNS ()   #200213-00032
   #add-point:set_act_no_visible段define(客製用) name="set_act_no_visible.define_customerization"
   
   #end add-point   
   #add-point:set_act_no_visible段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_act_no_visible.define"
   
   #end add-point   
   #add-point:set_act_no_visible段 name="set_act_no_visible.set_act_no_visible"
   
   #end add-point   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_act_visible_b" type="s" >}
#+ 單身權限開啟
PRIVATE FUNCTION azzi600_set_act_visible_b() RETURNS ()   #200213-00032
   #add-point:set_act_visible_b段define(客製用) name="set_act_visible_b.define_customerization"
   
   #end add-point   
   #add-point:set_act_visible_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_act_visible_b.define"
   
   #end add-point   
   #add-point:set_act_visible_b段 name="set_act_visible_b.set_act_visible_b"
   
   #end add-point   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.set_act_no_visible_b" type="s" >}
#+ 單身權限關閉
PRIVATE FUNCTION azzi600_set_act_no_visible_b() RETURNS ()   #200213-00032
   #add-point:set_act_no_visible_b段define(客製用) name="set_act_no_visible_b.define_customerization"
   
   #end add-point   
   #add-point:set_act_no_visible_b段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_act_no_visible_b.define"
   
   #end add-point   
   #add-point:set_act_no_visible_b段 name="set_act_no_visible_b.set_act_no_visible_b"
   
   #end add-point   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.default_search" type="s" >}
#+ 外部參數搜尋
PRIVATE FUNCTION azzi600_default_search() RETURNS ()   #200213-00032
   #add-point:default_search段define(客製用) name="default_search.define_customerization"
   
   #end add-point  
   DEFINE li_idx     LIKE type_t.num10
   DEFINE li_cnt     LIKE type_t.num10
   DEFINE ls_wc      STRING
   DEFINE la_wc      DYNAMIC ARRAY OF RECORD
          tableid    STRING,
          wc         STRING
          END RECORD
   DEFINE ls_where   STRING
   #add-point:default_search段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="default_search.define"
   
   #end add-point  
   
   #add-point:Function前置處理 name="default_search.before"
   
   #end add-point  
   
   LET g_pagestart = 1
   
   IF cl_null(g_order) THEN
      LET g_order = "ASC"
   END IF
   
   IF NOT cl_null(g_argv[01]) THEN
      LET ls_wc = ls_wc, " gzca001 = '", g_argv[01], "' AND "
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
         LET g_wc = ls_wc.subString(1,ls_wc.getLength()-5)
         LET g_default = TRUE
      ELSE
         #若無外部參數則預設為1=2
         LET g_default = FALSE
         
         #預設查詢條件
         CALL cl_qbe_get_default_qryplan() RETURNING ls_where
         IF NOT cl_null(ls_where) THEN
            CALL util.JSON.parse(ls_where, la_wc)
            INITIALIZE g_wc, g_wc2,g_wc2_table1,g_wc2_extend TO NULL
            LET g_wc2_extend = " 1=1" #190730-00003#4 add
 
            FOR li_idx = 1 TO la_wc.getLength()
               CASE
                  WHEN la_wc[li_idx].tableid = "gzca_t" 
                     LET g_wc = la_wc[li_idx].wc
                  WHEN la_wc[li_idx].tableid = "gzcb_t" 
                     LET g_wc2_table1 = la_wc[li_idx].wc
 
                  WHEN la_wc[li_idx].tableid = "EXTENDWC"
                     LET g_wc2_extend = la_wc[li_idx].wc
               END CASE
            END FOR
            IF NOT cl_null(g_wc) OR NOT cl_null(g_wc2_table1) 
 
               OR NOT cl_null(g_wc2_extend)
               THEN
               #組合g_wc2
               IF g_wc2_table1 <> " 1=1" AND NOT cl_null(g_wc2_table1) THEN
                  LET g_wc2 = g_wc2_table1
               END IF
 
               IF g_wc2_extend <> " 1=1" AND NOT cl_null(g_wc2_extend)
                                         AND NOT g_wc2.getIndexOf(g_wc2_extend,1) THEN   #200828-00027檢查後補入,避免g_wc2重複增加 (代追單)
                  LET g_wc2 = g_wc2 ," AND ", g_wc2_extend   #200917-00047
               END IF
            
               IF g_wc2.subString(1,5) = " AND " THEN
                  LET g_wc2 = g_wc2.subString(6,g_wc2.getLength())
               END IF
            END IF
         END IF
       
         IF cl_null(g_wc) AND cl_null(g_wc2) THEN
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
 
{<section id="azzi600.state_change" type="s" >}
   #應用 a09 樣板自動產生(Version:26)
#+ 確認碼變更 
PRIVATE FUNCTION azzi600_statechange() RETURNS ()   #200213-00032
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
   LET g_gzca_m_t.* = g_gzca_m.*
   LET g_gzca_m_o.* = g_gzca_m.*
   #180130-00006 --- end ---
 
   IF g_gzca_m.gzca001 IS NULL
 
   THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code   = "std-00003" 
      LET g_errparam.popup = FALSE 
      CALL cl_err()
      RETURN
   END IF
 
   CALL s_transaction_begin()
   
   OPEN azzi600_cl USING g_gzca_m.gzca001
   IF SQLCA.SQLCODE THEN
   #  CLOSE azzi600_cl
   #  CALL s_transaction_end('N','0')   #(ver:19)
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "OPEN azzi600_cl:",SQLERRMESSAGE
      LET g_errparam.code   = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE 
      CLOSE azzi600_cl
      CALL s_transaction_end('N','0')   #(ver:19)
      CALL cl_err()
      RETURN
   END IF
 
   #241107-00025 ---start---
   FETCH azzi600_cl
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = "FETCH azzi600_cl:",SQLERRMESSAGE
      LET g_errparam.code = SQLCA.SQLCODE
      LET g_errparam.popup = TRUE
      CLOSE azzi600_cl
      CALL s_transaction_end('N','0')
      CALL cl_err()
      RETURN
   END IF
   #241107-00025 --- end ---
   
   #顯示最新的資料
   EXECUTE azzi600_master_referesh USING g_gzca_m.gzca001 INTO g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt,g_gzca_m.gzcaownid_desc, 
       g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp_desc,g_gzca_m.gzcamodid_desc
   
 
   #檢查是否允許此動作
   IF NOT azzi600_action_chk() THEN
      CLOSE azzi600_cl
      CALL s_transaction_end('N','0')
      RETURN
   END IF
 
   #將資料顯示到畫面上
   DISPLAY BY NAME g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzcal003,g_gzca_m.gzcal004,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaownid_desc,g_gzca_m.gzcaowndp,g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdp_desc, 
       g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamodid_desc,g_gzca_m.gzcamoddt
 
   CASE g_gzca_m.gzcastus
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
         CASE g_gzca_m.gzcastus
            
            WHEN "N"
               HIDE OPTION "inactive"
            WHEN "Y"
               HIDE OPTION "active"
         END CASE
     
         #181128-00048 ---start---
         #181211 SA說暫時先mark此段功能
      #  #BPM功能
      #  CALL cl_set_act_visible("reunconfirmed",FALSE)
      #  CASE g_gzca_m.gzcastus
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
      g_gzca_m.gzcastus = lc_state OR cl_null(lc_state) THEN
      CLOSE azzi600_cl
      CALL s_transaction_end('N','0')
      RETURN
   END IF
   
   #add-point:stus修改前 name="statechange.b_update"
   
   #end add-point
   
   LET g_gzca_m.gzcamodid = g_user
   LET g_gzca_m.gzcamoddt = cl_get_current()
   LET g_gzca_m.gzcastus = lc_state
   
   #異動狀態碼欄位/修改人/修改日期
   UPDATE gzca_t 
      SET (gzcastus,gzcamodid,gzcamoddt) 
        = (g_gzca_m.gzcastus,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt)     
    WHERE  gzca001 = g_gzca_m.gzca001
 
    
   IF SQLCA.SQLCODE THEN
   #241107-00025 ---mark start---
   #  #171011-00030 ---start---
   #  CLOSE azzi600_cl
   #  CALL s_transaction_end('N','0')
   #  #171011-00030 --- end ---
   #241107-00025 --- mark end ---
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = SQLCA.SQLCODE 
      LET g_errparam.popup = FALSE 
      CLOSE azzi600_cl   #241107-00025
      CALL s_transaction_end('N','0')   #241107-00025
      CALL cl_err()
      #170801-00033 ---start---
   #  CLOSE azzi600_cl   #171011-00030 mark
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
      LET g_log1 = util.JSON.stringify(g_gzca_m_t)
      LET g_log2 = util.JSON.stringify(g_gzca_m)
      IF NOT cl_log_modified_record(g_log1,g_log2) THEN
         CALL s_transaction_end('N','0')
         RETURN
      END IF
      #180130-00006 --- end ---
    
      #撈取異動後的資料
      EXECUTE azzi600_master_referesh USING g_gzca_m.gzca001 INTO g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaowndp,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamoddt,g_gzca_m.gzcaownid_desc, 
          g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp_desc,g_gzca_m.gzcamodid_desc
      
      #將資料顯示到畫面上
      DISPLAY BY NAME g_gzca_m.gzca004,g_gzca_m.gzca001,g_gzca_m.gzcal003,g_gzca_m.gzcal004,g_gzca_m.gzca002,g_gzca_m.gzca003,g_gzca_m.gzcastus,g_gzca_m.gzcaownid,g_gzca_m.gzcaownid_desc,g_gzca_m.gzcaowndp,g_gzca_m.gzcaowndp_desc,g_gzca_m.gzcacrtid,g_gzca_m.gzcacrtid_desc,g_gzca_m.gzcacrtdp,g_gzca_m.gzcacrtdp_desc, 
          g_gzca_m.gzcacrtdt,g_gzca_m.gzcamodid,g_gzca_m.gzcamodid_desc,g_gzca_m.gzcamoddt
   END IF
 
   #add-point:stus修改後 name="statechange.a_update"
   
   #end add-point
 
   #add-point:statechange段結束前 name="statechange.after"
   
   #end add-point  
 
   CLOSE azzi600_cl
   CALL s_transaction_end('Y','0')
   
   #(ver:20) ---start---
   #add-point:transaction結束後 name="statechange.transaction_after"
   
   #end add-point  
   #(ver:20) --- end --- 
 
   #功能已完成,通報訊息中心
   CALL azzi600_msgcentre_notify('statechange:'||lc_state)
   
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi600.idx_chk" type="s" >}
#+ 顯示正確的單身資料筆數
PRIVATE FUNCTION azzi600_idx_chk() RETURNS ()   #200213-00032
   #add-point:idx_chk段define(客製用) name="idx_chk.define_customerization"
   
   #end add-point  
   #add-point:idx_chk段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="idx_chk.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="idx_chk.pre_function"
   
   #end add-point
   
   LET g_curr_diag = ui.DIALOG.getCurrent()   #(ver:83)
   
   IF g_current_page = 1 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail1")
      IF g_detail_idx > g_gzcb_d.getLength() THEN
         LET g_detail_idx = g_gzcb_d.getLength()
      END IF
      IF g_detail_idx = 0 AND g_gzcb_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      DISPLAY g_detail_idx TO FORMONLY.idx
      DISPLAY g_gzcb_d.getLength() TO FORMONLY.cnt
   END IF
   
 
   
   #add-point:idx_chk段other name="idx_chk.other"
   
   #end add-point  
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.b_fill2" type="s" >}
#+ 單身陣列填充2
PRIVATE FUNCTION azzi600_b_fill2(pi_idx) RETURNS ()   #200213-00032
   #add-point:b_fill2段define(客製用) name="b_fill2.define_customerization"
   
   #end add-point
   DEFINE pi_idx                 LIKE type_t.num10
   DEFINE li_ac                  LIKE type_t.num10
   DEFINE li_detail_idx_tmp      LIKE type_t.num10
   DEFINE ls_chk                 LIKE type_t.chr1
   #add-point:b_fill2段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="b_fill2.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="b_fill2.pre_function"
   
   #end add-point
   
   LET li_ac = l_ac 
   
   IF g_detail_idx <= 0 THEN
      RETURN
   END IF
   
   LET li_detail_idx_tmp = g_detail_idx
   
 
      
 
      
   #add-point:單身填充後 name="b_fill2.after_fill"
   
   #end add-point
    
   LET l_ac = li_ac
   
   CALL azzi600_detail_show()
   
   LET g_detail_idx = li_detail_idx_tmp
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.fill_chk" type="s" >}
#+ 單身填充確認
PRIVATE FUNCTION azzi600_fill_chk(ps_idx) RETURNS (INT)   #200213-00032
   #add-point:fill_chk段define(客製用) name="fill_chk.define_customerization"
   
   #end add-point
   DEFINE ps_idx        LIKE type_t.chr10
   #add-point:fill_chk段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="fill_chk.define"
   
   #end add-point
   
   #add-point:Function前置處理 name="fill_chk.before_chk"
   
   #end add-point
   
   #此funtion功能暫時停用(2015/1/12)
   #無論傳入值為何皆回傳true(代表要填充該單身)
 
   #全部為1=1 or null時回傳true
   IF (cl_null(g_wc2_table1) OR g_wc2_table1.trim() = '1=1') THEN
      #add-point:fill_chk段other_chk name="fill_chk.other_chk"
      
      #end add-point
      RETURN TRUE
   END IF
   
   #add-point:fill_chk段after_chk name="fill_chk.after_chk"
   
   #end add-point
   
   RETURN TRUE
 
END FUNCTION
 
{</section>}
 
{<section id="azzi600.status_show" type="s" >}
PRIVATE FUNCTION azzi600_status_show() RETURNS ()   #200213-00032
   #add-point:status_show段define(客製用) name="status_show.define_customerization"
   
   #end add-point
   #add-point:status_show段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="status_show.define"
   
   #end add-point
   
   #add-point:status_show段status_show name="status_show.status_show"
   
   #end add-point
END FUNCTION
 
{</section>}
 
{<section id="azzi600.mask_functions" type="s" >}
&include "erp/azz/azzi600_mask.4gl"
 
{</section>}
 
{<section id="azzi600.signature" type="s" >}
   
 
{</section>}
 
{<section id="azzi600.set_pk_array" type="s" >}
   #應用 a51 樣板自動產生(Version:11)
#+ 給予pk_array內容
PRIVATE FUNCTION azzi600_set_pk_array() RETURNS ()   #200213-00032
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
   IF cl_null(g_gzca_m.gzca001) THEN
      RETURN
   END IF
   #210120-00006 --- modify end ---
   #181105-00036 --- modify end ---
   
   LET g_pk_array[1].values = g_gzca_m.gzca001
   LET g_pk_array[1].column = 'gzca001'
 
   
   #add-point:set_pk_array段之後 name="set_pk_array.after"
   
   #end add-point  
   
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi600.other_dialog" readonly="Y" type="s" >}
   
 
{</section>}
 
{<section id="azzi600.msgcentre_notify" type="s" >}
#應用 a66 樣板自動產生(Version:7)
PRIVATE FUNCTION azzi600_msgcentre_notify(lc_state) RETURNS ()   #200213-00032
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
   CALL azzi600_set_pk_array()
   #單頭資料填寫
   LET g_msgparam.data[1] = util.JSON.stringify(g_gzca_m)
 
   #add-point:msgcentre其他通知 name="msgcentre_notify.process"
   
   #end add-point
 
   #呼叫訊息中心傳遞本關完成訊息
   CALL cl_msgcentre_notify()
 
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi600.action_chk" type="s" >}
#+ 修改/刪除前行為檢查(是否可允許此動作), 若有其他行為須管控也可透過此段落
PRIVATE FUNCTION azzi600_action_chk() RETURNS (INT)   #200213-00032
   #add-point:action_chk段define(客製用) name="action_chk.define_customerization"
   
   #end add-point
   #add-point:action_chk段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="action_chk.define"
   
   #end add-point
   
   #add-point:action_chk段action_chk name="action_chk.action_chk"
   
   #end add-point
      
   RETURN TRUE
   
END FUNCTION
 
{</section>}
 
{<section id="azzi600.cut_paste" type="s" >}
DIALOG azzi600_control_list1()   #241203-00009 modify
   #parallel dialogs implicitly use the unbuffered mode.
   INPUT ARRAY g_gzcb_d_pas FROM s_detail1.*
      BEFORE INPUT
         CLEAR s_detail1.*
      ON ACTION exit
         CALL azzi600_termiate1()
   END INPUT
END DIALOG
 
#&include "erp/azz/azzi600_cutpst.4gl"
 
PRIVATE FUNCTION azzi600_termiate1()
   TERMINATE DIALOG azzi600_control_list1   #241203-00009 modify
END FUNCTION
 
 
 
{</section>}
 
{<section id="azzi600.other_function" readonly="Y" type="s" >}
################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL azzi600_gzca004_def_gzca001(p_gzca004)
#                  RETURNING r_gzca001
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi600_gzca004_def_gzca001(p_gzca004)
   DEFINE p_gzca004  LIKE gzca_t.gzca004
   DEFINE r_gzca001  LIKE gzca_t.gzca001
   DEFINE lc_gzcb004 LIKE gzcb_t.gzcb004 #最小範圍
   DEFINE lc_gzcb005 LIKE gzcb_t.gzcb005 #最大範圍
   #190401-00028#1 add-S
   DEFINE l_ind_range   DYNAMIC ARRAY OF RECORD
      gzcl004      LIKE gzcl_t.gzcl004, #起始值
      gzcl005      LIKE gzcl_t.gzcl005  #截止值
   END RECORD
   DEFINE l_sql      STRING
   DEFINE l_gzcb004  LIKE gzcb_t.gzcb004  #当前最大编码
   DEFINE l_n        LIKE type_t.num10
   #190401-00028#1 add-E   

#160615-00035 #1 start   
   LET r_gzca001  = 0
   
   #190401-00028#1 add-S
   IF p_gzca004 = '8' THEN
      IF cl_null(g_topind) OR g_topind = 'sd' THEN
         RETURN r_gzca001
      ELSE
         #取系统分类码范围
         LET l_sql = " SELECT gzcl004,gzcl005 ",
                     "   FROM gzcl_t ",
                     "  WHERE gzcl001 = '",g_topind,"' ",
                     "  ORDER BY gzcl002 ASC "
         PREPARE azzi600_ind_gzcl_sel_pre FROM l_sql
         DECLARE azzi600_ind_gzcl_sel_cur CURSOR FOR azzi600_ind_gzcl_sel_pre
         LET l_n = 1
         CALL l_ind_range.clear()
         FOREACH azzi600_ind_gzcl_sel_cur INTO l_ind_range[l_n].*
            IF SQLCA.SQLCODE THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = cl_getmsg('azz-11139',g_lang) 
               LET g_errparam.code = SQLCA.SQLCODE 
               LET g_errparam.popup = TRUE 
               CALL cl_err()
               RETURN r_gzca001
            END IF
            LET l_n = l_n + 1
         END FOREACH
         LET l_n = l_n - 1
         CALL l_ind_range.deleteElement(l_ind_range.getLength())
         #获取范围内当前编码的最大值，如果没有到达上限，则按照该区间下一个流水码进行编号
         LET l_sql = " SELECT MAX(gzca001) FROM gzca_t WHERE gzca004 = '",p_gzca004,"' AND gzca001 BETWEEN ? AND ? "
         PREPARE azzi600_ind_getmax_pre FROM l_sql
         FOR l_n = 1 TO l_ind_range.getLength()
            INITIALIZE l_gzcb004 TO NULL
            EXECUTE azzi600_ind_getmax_pre USING l_ind_range[l_n].gzcl004,l_ind_range[l_n].gzcl005 INTO l_gzcb004
            IF cl_null(l_gzcb004) THEN 
               LET l_gzcb004 = l_ind_range[l_n].gzcl004
               EXIT FOR               
            END IF
            IF l_gzcb004 < l_ind_range[l_n].gzcl005 THEN
               LET l_gzcb004 = l_gzcb004 + 1
               EXIT FOR
            END IF
         END FOR
         RETURN l_gzcb004
      END IF
   END IF
   #190401-00028#1 add-E
   #取分類碼系統範圍
   SELECT gzcb004,gzcb005 INTO lc_gzcb004,lc_gzcb005 FROM gzcb_t
    WHERE gzcb001 = '4' 
     AND gzcb002 = p_gzca004;

   #取最大值
   SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
    WHERE gzca004 = p_gzca004

   #判斷是空值 
   IF cl_null(r_gzca001) THEN
      LET r_gzca001 = lc_gzcb004
   ELSE
      LET r_gzca001 = r_gzca001 + 1   
   END IF 

   #假如超過最大範圍
   IF r_gzca001 > lc_gzcb005 THEN
     CASE 
        WHEN p_gzca004 = 1  #1:集團/研發
           SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
            WHERE gzca001 <=lc_gzcb005 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t) 

        WHEN p_gzca004 = 3 OR p_gzca004 = "5" #3:製造 5:財務
           SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
            WHERE gzca001 <lc_gzcb005 AND gzca001 >=lc_gzcb004 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)

        OTHERWISE  #其他
           SELECT MIN(gzca001+1) INTO r_gzca001 FROM gzca_t 
            WHERE gzca001 < lc_gzcb004 AND gzca001 >=lc_gzcb005 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
        
     END CASE 
      #超過範圍值
      IF r_gzca001 >=lc_gzcb005 THEN
         LET r_gzca001 = lc_gzcb004
      END IF
         
   END IF  
#160615-00035 #1 end

#160615-00035 #1 start
#   LET r_gzca001  = 0
#   IF p_gzca004 = 1 THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = 1
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = 1
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF 
#      IF r_gzca001 >2000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 <=2000 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=2000 THEN
#            LET r_gzca001 = "1"
#         END IF
#      END IF 
#   END IF 
#   IF p_gzca004 = 2 THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = 2
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = 2001
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF 
#      IF r_gzca001 >4000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 <4001 AND gzca001 >=2001 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=4000 THEN
#            LET r_gzca001 = "2001"
#         END IF
#      END IF 
#   END IF 
#   IF p_gzca004 = 3 THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = 3
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = "4001"
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF
#      IF r_gzca001 >6000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 <6001 AND gzca001 >=4001 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=6000 THEN
#            LET r_gzca001 = "4001"
#         END IF
#      END IF
#   END IF
#   IF p_gzca004 = "4" THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = '4'
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = "6001"
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF
#      IF r_gzca001 >8000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 <8001 AND gzca001 >=6001 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=8000 THEN
#            LET r_gzca001 = "6000"
#         END IF
#      END IF
#   END IF 
#   IF p_gzca004 = "5" THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = '5'
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = "8001"
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF
#      IF r_gzca001 >10000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 <10001 AND gzca001 >=8001 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=10000 THEN
#            LET r_gzca001 = "8001"
#         END IF
#      END IF
#   END IF 
#   IF p_gzca004 = "6" THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = '6'
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = "16001"
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF
#      IF r_gzca001 >18000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 <18001 AND gzca001 >=16001 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=18000 THEN
#            LET r_gzca001 = "16001"
#         END IF
#      END IF
#   END IF 
#   IF p_gzca004 = "7" THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = '7'
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = "18001"
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF
#      IF r_gzca001 >20000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 >=18001 AND gzca001 <= 20000 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=20000 THEN
#            LET r_gzca001 = "18001"
#         END IF
#      END IF
#   END IF 
#   IF p_gzca004 = "8" THEN
#      SELECT max(gzca001) INTO r_gzca001 FROM gzca_t
#       WHERE gzca004 = '8'
#      IF cl_null(r_gzca001) THEN
#         LET r_gzca001 = "20001"
#      ELSE
#         LET r_gzca001 = r_gzca001 +1
#      END IF
#      IF r_gzca001 >50000 THEN
#         SELECT min(gzca001+1) INTO r_gzca001 FROM gzca_t 
#          WHERE gzca001 >=20001 AND gzca001 <= 50000 AND gzca001+1 NOT IN (select gzca001 FROM gzca_t)
#         IF r_gzca001 >=50000 THEN
#            LET r_gzca001 = "20001"
#         END IF
#      END IF
#   END IF 
#160615-00035 #1 end
   RETURN r_gzca001
END FUNCTION

################################################################################
# Descriptions...: SCC13,17,50的狀態碼在單身的系統應用欄位三顯示action id多語言說明
# Memo...........:
# Usage..........: CALL s_aooi150_ins (传入参数)
#                  RETURNING 回传参数
# Input parameter: p_gzcb004   狀態碼action id
# Return code....: r_gzzq004   action id多語言說明
# Date & Author..: 14/04/24 By Sarah
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi600_get_gzzq004(p_gzcb004)
   DEFINE p_gzcb004    LIKE gzcb_t.gzcb004
   DEFINE r_gzzq004    LIKE gzzq_t.gzzq004

   #抓取點擊狀態圖示時出現的popmenu上的ACTION動詞，例如：核准(approved)
   LET r_gzzq004 = ''
   SELECT gzzq004 INTO r_gzzq004
     FROM gzzq_t
    WHERE gzzq001 = 'standard'
      AND gzzq002 = p_gzcb004
      AND gzzq003 = g_dlang
   RETURN r_gzzq004
END FUNCTION

################################################################################
# Descriptions...: 檢查輸入的系統分類碼是否有落在模組標定的範圍區間內
# Memo...........:
# Usage..........: CALL azzi600_chk_gzca001(p_gzca001,p_gzca004)
#                  RETURNING r_success
# Input parameter: p_gzca001   系統分類碼
#                : p_gzca004   模組
# Return code....: r_success   檢查狀態(TRUE/FALSE)
# Date & Author..: 14/08/01 By Sarah
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi600_chk_gzca001(p_gzca001,p_gzca004)
DEFINE p_gzca001   LIKE gzca_t.gzca001
DEFINE p_gzca004   LIKE gzca_t.gzca004
DEFINE r_success   LIKE type_t.num5
DEFINE l_str       LIKE gzca_t.gzca001
DEFINE l_end       LIKE gzca_t.gzca001
DEFINE lc_gzcb004  LIKE gzcb_t.gzcb004
DEFINE lc_gzcb005  LIKE gzcb_t.gzcb005

   LET r_success = TRUE

#160516-00008 #1 mark by jrg542   
#   CASE p_gzca004
#      WHEN 1   #集團/研發
#         LET l_str = 1
#         LET l_end = 2000
#      WHEN 2   #進銷存
#         LET l_str = 2001
#         LET l_end = 4000
#      WHEN 3   #製造
#         LET l_str = 4001
#         LET l_end = 6000
#      WHEN 4   #流通
#         LET l_str = 6001
#         LET l_end = 8000
#      WHEN 5   #財務
#         LET l_str = 8001
#         LET l_end = 10000
#      WHEN 6   #其它小模組
#         LET l_str = 16001
#         LET l_end = 18000
#      WHEN 7   #User自定
#         LET l_str = 18001
#         LET l_end = 20000
#      WHEN 8   #行業別
#         LET l_str = 20001
#         LET l_end = 50000
#   END CASE
#
#   IF p_gzca001 < l_str OR p_gzca001 > l_end THEN 
#      LET r_success = FALSE
#      INITIALIZE g_errparam TO NULL 
#      LET g_errparam.extend = "" 
#      LET g_errparam.code   = "azz-00600"
#      LET g_errparam.popup  = TRUE
#      LET g_errparam.replace[1] = l_str CLIPPED
#      LET g_errparam.replace[2] = l_end CLIPPED
#      CALL cl_err()
#   END IF

#160516-00008 #1 add by jrg542 
   #撈取統分類碼是否有落在標定的範圍區間內
   SELECT gzcb004,gzcb005 INTO lc_gzcb004,lc_gzcb005 FROM gzcb_t
    WHERE gzcb001 = '4' 
     AND gzcb002 = p_gzca004;

   IF p_gzca001 < lc_gzcb004 OR p_gzca001 > lc_gzcb005 THEN 
      LET r_success = FALSE
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code   = "azz-00600"
      LET g_errparam.popup  = TRUE
      LET g_errparam.replace[1] = lc_gzcb004 CLIPPED
      LET g_errparam.replace[2] = lc_gzcb005 CLIPPED
      CALL cl_err()

   END IF 
#160516-00008 #1 add by jrg542 

   RETURN r_success
END FUNCTION

################################################################################
# Descriptions...: 檢查若存在客製環境,則提示不可修改標準資料
# Memo...........:
# Usage..........: CALL azzi600_detail_modify_chk(p_gzcb002,p_gzcb013)
#                  RETURNING r_success
# Input parameter: p_gzcb002   系統分類碼值
#                : p_gzcb013   客製(s:標準 c:客製)
# Return code....: r_success   檢查狀態(TRUE/FALSE)
# Date & Author..: 14/10/06 By Sarah
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi600_detail_modify_chk(p_gzcb002,p_gzcb013)
DEFINE p_gzcb002   LIKE gzcb_t.gzcb002
DEFINE p_gzcb013   LIKE gzcb_t.gzcb013
DEFINE r_success   LIKE type_t.num5

   LET r_success = TRUE
   
   IF g_dgenv = "c" AND p_gzcb013 = "s" THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = p_gzcb002
      LET g_errparam.code = "azz-00049"
      LET g_errparam.popup = TRUE
      CALL cl_err()

      LET r_success = FALSE   
   END IF 
   
   RETURN r_success
END FUNCTION

################################################################################
# Descriptions...: 檢查scc有沒有被使用
# Memo...........:
# Usage..........: CALL azzi600_scc_use_chk(p_type,p_gzca001,p_gzcb002)
#                  RETURNING r_success
# Input parameter: p_type      檢查類型(d:刪除檢查 a:使用檢查)
#                : p_gzca001   系統分類碼
#                : p_gzcb002   系統分類碼值
# Return code....: r_success   可否刪除(True/False)
# Date & Author..: 14/09/11 By Sarah
# Modify.........:
################################################################################
PRIVATE FUNCTION azzi600_scc_use_chk(p_type,p_gzca001,p_gzcb002)
DEFINE p_type      LIKE type_t.chr1
DEFINE p_gzca001   LIKE gzca_t.gzca001
DEFINE p_gzcb002   LIKE gzcb_t.gzcb002
DEFINE r_success   LIKE type_t.num5
DEFINE ls_cmd      STRING 
DEFINE ls_str      STRING
DEFINE l_read      base.Channel
DEFINE ls_msg      STRING
DEFINE l_prog      STRING
   
   LET r_success = TRUE
   LET l_read = base.Channel.create()
   IF cl_null(p_type) THEN LET p_type = "a" END IF
   
   #檢查系統中有沒有程式使用到這個SCC碼
   #grep 'cl_set_combo_scc(' $ERP/???/4gl/*.4gl | grep 'SCC碼'
   LET ls_cmd = "grep \"cl_set_combo_scc(\" $ERP",os.Path.separator(),
                                            "???",os.Path.separator(),
                                            "4gl",os.Path.separator(),"*.4gl",
                " | grep \"'",p_gzca001 USING "<<<<<<<<<<","')\""
   #執行指令
   CALL l_read.openPipe(ls_cmd, "r")
   
   WHILE TRUE
      LET ls_str = l_read.readLine()
      IF l_read.isEof() THEN 
         EXIT WHILE 
      END IF
      #取到的ls_str值會是像下面這行的字串
      #/u1/t10dev/erp/azz/4gl/azzi800.4gl:      CALL cl_set_combo_scc('gzxa002','1')
      #l_prog是想要截取上面字串當中azzi800這樣的程式代號
      LET l_prog = ls_str.substring(s_chr_get_index_of(ls_str,"4gl/",1)+4,s_chr_get_index_of(ls_str,".4gl",1)-1)
      IF ls_msg.getIndexOf(l_prog||",",1) = 0 THEN   #已經有的程式代號就不再組進去
         LET ls_msg = ls_msg, l_prog, ASCII 10
      END IF
   END WHILE   
   CALL l_read.close()

   #沒有傳入某一個SCC碼值,表示要檢查系統中呼叫cl_set_combo_scc_part的程式有沒有使用到這個SCC碼
   IF cl_null(p_gzcb002) THEN
   
      #grep 'cl_set_combo_scc_part(' $ERP/???/4gl/*.4gl | grep 'SCC碼'
      LET ls_cmd = "grep \"cl_set_combo_scc_part(\" $ERP",os.Path.separator(),
                                                   "???",os.Path.separator(),
                                                   "4gl",os.Path.separator(),"*.4gl",
                " | grep \"'",p_gzca001 USING "<<<<<<<<<<","','\""
      #執行指令
      CALL l_read.openPipe(ls_cmd, "r")
      WHILE TRUE
         LET ls_str = l_read.readLine()
         IF l_read.isEof() THEN 
            EXIT WHILE 
         END IF
         #取到的ls_str值會是像下面這行的字串
         #/u1/t10dev/erp/axr/4gl/axrt400.4gl:      CALL cl_set_combo_scc_part('xrdastus','13','N,X,Y')
         #l_prog是想要截取上面字串當中axrt400這樣的程式代號
         LET l_prog = ls_str.substring(s_chr_get_index_of(ls_str,"4gl/",1)+4,s_chr_get_index_of(ls_str,".4gl",1)-1)
         IF ls_msg.getIndexOf(l_prog||",",1) = 0 THEN   #已經有的程式代號就不再組進去
            LET ls_msg = ls_msg, l_prog, ASCII 10
         END IF
      END WHILE
      CALL l_read.close()
      LET ls_str = ls_msg.subString(1,ls_msg.getLength()-1)
      IF NOT cl_null(ls_str) THEN 
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ""
         IF p_type = "d" THEN
            LET g_errparam.code   = "azz-00601"  #系統分類碼(SCC)%1在系統中有%2等程式使用中，不可刪除！
         ELSE
            LET g_errparam.code   = "azz-00603"  #系統分類碼(SCC)%1在系統中有以下程式使用中%2
         END IF
         LET g_errparam.popup  = TRUE
         LET g_errparam.replace[1] = p_gzca001 USING "<<<<<<<<<<"
         LET g_errparam.replace[2] = ASCII 10, ls_str
         CALL cl_err()
         LET r_success = FALSE
      END IF

   #有傳入某一個SCC碼值,表示要檢查系統中呼叫cl_set_combo_scc_part的程式有沒有使用到這個SCC碼的這個值(gzcb002)
   ELSE

      #grep 'cl_set_combo_scc_part(' $ERP/???/4gl/*.4gl | grep 'SCC碼' | grep SCC碼值
      LET ls_cmd = "grep \"cl_set_combo_scc_part(\" $ERP",os.Path.separator(),
                                                   "???",os.Path.separator(),
                                                   "4gl",os.Path.separator(),"*.4gl",
                " | grep \"'",p_gzca001 USING "<<<<<<<<<<","','\"",
                " | grep ",p_gzcb002 CLIPPED
      #執行指令
      CALL l_read.openPipe(ls_cmd, "r")
      WHILE TRUE
         LET ls_str = l_read.readLine()
         IF l_read.isEof() THEN 
            EXIT WHILE 
         END IF
         #取到的ls_str值會是像下面這行的字串
         #/u1/t10dev/erp/axr/4gl/axrt400.4gl:      CALL cl_set_combo_scc_part('xrdastus','13','N,X,Y')
         #l_prog是想要截取上面字串當中axrt400這樣的程式代號
         LET l_prog = ls_str.substring(s_chr_get_index_of(ls_str,"4gl/",1)+4,s_chr_get_index_of(ls_str,".4gl",1)-1)
         IF ls_msg.getIndexOf(l_prog||",",1) = 0 THEN   #已經有的程式代號就不再組進去
            LET ls_msg = ls_msg, l_prog, ASCII 10
         END IF
      END WHILE
      CALL l_read.close()
      LET ls_str = ls_msg.subString(1,ls_msg.getLength()-1)
      IF NOT cl_null(ls_str) THEN 
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ""
         LET g_errparam.code   = "azz-00602"  #系統分類碼(SCC)%1的值%2在系統中有%3等程式使用中，不可刪除！
         LET g_errparam.popup  = TRUE
         LET g_errparam.replace[1] = p_gzca001 USING "<<<<<<<<<<"
         LET g_errparam.replace[2] = p_gzcb002
         LET g_errparam.replace[3] = ASCII 10, ls_str
         CALL cl_err()
         LET r_success = FALSE
      END IF
   END IF
   
   #171011-00013#1 -S add
   IF cl_null(ls_msg) THEN 
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = ""
      LET g_errparam.code   = "sub-01506"  #無任何程式使用
      LET g_errparam.popup  = TRUE
      CALL cl_err()
   END IF
   #171011-00013#1 -E add
   
   RETURN r_success

END FUNCTION

 
{</section>}
 
