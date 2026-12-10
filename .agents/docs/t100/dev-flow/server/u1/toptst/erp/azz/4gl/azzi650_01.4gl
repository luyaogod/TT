#該程式未解開Section, 採用最新樣板產出!
#該程式非freestyle程式!
{<section id="azzi650_01.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0001(2014-05-23 16:27:56), PR版次:0001(1900-01-01 00:00:00)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000672
#+ Filename...: azzi650_01
#+ Description: 應用分類碼開窗
#+ Creator....: 00593(2014-05-23 16:02:27)
#+ Modifier...: 00593 -SD/PR- 00000
 
{</section>}
 
{<section id="azzi650_01.global" type="s" >}
#應用 i02 樣板自動產生(Version:73)
#add-point:填寫註解說明 name="global.memo"
#Memos
#end add-point
#add-point:填寫註解說明(客製用) name="global.memo_customerization"

#end add-point
#(ver:46) ---start---
#add-point:填寫註解說明(行業用) name="global.memo_industry"

#end add-point
#(ver:46) --- end ---
 
IMPORT os
IMPORT util
IMPORT JAVA com.fourjs.fgl.lang.FglRecord  #(ver:47) add
#add-point:增加匯入項目 name="global.import"

#end add-point
 
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"
GLOBALS   #(ver:36) add
   DEFINE mc_data_owner_check LIKE type_t.num5   #(ver:36) add
   #(ver:47) ---add start---
   #單身匯excel POI變數
   TYPE rec_arr_type           ARRAY [] OF com.fourjs.fgl.lang.FglRecord
   DEFINE g_export_tag         DYNAMIC ARRAY OF rec_arr_type                 #畫面欄位數
   DEFINE g_export_tabname     DYNAMIC ARRAY OF STRING                       #畫面名稱
   #(ver:47) --- add end ---
END GLOBALS   #(ver:36) add
 
#add-point:增加匯入變數檔 name="global.inc"

#end add-point
 
#單身 type 宣告
PRIVATE TYPE type_g_oocq_d RECORD
       check LIKE type_t.chr500, 
   oocq001 LIKE oocq_t.oocq001, 
   oocq002 LIKE oocq_t.oocq002, 
   oocql004 LIKE oocql_t.oocql004
       END RECORD
 
 
DEFINE g_detail_multi_table_t    RECORD
      oocql001 LIKE oocql_t.oocql001,
      oocql002 LIKE oocql_t.oocql002,
      oocql003 LIKE oocql_t.oocql003,
      oocql004 LIKE oocql_t.oocql004
      END RECORD
 
#add-point:自定義模組變數(Module Variable) (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="global.variable"

#end add-point
 
#模組變數(Module Variables)
DEFINE g_oocq_d          DYNAMIC ARRAY OF type_g_oocq_d #單身變數
DEFINE g_oocq_d_t        type_g_oocq_d                  #單身備份
DEFINE g_oocq_d_o        type_g_oocq_d                  #單身備份
DEFINE g_oocq_d_mask_o   DYNAMIC ARRAY OF type_g_oocq_d #單身變數
DEFINE g_oocq_d_mask_n   DYNAMIC ARRAY OF type_g_oocq_d #單身變數
 
      
DEFINE g_wc2                STRING
DEFINE g_sql                STRING
DEFINE g_forupd_sql         STRING                        #SELECT ... FOR UPDATE SQL
DEFINE g_before_input_done  LIKE type_t.num5
DEFINE g_cnt                LIKE type_t.num10    
DEFINE l_ac                 LIKE type_t.num10             #目前處理的ARRAY CNT 
DEFINE g_curr_diag          ui.Dialog                     #Current Dialog
DEFINE gwin_curr            ui.Window                     #Current Window
DEFINE gfrm_curr            ui.Form                       #Current Form
DEFINE g_temp_idx           LIKE type_t.num10             #單身 所在筆數(暫存用)
DEFINE g_detail_idx         LIKE type_t.num10             #單身 所在筆數(所有資料)
DEFINE g_detail_cnt         LIKE type_t.num10             #單身 總筆數(所有資料)
DEFINE g_ref_fields         DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_rtn_fields         DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_ref_vars           DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE gs_keys              DYNAMIC ARRAY OF VARCHAR(500) #同步資料用陣列
DEFINE gs_keys_bak          DYNAMIC ARRAY OF VARCHAR(500) #同步資料用陣列
DEFINE g_insert             LIKE type_t.chr5              #是否導到其他page
DEFINE g_error_show         LIKE type_t.num5
DEFINE g_chk                BOOLEAN
DEFINE g_aw                 STRING                        #確定當下點擊的單身
DEFINE g_log1               STRING                        #log用
DEFINE g_log2               STRING                        #log用
DEFINE g_current_page       LIKE type_t.num10             #目前所在頁數   #(ver:42)
DEFINE g_err_rec            LIKE type_t.chr1              #紀錄是否有錯誤   #161130-00056
 
#多table用wc
DEFINE g_wc_table           STRING
 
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
 
{<section id="azzi650_01.main" type="s" >}
#應用 a27 樣板自動產生(Version:7)
#+ 作業開始(子程式類型)
PUBLIC FUNCTION azzi650_01(--) RETURNS ()   #200213-00032
   #add-point:main段變數傳入 name="main.get_var"
   
   #end add-point
   )
   #add-point:main段define(客製用) name="main.define_customerization"
   
   #end add-point   
   #add-point:main段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="main.define"
   
   #end add-point   
   
   #設定SQL錯誤記錄方式 (模組內定義有效)
   WHENEVER ERROR CALL cl_err_msg_log
 
   #add-point:作業初始化 name="main.init"
   
   #end add-point
   
   
 
   #LOCK CURSOR (identifier)
 
   
   #add-point:main段define_sql name="main.body.define_sql"
   
   #end add-point 
   LET g_forupd_sql = "SELECT oocq001,oocq002 FROM oocq_t WHERE oocqent=? AND oocq001=? AND oocq002=? FOR UPDATE"
   #add-point:main段define_sql name="main.body.after_define_sql"
   
   #end add-point 
   LET g_forupd_sql = cl_sql_forupd(g_forupd_sql)
   LET g_forupd_sql = cl_sql_add_mask(g_forupd_sql)              #遮蔽特定資料
   DECLARE azzi650_01_bcl CURSOR FROM g_forupd_sql
 
 
   
   #畫面開啟 (identifier)
   OPEN WINDOW w_azzi650_01 WITH FORM cl_ap_formpath("azz","azzi650_01")
   
   #瀏覽頁簽資料初始化
   CALL cl_ui_init()
   
   #程式初始化
   CALL azzi650_01_init()   
 
   #進入選單 Menu (="N")
   CALL azzi650_01_ui_dialog() 
 
   #畫面關閉
   CLOSE WINDOW w_azzi650_01
 
   
   
 
   #add-point:離開前 name="main.exit"
   
   #end add-point
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi650_01.init" type="s" >}
#+ 畫面資料初始化
PRIVATE FUNCTION azzi650_01_init() RETURNS ()   #200213-00032
   #add-point:init段define(客製用) name="init.define_customerization"
   
   #end add-point
   #190108-00038 ---start---
   DEFINE tpl_msg            STRING   #200630-00032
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
   
   LET gwin_curr = ui.Window.getCurrent()   #180517-00033
   LET gfrm_curr = gwin_curr.getForm()      #180517-00033
 
   
   
   LET g_error_show = 1
   LET g_err_rec = "N"   #161130-00056
   
   #190108-00038 ---start---
   CALL gfrm_curr.setElementHidden('ui_change',1)   #隱藏畫面切換action
   #190108-00038 --- end ---
 
   #add-point:畫面資料初始化 name="init.init"
   
   #end add-point
   
   #第一次進入init段時才跑default_search()，以避免後續作畫面轉換時因為重複執行init()段而導致g_wc條件值被異動
   IF cl_null(gs_first_time) OR gs_first_time <> "N" THEN   #190108-00038
      CALL azzi650_01_default_search()
   END IF   #190108-00038
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.ui_dialog" type="s" >}
#+ 功能選單 
PRIVATE FUNCTION azzi650_01_ui_dialog() RETURNS ()   #200213-00032
   #add-point:ui_dialog段define(客製用) name="ui_dialog.define_customerization"
   
   #end add-point
   DEFINE li_idx   LIKE type_t.num10
   DEFINE la_param  RECORD #串查用
             prog   STRING,
             param  DYNAMIC ARRAY OF STRING
                    END RECORD
   DEFINE ls_js     STRING
   DEFINE l_cmd_token           base.StringTokenizer   #報表作業cmdrun使用 
   DEFINE l_cmd_next            STRING                 #報表作業cmdrun使用
   DEFINE l_cmd_cnt             LIKE type_t.num5       #報表作業cmdrun使用
   DEFINE l_cmd_prog_arg        STRING                 #報表作業cmdrun使用
   DEFINE l_cmd_arg             STRING                 #報表作業cmdrun使用
   #(ver:47) ---add start---
   DEFINE l_arr_len       INTEGER
   DEFINE l_arr_cnt       INTEGER
   DEFINE lb_get_type     LIKE type_t.chr20
   #(ver:47) --- add end ---
   #add-point:ui_dialog段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_dialog.define"
   
   #end add-point 
   
   #add-point:Function前置處理  name="ui_dialog.pre_function"
   
   #end add-point
   
   LET g_action_choice = " "  
