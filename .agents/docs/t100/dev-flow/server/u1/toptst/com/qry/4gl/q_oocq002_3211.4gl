#應用 qry 樣板自動產生(Version:22)
#+ Version..: T100-ERP-2.00.00
#
# Program name...: q_oocq002_3211.4gl
# Descriptions...: 
# Date & Author..: 
 
IMPORT os
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"
GLOBALS
  DEFINE g_qry_code_id STRING
END GLOBALS
 
#開窗畫面顯示欄位 type 宣告
PRIVATE TYPE type_gr_qry RECORD
         check   LIKE type_t.chr1,
                  oocq002_1   LIKE oocq_t.oocq002, 
         oocql004_2   LIKE oocql_t.oocql004
       END RECORD
 
#@查詢資料的暫存器.
DEFINE gr_qry            DYNAMIC ARRAY OF type_gr_qry  
DEFINE gr_qry_sel        DYNAMIC ARRAY OF type_gr_qry  #多選時記錄已勾選的資料
 
DEFINE gi_multi_sel      LIKE type_t.num10   #是否需要複選資料(TRUE/FALSE)
DEFINE gi_need_cons      LIKE type_t.num10   #是否需要CONSTRUCT(TRUE/FALSE)
DEFINE gi_cons_where     STRING                #暫存CONSTRUCT區塊的WHERE條件
DEFINE gi_cons_where_old STRING                #暫存CONSTRUCT區塊的WHERE條件(舊的,用來比對條件是否改變)
 
DEFINE gs_default1       STRING 
DEFINE gs_default2       STRING 

DEFINE gi_page_count     LIKE type_t.num10  #每頁顯現資料筆數
DEFINE gs_pageswitch     STRING                #選擇的頁面
DEFINE gs_action         STRING
DEFINE gi_reconstruct    LIKE type_t.num10   #重新查詢
DEFINE g_pagestart       LIKE type_t.num10
DEFINE g_data_cnt        LIKE type_t.num10
DEFINE g_page_idx        LIKE type_t.num10   #目前所在頁數
DEFINE g_page_last       LIKE type_t.num10   #最後一頁
DEFINE g_sel_limit       LIKE type_t.num10   #選擇筆數的上限
DEFINE gwin_curr         ui.Window  
DEFINE g_today_with_format STRING            #帶有TO_DATE語法
DEFINE gs_rsfilter_value   STRING            #結果過濾:過濾條件值(預設為NULL) #191009-00009
DEFINE gs_rsfilter_cond    STRING            #結果過濾:整理後的sql條件        #191009-00009
DEFINE gb_result           BOOLEAN                                            #191009-00009
DEFINE gc_qry_cust_flag    LIKE type_t.chr1                                   #191009-00009
 
PUBLIC FUNCTION q_oocq002_3211()
 
   DEFINE pi_multi_sel   LIKE type_t.num10
   DEFINE pi_need_cons   LIKE type_t.num10
   DEFINE lwin_curr      ui.Window
   DEFINE lfrm_curr      ui.Form
   DEFINE ls_path        STRING
 
   WHENEVER ERROR CALL cl_err_msg_log
 
   LET g_qry_code_id = "q_oocq002_3211"
   #畫面
   OPEN WINDOW w_qry_q_oocq002_3211 WITH FORM cl_ap_formpath("qry","q_oocq002_3211")
      ATTRIBUTE(STYLE="openwin")
   CALL cl_ui_locale("q_oocq002_3211")
 
#  LET lwin_curr = ui.Window.getCurrent()
#  LET lfrm_curr = lwin_curr.getForm()
#  LET ls_path = os.Path.join(os.Path.join(FGL_GETENV("ERP"),"cfg"),"4tb")
#  LET ls_path = os.Path.join(ls_path,"toolbar_openwin.4tb")
#  CALL lfrm_curr.loadToolBar(ls_path)
 
   IF g_qryparam.state = 'i' THEN
      LET gi_multi_sel = FALSE
   ELSE
      LET gi_multi_sel = TRUE
   END IF 
   LET gi_need_cons = g_qryparam.reqry
   LET gi_need_cons = cl_adz_get_qry_need_cons("q_oocq002_3211",gi_need_cons) #參考r.q設定是否帶出資料 #180720-00033 
 
   LET gs_default1 = g_qryparam.default1 
   LET gs_default2 = g_qryparam.default2 

 
   CALL q_oocq002_3211_init()
   CALL q_oocq002_3211_sel()
 
   IF INT_FLAG THEN
      LET INT_FLAG = 0
   END IF 
 
   CLOSE WINDOW w_qry_q_oocq002_3211
   LET g_qry_code_id = ""
 
END FUNCTION
 
##################################################
# Description   : 初始化
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_init()
   DEFINE l_qry_text LIKE dzcal_t.dzcal003
   DEFINE l_qry_id   LIKE dzca_t.dzca001
   DEFINE l_text     STRING
 
   IF NOT (gi_multi_sel) THEN
      CALL cl_set_comp_visible("check", FALSE)
      CALL cl_set_toolbaritem_visible("selectall, selectnone, selectpageall, selectpagenone", FALSE)
   END IF
 
   IF (gi_multi_sel) THEN
      #lib尚未修正
      #CALL cl_set_comp_font_color("oea01", "red")
   END IF
 
   LET INT_FLAG = FALSE         #避免被其他函式影響
   LET g_page_idx = 0
   LET g_page_last = 0
   LET g_sel_limit = q_oocq002_3211_get_sel_limit()     #選擇筆數的上限
   LET gi_page_count = q_oocq002_3211_get_page_count()  #每頁顯現資料筆數
   LET gi_cons_where = " 1=1"   #預設查詢全部資料
   LET gi_cons_where_old = NULL
   LET gi_reconstruct =  FALSE
 
   INITIALIZE gs_pageswitch TO NULL
   INITIALIZE gs_action TO NULL
   INITIALIZE g_qryparam.return1 TO NULL  
   INITIALIZE g_qryparam.return2 TO NULL  

   CALL gr_qry.clear()
   CALL gr_qry_sel.clear()
 
   #動態設定comboBox項目
   ### 此開窗無comboBox的欄位 ###
 
   #設定開窗識別碼的說明
   LET gwin_curr = ui.Window.forName("w_qry_q_oocq002_3211")
   SELECT dzca001,dzcal003 INTO l_qry_id,l_qry_text FROM dzca_t
     LEFT JOIN dzcal_t ON dzcal001=dzca001 AND dzcal002=g_lang 
    WHERE dzca001="q_oocq002_3211"
 
   LET l_text = l_qry_text,"(",l_qry_id,")"
   CALL gwin_curr.setText(l_text)
 
   LET g_today_with_format = cl_get_today_with_format()
   
   #Begin: 191009-00009
   #結果過濾:變數init
   LET gs_rsfilter_value = NULL
   LET gs_rsfilter_cond = NULL
   #結果過濾:確認呼叫端是否有輸入過濾條件
   IF cl_get_para(g_enterprise,g_site,"A-SYS-0073") = "Y" THEN
      CALL FGL_DIALOG_GETBUFFER() RETURNING gs_rsfilter_value
   END IF
   LET gc_qry_cust_flag = q_oocq002_3211_get_cust_flag()
   #End: 191009-00009
 