#  LET gwin_curr = ui.Window.getCurrent()   #180517-00033 mark
#  LET gfrm_curr = gwin_curr.getForm()      #180517-00033 mark
 
   CALL cl_set_act_visible("accept,cancel", FALSE)
   
   LET g_detail_idx = 1
   
   #add-point:ui_dialog段before dialog  name="ui_dialog.before_dialog"
   
   #end add-point
   
   WHILE TRUE
   
      IF g_action_choice = "logistics" THEN
         #清除畫面及相關資料
         CLEAR FORM
         CALL g_oocq_d.clear()
 
         LET g_wc2 = ' 1=2'
         LET g_action_choice = ""
         CALL azzi650_01_init()
      END IF
   
      #190108-00038 ---start---
      
      #190108-00038 --- end ---
 
      CALL azzi650_01_b_fill(g_wc2)
   
      DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
         DISPLAY ARRAY g_oocq_d TO s_detail1.* ATTRIBUTE(COUNT=g_detail_cnt) 
      
            BEFORE DISPLAY 
               #add-point:ui_dialog段before display  name="ui_dialog.body.before_display"
               
               #end add-point
               #讓各頁籤能夠同步指到特定資料
               CALL FGL_SET_ARR_CURR(g_detail_idx)
               #add-point:ui_dialog段before display2 name="ui_dialog.body.before_display2"
               
               #end add-point
               
            BEFORE ROW
               #(ver:42) ---start---
               LET g_current_page = 1
               CALL azzi650_01_idx_chk()
               #(ver:42) --- end ---
               LET g_detail_idx = DIALOG.getCurrentRow("s_detail1")
               LET l_ac = g_detail_idx
               LET g_temp_idx = l_ac
               DISPLAY g_detail_idx TO FORMONLY.idx
               CALL cl_show_fld_cont() 
               #顯示followup圖示
               #應用 a48 樣板自動產生(Version:3)
   CALL azzi650_01_set_pk_array()
   #add-point:ON ACTION agendum name="show.follow_pic"
   
   #END add-point
   CALL cl_user_overview_set_follow_pic()
  
 
 
 
               #add-point:display array-before row name="ui_dialog.before_row"
               
               #end add-point
         
            #自訂ACTION(detail_show,page_1)
            
               
         END DISPLAY
      
 
      
         #add-point:ui_dialog段自定義display array name="ui_dialog.more_displayarray"
         
         #end add-point
    
         BEFORE DIALOG
            CALL cl_ap_code_set_action() #171110-00013#1
            IF g_temp_idx > 0 THEN
               LET l_ac = g_temp_idx
               CALL DIALOG.setCurrentRow("s_detail1",l_ac)
               LET g_temp_idx = 1
            END IF
            LET g_curr_diag = ui.DIALOG.getCurrent()         
            CALL DIALOG.setSelectionMode("s_detail1", 1)
 
            #add-point:ui_dialog段before name="ui_dialog.b_dialog"
            
            #end add-point
            NEXT FIELD CURRENT
      
         
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION cmd
            LET g_action_choice="cmd"
            IF cl_auth_chk_act("cmd") THEN
               
               #add-point:ON ACTION cmd name="menu.cmd"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a67 樣板自動產生(Version:1)
         ON ACTION delete
            LET g_action_choice="delete"
            CALL azzi650_01_show_ownid_msg()
            #因為不呼叫cl_auth_chk_act()，所以需另外紀錄log，
            #但紀錄log時需紀錄status，與鴻傑討論後，決議先一律紀錄成功
            CALL cl_log_act(g_action_choice,TRUE)
            CALL azzi650_01_delete()
            #add-point:ON ACTION delete name="menu.delete"
            
            #END add-point
            
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION insert
            LET g_action_choice="insert"
            IF cl_auth_chk_act("insert") THEN
               CALL azzi650_01_insert()
               #add-point:ON ACTION insert name="menu.insert"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a67 樣板自動產生(Version:1)
         ON ACTION modify
            LET g_action_choice="modify"
            LET g_aw = ''
            CALL azzi650_01_show_ownid_msg()
            #因為不呼叫cl_auth_chk_act()，所以需另外紀錄log，
            #但紀錄log時需紀錄status，與鴻傑討論後，決議先一律紀錄成功
            CALL cl_log_act(g_action_choice,TRUE)
            CALL azzi650_01_modify()
            #add-point:ON ACTION modify name="menu.modify"
            
            #END add-point
            
 
 
 
 
         #應用 a67 樣板自動產生(Version:1)
         ON ACTION modify_detail
            LET g_action_choice="modify_detail"
            LET g_aw = g_curr_diag.getCurrentItem()
            CALL azzi650_01_show_ownid_msg()
            #因為不呼叫cl_auth_chk_act()，所以需另外紀錄log，
            #但紀錄log時需紀錄status，與鴻傑討論後，決議先一律紀錄成功
            CALL cl_log_act(g_action_choice,TRUE)
            CALL azzi650_01_modify()
            #add-point:ON ACTION modify_detail name="menu.modify_detail"
            
            #END add-point
            
 
 
 
 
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
               CALL azzi650_01_query()
               #add-point:ON ACTION query name="menu.query"
               
               #END add-point
               #應用 a59 樣板自動產生(Version:3)  
               CALL g_curr_diag.setCurrentRow("s_detail1",1)
 
 
 
 
            END IF
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION reproduce
            LET g_action_choice="reproduce"
            IF cl_auth_chk_act("reproduce") THEN
               
               #add-point:ON ACTION reproduce name="menu.reproduce"
               
               #END add-point
               
            END IF
 
 
 
 
      
         ON ACTION exporttoexcel
            LET g_action_choice="exporttoexcel"
            IF cl_auth_chk_act("exporttoexcel") THEN
               #(ver:47) ---start---
               #因應匯出excel規則調整，需同時符合新舊做法
               LET lb_get_type = cl_get_exporttoexcel_type()
               #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_type_change"
               
               #END add-point
               DISPLAY "lb_get_type:",lb_get_type
 
               CASE
                  WHEN lb_get_type = "poi"   #使用poi樣板
                     CALL g_export_node.clear()
                     LET l_arr_len = g_oocq_d.getLength()
                     LET g_export_tag[1] = rec_arr_type.create(l_arr_len)
                     LET g_export_tabname[1] = "s_detail1"
                     FOR l_arr_cnt = 1 TO l_arr_len
                        LET g_export_tag[1][l_arr_cnt] = g_oocq_d[l_arr_cnt]
                     END FOR
 
 
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_poi"
                     
                     #END add-point
                     CALL cl_export_to_excel_getpage()
                     CALL cl_export_poi()
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_after_poi"
                     
                     #END add-point
 
                  OTHERWISE   #使用原始樣板
               #(ver:47) --- end ---
                     CALL g_export_node.clear()
                     LET g_export_node[1] = base.typeInfo.create(g_oocq_d)
                     LET g_export_id[1]   = "s_detail1"
 
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel"
                     
                     #END add-point
                     CALL cl_export_to_excel_getpage()
                     CALL cl_export_to_excel()
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_after"   #(ver:40)
                     
                     #END add-point
               END CASE   #(ver:47) add
            END IF
       
         ON ACTION close
            LET INT_FLAG=FALSE         
            LET g_action_choice="exit"
            CANCEL DIALOG
      
         ON ACTION exit
            LET g_action_choice="exit"
            CANCEL DIALOG
            
         
 
            #180611-00048
         
         #應用 a46 樣板自動產生(Version:3)
         #新增相關文件
         ON ACTION related_document
            CALL azzi650_01_set_pk_array()
            IF cl_auth_chk_act("related_document") THEN
               #add-point:ON ACTION related_document name="ui_dialog.dialog.related_document"
               
               #END add-point
               CALL cl_doc()
            END IF
            
         ON ACTION agendum
            CALL azzi650_01_set_pk_array()
            #add-point:ON ACTION agendum name="ui_dialog.dialog.agendum"
            
            #END add-point
            CALL cl_user_overview()
            CALL cl_user_overview_set_follow_pic()
         
         ON ACTION followup
            CALL azzi650_01_set_pk_array()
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
      
      IF g_action_choice = "exit" AND NOT cl_null(g_action_choice) THEN
         #add-point:ui_dialog段離開dialog前 name="ui_dialog.b_exit"
         
         #end add-point
         EXIT WHILE
      END IF
      
   END WHILE
 
   CALL cl_set_act_visible("accept,cancel", TRUE)
 
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.query" type="s" >}
#+ QBE資料查詢
PRIVATE FUNCTION azzi650_01_query() RETURNS ()   #200213-00032
   #add-point:query段define(客製用) name="query.define_customerization"
   
   #end add-point
   DEFINE ls_wc      LIKE type_t.chr500
   DEFINE ls_return  STRING
   DEFINE ls_result  STRING 
   DEFINE lp_str     STRING   #201109-00009
   #add-point:query段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="query.define"
   
   #end add-point 
   
   #add-point:Function前置處理  name="query.pre_function"
   
   #end add-point
   
   LET INT_FLAG = 0
   CLEAR FORM
   CALL g_oocq_d.clear()
   
   LET g_qryparam.state = "c"
   
   #wc備份
   LET ls_wc = g_wc2
   
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
 
      CONSTRUCT g_wc2 ON check,oocq001,oocq002,oocql004 
 
         FROM s_detail1[1].check,s_detail1[1].oocq001,s_detail1[1].oocq002,s_detail1[1].oocql004 
      
         
      
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD check
            #add-point:BEFORE FIELD check name="query.b.page1.check"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD check
            
            #add-point:AFTER FIELD check name="query.a.page1.check"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.check
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD check
            #add-point:ON ACTION controlp INFIELD check name="query.c.page1.check"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq001
            #add-point:BEFORE FIELD oocq001 name="query.b.page1.oocq001"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq001
            
            #add-point:AFTER FIELD oocq001 name="query.a.page1.oocq001"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq001
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq001
            #add-point:ON ACTION controlp INFIELD oocq001 name="query.c.page1.oocq001"
            
            #END add-point
 
 
         #Ctrlp:construct.c.page1.oocq002
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq002
            #add-point:ON ACTION controlp INFIELD oocq002 name="construct.c.page1.oocq002"
            #此段落由子樣板a08產生
            #開窗c段
            INITIALIZE g_qryparam.* TO NULL
            LET g_qryparam.state = 'c'
            LET g_qryparam.reqry = FALSE
            CALL q_oocq002()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO oocq002  #顯示到畫面上
            NEXT FIELD oocq002                     #返回原欄位
    


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq002
            #add-point:BEFORE FIELD oocq002 name="query.b.page1.oocq002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq002
            
            #add-point:AFTER FIELD oocq002 name="query.a.page1.oocq002"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocql004
            #add-point:BEFORE FIELD oocql004 name="query.b.page1.oocql004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocql004
            
            #add-point:AFTER FIELD oocql004 name="query.a.page1.oocql004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocql004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocql004
            #add-point:ON ACTION controlp INFIELD oocql004 name="query.c.page1.oocql004"
            
            #END add-point
 
 
  
         
 
      
         BEFORE CONSTRUCT
            #add-point:cs段more_construct name="cs.before_construct"
            
            #end add-point 
      
      END CONSTRUCT
  
      #add-point:query段more_construct name="query.more_construct"
      
      #end add-point 
  
      BEFORE DIALOG 
         CALL cl_qbe_init()
         #add-point:query段before_dialog name="query.before_dialog"
         
         #end add-point 
      
      ON ACTION qbe_select
         CLEAR FORM #200326-00032#1
         CALL cl_qbe_list("c") RETURNING ls_wc
      
      ON ACTION qbe_save
         CALL cl_qbe_save()
      
      ON ACTION accept 
         CALL cl_qbe_auto_save() #180530-00049#1
         ACCEPT DIALOG
         
      ON ACTION cancel
         LET INT_FLAG = 1
      #  CANCEL DIALOG   #(ver:44) mark
         EXIT DIALOG   #(ver:44)
      
      #交談指令共用ACTION
      &include "common_action.4gl"
      CONTINUE DIALOG 
   END DIALOG
 
   #add-point:query段after_construct name="query.after_construct"
   
   #end add-point
 
   IF INT_FLAG THEN
      LET INT_FLAG = 0
      #還原
      #LET g_wc2 = ls_wc
      LET g_wc2 = " 1=2"
      RETURN
   ELSE
      LET g_error_show = 1
      LET g_detail_idx = 1
   END IF
    
   CALL azzi650_01_b_fill(g_wc2)
 
   IF g_detail_cnt = 0 AND NOT INT_FLAG THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = -100 
      LET g_errparam.popup = TRUE 
      CALL cl_err()
   END IF
   
   LET INT_FLAG = FALSE
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.insert" type="s" >}
#+ 資料新增
PRIVATE FUNCTION azzi650_01_insert() RETURNS ()   #200213-00032
   #add-point:insert段define(客製用) name="insert.define_customerization"
   
   #end add-point
   #add-point:delete段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="insert.define"
   
   #end add-point                
   
   #add-point:Function前置處理  name="insert.pre_function"
   
   #end add-point
   
   #add-point:單身新增前 name="insert.b_insert"
   
   #end add-point
   
   LET g_insert = 'Y'
   CALL azzi650_01_modify()
            
   #add-point:單身新增後 name="insert.a_insert"
   
   #end add-point
 
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.modify" type="s" >}
#+ 資料修改
PRIVATE FUNCTION azzi650_01_modify() RETURNS ()   #200213-00032
   #add-point:modify段define(客製用) name="modify.define_customerization"
   
   #end add-point
   DEFINE  l_cmd                  LIKE type_t.chr1
   DEFINE  l_ac_t                 LIKE type_t.num10               #未取消的ARRAY CNT 
   DEFINE  l_n                    LIKE type_t.num10               #檢查重複用  
   DEFINE  l_cnt                  LIKE type_t.num10               #檢查重複用  
   DEFINE  l_lock_sw              LIKE type_t.chr1                #單身鎖住否  
   DEFINE  l_allow_insert         LIKE type_t.num5                #可新增否 
   DEFINE  l_allow_delete         LIKE type_t.num5                #可刪除否  
   DEFINE  l_count                LIKE type_t.num10
   DEFINE  l_i                    LIKE type_t.num10
   DEFINE  ls_return              STRING
   DEFINE  l_var_keys             DYNAMIC ARRAY OF STRING
   DEFINE  l_field_keys           DYNAMIC ARRAY OF STRING
   DEFINE  l_vars                 DYNAMIC ARRAY OF STRING
   DEFINE  l_fields               DYNAMIC ARRAY OF STRING
   DEFINE  l_var_keys_bak         DYNAMIC ARRAY OF STRING
   DEFINE  li_reproduce           LIKE type_t.num10
   DEFINE  li_reproduce_target    LIKE type_t.num10
   DEFINE  lb_reproduce           BOOLEAN
   DEFINE  l_insert               BOOLEAN
   DEFINE  ls_mdl_str             STRING   #180411-00062
   DEFINE  ls_sqladdon_t          STRING   #200828-00027
   #add-point:modify段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="modify.define"
   
   #end add-point 
   
   #add-point:Function前置處理  name="modify.pre_function"
   
   #end add-point
   
#  LET g_action_choice = ""   #(ver:35) mark
   
   LET g_qryparam.state = "i"
 
   LET l_allow_insert = cl_auth_detail_input("insert")
   LET l_allow_delete = cl_auth_detail_input("delete")
   
   #add-point:modify開始前 name="modify.define_sql"
   
   #end add-point
   
   LET INT_FLAG = FALSE
   LET lb_reproduce = FALSE
   LET l_insert = FALSE
 
   #關閉被遮罩相關欄位輸入, 無法確定USER是否會需要輸入此欄位
   #因此先行關閉, 若有需要可於下方add-point中自行開啟
   CALL cl_mask_set_no_entry()
 
   #add-point:modify段修改前 name="modify.before_input"
   
   #end add-point
 
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
 
      #Page1 預設值產生於此處
      INPUT ARRAY g_oocq_d FROM s_detail1.*
          ATTRIBUTE(COUNT = g_detail_cnt,WITHOUT DEFAULTS, #MAXCOUNT = g_max_rec,
                  INSERT ROW = l_allow_insert, 
                  DELETE ROW = l_allow_delete,
                  APPEND ROW = l_allow_insert)
 
         #自訂ACTION(detail_input,page_1)
         
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION update_item
            LET g_action_choice="update_item"
            IF cl_auth_chk_act("update_item") THEN
               
               #add-point:ON ACTION update_item name="input.detail_input.page1.update_item"
               #應用 a71 樣板自動產生(Version:2)
               IF NOT cl_null(g_oocq_d[l_ac].oocq001)
                  AND NOT cl_null(g_oocq_d[l_ac].oocq002)
               THEN
                  CALL n_oocql(g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002)
                  INITIALIZE g_ref_fields TO NULL
                  LET g_ref_fields[1] = g_oocq_d[l_ac].oocq001
                  LET g_ref_fields[2] = g_oocq_d[l_ac].oocq002
                  #同一個多語言表格，預設只產生第一個欄位的多語言開窗，若有多個欄位請自行調整以下程式段
                  LET ls_mdl_str = "SELECT oocql004 FROM oocql_t ",
                                   " WHERE oocql001 = ? ",
                                     " AND oocql002 = ? ",
                                     " AND oocqlent = ", g_enterprise,
                                     " AND oocql003 = '",g_lang,"'"
          
                  CALL ap_ref_array2(g_ref_fields, ls_mdl_str,"") RETURNING g_rtn_fields
                  LET g_oocq_d[l_ac].oocql004 = g_rtn_fields[1]
                  DISPLAY BY NAME g_oocq_d[l_ac].oocql004
               END IF



               #END add-point
            END IF
 
 
 
 
         
         BEFORE INPUT
            IF g_insert = 'Y' AND NOT cl_null(g_insert) THEN 
              CALL FGL_SET_ARR_CURR(g_oocq_d.getLength()+1) 
              LET g_insert = 'N' 
           END IF 
 
            CALL azzi650_01_b_fill(g_wc2)
            LET g_detail_cnt = g_oocq_d.getLength()
         
         BEFORE ROW
            #add-point:modify段before row name="input.body.before_row2"
            
            #end add-point  
            #(ver:42) ---start---
            LET g_current_page = 1
            CALL azzi650_01_idx_chk()
            #(ver:42) --- end ---
            LET l_insert = FALSE
            LET g_detail_idx = DIALOG.getCurrentRow("s_detail1")
            LET l_cmd = ''
            LET l_ac_t = l_ac 
            LET l_ac = g_detail_idx
            LET l_lock_sw = 'N'            #DEFAULT
            LET l_n = ARR_COUNT()
            DISPLAY l_ac TO FORMONLY.idx
            DISPLAY g_oocq_d.getLength() TO FORMONLY.cnt
         
            CALL s_transaction_begin()
            LET g_detail_cnt = g_oocq_d.getLength()
            
            IF g_detail_cnt >= l_ac 
               AND g_oocq_d[l_ac].oocq001 IS NOT NULL
               AND g_oocq_d[l_ac].oocq002 IS NOT NULL
 
            THEN
               LET l_cmd='u'
               LET g_oocq_d_t.* = g_oocq_d[l_ac].*  #BACKUP
               LET g_oocq_d_o.* = g_oocq_d[l_ac].*  #BACKUP
               IF NOT azzi650_01_lock_b("oocq_t") THEN
                  LET l_lock_sw='Y'
               ELSE
                  FETCH azzi650_01_bcl INTO g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002
                  IF SQLCA.SQLCODE THEN
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = g_oocq_d_t.oocq001,":",SQLERRMESSAGE  
                     LET g_errparam.code = SQLCA.SQLCODE
                     LET g_errparam.popup = TRUE 
                     CALL cl_err()
                     LET l_lock_sw = "Y"
                     RETURN   #190806-00019
                  END IF
                  
                  #遮罩相關處理
                  LET g_oocq_d_mask_o[l_ac].* =  g_oocq_d[l_ac].*
                  CALL azzi650_01_oocq_t_mask()
                  LET g_oocq_d_mask_n[l_ac].* =  g_oocq_d[l_ac].*
                  
                  CALL azzi650_01_detail_show()
                  CALL cl_show_fld_cont()
               END IF
            ELSE
               LET l_cmd='a'
            END IF
            CALL azzi650_01_set_entry_b(l_cmd)
            CALL azzi650_01_set_no_entry_b(l_cmd)
            #add-point:modify段before row name="input.body.before_row"
            
            #end add-point  
            #其他table資料備份(確定是否更改用)
            