END FUNCTION
 
##################################################
# Description   : 取得每頁顯現資料筆數
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_get_page_count()
   DEFINE l_sel_limit  LIKE type_t.num10
   DEFINE l_ooaa002    LIKE ooaa_t.ooaa002
   DEFINE l_default    LIKE type_t.num10
 
   LET l_default = 10 #設定預設值
 
   #取值優先權: ds.dzca_t><DEMO_SCHEMA>.ooaa_t
   
   #從ds.dzca_t提取開窗每頁顯現資料筆數
   SELECT dzca004 INTO l_ooaa002 FROM dzca_t
    WHERE dzca001 = "q_oocq002_3211"
 
   IF l_ooaa002 <10 OR cl_null(l_ooaa002) THEN
      #提取開窗每頁顯現資料筆數
      LET l_ooaa002 = cl_get_para(g_enterprise,g_site,"E-SYS-0002")
      IF l_ooaa002 <10 OR cl_null(l_ooaa002) THEN
         LET l_sel_limit = l_default
      ELSE
         LET l_sel_limit = l_ooaa002
      END IF
 
   ELSE
      LET l_sel_limit = l_ooaa002
   END IF
 
   RETURN l_sel_limit
END FUNCTION
 
##################################################
# Description   : 取得選擇筆數的上限
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_get_sel_limit()
   DEFINE l_sel_limit  LIKE type_t.num10
   DEFINE l_ooaa002    LIKE ooaa_t.ooaa002
   DEFINE l_default    LIKE type_t.num10
 
   LET l_default = 200 #設定預設值
 
   #從資料庫提取開窗選擇筆數資料上限
   LET l_ooaa002 = cl_get_para(g_enterprise,g_site,"E-SYS-0003")
   IF l_ooaa002 <200 OR cl_null(l_ooaa002) THEN
      LET l_sel_limit = l_default
   ELSE
      LET l_sel_limit = l_ooaa002
   END IF
 
   RETURN l_sel_limit
END FUNCTION
 
##################################################
# Description   : 畫面顯現與資料的選擇.
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_sel()
 
   WHILE TRUE
      CALL q_oocq002_3211_prep_result_set()
      #181102-00031 (s)
      IF gs_action = "exit" THEN                                                                               
         EXIT WHILE
      END IF
      #181102-00031 (e)
 
      IF (gi_multi_sel) THEN
         CALL q_oocq002_3211_input_array()
      ELSE
         CALL q_oocq002_3211_display_array()
      END IF
 
      IF gs_action = "exit" THEN
         EXIT WHILE
      END IF
   END WHILE
END FUNCTION
 
##################################################
# Description   : 準備查詢畫面的資料集.
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_prep_result_set()
   DEFINE ls_result   STRING #181206-00036
 
   CALL gr_qry.clear()
   CALL gr_qry_sel.clear()
 
   IF (gi_need_cons) OR (gi_reconstruct) THEN
      #Begin: 191009-00009 add
      IF gi_need_cons AND (NOT cl_null(gs_rsfilter_value)) THEN
         #預先查詢與+結果過濾 同時存在:優先做結果過濾
         #none
      ELSE
         #結果過濾機制off
         LET gs_rsfilter_value = NULL
         LET gs_rsfilter_cond = NULL
      #End: 191009-00009 add
 
         #避免使用預先查詢時,按重新整理的時候,進入CONSTRUCT段
         LET gi_need_cons = FALSE
         
         LET gi_reconstruct = FALSE
         LET gi_cons_where_old = NULL
         DISPLAY "" TO formonly.index
         CONSTRUCT gi_cons_where ON oocq002, oocql004 
            FROM s_qry[1].oocq002_1, s_qry[1].oocql004_2 
         
            BEFORE CONSTRUCT #181206-00036
         #none

         #增加AFTER FIELD段 #181206-00036 
         AFTER FIELD oocq002_1
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               LET ls_result = cl_ap_code_fuzzyquery(ls_result)
               CALL FGL_DIALOG_SETBUFFER(ls_result)
            END IF

         AFTER FIELD oocql004_2
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               LET ls_result = cl_ap_code_fuzzyquery(ls_result)
               CALL FGL_DIALOG_SETBUFFER(ls_result)
            END IF


         END CONSTRUCT #181206-00036
 
         IF INT_FLAG THEN
            LET INT_FLAG = FALSE
            LET gi_cons_where = " 1=1"
            LET gs_action = "exit"    #181102-00031
            #181109-00002 (s)
            IF NOT (gi_multi_sel) THEN
            LET g_qryparam.return1 = gs_default1 
            LET g_qryparam.return2 = gs_default2 

            END IF
            #181109-00002 (e)
            RETURN                    #181102-00031
         END IF
      END IF #191009-00009
   END IF
 
   IF cl_null(gs_pageswitch) THEN
      LET gs_pageswitch = "first"
   END IF
   CALL q_oocq002_3211_pagedata_fill(gs_pageswitch)
   INITIALIZE gs_pageswitch TO NULL