LET g_detail_multi_table_t.oocql001 = g_oocq_d[l_ac].oocq001
LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002
LET g_detail_multi_table_t.oocql003 = g_dlang
LET g_detail_multi_table_t.oocql004 = g_oocq_d[l_ac].oocql004
 
            #其他table進行lock
            
            INITIALIZE l_var_keys TO NULL 
            INITIALIZE l_field_keys TO NULL 
            INITIALIZE g_errparam TO NULL   #161130-00056
            LET l_field_keys[01] = 'oocqlent'
            LET l_var_keys[01] = g_enterprise
            LET l_field_keys[02] = 'oocql001'
            LET l_var_keys[02] = g_oocq_d[l_ac].oocq001
            LET l_field_keys[03] = 'oocql002'
            LET l_var_keys[03] = g_oocq_d[l_ac].oocq002
            LET l_field_keys[04] = 'oocql003'
            LET l_var_keys[04] = g_dlang
            IF NOT cl_multitable_lock(l_var_keys,l_field_keys,'oocql_t') THEN
               RETURN 
            END IF 
 
        
         BEFORE INSERT
            
            LET l_insert = TRUE
            IF s_transaction_chk("N",0) THEN
               CALL s_transaction_begin()
            END IF
            LET l_n = ARR_COUNT()
            LET l_cmd = 'a'
            CALL azzi650_01_idx_chk()   #(ver:42)
            INITIALIZE g_oocq_d_t.* TO NULL
            INITIALIZE g_oocq_d_o.* TO NULL
            INITIALIZE g_oocq_d[l_ac].* TO NULL 
            #公用欄位給值(單身)
            
            #自定義預設值(單身1)
                  LET g_oocq_d[l_ac].check = "N"
      LET g_oocq_d[l_ac].oocq001 = "3114"
 
            #add-point:modify段before備份 name="input.body.before_bak"
            
            #end add-point
            LET g_oocq_d_t.* = g_oocq_d[l_ac].*     #新輸入資料
            LET g_oocq_d_o.* = g_oocq_d[l_ac].*     #新輸入資料
            CALL cl_show_fld_cont()
            IF lb_reproduce THEN
               LET lb_reproduce = FALSE
               LET g_oocq_d[li_reproduce_target].* = g_oocq_d[li_reproduce].*
 
               LET g_oocq_d[g_oocq_d.getLength()].oocq001 = NULL
               LET g_oocq_d[g_oocq_d.getLength()].oocq002 = NULL
 
            END IF
            
LET g_detail_multi_table_t.oocql001 = g_oocq_d[l_ac].oocq001
LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002
LET g_detail_multi_table_t.oocql003 = g_dlang
LET g_detail_multi_table_t.oocql004 = g_oocq_d[l_ac].oocql004
 
            CALL azzi650_01_set_entry_b(l_cmd)
            CALL azzi650_01_set_no_entry_b(l_cmd)
            #add-point:modify段before insert name="input.body.before_insert"
            
            #end add-point  
  
         AFTER INSERT
            IF INT_FLAG THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CALL cl_err()
               LET INT_FLAG = 0
               CANCEL INSERT
            END IF
               
            LET l_count = 1  
            SELECT COUNT(1) INTO l_count FROM oocq_t 
             WHERE oocqent = g_enterprise AND oocq001 = g_oocq_d[l_ac].oocq001
                                       AND oocq002 = g_oocq_d[l_ac].oocq002
 
                
            #資料未重複, 插入新增資料
            IF l_count = 0 THEN 
               #add-point:單身新增前 name="input.body.b_insert"
               
               #end add-point
            
                              INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d[g_detail_idx].oocq001
               LET gs_keys[2] = g_oocq_d[g_detail_idx].oocq002
               CALL azzi650_01_insert_b('oocq_t',gs_keys,"'1'")
                           
               #add-point:單身新增後 name="input.body.a_insert"
               
               #end add-point
            ELSE    
               INITIALIZE g_oocq_d[l_ac].* TO NULL
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = 'INSERT' 
               LET g_errparam.code = "std-00006" 
               LET g_errparam.popup = TRUE 
               CALL cl_err()
               CANCEL INSERT
            END IF
 
            IF SQLCA.SQLCODE THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
               LET g_errparam.code = SQLCA.SQLCODE
               LET g_errparam.popup = TRUE 
               CALL cl_err()
               CANCEL INSERT
            ELSE
               #先刷新資料
               #CALL azzi650_01_b_fill(g_wc2)
               #資料多語言用-增/改
                        INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE l_var_keys_bak TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_oocq_d[l_ac].oocq001 = g_detail_multi_table_t.oocql001 AND
         g_oocq_d[l_ac].oocq002 = g_detail_multi_table_t.oocql002 AND
         g_oocq_d[l_ac].oocql004 = g_detail_multi_table_t.oocql004 THEN
         ELSE 
            LET l_var_keys[01] = g_enterprise
            LET l_field_keys[01] = 'oocqlent'
            LET l_var_keys_bak[01] = g_enterprise
            LET l_var_keys[02] = g_oocq_d[l_ac].oocq001
            LET l_field_keys[02] = 'oocql001'
            LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
            LET l_var_keys[03] = g_oocq_d[l_ac].oocq002
            LET l_field_keys[03] = 'oocql002'
            LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
            LET l_var_keys[04] = g_dlang
            LET l_field_keys[04] = 'oocql003'
            LET l_var_keys_bak[04] = g_detail_multi_table_t.oocql003
            LET l_vars[01] = g_oocq_d[l_ac].oocql004
            LET l_fields[01] = 'oocql004'
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'oocql_t')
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
         #161130-00056 --- end ---   #161130-00056
               #add-point:input段-after_insert name="input.body.a_insert2"
               
               #end add-point
               ##ERROR 'INSERT O.K'
               LET g_detail_cnt = g_detail_cnt + 1
 
            #  LET g_wc2 = g_wc2, " OR (oocq001 = '", g_oocq_d[l_ac].oocq001, "' "   #200828-00027 mark
               LET ls_sqladdon_t= " OR (oocq001 = '", g_oocq_d[l_ac].oocq001, "' "   #200828-00027
                                  ," AND oocq002 = '", g_oocq_d[l_ac].oocq002, "' "
 
                                  ,")"
               
               #200828-00027 -S-
               #檢查後增加,以避免被重複加入g_wc2
               IF NOT g_wc2.getIndexOf(ls_sqladdon_t,1) THEN
                  LET g_wc2 = g_wc2, ls_sqladdon_t      #200917-00047 偵測若已存在則不加入
               END IF
               #200828-00027 -E-
            END IF                
              
         BEFORE DELETE                            #是否取消單身
            IF l_cmd = 'a' THEN
               LET l_cmd='d'
            ELSE
               #add-point:單身刪除ask前 name="input.body.b_delete_ask"
               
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
 
               #171006-00020 ---start---
               #確定是否有刪除的權限
               #先確定該table有ownid
               IF cl_getField("oocq_t","") THEN
                  IF NOT cl_auth_chk_act_permission("delete") THEN
                     #有目前權限無法刪除的資料
                     CANCEL DELETE
                  END IF
               END IF
               #171006-00020 --- end ---
              
               #add-point:單身刪除前 name="input.body.b_delete"
               
               #end add-point   
               
               DELETE FROM oocq_t
                WHERE oocqent = g_enterprise AND 
                      oocq001 = g_oocq_d_t.oocq001
                      AND oocq002 = g_oocq_d_t.oocq002
 
                      
               #add-point:單身刪除中 name="input.body.m_delete"
               
               #end add-point  
                      
               IF SQLCA.SQLCODE THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
                  LET g_errparam.code = SQLCA.SQLCODE
                  LET g_errparam.popup = TRUE 
                  CALL cl_err()
                  CANCEL DELETE   
               ELSE
                  LET g_detail_cnt = g_detail_cnt-1
                  
                  INITIALIZE l_var_keys_bak TO NULL 
                  INITIALIZE l_field_keys TO NULL 
                  INITIALIZE g_errparam TO NULL    #161130-00056
                  LET l_field_keys[01] = 'oocqlent'
                  LET l_var_keys_bak[01] = g_enterprise
                  LET l_field_keys[02] = 'oocql001'
                  LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
                  LET l_field_keys[03] = 'oocql002'
                  LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
                  CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'oocql_t')
                  #161130-00056 ---start---
                  IF NOT cl_null(g_errparam.code) THEN
                     LET g_err_rec = 'Y'
                  END IF
                  #161130-00056 --- end ---
 
                  
                  #161130-00056 ---start---
                  IF g_err_rec = 'Y' THEN
                     CALL s_transaction_end('N','0')
                     CLOSE azzi650_01_bcl
                     LET g_err_rec = 'N'
                     CANCEL DELETE
                  END IF
                  #161130-00056 --- end ---   #161130-00056
                  #add-point:單身刪除後 name="input.body.a_delete"
                  
                  #end add-point
                  #修改歷程記錄(刪除)
                  CALL azzi650_01_set_pk_array()
                  LET g_log1 = util.JSON.stringify(g_oocq_d[l_ac])   #(ver:38)
                  IF NOT cl_log_modified_record(g_log1,'') THEN    #(ver:38)
                  ELSE
                  END IF
               END IF 
               CLOSE azzi650_01_bcl
               #add-point:單身關閉bcl name="input.body.close"
               
               #end add-point
               LET l_count = g_oocq_d.getLength()
                              INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d_t.oocq001
               LET gs_keys[2] = g_oocq_d_t.oocq002
 
               #應用 a47 樣板自動產生(Version:4)
      #刪除相關文件
      CALL azzi650_01_set_pk_array()
      #add-point:相關文件刪除前 name="delete.befroe.related_document_remove"
      
      #end add-point   
      CALL cl_doc_remove()  
 
 
 
 
            END IF 
              
         AFTER DELETE 
            IF l_cmd <> 'd' THEN
               #add-point:單身刪除後2 name="input.body.after_delete"
               
               #end add-point
                              CALL azzi650_01_delete_b('oocq_t',gs_keys,"'1'")
            END IF
            #如果是最後一筆
            IF l_ac = (g_oocq_d.getLength() + 1) THEN
               CALL FGL_SET_ARR_CURR(l_ac-1)
            END IF
            #add-point:單身刪除後3 name="input.body.after_delete3"
            
            #end add-point
 
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD check
            #add-point:BEFORE FIELD check name="input.b.page1.check"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD check
            
            #add-point:AFTER FIELD check name="input.a.page1.check"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE check
            #add-point:ON CHANGE check name="input.g.page1.check"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq001
            #應用 a15 樣板自動產生(Version:3)
            #確認欄位值在特定區間內
            IF NOT cl_ap_chk_range(g_oocq_d[l_ac].oocq001,"1.000","0","30000.000","0","azz-00087",1) THEN
               NEXT FIELD oocq001
            END IF 
 
 
 
            #add-point:AFTER FIELD oocq001 name="input.a.page1.oocq001"
            IF NOT cl_null(g_oocq_d[l_ac].oocq001) THEN 
            END IF 


            #此段落由子樣板a05產生
            IF  g_oocq_d[g_detail_idx].oocq001 IS NOT NULL AND g_oocq_d[g_detail_idx].oocq002 IS NOT NULL THEN 
               IF l_cmd = 'a' OR ( l_cmd = 'u' AND (g_oocq_d[g_detail_idx].oocq001 != g_oocq_d_t.oocq001 OR g_oocq_d[g_detail_idx].oocq002 != g_oocq_d_t.oocq002)) THEN 
                  IF NOT ap_chk_notDup("","SELECT COUNT(*) FROM oocq_t WHERE "||"oocqent = '" ||g_enterprise|| "' AND "||"oocq001 = '"||g_oocq_d[g_detail_idx].oocq001 ||"' AND "|| "oocq002 = '"||g_oocq_d[g_detail_idx].oocq002 ||"'",'std-00004',0) THEN 
                     NEXT FIELD CURRENT
                  END IF
               END IF
            END IF


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq001
            #add-point:BEFORE FIELD oocq001 name="input.b.page1.oocq001"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq001
            #add-point:ON CHANGE oocq001 name="input.g.page1.oocq001"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq002
            #add-point:BEFORE FIELD oocq002 name="input.b.page1.oocq002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq002
            
            #add-point:AFTER FIELD oocq002 name="input.a.page1.oocq002"
            #此段落由子樣板a05產生
            IF  g_oocq_d[g_detail_idx].oocq001 IS NOT NULL AND g_oocq_d[g_detail_idx].oocq002 IS NOT NULL THEN 
               IF l_cmd = 'a' OR ( l_cmd = 'u' AND (g_oocq_d[g_detail_idx].oocq001 != g_oocq_d_t.oocq001 OR g_oocq_d[g_detail_idx].oocq002 != g_oocq_d_t.oocq002)) THEN 
                  IF NOT ap_chk_notDup("","SELECT COUNT(*) FROM oocq_t WHERE "||"oocqent = '" ||g_enterprise|| "' AND "||"oocq001 = '"||g_oocq_d[g_detail_idx].oocq001 ||"' AND "|| "oocq002 = '"||g_oocq_d[g_detail_idx].oocq002 ||"'",'std-00004',0) THEN 
                     NEXT FIELD CURRENT
                  END IF
               END IF
            END IF


            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq002
            #add-point:ON CHANGE oocq002 name="input.g.page1.oocq002"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocql004
            
            #add-point:AFTER FIELD oocql004 name="input.a.page1.oocql004"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocql004
            #add-point:BEFORE FIELD oocql004 name="input.b.page1.oocql004"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocql004
            #add-point:ON CHANGE oocql004 name="input.g.page1.oocql004"
            
            #END add-point 
 
 
 
                  #Ctrlp:input.c.page1.check
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD check
            #add-point:ON ACTION controlp INFIELD check name="input.c.page1.check"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq001
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq001
            #add-point:ON ACTION controlp INFIELD oocq001 name="input.c.page1.oocq001"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq002
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq002
            #add-point:ON ACTION controlp INFIELD oocq002 name="input.c.page1.oocq002"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocql004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocql004
            #add-point:ON ACTION controlp INFIELD oocql004 name="input.c.page1.oocql004"
            
            #END add-point
 
 
 
 
         ON ROW CHANGE
            IF INT_FLAG THEN
               CLOSE azzi650_01_bcl
               LET INT_FLAG = 0
               LET g_oocq_d[l_ac].* = g_oocq_d_t.*
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CALL cl_err()
               #add-point:單身取消時 name="input.body.cancel"
               
               #end add-point
               EXIT DIALOG 
            END IF
              
            IF l_lock_sw = 'Y' THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = g_oocq_d[l_ac].oocq001 
               LET g_errparam.code = -263 
               LET g_errparam.popup = TRUE 
               CALL cl_err()
               LET g_oocq_d[l_ac].* = g_oocq_d_t.*
               EXIT DIALOG   #210416-00007
            ELSE
               #寫入修改者/修改日期資訊(單身)
               
            
               #add-point:單身修改前 name="input.body.b_update"
               
               #end add-point
               
               #將遮罩欄位還原
               CALL azzi650_01_oocq_t_mask_restore('restore_mask_o')
 
               UPDATE oocq_t SET (oocq001,oocq002) = (g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002)
                WHERE oocqent = g_enterprise AND
                  oocq001 = g_oocq_d_t.oocq001 #項次   
                  AND oocq002 = g_oocq_d_t.oocq002  
 
                  
               #add-point:單身修改中 name="input.body.m_update"
               
               #end add-point
                  
               CASE
                  WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "oocq_t" 
                     LET g_errparam.code = "std-00009" 
                     LET g_errparam.popup = TRUE 
                     CALL cl_err()
                     EXIT DIALOG   #210416-00007
                  WHEN SQLCA.SQLCODE #其他錯誤
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
                     LET g_errparam.code = SQLCA.SQLCODE
                     LET g_errparam.popup = TRUE 
                     CALL cl_err()
                     EXIT DIALOG   #210416-00007
                  OTHERWISE
                                    INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d[g_detail_idx].oocq001
               LET gs_keys_bak[1] = g_oocq_d_t.oocq001
               LET gs_keys[2] = g_oocq_d[g_detail_idx].oocq002
               LET gs_keys_bak[2] = g_oocq_d_t.oocq002
               CALL azzi650_01_update_b('oocq_t',gs_keys,gs_keys_bak,"'1'")
                     #資料多語言用-增/改
                              INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE l_var_keys_bak TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_oocq_d[l_ac].oocq001 = g_detail_multi_table_t.oocql001 AND
         g_oocq_d[l_ac].oocq002 = g_detail_multi_table_t.oocql002 AND
         g_oocq_d[l_ac].oocql004 = g_detail_multi_table_t.oocql004 THEN
         ELSE 
            LET l_var_keys[01] = g_enterprise
            LET l_field_keys[01] = 'oocqlent'
            LET l_var_keys_bak[01] = g_enterprise
            LET l_var_keys[02] = g_oocq_d[l_ac].oocq001
            LET l_field_keys[02] = 'oocql001'
            LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
            LET l_var_keys[03] = g_oocq_d[l_ac].oocq002
            LET l_field_keys[03] = 'oocql002'
            LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
            LET l_var_keys[04] = g_dlang
            LET l_field_keys[04] = 'oocql003'
            LET l_var_keys_bak[04] = g_detail_multi_table_t.oocql003
            LET l_vars[01] = g_oocq_d[l_ac].oocql004
            LET l_fields[01] = 'oocql004'
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'oocql_t')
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
         END IF
         #161130-00056 --- end ---   #161130-00056
                     #修改歷程記錄(修改)
                     LET g_log1 = util.JSON.stringify(g_oocq_d_t)
                     LET g_log2 = util.JSON.stringify(g_oocq_d[l_ac])
                     IF NOT cl_log_modified_record(g_log1,g_log2) THEN
                        EXIT DIALOG   #210416-00007
                     END IF
               END CASE
 
               #210416-00007 樣板新增add-point ---start---
               #add-point:單身修改後，遮罩還原前 name="input.body.a_update_b_mask"
               
               #end add-point
               #210416-00007 樣板新增add-point --- end ---
               
               #將遮罩欄位進行遮蔽
               CALL azzi650_01_oocq_t_mask_restore('restore_mask_n')
               
               #add-point:單身修改後 name="input.body.a_update"
               
               #end add-point
 
            END IF
            
         AFTER ROW
            CALL azzi650_01_unlock_b("oocq_t")
            IF INT_FLAG THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CALL cl_err()
               LET INT_FLAG = 0
               IF l_cmd = 'u' THEN
                  LET g_oocq_d[l_ac].* = g_oocq_d_t.*
               END IF
               #add-point:單身after row name="input.body.a_close"
               
               #end add-point
               EXIT DIALOG   #(ver:44)
            ELSE
            END IF
            #其他table進行unlock
            CALL cl_multitable_unlock()
             #add-point:單身after row name="input.body.a_row"
            
            #end add-point
            
         AFTER INPUT
            #add-point:單身input後 name="input.body.a_input"
            
            #end add-point
            #錯誤訊息統整顯示
            #CALL cl_err_collect_show()
            #CALL cl_showmsg()
            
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
                  LET g_oocq_d[li_reproduce_target].* = g_oocq_d[li_reproduce].*
 
                  LET g_oocq_d[li_reproduce_target].oocq001 = NULL
                  LET g_oocq_d[li_reproduce_target].oocq002 = NULL
 
               END IF
               #170920-00028 --- modify end ---
            ELSE
               CALL FGL_SET_ARR_CURR(g_oocq_d.getLength()+1)
               LET lb_reproduce = TRUE
               LET li_reproduce = l_ac
               LET li_reproduce_target = g_oocq_d.getLength()+1
            END IF
            #(ver:43) ---start---
            #add-point:單身複製後 name="input.body.controlo"
            
            #end add-point
            #(ver:43) --- end ---
            
      END INPUT
      
 
      
 
      
      #add-point:before_more_input name="input.more_input"
      
      #end add-point
      
      BEFORE DIALOG
         #CALL cl_err_collect_init()      
         IF g_temp_idx > 0 THEN
            LET l_ac = g_temp_idx
            CALL DIALOG.setCurrentRow("s_detail1",l_ac)
            LET g_temp_idx = 1
         END IF
         #LET g_curr_diag = ui.DIALOG.getCurrent()
         #add-point:before_dialog name="input.before_dialog"
         
         #end add-point
         CASE g_aw
            WHEN "s_detail1"
               NEXT FIELD check #170906-00011#1
 
         END CASE
   
      ON ACTION accept
         ACCEPT DIALOG
      
      ON ACTION cancel
         LET INT_FLAG = TRUE 
         #(ver:45) ---start---
         #add-point:modify段cancel name="query.cancel"
         
         #end add-point
         #(ver:45) --- end ---
      #  CANCEL DIALOG   #(ver:44) mark
         EXIT DIALOG   #(ver:44)
 
      ON ACTION controlr
         CALL cl_show_req_fields()
 
      ON ACTION controlf
         CALL cl_set_focus_form(ui.Interface.getRootNode()) 
              RETURNING g_fld_name,g_frm_name 
         CALL cl_fldhelp(g_frm_name,g_fld_name,g_lang) 
           
      #交談指令共用ACTION
      &include "common_action.4gl"
         CONTINUE DIALOG
   
   END DIALOG 
    
   #新增後取消
   IF l_cmd = 'a' THEN
      #當取消或無輸入資料按確定時刪除對應資料
      IF INT_FLAG OR cl_null(g_oocq_d[g_detail_idx].oocq001) THEN
         CALL g_oocq_d.deleteElement(g_detail_idx)
 
         CALL azzi650_01_idx_chk()   #(ver:42)
      END IF
   END IF
   
   #修改後取消
   IF l_cmd = 'u' AND INT_FLAG THEN
      LET g_oocq_d[g_detail_idx].* = g_oocq_d_t.*
   END IF
   
   #add-point:modify段修改後 name="modify.after_input"
   
   #end add-point
 
   CLOSE azzi650_01_bcl
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.delete" type="s" >}
#+ 資料刪除
PRIVATE FUNCTION azzi650_01_delete() RETURNS ()   #200213-00032
   #add-point:delete段define(客製用) name="delete.define_customerization"
   
   #end add-point
   DEFINE li_idx          LIKE type_t.num10
   DEFINE li_ac_t         LIKE type_t.num10
   DEFINE li_detail_tmp   LIKE type_t.num10
   DEFINE l_var_keys      DYNAMIC ARRAY OF STRING
   DEFINE l_var_keys_bak  DYNAMIC ARRAY OF STRING
   DEFINE l_field_keys    DYNAMIC ARRAY OF STRING
   DEFINE l_vars          DYNAMIC ARRAY OF STRING
   DEFINE l_fields        DYNAMIC ARRAY OF STRING
   #add-point:delete段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="delete.define"
   
   #end add-point 
   
   #add-point:Function前置處理  name="delete.body.before_delete"
   
   #end add-point
   
   LET g_curr_diag = ui.DIALOG.getCurrent() #(ver:45)
 
   CALL s_transaction_begin()
   
   LET li_ac_t = l_ac
   
   LET li_detail_tmp = g_detail_idx
    
   #lock所有所選資料
   FOR li_idx = 1 TO g_oocq_d.getLength()
      LET g_detail_idx = li_idx
      #已選擇的資料
      IF g_curr_diag.isRowSelected(g_curr_diag.getCurrentItem(), li_idx) THEN 
         #確定是否有被鎖定
         IF NOT azzi650_01_lock_b("oocq_t") THEN
            #已被他人鎖定
            RETURN
         END IF
 
         #(ver:35) ---add start---
         #確定是否有刪除的權限
         #先確定該table有ownid
      #  IF cl_getField("oocq_t","") THEN   #171006-00020 mark
         IF cl_getField("oocq_t","") THEN   #171006-00020 modify
            IF NOT cl_auth_chk_act_permission("delete") THEN
               #有目前權限無法刪除的資料
               RETURN
            END IF
         END IF
         #(ver:35) --- add end ---
      END IF
   END FOR
   
   #add-point:單身刪除詢問前 name="delete.body.b_delete_ask"
   
   #end add-point  
   
   #詢問是否確定刪除所選資料
   IF NOT cl_ask_del_detail() THEN
      RETURN
   END IF
   
   FOR li_idx = 1 TO g_oocq_d.getLength()
      IF g_oocq_d[li_idx].oocq001 IS NOT NULL
         AND g_oocq_d[li_idx].oocq002 IS NOT NULL
 
         AND g_curr_diag.isRowSelected(g_curr_diag.getCurrentItem(), li_idx) THEN 
         
         #add-point:單身刪除前 name="delete.body.b_delete"
         
         #end add-point   
         
         DELETE FROM oocq_t
          WHERE oocqent = g_enterprise AND 
                oocq001 = g_oocq_d[li_idx].oocq001
                AND oocq002 = g_oocq_d[li_idx].oocq002
 
         #add-point:單身刪除中 name="delete.body.m_delete"
         
         #end add-point  
                
         IF SQLCA.SQLCODE THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE
            LET g_errparam.popup = TRUE 
            CALL cl_err()
            RETURN
         ELSE 
            #(ver:41) ---start---
            #修改歷程記錄(刪除)
            LET g_log1 = util.JSON.stringify(g_oocq_d[li_idx])
            IF NOT cl_log_modified_record(g_log1,'') THEN
               CALL s_transaction_end('N','0')
               RETURN
            END IF
            #(ver:41) --- end ---
 
            LET g_detail_cnt = g_detail_cnt-1
            LET l_ac = li_idx
            