END FUNCTION
 
##################################################
# Description   : 採用INPUT ARRAY的方式來顯現查詢過後的資料.
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_input_array()
 
   DEFINE li_ac     LIKE type_t.num10
   DEFINE ldig_curr ui.Dialog
   DEFINE l_msg     STRING           
   DEFINE l_chk     LIKE type_t.num10 
 
   #動態設定comboBox項目
   ### 此開窗無comboBox的欄位 ###
 
   DIALOG ATTRIBUTES(UNBUFFERED)
      INPUT ARRAY gr_qry FROM s_qry.*
         ATTRIBUTES(COUNT=g_data_cnt, 
                    APPEND ROW=FALSE, INSERT ROW=FALSE, DELETE ROW=FALSE) 
         
         BEFORE INPUT
            CALL q_oocq002_3211_set_pagebutton(ldig_curr) 
            
         BEFORE ROW
            LET li_ac = DIALOG.getCurrentRow("s_qry") 
            
         ON CHANGE check   #改變勾選狀態
            CALL q_oocq002_3211_qry_check("", gr_qry[li_ac].check, li_ac, li_ac)
      END INPUT
 
      BEFORE DIALOG
         LET ldig_curr = ui.Dialog.getCurrent()
 
      ON ACTION accept
         CALL q_oocq002_3211_get_multiret()
         LET gs_action = "exit"
         EXIT DIALOG
         
      ON ACTION cancel
         LET g_qryparam.return1 = NULL
         
         LET gs_action = "exit"
         LET INT_FLAG = TRUE
         EXIT DIALOG
         
      ON ACTION pg_first
         CALL q_oocq002_3211_pagedata_fill("first")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      ON ACTION pg_prev
         CALL q_oocq002_3211_pagedata_fill("prev")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      ON ACTION pg_next
         CALL q_oocq002_3211_pagedata_fill("next")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      ON ACTION pg_last
         CALL q_oocq002_3211_pagedata_fill("last")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      #重新整理
      ON ACTION refresh
         CALL q_oocq002_3211_pagedata_fill("first")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         EXIT DIALOG
         
      #重新查詢
      ON ACTION reconstruct
         LET gi_reconstruct = TRUE
         CALL gr_qry.clear()
         CALL gr_qry_sel.clear()
         CALL q_oocq002_3211_data_count("0")    #總筆數
         LET gs_rsfilter_value = NULL      #191009-00009
         EXIT DIALOG
         
      #全部選取
      ON ACTION selectall
         # 連未選擇的頁面都必須選擇
         CALL q_oocq002_3211_qry_check("selectall", "Y", 1, gr_qry.getLength()) 
         
      #全部取消選取
      ON ACTION selectnone
         CALL q_oocq002_3211_qry_check("selectnone", "N", 1, gr_qry.getLength()) 
         
      #此頁全選
      ON ACTION selectpageall
         CALL q_oocq002_3211_qry_check("selectpageall", "Y", 1, gr_qry.getLength()) 
         
      #此頁取消選取
      ON ACTION selectpagenone
         CALL q_oocq002_3211_qry_check("selectpagenone", "N", 1, gr_qry.getLength()) 
         
      ON ACTION exporttoexcel
         CALL g_export_node.clear()
         LET g_export_node[1] = base.typeInfo.create(gr_qry)
         LET g_export_id[1] = "s_qry"
         CALL cl_export_to_excel()
 
      ON ACTION cmd
         CALL cl_cmdrun('aapi010')
 
      #交談指令共用ACTION
      &include "common_action.4gl"
         CONTINUE DIALOG
   END DIALOG
END FUNCTION
 
##################################################
# Description   : 採用DISPLAY ARRAY的方式來顯現查詢過後的資料.
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_display_array()
 
   DEFINE li_ac       LIKE type_t.num10
   DEFINE ldig_curr   ui.Dialog
   DEFINE l_msg       STRING           
   DEFINE l_chk       LIKE type_t.num10 
 
   #動態設定comboBox項目
   ### 此開窗無comboBox的欄位 ###
   
   DIALOG ATTRIBUTES(UNBUFFERED)
      DISPLAY ARRAY gr_qry TO s_qry.*
         ATTRIBUTES(COUNT=g_data_cnt)
         BEFORE ROW
            LET li_ac = DIALOG.getCurrentRow("s_qry")
      END DISPLAY
 
      BEFORE DIALOG
         LET ldig_curr = ui.Dialog.getCurrent()
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
 
      ON ACTION accept
         IF li_ac > 0 THEN
            LET g_qryparam.return1 = gr_qry[li_ac].oocq002_1 
            LET g_qryparam.return2 = gr_qry[li_ac].oocql004_2 
          
         ELSE
            LET g_qryparam.return1 = gs_default1 
            LET g_qryparam.return2 = gs_default2 

         END IF
         LET gs_action = "exit"
         EXIT DIALOG
         
      ON ACTION CANCEL
            LET g_qryparam.return1 = gs_default1 
            LET g_qryparam.return2 = gs_default2 

 
         LET gs_action = "exit"
         LET INT_FLAG = TRUE
         EXIT DIALOG
         
      ON ACTION pg_first
         CALL q_oocq002_3211_pagedata_fill("first")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      ON ACTION pg_prev
         CALL q_oocq002_3211_pagedata_fill("prev")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      ON ACTION pg_next
         CALL q_oocq002_3211_pagedata_fill("next")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      ON ACTION pg_last
         CALL q_oocq002_3211_pagedata_fill("last")
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         NEXT FIELD CURRENT
         
      ON ACTION refresh       #重新整理
         CALL q_oocq002_3211_pagedata_fill("first") 
         CALL q_oocq002_3211_set_pagebutton(ldig_curr)
         EXIT DIALOG
         
      ON ACTION reconstruct   #重新查詢 
         LET gi_reconstruct = TRUE
         CALL gr_qry.clear()
         CALL q_oocq002_3211_data_count("0")    #總筆數
         LET gs_rsfilter_value = NULL      #191009-00009
         EXIT DIALOG
         
      ON ACTION exporttoexcel
         CALL g_export_node.clear()
         LET g_export_node[1] = base.typeInfo.create(gr_qry)
         LET g_export_id[1] = "s_qry"
         CALL cl_export_to_excel()
 
      ON ACTION cmd
         CALL cl_cmdrun('aapi010')
 
      #交談指令共用ACTION
      &include "common_action.4gl"
         CONTINUE DIALOG
   END DIALOG