LET g_detail_multi_table_t.oocql001 = g_oocq_d[l_ac].oocq001
LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002
LET g_detail_multi_table_t.oocql003 = g_dlang
LET g_detail_multi_table_t.oocql004 = g_oocq_d[l_ac].oocql004
 
 
            
                  INITIALIZE l_var_keys_bak TO NULL 
                  INITIALIZE l_field_keys TO NULL 
                  INITIALIZE g_errparam TO NULL    #161130-00056
                  LET l_field_keys[01] = 'oocqlent'
                  LET l_var_keys_bak[01] = g_enterprise
                  LET l_field_keys[02] = 'oocql001'
                  LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
                  LET l_field_keys[03] = 'oocql002'
                  LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
                  CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'oocql_t')
                  #161130-00056 ---start---
                  IF NOT cl_null(g_errparam.code) THEN
                     LET g_err_rec = 'Y'
                  END IF
                  #161130-00056 --- end ---
 
            
                  #161130-00056 ---start---
                  IF g_err_rec = 'Y' THEN
                     CALL s_transaction_end('N','0')
                     CLOSE azzi650_01_bcl
                     LET g_err_rec = 'N'
                     RETURN
                  END IF
                  #161130-00056 --- end ---   #161130-00056
 
            #add-point:單身同步刪除前(同層table) name="delete.body.a_delete"
            
            #end add-point
            LET g_detail_idx = li_idx
                           INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d_t.oocq001
               LET gs_keys[2] = g_oocq_d_t.oocq002
 
            #add-point:單身同步刪除中(同層table) name="delete.body.a_delete2"
            
            #end add-point
                           CALL azzi650_01_delete_b('oocq_t',gs_keys,"'1'")
            #add-point:單身同步刪除後(同層table) name="delete.body.a_delete3"
            
            #end add-point
            #刪除相關文件
            #應用 a47 樣板自動產生(Version:4)
      #刪除相關文件
      CALL azzi650_01_set_pk_array()
      #add-point:相關文件刪除前 name="delete.befroe.related_document_remove.func"
      
      #end add-point   
      CALL cl_doc_remove()  
 
 
 
 
            
         END IF 
      END IF 
    
   END FOR
   
   LET g_detail_idx = li_detail_tmp
            
   #add-point:單身刪除後 name="delete.after"
   
   #end add-point  
   
   LET l_ac = li_ac_t
   
   #刷新資料
   CALL azzi650_01_b_fill(g_wc2)
            
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.b_fill" type="s" >}
#+ 單身陣列填充
PRIVATE FUNCTION azzi650_01_b_fill(p_wc2) RETURNS ()   #200213-00032             #BODY FILL UP
   #add-point:b_fill段define(客製用) name="b_fill.define_customerization"
   
   #end add-point
   DEFINE p_wc2            STRING
   DEFINE ls_owndept_list  STRING  #(ver:35) add
   DEFINE ls_ownuser_list  STRING  #(ver:35) add
   #add-point:b_fill段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="b_fill.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="b_fill.pre_function"
   
   #end add-point
   
   IF cl_null(p_wc2) THEN
      LET p_wc2 = " 1=1"
   END IF
   
   #add-point:b_fill段sql之前 name="b_fill.sql_before"
   
   #end add-point
 
   LET g_sql = "SELECT  DISTINCT t0.oocq001,t0.oocq002  FROM oocq_t t0",
               " LEFT JOIN oocql_t ON oocqlent = "||g_enterprise||" AND oocq001 = oocql001 AND oocq002 = oocql002 AND oocql003 = '",g_dlang,"'",
               
               " WHERE t0.oocqent= ?  AND  1=1 AND (", p_wc2, ") "
 
   #(ver:35) ---add start---
   
   #(ver:35) --- add end ---
 
   #add-point:b_fill段sql wc name="b_fill.sql_wc"
   
   #end add-point
   LET g_sql = g_sql, cl_sql_add_filter("oocq_t"),
                      " ORDER BY t0.oocq001,t0.oocq002"
   
   #add-point:b_fill段sql之後 name="b_fill.sql_after"
   
   #end add-point
   
   #LET g_sql = cl_sql_add_tabid(g_sql,"oocq_t")            #WC重組
   LET g_sql = cl_sql_add_mask(g_sql)              #遮蔽特定資料
   PREPARE azzi650_01_pb FROM g_sql
   DECLARE b_fill_curs CURSOR FOR azzi650_01_pb
   
   #OPEN b_fill_curs USING g_enterprise #181211-00007#1
 
   CALL g_oocq_d.clear()
 
 
   LET g_cnt = l_ac
   LET l_ac = 1   