END FUNCTION
 
##################################################
# Description   : 準備查詢畫面的資料集.
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : ps_page_action  STRING   上下頁
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_pagedata_fill(ps_page_action)
 
   DEFINE ps_page_action STRING
   DEFINE ls_sql         STRING
   DEFINE ls_where       STRING
   DEFINE li_i           LIKE type_t.num10
   DEFINE li_j           LIKE type_t.num10
   DEFINE l_datarange    STRING   #第m-n筆
   DEFINE l_str          STRING   #字串
   DEFINE l_str1         STRING
   DEFINE l_str2         STRING
   DEFINE ls_filter      STRING
   DEFINE ls_sql_1       STRING
 
   CASE ps_page_action
      WHEN "first"
         LET g_page_idx = 1
      WHEN "prev"
         LET g_page_idx = g_page_idx - 1
      WHEN "next"
         LET g_page_idx = g_page_idx + 1
      WHEN "last"
         LET g_page_idx = g_page_last
   END CASE
 
   IF g_page_idx > 0 THEN
      LET g_pagestart = (g_page_idx - 1) * gi_page_count + 1
   END IF
 
   CALL q_oocq002_3211_sqlwhere() RETURNING ls_where
 
   LET ls_sql_1 = "SELECT DISTINCT  'Y' as fd,  oocq002,oocql004 
  FROM  oocq_t LEFT OUTER JOIN oocql_t ON oocq001 = oocql001 AND oocq002 = oocql002 AND oocqent = oocqlent AND oocql003 = '",g_dlang,"' 
 WHERE  oocqent = ",g_enterprise," AND oocq001 = '3211'   AND ", ls_where CLIPPED," ","
                
 ORDER BY oocq002"
   #檢核這句sql 在azzi860 對應 要符合這個 table 
   IF cl_sql_chk_sql_other_table(ls_sql_1) THEN 
      #LET ls_where = ls_where_bak
      #權限過濾器功能
      LET ls_filter = cl_sql_auth_filter()
      LET ls_where = ls_where," ",ls_filter
   END IF
   
   #Begin: 191009-00009
   #結果過濾:組合過濾條件
   IF NOT cl_null(gs_rsfilter_value) THEN
      CALL q_oocq002_3211_rsfilter() RETURNING gb_result,gs_rsfilter_cond
      IF gb_result THEN
        LET ls_where = ls_where," ",gs_rsfilter_cond
      END IF
   END IF
   #End: 191009-00009
   
   #全部選取
   LET ls_sql = 
   "SELECT DISTINCT  'Y' as fd,  oocq002,oocql004 
  FROM  oocq_t LEFT OUTER JOIN oocql_t ON oocq001 = oocql001 AND oocq002 = oocql002 AND oocqent = oocqlent AND oocql003 = '",g_dlang,"' 
 WHERE  oocqent = ",g_enterprise," AND oocq001 = '3211'   AND ", ls_where CLIPPED," ","
                
 ORDER BY oocq002"
   DECLARE lcurs_qry_all CURSOR FROM ls_sql
 
   #此頁
   #@如果不需要複選資料,則不要設定check的預設值(將'N'刪除)
   LET ls_sql = 
   "SELECT 'N', oocq002_1, oocql004_2, RANK 
  FROM ( SELECT oocq002_1, oocql004_2, ROWNUM AS RANK  FROM (SELECT DISTINCT  oocq002 oocq002_1, oocql004 oocql004_2 
  FROM  oocq_t LEFT OUTER JOIN oocql_t ON oocq001 = oocql001 AND oocq002 = oocql002 AND oocqent = oocqlent AND oocql003 = '",g_dlang,"' 
 WHERE  oocqent = ",g_enterprise," AND oocq001 = '3211'   AND ", ls_where CLIPPED," ","
                
 ORDER BY oocq002) sub1) sub2",
   " WHERE RANK >= ", g_pagestart," AND RANK < ", g_pagestart + gi_page_count
 
   DECLARE lcurs_qry CURSOR FROM ls_sql
   CALL gr_qry.clear()
 
   LET li_i = 1
   FOREACH lcurs_qry INTO gr_qry[li_i].*
      LET l_str1 = gr_qry[li_i].oocq002_1, gr_qry[li_i].oocql004_2
      FOR li_j = 1 TO gr_qry_sel.getLength()
         LET l_str2 = gr_qry_sel[li_j].oocq002_1, gr_qry_sel[li_j].oocql004_2
         IF l_str1 = l_str2 THEN
            LET gr_qry[li_i].check = gr_qry_sel[li_j].check
         END IF
      END FOR
      LET li_i = li_i + 1
   END FOREACH
   CALL gr_qry.deleteElement(li_i)
 
   IF gi_cons_where <> gi_cons_where_old OR cl_null(gi_cons_where) OR cl_null(gi_cons_where_old) THEN   #查詢條件改變
      LET gi_cons_where_old = gi_cons_where
      #CALL q_oocq002_3211_data_count("db")  #查詢資料的總筆數,給下一段計算第m-n筆
   END IF
 
   CALL q_oocq002_3211_data_count("db") #查詢資料的總筆數,給下一段計算第m-n筆
 
   #第m-n筆
   IF g_page_idx > 0 THEN
      LET li_i = g_data_cnt MOD gi_page_count
      #現在在最後一頁，而且不是滿頁的狀況
      IF g_page_idx = g_page_last AND li_i > 0 THEN
         LET l_str = g_pagestart - 1 + li_i
      ELSE
         LET l_str = g_pagestart - 1 + gi_page_count
      END IF
      LET l_datarange = g_pagestart
      LET l_datarange = l_datarange CLIPPED, " - ", l_str
   ELSE
      LET l_datarange = ""
   END IF
   DISPLAY l_datarange TO formonly.index
 
END FUNCTION
 
##################################################
# Description   : 查詢資料的總筆數
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_data_count(p_data_cnt)
 
   DEFINE p_data_cnt  STRING     #總筆數計算方式 "db":資料庫中的資料/非"db"則以此值為總筆數
   DEFINE ls_sql      STRING
   DEFINE ls_where    STRING
   DEFINE ls_sql_1    STRING
   DEFINE ls_filter    STRING
 
   IF p_data_cnt = "db" THEN
      CALL q_oocq002_3211_sqlwhere() RETURNING ls_where
      
      LET ls_sql_1 = "SELECT DISTINCT  'Y' as fd,  oocq002,oocql004 
  FROM  oocq_t LEFT OUTER JOIN oocql_t ON oocq001 = oocql001 AND oocq002 = oocql002 AND oocqent = oocqlent AND oocql003 = '",g_dlang,"' 
 WHERE  oocqent = ",g_enterprise," AND oocq001 = '3211'   AND ", ls_where CLIPPED," ","
                
 ORDER BY oocq002"
      #檢核這句sql 在azzi860 對應 要符合這個 table 
      IF cl_sql_chk_sql_other_table(ls_sql_1) THEN 
         #權限過濾器功能
         LET ls_filter = cl_sql_auth_filter()
         LET ls_where = ls_where," ",ls_filter
      END IF 
      
      #Begin: 191009-00009
      #結果過濾:組合過濾條件
      IF NOT cl_null(gs_rsfilter_value) THEN
         CALL q_oocq002_3211_rsfilter() RETURNING gb_result,gs_rsfilter_cond
         IF gb_result THEN
           LET ls_where = ls_where," ",gs_rsfilter_cond
         END IF
      END IF
      #End: 191009-00009
      
      CALL q_oocq002_3211_sql_verify(ls_sql_1)                         #16/11/29 #190916-00034 modify:原本註解掉，重新啟用
      LET ls_sql = "SELECT COUNT(1) FROM (", "SELECT DISTINCT  'Y' as fd,  oocq002,oocql004 
  FROM  oocq_t LEFT OUTER JOIN oocql_t ON oocq001 = oocql001 AND oocq002 = oocql002 AND oocqent = oocqlent AND oocql003 = '",g_dlang,"' 
 WHERE  oocqent = ",g_enterprise," AND oocq001 = '3211'   AND ", ls_where CLIPPED," ","
                
 ORDER BY oocq002", ") tsed "   #200819-00003
      
      DISPLAY "########################################################################"
      DISPLAY "[sql for q_oocq002_3211] = ",ls_sql
      DISPLAY "########################################################################"
      PREPARE qry_count FROM ls_sql
      EXECUTE qry_count INTO g_data_cnt
   ELSE
      LET g_data_cnt = p_data_cnt
   END IF
 
   IF g_data_cnt > 0 THEN
      IF g_data_cnt MOD gi_page_count = 0 THEN
         LET g_page_last = g_data_cnt / gi_page_count   #總筆數 / 每頁顯現資料筆數
      ELSE
         LET g_page_last = g_data_cnt / gi_page_count + 1
      END IF
   ELSE
      LET g_page_last = 0
   END IF
 
   #DISPLAY "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"
   #DISPLAY "ls_sql = ",ls_sql
   #DISPLAY "ls_sql_1 = ",ls_sql_1
   #DISPLAY "g_data_cnt = ",g_data_cnt
   #DISPLAY "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"
 
   DISPLAY g_data_cnt TO formonly.count    #顯示總筆數
END FUNCTION
 
##################################################
# Description   : 進行SQL驗證
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_sql_verify(p_sql)
   DEFINE p_sql      STRING
   DEFINE l_sql      STRING
   DEFINE l_sql_msg  STRING
   
   TRY
      LET l_sql = "SELECT COUNT(1) FROM (",p_sql,") tsed "   #200819-00003
       
      #實際進行驗證
      EXECUTE IMMEDIATE l_sql
 
      MESSAGE 'Verify OK!'
   CATCH
      DISPLAY "ERROR:SQLCA.SQLCODE=",SQLCA.SQLCODE," ,SQLERRMESSAGE=",SQLERRMESSAGE #190916-00034 modify
      LET l_sql_msg = " ",ASCII 10,"sql=",l_sql," ",ASCII 10,"SQLCA.SQLCODE=",SQLCA.SQLCODE," ",ASCII 10, "SQLERRMESSAGE=",SQLERRMESSAGE
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.code   =  "adz-00926"
      LET g_errparam.replace[1] = "q_oocq002_3211"
      LET g_errparam.replace[2] = l_sql_msg
      LET g_errparam.popup  = TRUE 
      CALL cl_err()
   END TRY 
 
END FUNCTION
 
##################################################
# Description   : 組SQL的where條件
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_sqlwhere()
 
   DEFINE ls_where   STRING
 
   LET ls_where = gi_cons_where CLIPPED   #gi_cons_where 螢幕抓取的where 條件
 
   #在input段開窗的時候自動加入<inwc></inwc>之間的where條件 <人员>_20130605
   IF g_qryparam.state = "i" OR g_qryparam.state = "m" THEN
      LET ls_where = ls_where," "," AND oocqstus = 'Y'"
   END IF
   
   #entprise - Start -
    
   #entprise -  End  -
   IF NOT cl_null(g_qryparam.where) THEN
      LET ls_where = ls_where, " AND ", g_qryparam.where CLIPPED   # g_qryparam.where查詢資料的條件
   END IF
 
   RETURN ls_where
 
END FUNCTION
 