#  ERROR "Searching!"    #(ver:38) mark
  
   #FOREACH b_fill_curs INTO g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002 #181211-00007#1
   FOREACH b_fill_curs USING g_enterprise  INTO g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002 #181211-00007#1
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "FOREACH b_fill_curs:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE
         LET g_errparam.popup = TRUE 
         CALL cl_err()
         EXIT FOREACH
      END IF
  
      #add-point:b_fill段資料填充 name="b_fill.fill"
      
      #end add-point
      
      CALL azzi650_01_detail_show()      
 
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
   
 
   
   CALL g_oocq_d.deleteElement(g_oocq_d.getLength())   
 
   
   #將key欄位填到每個page
   FOR l_ac = 1 TO g_oocq_d.getLength()
 
      #add-point:b_fill段key值相關欄位 name="b_fill.keys.fill"
      
      #end add-point
   END FOR
   
   IF g_cnt > g_oocq_d.getLength() THEN
      LET l_ac = g_oocq_d.getLength()
   ELSE
      LET l_ac = g_cnt
   END IF
   LET g_cnt = l_ac
 
   #遮罩相關處理
   FOR l_ac = 1 TO g_oocq_d.getLength()
      LET g_oocq_d_mask_o[l_ac].* =  g_oocq_d[l_ac].*
      CALL azzi650_01_oocq_t_mask()
      LET g_oocq_d_mask_n[l_ac].* =  g_oocq_d[l_ac].*
   END FOR
   
 
   
   LET l_ac = g_cnt
 
   #add-point:b_fill段資料填充(其他單身) name="b_fill.others.fill"
   
   #end add-point
   