##################################################
# Description   : 設定上下頁按鈕狀態
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : pdig_curr   ui.Dialog   目的DIALOG
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_set_pagebutton(pdig_curr)
 
   DEFINE pdig_curr ui.Dialog
 
   CALL pdig_curr.setActionActive("pg_first", 0)
   CALL pdig_curr.setActionActive("pg_prev", 0)
   CALL pdig_curr.setActionActive("pg_next", 0)
   CALL pdig_curr.setActionActive("pg_last", 0)
 
   IF g_page_idx > 1 THEN
      CALL pdig_curr.setActionActive("pg_first", 1)
      CALL pdig_curr.setActionActive("pg_prev", 1)
   END IF
 
   IF g_page_idx < g_page_last THEN
      CALL pdig_curr.setActionActive("pg_next", 1)
      CALL pdig_curr.setActionActive("pg_last", 1)
   END IF
 
END FUNCTION
 
##################################################
# Description   : 組合多選資料
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_get_multiret()
 
   DEFINE li_i   LIKE type_t.num10
 
   IF g_qryparam.state = "c" THEN
      LET g_qryparam.return1 = ""
      FOR li_i = 1 TO gr_qry_sel.getLength()
         IF gr_qry_sel[li_i].check = "Y" THEN
           #20150804 mark: Begin -
           ##@因為複選資料(display array)只能回傳一個欄位的組合字串.這裡不處理多欄位的回傳,以序號最小的回傳欄位為回傳值
           #IF cl_null(g_qryparam.return1) THEN
           #   LET g_qryparam.return1 = gr_qry_sel[li_i].
           #ELSE
           #   LET g_qryparam.return1 = g_qryparam.return1 , "|", gr_qry_sel[li_i]. 
           #END IF
           #20150804 mark: End -
 
           #20150804 add Begin -
           IF cl_null(g_qryparam.return1) THEN 
              LET g_qryparam.return1 = gr_qry_sel[li_i].oocq002_1
           ELSE
              LET g_qryparam.return1 = g_qryparam.return1,"|",gr_qry_sel[li_i].oocq002_1
           END IF
 
           IF cl_null(g_qryparam.return2) THEN 
              LET g_qryparam.return2 = gr_qry_sel[li_i].oocql004_2
           ELSE
              LET g_qryparam.return2 = g_qryparam.return2,"|",gr_qry_sel[li_i].oocql004_2
           END IF
 

           #20150804 add End - 
         END IF
      END FOR
   END IF
 
   IF g_qryparam.state = "m" THEN
      CALL g_qryparam.str_array.clear()
 
      FOR li_i = 1 TO gr_qry_sel.getLength()
         #DISPLAY "gr_qry_sel[",li_i,"] = ",gr_qry_sel[li_i].*
         
         LET g_qryparam.str_array[li_i] = gr_qry_sel[li_i].oocq002_1,'|', 
gr_qry_sel[li_i].oocql004_2
         #DISPLAY "g_qryparam.str_array[",li_i,"] = ",g_qryparam.str_array[li_i]
      END FOR
   END IF
 
END FUNCTION
 
##################################################
# Description   : 記錄已勾選的資料
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_qry_check(p_mode, p_check, p_start, p_end)
 
   DEFINE p_mode   STRING                 #選取方式
   DEFINE p_check  LIKE type_t.chr1    #選取狀態 Y/N
   DEFINE p_start  LIKE type_t.num10   #此頁選取範圍第一筆
   DEFINE p_end    LIKE type_t.num10   #此頁選取範圍最後一筆
   DEFINE li_i     LIKE type_t.num10
   DEFINE li_j     LIKE type_t.num10
   DEFINE l_check  LIKE type_t.chr1
   DEFINE l_str1   STRING
   DEFINE l_str2   STRING
 
   CASE
      #全部選取
      WHEN p_mode = "selectall"
         IF g_data_cnt > g_sel_limit THEN   #選取資料筆數超出系統容許上限
            #qry-005:選取資料筆數超出系統容許上限%1
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = g_sel_limit
            LET g_errparam.code   =  "9035" 
            LET g_errparam.popup  = TRUE 
            CALL cl_err()
 
         ELSE
            FOR li_i = p_start TO p_end
               LET gr_qry[li_i].check = "Y"
            END FOR
 
            CALL gr_qry_sel.clear()
            LET li_i = 1
            FOREACH lcurs_qry_all INTO gr_qry_sel[li_i].*
               LET li_i = li_i + 1
            END FOREACH
            CALL gr_qry_sel.deleteElement(li_i)
         END IF
 
      #全部取消選取
      WHEN p_mode = "selectnone"
         CALL gr_qry_sel.clear()
         FOR li_i = p_start TO p_end
            LET gr_qry[li_i].check = "N"
         END FOR
 
      #改變單筆資料的選取狀態/此頁全選/此頁取消選取
      WHEN p_end > 0 AND (cl_null(p_mode) OR p_mode = "selectpageall" OR p_mode = "selectpagenone")
         FOR li_i = p_start TO p_end
            #將所有欄位值串在一起,以利做開窗record唯一值判斷
            #要和已被選取的陣列(gr_qry_sel)做唯一值判斷比較
            LET l_str1 = gr_qry[li_i].oocq002_1, gr_qry[li_i].oocql004_2
 
            IF p_check = "Y" THEN
               IF gr_qry_sel.getLength() >= g_sel_limit THEN   #選取資料筆數超出系統容許上限
                  LET gr_qry[li_i].check = "N"
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = g_sel_limit
                  LET g_errparam.code   =  "9035" 
                  LET g_errparam.popup  = TRUE 
                  CALL cl_err()
                  EXIT FOR
               ELSE
                  LET l_check = "Y"
                  LET gr_qry[li_i].check = "Y"             #此頁全選時,用程式批次改變值
                  FOR li_j = 1 TO gr_qry_sel.getLength()   #勾選清單中有此筆資料
                     LET l_str2 = gr_qry_sel[li_j].oocq002_1, gr_qry_sel[li_j].oocql004_2
                     IF l_str1 = l_str2 THEN
                        LET l_check = ""
                        EXIT FOR
                     END IF
                  END FOR
                  IF l_check = "Y" THEN  #加入勾選清單
                     LET li_j = gr_qry_sel.getLength() + 1
                     LET gr_qry_sel[li_j].* = gr_qry[li_i].*
                  END IF
               END IF
            ELSE
               LET gr_qry[li_i].check = "N"             #此頁取消選取時,用程式批次改變值
               FOR li_j = 1 TO gr_qry_sel.getLength()   #刪除勾選清單中的此筆資料
                  LET l_str2 = gr_qry_sel[li_j].oocq002_1, gr_qry_sel[li_j].oocql004_2
                  IF l_str1 = l_str2 THEN
                      CALL gr_qry_sel.deleteElement(li_j)
                     EXIT FOR
                  END IF
               END FOR
            END IF
         END FOR
   END CASE
END FUNCTION
 
##################################################
# Description   : 設定comboBox
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
PRIVATE FUNCTION q_oocq002_3211_setting_comboBox(p_col_str)  
   DEFINE p_col_str           STRING 
   DEFINE l_i                 LIKE type_t.num10 
   DEFINE l_dzep011           LIKE dzep_t.dzep010  #系統分類碼
   DEFINE l_dzeb001           LIKE dzeb_t.dzeb001  #表格代號
   DEFINE l_gzcc003           LIKE gzcc_t.gzcc003  #系統分類碼
   DEFINE l_gzcc004_str       STRING               #系統分類值的字串 
   DEFINE l_token             base.StringTokenizer 
   DEFINE l_token_str         LIKE dzeb_t.dzeb002 
   DEFINE l_str               STRING 
   DEFINE l_parameter1        STRING 
   DEFINE l_parameter2        STRING 
   DEFINE l_parameter3        STRING 
   DEFINE l_col_id            LIKE dzeb_t.dzeb002
          
   #優先處理 token
   LET l_token = base.StringTokenizer.create(p_col_str,"|")
 
   WHILE l_token.hasMoreTokens()
 
      LET l_token_str =l_token.nextToken()
      LET l_str = l_token_str
      LET l_str = l_str.subString(1,l_str.getIndexOf("_",1)-1)
      LET l_col_id = l_str.trim()
 
      #找出欄位的所屬表格代號
      SELECT dzeb001 INTO l_dzeb001 FROM dzeb_t WHERE dzeb002 = l_col_id
      
      IF l_col_id MATCHES "*stus" THEN
         #找出該表格的狀態碼欄位和系統分類碼
         SELECT DISTINCT gzcc003 INTO l_gzcc003 FROM gzcc_t WHERE gzcc001 = l_dzeb001
         #組合出表格有效的系統分類值的字串
        #LET l_gzcc004_str = q_oocq002_3211_setting_system_type_value_for_table(l_dzeb001)
         LET l_gzcc004_str = q_oocq002_3211_setting_acc_for_table(l_dzeb001)
 
         LET l_parameter1 = "formonly.",l_token_str
         LET l_parameter2 = l_gzcc003
         LET l_parameter3 = l_gzcc004_str
 
         #組合 動態設定有選擇SCC資料的ComboBox選項 的程式碼,列出部分的系統分類值
         CALL cl_set_combo_scc_part(l_parameter1,l_parameter2,l_parameter3)
      ELSE
         #找出該欄位的系統分類碼
         SELECT dzep011 INTO l_dzep011 FROM dzep_t WHERE dzep002 = l_col_id
 
         LET l_parameter1 = "formonly.",l_token_str
         LET l_parameter2 = l_dzep011
         
         #組合 動態設定有選擇SCC資料的ComboBox選項 的程式碼,列出全部的系統分類值
         CALL cl_set_combo_scc(l_parameter1,l_parameter2)
      END IF
 
   END WHILE
   
END FUNCTION
 
##################################################
# Description   : 組合出表格有效的系統分類值的字串
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : void
##################################################
#PRIVATE FUNCTION q_oocq002_3211_setting_system_type_value_for_table(p_table)
PRIVATE FUNCTION q_oocq002_3211_setting_acc_for_table(p_table)
   DEFINE p_table     LIKE  gzcc_t.gzcc001
   DEFINE l_gzcc_d    DYNAMIC ARRAY OF  RECORD
            gzcc004     LIKE dzeb_t.dzeb001
                      END  RECORD
   DEFINE l_cnt       LIKE type_t.num10
   DEFINE ls_sql      STRING
   DEFINE r_str       STRING
 
   LET ls_sql = "SELECT gzcc004 FROM gzcc_t ",
                 "WHERE gzcc001='",p_table,"' AND gzccstus='Y' ",
                 "ORDER BY gzcc006 "
   LET r_str = ""
 
   PREPARE gzcc_prep FROM ls_sql
   DECLARE gzcc_curs CURSOR FOR gzcc_prep
   LET l_cnt = 1
   FOREACH gzcc_curs INTO l_gzcc_d[l_cnt].gzcc004
      LET r_str = r_str,l_gzcc_d[l_cnt].gzcc004,","
      LET l_cnt = l_cnt + 1
   END FOREACH
 
   CALL l_gzcc_d.deleteElement(l_cnt)
 
   #去掉最後面的逗號
   LET r_str = r_str.subString(1,r_str.getLength()-1)
   
   RETURN r_str
END FUNCTION
 