#  ERROR ""    #(ver:48) mark
 
   LET g_detail_cnt = g_oocq_d.getLength()
   DISPLAY g_detail_idx TO FORMONLY.idx
   DISPLAY g_detail_cnt TO FORMONLY.cnt
   
   CLOSE b_fill_curs
   FREE azzi650_01_pb
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.detail_show" type="s" >}
#+ 顯示相關資料
PRIVATE FUNCTION azzi650_01_detail_show() RETURNS ()   #200213-00032
   #add-point:detail_show段define(客製用) name="detail_show.define_customerization"
   
   #end add-point
   #add-point:show段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="detail_show.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="detail_show.before"
   
   #end add-point
   
   
   
   #帶出公用欄位reference值page1
   
    
 
   
   #讀入ref值
   #add-point:show段單身reference name="detail_show.reference"

   INITIALIZE g_ref_fields TO NULL 
   LET g_ref_fields[1] = g_oocq_d[l_ac].oocq001
   LET g_ref_fields[2] = g_oocq_d[l_ac].oocq002
   CALL ap_ref_array2(g_ref_fields," SELECT oocql004 FROM oocql_t WHERE oocqlent = '"||g_enterprise||"' AND oocql001 = ? AND oocql002 = ? AND oocql003 = '"||g_dlang||"'","") RETURNING g_rtn_fields 
   LET g_oocq_d[l_ac].oocql004 = g_rtn_fields[1] 
   DISPLAY BY NAME g_oocq_d[l_ac].oocql004
   #end add-point
   
 
   #add-point:detail_show段之後 name="detail_show.after"
   
   #end add-point
 
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.set_entry_b" type="s" >}
#+ 單身欄位開啟設定
PRIVATE FUNCTION azzi650_01_set_entry_b(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_entry_b段define(客製用) name="set_entry_b.define_customerization"
   
   #end add-point
   DEFINE p_cmd   LIKE type_t.chr1         
   #add-point:set_entry_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_entry_b.define"
   
   #end add-point
 
   IF p_cmd = "a" THEN
      CALL cl_set_comp_entry("",TRUE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,TRUE)
      END IF
      #add-point:set_entry_b段欄位控制 name="set_entry_b.field_control"
      
      #end add-point 
   END IF
   
   #add-point:set_entry_b段control name="set_entry_b.set_entry_b"
   
   #end add-point                                                                   
                                                                                
END FUNCTION                                                                 
 
{</section>}
 
{<section id="azzi650_01.set_no_entry_b" type="s" >}
#+ 單身欄位關閉設定
PRIVATE FUNCTION azzi650_01_set_no_entry_b(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_no_entry_b段define(客製用) name="set_no_entry_b.define_customerization"
   
   #end add-point   
   DEFINE p_cmd   LIKE type_t.chr1           
   #add-point:set_no_entry_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_no_entry_b.define"
   
   #end add-point
   
   IF p_cmd = 'u' AND g_chkey = 'N' THEN
      CALL cl_set_comp_entry("",FALSE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,FALSE)
      END IF
      #add-point:set_no_entry_b段欄位控制 name="set_no_entry_b.field_control"
      
      #end add-point 
   END IF
   
   #add-point:set_no_entry_b段control name="set_no_entry_b.set_no_entry_b"
   
   #end add-point       
                                                                                
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.default_search" type="s" >}
#+ 外部參數搜尋
PRIVATE FUNCTION azzi650_01_default_search() RETURNS ()   #200213-00032
   #add-point:default_search段define(客製用) name="default_search.define_customerization"
   
   #end add-point
   DEFINE li_idx  LIKE type_t.num10
   DEFINE li_cnt  LIKE type_t.num10
   DEFINE ls_wc   STRING
   #add-point:default_search段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="default_search.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="default_search.before"
   
   #end add-point  
   
   IF NOT cl_null(g_argv[01]) THEN
      LET ls_wc = ls_wc, " oocq001 = '", g_argv[01], "' AND "
   END IF
   
   IF NOT cl_null(g_argv[02]) THEN
      LET ls_wc = ls_wc, " oocq002 = '", g_argv[02], "' AND "
   END IF
 
   
   #add-point:default_search段after sql name="default_search.after_sql"
   
   #end add-point  
   
   #200330-00044 ---start---
   IF NOT cl_null(g_default_wc) THEN
      LET g_wc2 = g_default_wc
   ELSE
   #200330-00044 --- end ---
      IF NOT cl_null(ls_wc) THEN
         LET ls_wc = ls_wc.subString(1,ls_wc.getLength()-5)
         LET g_wc2 = ls_wc
      ELSE
         LET g_wc2 = " 1=1"
         #預設查詢條件
         LET g_wc2 = cl_qbe_get_default_qryplan()
         IF cl_null(g_wc2) THEN
            LET g_wc2 = " 1=1"
         END IF
      END IF
   END IF  #200330-00044
 
   #add-point:default_search段結束前 name="default_search.after"
   
   #end add-point  
   
   #181128-00048 ---start---
   #若有外部串查條件,則以該條件為主
   IF NOT cl_null(g_default_wc) THEN
      LET g_wc2 = g_default_wc
   END IF
   #181128-00048 --- end ---
 
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.delete_b" type="s" >}
#+ 刪除單身後其他table連動
PRIVATE FUNCTION azzi650_01_delete_b(ps_table,ps_keys_bak,ps_page) RETURNS ()   #200213-00032
   #add-point:delete_b段define(客製用) name="delete_b.define_customerization"
   
   #end add-point
   DEFINE ps_table    STRING
   DEFINE ps_page     STRING
   DEFINE ps_keys_bak DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group    STRING
   DEFINE li_idx      LIKE type_t.num10
   #add-point:delete_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="delete_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="delete_b.pre_function"
   
   #end add-point
   
   #判斷是否是同一群組的table
   LET ls_group = "oocq_t,"
   IF ls_group.getIndexOf(ps_table,1) > 0 THEN
      IF ps_table <> 'oocq_t' THEN
         #add-point:delete_b段刪除前 name="delete_b.b_delete"
         
         #end add-point     
         
         DELETE FROM oocq_t
          WHERE oocqent = g_enterprise AND
            oocq001 = ps_keys_bak[1] AND oocq002 = ps_keys_bak[2]
         
         #add-point:delete_b段刪除中 name="delete_b.m_delete"
         
         #end add-point  
            
         IF SQLCA.SQLCODE THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = ":",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE
            LET g_errparam.popup = FALSE 
            CALL cl_err()
         END IF
      END IF
      
      LET li_idx = g_detail_idx
      IF ps_page <> "'1'" THEN 
         CALL g_oocq_d.deleteElement(li_idx) 
      END IF 
 
      
      #add-point:delete_b段刪除後 name="delete_b.a_delete"
      
      #end add-point
      
      RETURN
   END IF
   
 
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.insert_b" type="s" >}
#+ 新增單身後其他table連動
PRIVATE FUNCTION azzi650_01_insert_b(ps_table,ps_keys,ps_page) RETURNS ()   #200213-00032
   #add-point:insert_b段define(客製用) name="insert_b.define_customerization"
   
   #end add-point
   DEFINE ps_table    STRING
   DEFINE ps_page     STRING
   DEFINE ps_keys     DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group    STRING
   DEFINE lp_js       STRING   #190412-00022
   #add-point:insert_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="insert_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="insert_b.pre_function"
   
   #end add-point
   
   #判斷是否是同一群組的table
   LET ls_group = "oocq_t,"
   #IF ls_group.getIndexOf(ps_table,1) > 0 THEN
      
      #add-point:insert_b段新增前 name="insert_b.b_insert"
      
      #end add-point    
 
      #190412-00022 ---start---
      #資料所有者與資料所有部門改為呼叫FUNCTION取得
      LET lp_js = util.JSON.stringify(g_oocq_d[l_ac])
      #190412-00022 --- end ---
 
      INSERT INTO oocq_t
                  (oocqent,
                   oocq001,oocq002
                   ) 
            VALUES(g_enterprise,
                   ps_keys[1],ps_keys[2]
                   )
      #add-point:insert_b段新增中 name="insert_b.m_insert"
      
      #end add-point    
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE
         LET g_errparam.popup = FALSE 
         CALL cl_err()
      END IF
      #add-point:insert_b段新增後 name="insert_b.a_insert"
      
      #end add-point    
   #END IF
   
 
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.update_b" type="s" >}
#+ 修改單身後其他table連動
PRIVATE FUNCTION azzi650_01_update_b(ps_table,ps_keys,ps_keys_bak,ps_page) RETURNS ()   #200213-00032
   #add-point:update_b段define(客製用) name="update_b.define_customerization"
   
   #end add-point
   DEFINE ps_page          STRING
   DEFINE ps_table         STRING
   DEFINE ps_keys          DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ps_keys_bak      DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group         STRING
   DEFINE li_idx           LIKE type_t.num10
   DEFINE lb_chk           BOOLEAN
   DEFINE l_new_key        DYNAMIC ARRAY OF STRING
   DEFINE l_old_key        DYNAMIC ARRAY OF STRING
   DEFINE l_field_key      DYNAMIC ARRAY OF STRING
   #add-point:update_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="update_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="update_b.pre_function"
   
   #end add-point
   
   #比對新舊值, 判斷key是否有改變
   LET lb_chk = TRUE
   FOR li_idx = 1 TO ps_keys.getLength()
      IF ps_keys[li_idx] <> ps_keys_bak[li_idx] THEN
         LET lb_chk = FALSE
         EXIT FOR
      END IF
   END FOR
   
   #若key無變動, 不需要做處理
   IF lb_chk THEN
      RETURN
   END IF
    
   #若key有變動, 則連動其他table的資料   
   #判斷是否是同一群組的table
   LET ls_group = "oocq_t,"
   IF ls_group.getIndexOf(ps_table,1) > 0 AND ps_table <> "oocq_t" THEN
      #add-point:update_b段修改前 name="update_b.b_update"
      
      #end add-point     
      UPDATE oocq_t 
         SET (oocq001,oocq002
              ) 
              = 
             (ps_keys[1],ps_keys[2]
              ) 
         WHERE oocqent = g_enterprise AND oocq001 = ps_keys_bak[1] AND oocq002 = ps_keys_bak[2]
      #add-point:update_b段修改中 name="update_b.m_update"
      
      #end add-point 
      CASE
         WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "oocq_t" 
            LET g_errparam.code = "std-00009" 
            LET g_errparam.popup = TRUE 
            CALL cl_err()
         WHEN SQLCA.SQLCODE #其他錯誤
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE
            LET g_errparam.popup = TRUE 
            CALL cl_err()
         OTHERWISE
            
      END CASE
      #add-point:update_b段修改後 name="update_b.a_update"
      
      #end add-point 
      RETURN
   END IF
   
 
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.lock_b" type="s" >}
#+ 連動lock其他單身table資料
PRIVATE FUNCTION azzi650_01_lock_b(ps_table) RETURNS (INT)   #200213-00032
   #add-point:lock_b段define(客製用) name="lock_b.define_customerization"
   
   #end add-point
   DEFINE ps_table STRING
   DEFINE ls_group STRING
   #add-point:lock_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="lock_b.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="lock_b.pre_function"
   
   #end add-point
   
   #先刷新資料
   #CALL azzi650_01_b_fill(g_wc2)
   
   #鎖定整組table
   #LET ls_group = ""
   #僅鎖定自身table
   LET ls_group = "oocq_t"
   
   IF ls_group.getIndexOf(ps_table,1) THEN
   
      OPEN azzi650_01_bcl USING g_enterprise,
                                       g_oocq_d[g_detail_idx].oocq001,g_oocq_d[g_detail_idx].oocq002
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "azzi650_01_bcl:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE
         LET g_errparam.popup = TRUE 
         CALL cl_err()
         RETURN FALSE
      END IF
   
   END IF
                                    
 
   
   RETURN TRUE
 
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.unlock_b" type="s" >}
#+ 連動unlock其他單身table資料
PRIVATE FUNCTION azzi650_01_unlock_b(ps_table) RETURNS ()   #200213-00032
   #add-point:unlock_b段define(客製用) name="unlock_b.define_customerization"
   
   #end add-point
   DEFINE ps_table STRING
   DEFINE ls_group STRING
   #add-point:unlock_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="unlock_b.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="unlock_b.pre_function"
   
   #end add-point
   
   LET ls_group = ""
   
   #IF ls_group.getIndexOf(ps_table,1) THEN
      CLOSE azzi650_01_bcl
   #END IF
   
 
   
   #add-point:unlock_b段結束前 name="unlock_b.after"
   
   #end add-point 
 
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.modify_detail_chk" type="s" >}
#+ 單身輸入判定(因應modify_detail)
PRIVATE FUNCTION azzi650_01_modify_detail_chk(ps_record) RETURNS (STRING)   #200213-00032
   #add-point:modify_detail_chk段define(客製用) name="modify_detail_chk.define_customerization"
   
   #end add-point
   DEFINE ps_record STRING
   DEFINE ls_return STRING
   #add-point:modify_detail_chk段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="modify_detail_chk.define"
   
   #end add-point
   
   #add-point:modify_detail_chk段開始前 name="modify_detail_chk.before"
   
   #end add-point
   
   #根據sr名稱確定該page第一個欄位的名稱
   CASE ps_record
      WHEN "s_detail1" 
         LET ls_return = "check"
 
      #add-point:modify_detail_chk段自訂page控制 name="modify_detail_chk.page_control"
      
      #end add-point
   END CASE
    
   #add-point:modify_detail_chk段結束前 name="modify_detail_chk.after"
   
   #end add-point
   
   RETURN ls_return
   
END FUNCTION
 
{</section>}
 
{<section id="azzi650_01.show_ownid_msg" type="s" >}
#+ 判斷是否顯示只能修改自己權限資料的訊息
#(ver:35) ---add start---
PRIVATE FUNCTION azzi650_01_show_ownid_msg() RETURNS ()   #200213-00032
   #add-point:show_ownid_msg段define(客製用) name="show_ownid_msg.define_customerization"
   
   #end add-point
   #add-point:show_ownid_msg段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="show_ownid_msg.define"
   
   #end add-point
  
 
   
 
END FUNCTION
#(ver:35) --- add end ---
 
{</section>}
 
{<section id="azzi650_01.idx_chk" type="s" >}
#(ver:42) ---add start---
#+ 顯示正確的單身資料筆數
PRIVATE FUNCTION azzi650_01_idx_chk() RETURNS ()   #200213-00032
   #add-point:idx_chk段define(客製用) name="idx_chk.define_customerization"
   
   #end add-point
   #add-point:idx_chk段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="idx_chk"
   
   #end add-point
 
   #add-point:Function前置處理  name="idx_chk.pre_function"
   
   #end add-point
 
   LET g_curr_diag = ui.DIALOG.getCurrent() #(ver:42)
 
   IF g_current_page = 1 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail1")
      IF g_detail_idx > g_oocq_d.getLength() THEN
         LET g_detail_idx = g_oocq_d.getLength()
      END IF
      IF g_detail_idx = 0 AND g_oocq_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      DISPLAY g_detail_idx TO FORMONLY.idx
      DISPLAY g_oocq_d.getLength() TO FORMONLY.cnt
   END IF
 
 
 
   #add-point:idx_chk段other name="idx_chk.other"
   
   #end add-point
 
END FUNCTION
#(ver:42) --- add end ---
 
{</section>}
 
{<section id="azzi650_01.mask_functions" type="s" >}
&include "erp/azz/azzi650_01_mask.4gl"
 
{</section>}
 
{<section id="azzi650_01.set_pk_array" type="s" >}
   #應用 a51 樣板自動產生(Version:11)
#+ 給予pk_array內容
PRIVATE FUNCTION azzi650_01_set_pk_array() RETURNS ()   #200213-00032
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
   #若是單檔多欄型態，則應檢查陣列長度
   #若l_ac<=0代表沒有資料
   IF l_ac <= 0 THEN
      RETURN
   END IF
   #210120-00006 --- modify end ---
   #181105-00036 --- modify end ---
   
   LET g_pk_array[1].values = g_oocq_d[l_ac].oocq001
   LET g_pk_array[1].column = 'oocq001'
   LET g_pk_array[2].values = g_oocq_d[l_ac].oocq002
   LET g_pk_array[2].column = 'oocq002'
   
   #add-point:set_pk_array段之後 name="set_pk_array.after"
   
   #end add-point  
   
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="azzi650_01.state_change" type="s" >}
   
 
{</section>}
 
{<section id="azzi650_01.other_dialog" readonly="Y" type="s" >}

 
{</section>}
 
{<section id="azzi650_01.other_function" readonly="Y" type="s" >}

 
{</section>}
 