#Begin: 191009-00009
##################################################
# Description   : 組合結果過濾條件
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : boolean,string
##################################################
PRIVATE FUNCTION q_oocq002_3211_rsfilter()
  DEFINE lc_dzco001     LIKE dzco_t.dzco001
  DEFINE lc_dzco002     LIKE dzco_t.dzco002
  DEFINE lc_dzco003     LIKE dzco_t.dzco003
  DEFINE ls_dzco004     STRING
  DEFINE lr_dzco_t      RECORD
            dzco001     LIKE dzco_t.dzco001,
            dzco002     LIKE dzco_t.dzco002,
            dzco003     LIKE dzco_t.dzco003,
            dzco004     LIKE dzco_t.dzco004,
            dzco005     LIKE dzco_t.dzco005,
            dzcostus    LIKE dzco_t.dzcostus
         END RECORD
  DEFINE ls_sql         STRING
  DEFINE lb_result      BOOLEAN
  DEFINE lb_trans       BOOLEAN
  DEFINE ls_cond        STRING
  DEFINE ls_msg         STRING
  DEFINE ls_qry         STRING
  DEFINE li_cnt         INTEGER
 
 
  TRY 
     #init
     LET lb_result = FALSE
     LET lb_trans = FALSE
     LET ls_cond = NULL
     LET ls_qry = gs_rsfilter_value
     
     #過濾條件值補星號
     IF ls_qry.getIndexof("*",1) > 0 THEN
        #有輸入星號，表示是有自主性的查詢,維持不動
     ELSE
        #頭尾若沒有星號，自動補上
        IF ls_qry.getCharAt(1) = "*" THEN
        ELSE
           LET ls_qry = "*",ls_qry
        END IF
        IF ls_qry.getCharAt(ls_qry.getLength()) = "*" THEN
        ELSE
           LET ls_qry = ls_qry,"*"
        END IF
     END IF
     #星號轉百分比
     LET ls_qry = cl_str_replace(ls_qry, "*", "%")
     
     LET lc_dzco001 = 'q_oocq002_3211'
     
     LET ls_sql = "SELECT COUNT(1)         ",
                  "  FROM dzco_t           ",
                  " WHERE dzco001=?        ",
                  "   AND dzco002='c'      "
     PREPARE dzco_cnt_prep FROM ls_sql
     EXECUTE dzco_cnt_prep USING lc_dzco001 INTO li_cnt
     FREE dzco_cnt_prep
     IF SQLCA.SQLCODE THEN
        DISPLAY "ERROR:Get dzco_t count fail!"
        RETURN FALSE,ls_cond
     ELSE
        IF li_cnt > 0 THEN
           LET lc_dzco002 = 'c'
        ELSE
           LET lc_dzco002 = 's'
        END IF
     END IF
 
     LET ls_sql = "SELECT dzco001,dzco002,dzco003,dzco004,dzco005,dzcostus",
                  "  FROM dzco_t                                          ",
                  " WHERE dzco001=?                                       ",
                  "   AND dzco002=?                                       ",
                  "   AND EXISTS(                                         ",
                  "               SELECT 1 FROM dzcc_t                    ",
                  "                WHERE dzcc001 = dzco001                ",
                  "                  AND dzcc009 = ?                      ",
                  "                  AND dzcc003 = dzco004                ",
                  "             )                                         ",
                  "   AND EXISTS(                                         ",
                  "               SELECT 1 FROM dzeb_t                    ",
                  "                WHERE dzeb002 = dzco004                ",
                  "                  AND dzeb007 IN ('varchar2','clob')   ",
                  "             )                                         "
 
     PREPARE dzco_prep FROM ls_sql
     DECLARE dzco_cur CURSOR FOR dzco_prep
     INITIALIZE lr_dzco_t.* TO NULL
     FOREACH dzco_cur USING lc_dzco001,lc_dzco002,gc_qry_cust_flag INTO lr_dzco_t.*
        IF SQLCA.SQLCODE THEN
           LET ls_msg = cl_replace_err_msg(cl_getmsg("adz-01361", g_lang),lc_dzco001)
           DISPLAY ls_msg
           RETURN FALSE,ls_cond
        ELSE
           #處理表格別名
           IF cl_null(lr_dzco_t.dzco005) THEN
              LET ls_dzco004 = lr_dzco_t.dzco004
           ELSE
              LET ls_dzco004 = lr_dzco_t.dzco005,".",lr_dzco_t.dzco004
           END IF
           
           #條件式
           IF cl_null(ls_cond) THEN
              LET ls_cond = ls_dzco004," LIKE '",ls_qry,"'"
           ELSE
              LET ls_cond = ls_cond," OR ",ls_dzco004," LIKE '",ls_qry,"'"
           END IF
        END IF
     END FOREACH
     FREE dzco_prep
     
     IF NOT cl_null(ls_cond) THEN
        LET lb_result = TRUE
        LET ls_cond = " AND (",ls_cond,")"
     END IF
     
     RETURN lb_result,ls_cond
 
  CATCH
     DISPLAY "ERROR:call q_oocq002_3211_rsfilter() fail!"
     DISPLAY "STATUS=",STATUS
     DISPLAY "SQLERRMESSAGE=",SQLERRMESSAGE
     DISPLAY "SQLCA.SQLCODE=",cl_getmsg(SQLCA.SQLCODE,g_lang)
     RETURN lb_result,ls_cond
 
  END TRY
END FUNCTION
#End: 191009-00009
 
#Begin: 191009-00009
##################################################
# Description   : 取得樣板客製標示
# Date & Author : {%格式為:xxxx/xx/xx by xxx}
# Parameter     : none
# Return        : string
##################################################
PRIVATE FUNCTION q_oocq002_3211_get_cust_flag()
   DEFINE ls_sql       STRING
   DEFINE lc_dzca001   LIKE dzca_t.dzca001
   DEFINE lc_dzca002   LIKE dzca_t.dzca002
   DEFINE li_cnt       INTEGER
   
   LET lc_dzca001 = 'q_oocq002_3211'
   LET lc_dzca002 = 's'
   
   LET ls_sql = "SELECT COUNT(1)         ",
                "  FROM dzca_t           ",
                " WHERE dzca001=?        ",
                "   AND dzca002='c'      "
   PREPARE dzca_cnt_prep FROM ls_sql
   EXECUTE dzca_cnt_prep USING lc_dzca001 INTO li_cnt
   FREE dzca_cnt_prep
   IF SQLCA.SQLCODE THEN
      DISPLAY "ERROR:Get dzca_t count fail!"
      RETURN lc_dzca002
   ELSE
      IF li_cnt > 0 THEN
         LET lc_dzca002 = 'c'
      ELSE
         LET lc_dzca002 = 's'
      END IF
   END IF
   
   RETURN lc_dzca002
END FUNCTION
#End: 191009-00009
 
