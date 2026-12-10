#+ Version..: T100-ERP-1.00.00 Build-0001 at 2019/10/09
#+ Filename......: adzi210_02.4gl
#+ Buildtype..:
#+ Memo.......: 開窗模糊查詢欄位設定
# Modify.........: 20191009 by 10553 創建程式


IMPORT os
SCHEMA ds

GLOBALS "../../cfg/top_global.inc"

#單頭 type 宣告
PRIVATE TYPE type_g_dzco_m RECORD
   dzco001        LIKE dzco_t.dzco001,
   dzco001_desc   STRING
END RECORD

#單身 type 宣告
PRIVATE TYPE type_g_dzco_d RECORD
   dzcc001        LIKE dzcc_t.dzcc001,    #開窗識別碼
   dzcc009        LIKE dzcc_t.dzcc009,    #客製標示
   dzcc002        LIKE dzcc_t.dzcc002,    #顯示順序
   dzcc003        LIKE dzcc_t.dzcc003,    #欄位編號
   dzcc003_desc   LIKE type_t.chr500,     #欄位說明
   dzcc008        LIKE dzcc_t.dzcc008,    #對應表格別名
   check_1        LIKE type_t.chr1,       #是否為模糊查詢欄位
   check_2        LIKE type_t.chr1,       #記錄勾選原值
   dzcostus       LIKE dzco_t.dzcostus    #狀態碼
END RECORD

#單身 type 宣告
PRIVATE TYPE type_g_dzco1_info_d RECORD
   dzcc003        LIKE dzcc_t.dzcc003,      #欄位編號
   dzeb003        LIKE dzeb_t.dzeb003,      #欄位名稱
   dzcomodid      LIKE dzco_t.dzcomodid,    #資料修改者
   dzcomodid_desc LIKE type_t.chr500,       #資料修改者姓名
   dzcomoddt      DATETIME YEAR TO SECOND,  #資料修改日
   dzcoownid      LIKE dzco_t.dzcoownid,    #資料所有者
   dzcoownid_desc LIKE type_t.chr500,       #資料所有者姓名
   dzcoowndp      LIKE dzco_t.dzcoowndp,    #資料所屬部門
   dzcoowndp_desc LIKE type_t.chr500,       #資料所屬部門說明
   dzcocrtid      LIKE dzco_t.dzcocrtid,    #資料建立者
   dzcocrtid_desc LIKE type_t.chr500,       #資料建立者姓名
   dzcocrtdp      LIKE dzco_t.dzcocrtdp,    #資料建立部門
   dzcocrtdp_desc LIKE type_t.chr500,       #資料建立部門說明
   dzcocrtdt      DATETIME YEAR TO SECOND   #資料創建日
END RECORD

#dzco完整type 宣告
PRIVATE TYPE type_g_dzco_data      RECORD
   dzco001        LIKE dzco_t.dzco001,      #開窗識別碼
   dzco002        LIKE dzco_t.dzco002,      #使用標示
   dzco003        LIKE dzco_t.dzco003,      #顯示順序
   dzco004        LIKE dzco_t.dzco004,      #欄位編號
   dzco005        LIKE dzco_t.dzco005,      #對應表格別名
   dzcoownid      LIKE dzco_t.dzcoownid,    #資料所有者
   dzcoowndp      LIKE dzco_t.dzcoowndp,    #資料所屬部門
   dzcocrtid      LIKE dzco_t.dzcocrtid,    #資料建立者
   dzcocrtdp      LIKE dzco_t.dzcocrtdp,    #資料建立部門
   dzcocrtdt      LIKE dzco_t.dzcocrtdt,    #資料創建日
   dzcomodid      LIKE dzco_t.dzcomodid,    #資料修改者
   dzcomoddt      LIKE dzco_t.dzcomoddt,    #最近修改日
   dzcostus       LIKE dzco_t.dzcostus      #狀態碼
END RECORD

DEFINE g_dzco_m            type_g_dzco_m
DEFINE g_dzco_d            DYNAMIC ARRAY OF type_g_dzco_d
DEFINE g_dzco_d_t          type_g_dzco_d
DEFINE g_dzco1_info_d      DYNAMIC ARRAY OF type_g_dzco1_info_d
DEFINE g_dzco1_info_d_t    type_g_dzco1_info_d
DEFINE g_dzcc009           LIKE dzcc_t.dzcc009     #開窗顯現設定客製標示
DEFINE g_dzco002           LIKE dzco_t.dzco002     #開窗模糊查詢設定客製標示

DEFINE g_wc                STRING
DEFINE g_sql               STRING
DEFINE g_forupd_sql        STRING               #SELECT ... FOR UPDATE SQL
DEFINE g_curr_diag         ui.Dialog            #Current Dialog
DEFINE g_detail_idx        LIKE type_t.num5    #單身目前所在筆數
DEFINE g_detail_cnt        LIKE type_t.num5    #單身 總筆數(所有資料)
DEFINE l_ac                LIKE type_t.num5    #目前處理的ARRAY CNT
DEFINE g_current_page      LIKE type_t.num5    #目前所在頁數
DEFINE gs_sqlerrmessage    STRING
DEFINE g_dgenv             STRING
DEFINE ls_msg              STRING
DEFINE ls_path             STRING
DEFINE ls_sql              STRING


#+ 作業開始
PUBLIC FUNCTION adzi210_02(p_dzcc001,p_dzcc009)
   DEFINE p_dzcc001 LIKE dzcc_t.dzcc001
   DEFINE p_dzcc009 LIKE dzcc_t.dzcc009

   LET g_dzco_m.dzco001 = p_dzcc001
   LET g_dzcc009 = p_dzcc009
   CALL adzi210_02_get_qry_name(p_dzcc001) RETURNING g_dzco_m.dzco001_desc

   ##定義在其他link的程式則無效
   #WHENEVER ERROR CALL cl_err_msg_log

   #畫面開啟 (identifier)
   OPEN WINDOW w_adzi210_02 WITH FORM cl_ap_formpath("adz","adzi210_02")
      ATTRIBUTE(STYLE="openwin")

   #畫面初始化
   CALL adzi210_02_ui_init()

   #程式初始化
   CALL adzi210_02_init()

   #進入編輯
   CALL adzi210_02_ui_dialog()

   #畫面關閉
   CLOSE WINDOW w_adzi210_02

END FUNCTION

#+ 畫面初始化
PRIVATE FUNCTION adzi210_02_ui_init()
   DEFINE lwin_curr      ui.Window
   DEFINE lfrm_curr      ui.Form
   DEFINE ls_win_name    STRING
   DEFINE ls_img_path    STRING
   DEFINE ls_cfg_path    STRING
   DEFINE ls_4st_path    STRING

   CALL cl_ui_init()

   LET lwin_curr = ui.Window.getCurrent()
   LET lfrm_curr = lwin_curr.getForm()

   #4st
   LET ls_cfg_path = os.Path.join(FGL_GETENV("ERP"), "cfg")
   LET ls_4st_path = os.Path.join(os.Path.join(ls_cfg_path, "4st"),"adzi210_02.4st")
   CALL ui.Interface.loadStyles(ls_4st_path)

   #toolbar
   LET ls_path = os.Path.join(os.Path.join(FGL_GETENV("ERP"),"cfg"),"4tb")
   LET ls_path = os.Path.join(ls_path,"toolbar_lng.4tb")
   CALL lfrm_curr.loadToolBar(ls_path)


END FUNCTION

#+ 資料初始化
PRIVATE FUNCTION adzi210_02_init()

   LET g_dgenv = FGL_GETENV("DGENV")
   LET g_dgenv = IIF(g_dgenv.trim() IS NULL,"s",g_dgenv)
   LET g_dzco002 = adzi210_02_get_dzco002()

   LET l_ac = 0
   LET g_detail_idx = 0

END FUNCTION

#+ 選單功能實際執行處
PRIVATE FUNCTION adzi210_02_ui_dialog()

   #進行資料讀取
   CALL adzi210_02_query()

   #進入修改模式
   CALL adzi210_02_modify()

END FUNCTION

#+ 資料查詢QBE功能準備
PRIVATE FUNCTION adzi210_02_query()
   LET INT_FLAG = 0
   CLEAR FORM
   CALL g_dzco_d.clear()
   CALL g_dzco1_info_d.clear()
   CALL adzi210_02_show()     # 重新顯示

END FUNCTION

#+ 資料修改
PRIVATE FUNCTION adzi210_02_modify()
   DEFINE l_ac_t          LIKE type_t.num5   #未取消的ARRAY CNT
   DEFINE l_cnt           LIKE type_t.num5   #檢查重複用
   DEFINE l_lock_sw       LIKE type_t.chr1   #單身鎖住否
   DEFINE li_cnt          LIKE type_t.num5
   DEFINE l_i             LIKE type_t.num5
   DEFINE l_zh_lang       LIKE type_t.chr10
   DEFINE l_ac_old        LIKE type_t.num5
   DEFINE ls_trans        LIKE type_t.num5
   DEFINE l_cmd           LIKE type_t.chr1
   DEFINE lb_chk          BOOLEAN
   DEFINE lb_mod          BOOLEAN
   


   WHENEVER ERROR CONTINUE

   BEGIN WORK
   LET INT_FLAG = FALSE


   DISPLAY g_dzco_m.dzco001,g_dzco_m.dzco001_desc TO s_q_id,s_q_name
   DIALOG ATTRIBUTE(UNBUFFERED)

      INPUT ARRAY g_dzco_d FROM s_detail1.*
         ATTRIBUTE(COUNT = g_detail_cnt,MAXCOUNT = g_max_rec,WITHOUT DEFAULTS,
                   APPEND ROW = FALSE,INSERT ROW = FALSE,DELETE ROW = FALSE)

         BEFORE INPUT
            INITIALIZE g_dzco_d_t TO NULL
            IF g_detail_cnt != 0 THEN
               CALL fgl_set_arr_curr(l_ac)
            END IF

         BEFORE ROW
            LET g_current_page = 1
            CALL adzi210_02_idx_chk()
            LET g_detail_idx = DIALOG.getCurrentRow("s_detail1")
            LET l_ac = g_detail_idx


      END INPUT

      DISPLAY ARRAY g_dzco1_info_d TO s_detail2.* ATTRIBUTES(COUNT=g_detail_cnt)
         BEFORE DISPLAY
            CALL FGL_SET_ARR_CURR(g_detail_idx)

         BEFORE ROW
            LET g_detail_idx = DIALOG.getCurrentRow("s_detail2")
            LET l_ac = g_detail_idx
            LET g_curr_diag = ui.DIALOG.getCurrent()
            LET g_current_page = 2
            CALL adzi210_02_idx_chk()

      END DISPLAY

      ON ACTION accept
         IF g_dzco_d.getLength() > 0 THEN
            LET lb_chk = FALSE
            LET lb_mod = FALSE
            
            FOR li_cnt = 1 TO g_dzco_d.getLength()
               #DISPLAY li_cnt,":",g_dzco_d[li_cnt].check_1
               #檢查是否有勾選
               IF g_dzco_d[li_cnt].check_1 = "Y" THEN
                  LET lb_chk = TRUE
               END IF
               #檢查是否有修改
               IF g_dzco_d[li_cnt].check_1 <> g_dzco_d[li_cnt].check_2 THEN
                  LET lb_mod = TRUE
               END IF
            END FOR

            IF NOT lb_chk THEN
               #至少要勾選一個
               INITIALIZE g_errparam TO NULL
               LET g_errparam.code = "adz-01602"  #請至少勾選一個欄位的模糊查詢註記
               LET g_errparam.popup = TRUE
               CALL cl_err()
               NEXT FIELD CURRENT
            END IF
            
            #客製環境下,如有異動資料則複製標準資料
            IF g_dgenv = "c" AND lb_mod THEN
               CALL adzi210_02_copy_dzco_t_data_std_to_cust(g_dzco_m.dzco001)
            END IF
            
            #新增、修改模糊查詢設定資料
            IF lb_mod THEN
               IF adzi210_02_set_data() THEN
                  COMMIT WORK
               ELSE
                  ROLLBACK WORK
               END IF
            END IF
         END IF

         ACCEPT DIALOG

      ON ACTION cancel      #在dialog button (放棄)
         LET INT_FLAG = TRUE
         EXIT DIALOG

      ON ACTION close       #在dialog 右上角 (X)
         EXIT DIALOG

      ON ACTION exit        #toolbar 離開
         EXIT DIALOG
   END DIALOG
   
   COMMIT WORK

END FUNCTION

#+ 單頭資料重新顯示及單身資料重抓
PRIVATE FUNCTION adzi210_02_show()
   DISPLAY g_dzco_m.dzco001,g_dzco_m.dzco001_desc TO s_q_id,s_q_name

   CALL adzi210_02_b_fill()              #單身

END FUNCTION

#+ 單身陣列填充
PRIVATE FUNCTION adzi210_02_b_fill()
   DEFINE l_ac_tmp     LIKE type_t.num5

   CALL g_dzco_d.clear()
   CALL g_dzco1_info_d.clear()

   TRY
      
      LET ls_sql = "SELECT DISTINCT dzcc001, dzcc009, dzcc002, dzcc003, dzebl003, dzcc008    ",
                   "  FROM dzcc_t ",
                   "  LEFT OUTER JOIN dzebl_t ON dzcc003 = dzebl001 AND dzebl002 ='",g_lang,"'",
                   " WHERE dzcc001 = ? ",
                   "   AND dzcc009 = ? ",
                   " ORDER BY dzcc002  "

      PREPARE adzi210_02_pb FROM ls_sql
      DECLARE b_fill_cs CURSOR FOR adzi210_02_pb

      LET l_ac_tmp = l_ac
      LET l_ac = 1

      OPEN b_fill_cs USING g_dzco_m.dzco001,g_dzcc009
      FOREACH b_fill_cs INTO g_dzco_d[l_ac].dzcc001,g_dzco_d[l_ac].dzcc009,g_dzco_d[l_ac].dzcc002,g_dzco_d[l_ac].dzcc003,g_dzco_d[l_ac].dzcc003_desc,g_dzco_d[l_ac].dzcc008
         IF SQLCA.sqlcode THEN
            INITIALIZE g_errparam TO NULL
            LET g_errparam.extend = "FOREACH:"
            LET g_errparam.code   = SQLCA.sqlcode
            LET g_errparam.popup  = TRUE
            CALL cl_err()
            EXIT FOREACH
         END IF

         #檢查欄位是否存在模糊查詢資料
         IF adzi210_02_dzco_t_chk(g_dzco_d[l_ac].dzcc001,g_dzco_d[l_ac].dzcc002,g_dzco_d[l_ac].dzcc003) THEN
            LET g_dzco_d[l_ac].check_1 = "Y"
            LET g_dzco_d[l_ac].check_2 = "Y"
         ELSE
            LET g_dzco_d[l_ac].check_1 = "N"
            LET g_dzco_d[l_ac].check_2 = "N"
         END IF

         #取得異動資訊
         CALL adzi210_02_get_info_data(g_dzco_d[l_ac].dzcc001,g_dzco_d[l_ac].dzcc002,g_dzco_d[l_ac].dzcc003,g_dzco_d[l_ac].dzcc009) RETURNING g_dzco1_info_d[l_ac].*

         CALL adzi210_02_detail_show()

         LET l_ac = l_ac + 1
         IF l_ac > g_max_rec THEN
            INITIALIZE g_errparam TO NULL
            LET g_errparam.extend =  ''
            LET g_errparam.code   =  9035
            LET g_errparam.popup  = TRUE
            CALL cl_err()
            EXIT FOREACH
         END IF
      END FOREACH
      CALL g_dzco_d.deleteElement(l_ac)
      CALL g_dzco1_info_d.deleteElement(l_ac)

      LET g_detail_cnt = l_ac - 1
      LET l_ac = l_ac_tmp

   CATCH
      LET gs_sqlerrmessage = SQLERRMESSAGE
      LET ls_msg = cl_getmsg(SQLCA.SQLCODE,g_lang)," :",gs_sqlerrmessage
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "adz-00023"
      LET g_errparam.popup = TRUE
      LET g_errparam.replace[1] = ls_msg
      CALL cl_err()
   END TRY

END FUNCTION

#+ 顯示相關資料
PRIVATE FUNCTION adzi210_02_detail_show()
   #show段define

   #detail_show段之前

   #帶出預設欄位之值

   #讀入ref值

   #detail_show段之後

END FUNCTION

#+ 取得開窗名稱
PUBLIC FUNCTION adzi210_02_get_qry_name(p_dzca001)
   DEFINE p_dzca001  LIKE dzca_t.dzca001
   DEFINE l_dzcal002 LIKE dzcal_t.dzcal002
   DEFINE l_dzcal003 LIKE dzcal_t.dzcal003

   TRY
     LET ls_sql =  "SELECT dzcal003 FROM dzcal_t WHERE dzcal001 = ? AND dzcal002=?"
     LET l_dzcal002 = g_lang
     PREPARE get_dzcal003_pre FROM ls_sql
     EXECUTE get_dzcal003_pre USING p_dzca001,l_dzcal002 INTO l_dzcal003
     FREE get_dzcal003_pre

     RETURN l_dzcal003

   CATCH
      LET gs_sqlerrmessage = SQLERRMESSAGE
      LET ls_msg = cl_getmsg(SQLCA.SQLCODE,g_lang)," :",gs_sqlerrmessage
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "adz-00023"
      LET g_errparam.popup = TRUE
      LET g_errparam.replace[1] = ls_msg
      CALL cl_err()
      RETURN NULL
   END TRY

END FUNCTION

#+ 顯示正確的單身資料筆數
PRIVATE FUNCTION adzi210_02_idx_chk()

   LET g_curr_diag = ui.DIALOG.getCurrent()

   #判定目前選擇的頁面
   IF g_current_page = 1 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail1")
      #確保當下指標的位置未超過上限
      IF g_detail_idx > g_dzco_d.getLength() THEN
         LET g_detail_idx = g_dzco_d.getLength()
      END IF
      #確保資料位置不小於1
      IF g_detail_idx = 0 AND g_dzco_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      #將位置顯示到正確筆數上
      CALL g_curr_diag.setCurrentRow("s_detail1",g_detail_idx)
   END IF

   #同第一個page的做法進行其他頁面的處理
   IF g_current_page = 2 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail2")
      #確保當下指標的位置未超過上限
      IF g_detail_idx > g_dzco1_info_d.getLength() THEN
         LET g_detail_idx = g_dzco1_info_d.getLength()
      END IF
      #確保資料位置不小於1
      IF g_detail_idx = 0 AND g_dzco1_info_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      #將位置顯示到正確筆數上
      CALL g_curr_diag.setCurrentRow("s_detail2",g_detail_idx)
   END IF

END FUNCTION

#+ 檢查欄位是否存在模糊查詢資料
PRIVATE FUNCTION adzi210_02_dzco_t_chk(p_dzcc001,p_dzcc002,p_dzcc003)
   DEFINE p_dzcc001    LIKE dzcc_t.dzcc001
   DEFINE p_dzcc002    LIKE dzcc_t.dzcc002
   DEFINE p_dzcc003    LIKE dzcc_t.dzcc003
   DEFINE ls_sql       STRING
   DEFINE li_cnt       INTEGER
   DEFINE lb_result    BOOLEAN

   LET lb_result = FALSE

   LET ls_sql = "SELECT COUNT(1)         ",
                "  FROM dzco_t           ",
                " WHERE dzco001=?        ",
                "   AND dzco002=?        ",
                "   AND dzco003=?        ",
                "   AND dzco004=?        "
   PREPARE dzco_cnt_prep FROM ls_sql
   EXECUTE dzco_cnt_prep USING p_dzcc001,g_dzco002,p_dzcc002,p_dzcc003 INTO li_cnt
   FREE dzco_cnt_prep
   IF SQLCA.SQLCODE THEN
      DISPLAY "Get dzco_t count fail!"
      RETURN lb_result
   ELSE
      IF li_cnt > 0 THEN
         LET lb_result = TRUE
      END IF
   END IF

   RETURN lb_result
END FUNCTION

#+ 取得異動資訊
PRIVATE FUNCTION adzi210_02_get_info_data(p_dzcc001,p_dzcc002,p_dzcc003,p_dzcc009)
   DEFINE p_dzcc001    LIKE dzcc_t.dzcc001
   DEFINE p_dzcc002    LIKE dzcc_t.dzcc002
   DEFINE p_dzcc003    LIKE dzcc_t.dzcc003
   DEFINE p_dzcc009    LIKE dzcc_t.dzcc009
   DEFINE ls_sql       STRING
   DEFINE li_cnt       INTEGER
   DEFINE l_dzco002    LIKE dzco_t.dzco002
   DEFINE l_dzco_info  type_g_dzco1_info_d

   INITIALIZE l_dzco_info TO NULL
   
   LET ls_sql = "SELECT DISTINCT dzcc003,dzebl003,dzcomodid,dzcomoddt,dzcoownid,                      ",
                "                dzcoowndp,dzcocrtid,dzcocrtdp,dzcocrtdt,                             ",
                "                t2.ooag011,t3.ooag011,t4.ooag011,t5.ooefl003,t6.ooefl003             ",
                "  FROM dzcc_t ",
                "  LEFT OUTER JOIN dzebl_t ON dzcc003 = dzebl001 AND dzebl002 ='",g_lang,"'",
                "  LEFT OUTER JOIN dzco_t  ON dzco001 = dzcc001 AND dzco003 = dzcc002 AND dzco002 = '",g_dzco002,"' ",
                "  LEFT JOIN ooag_t t2 ON t2.ooagent="||g_enterprise||" AND t2.ooag001=dzcomodid  ",
                "  LEFT JOIN ooag_t t3 ON t3.ooagent="||g_enterprise||" AND t3.ooag001=dzcoownid  ",
                "  LEFT JOIN ooag_t t4 ON t4.ooagent="||g_enterprise||" AND t4.ooag001=dzcocrtid  ",
                "  LEFT JOIN ooefl_t t5 ON t5.ooeflent="||g_enterprise||" AND t5.ooefl001=dzcoowndp AND t5.ooefl002='"||g_dlang||"' ",
                "  LEFT JOIN ooefl_t t6 ON t6.ooeflent="||g_enterprise||" AND t6.ooefl001=dzcocrtdp AND t6.ooefl002='"||g_dlang||"' ",
                " WHERE dzcc001 = ? ",
                "   AND dzcc009 = ? ",
                "   AND dzcc002 = ? "
   PREPARE dzco_info_prep FROM ls_sql
   EXECUTE dzco_info_prep USING p_dzcc001,p_dzcc009,p_dzcc002
                           INTO l_dzco_info.dzcc003,l_dzco_info.dzeb003,l_dzco_info.dzcomodid,l_dzco_info.dzcomoddt,l_dzco_info.dzcoownid,
                                l_dzco_info.dzcoowndp,l_dzco_info.dzcocrtid,l_dzco_info.dzcocrtdp,l_dzco_info.dzcocrtdt,
                                l_dzco_info.dzcomodid_desc,l_dzco_info.dzcoownid_desc,l_dzco_info.dzcoowndp_desc,l_dzco_info.dzcocrtid_desc,l_dzco_info.dzcocrtdp_desc
   FREE dzco_info_prep
   IF SQLCA.SQLCODE THEN
      DISPLAY "Get dzco_t info fail!"
   END IF
   
   RETURN l_dzco_info.*
END FUNCTION

#+ 取得開窗模糊查詢設定客製標示
PRIVATE FUNCTION adzi210_02_get_dzco002()
   DEFINE ls_sql        STRING
   DEFINE li_cnt        INTEGER
   DEFINE lc_dzco002    LIKE dzco_t.dzco002
   
   LET lc_dzco002 = 's'
   LET ls_sql = "SELECT COUNT(1)   ",
                "  FROM dzco_t     ",
                " WHERE dzco001=?  ",
                "   AND dzco002='c'"
   PREPARE dzco_cnt_prep3 FROM ls_sql
   EXECUTE dzco_cnt_prep3 USING g_dzco_m.dzco001 INTO li_cnt
   FREE dzco_cnt_prep3
   IF SQLCA.SQLCODE THEN
      DISPLAY "Get dzco_t count fail!"
      RETURN lc_dzco002
   ELSE
      IF li_cnt > 0 THEN
         LET lc_dzco002 = 'c'
      ELSE
         LET lc_dzco002 = 's'
      END IF
   END IF
   
   RETURN lc_dzco002
END FUNCTION

#+ 新增、修改模糊查詢設定資料
PRIVATE FUNCTION adzi210_02_set_data()
   DEFINE li_cnt     INTEGER
   DEFINE li_cnt2    INTEGER
   DEFINE li_i       INTEGER
   DEFINE l_dzco_info   RECORD
      dzcoownid      LIKE dzco_t.dzcoownid,    #資料所有者
      dzcoowndp      LIKE dzco_t.dzcoowndp,    #資料所屬部門
      dzcocrtid      LIKE dzco_t.dzcocrtid,    #資料建立者
      dzcocrtdp      LIKE dzco_t.dzcocrtdp,    #資料建立部門
      dzcocrtdt      LIKE dzco_t.dzcocrtdt,    #資料創建日
      dzcomodid      LIKE dzco_t.dzcomodid,    #資料修改者
      dzcomoddt      LIKE dzco_t.dzcomoddt     #最近修改日
   END RECORD
   DEFINE l_dgenv    LIKE type_t.chr1
   
   LET l_dzco_info.dzcoownid = g_user 
   LET l_dzco_info.dzcoowndp = g_dept 
   LET l_dzco_info.dzcocrtid = g_user
   LET l_dzco_info.dzcocrtdp = g_dept
   LET l_dzco_info.dzcocrtdt = cl_get_current()
   LET l_dzco_info.dzcomodid = g_user
   LET l_dzco_info.dzcomoddt = cl_get_current()
   
   LET l_dgenv = g_dgenv
   
   FOR li_i = 1 TO g_dzco_d.getLength()
      IF g_dzco_d[li_i].check_1 <> g_dzco_d[li_i].check_2 THEN
         SELECT COUNT(1) INTO li_cnt
           FROM dzco_t
          WHERE dzco001 = g_dzco_d[li_i].dzcc001
            AND dzco002 = l_dgenv
            AND dzco003 = g_dzco_d[li_i].dzcc002
         IF g_dzco_d[li_i].check_1 = "Y" THEN
            #有勾選
            IF li_cnt = 0 THEN
               #新增模糊查詢設定
               INSERT INTO dzco_t (dzco001,dzco002,dzco003,dzco004,dzco005,dzcoownid,dzcoowndp,dzcocrtid,dzcocrtdp,dzcocrtdt,dzcomodid,dzcomoddt)
               VALUES (g_dzco_d[li_i].dzcc001,l_dgenv,g_dzco_d[li_i].dzcc002,g_dzco_d[li_i].dzcc003,g_dzco_d[li_i].dzcc008,
                       l_dzco_info.dzcoownid,l_dzco_info.dzcoowndp,l_dzco_info.dzcocrtid,l_dzco_info.dzcocrtdp,l_dzco_info.dzcocrtdt,l_dzco_info.dzcomodid,l_dzco_info.dzcomoddt) 
               IF SQLCA.sqlcode THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = "lib-00100"
                  LET g_errparam.popup = TRUE
                  LET g_errparam.replace[1] = g_dzco_m.dzco001
                  LET g_errparam.replace[2] ="dzco_t"
                  LET g_errparam.extend = ""
                  LET g_errparam. sqlerr = SQLCA.SQLERRD[2]
                  CALL cl_err()
                  RETURN FALSE
               END IF
            ELSE
               #修改模糊查詢設定
               UPDATE dzco_t SET (dzco004,dzco005,dzcomodid,dzcomoddt) =
                                (g_dzco_d[li_i].dzcc003,g_dzco_d[li_i].dzcc008,l_dzco_info.dzcomodid,l_dzco_info.dzcomoddt)
               WHERE dzco001 = g_dzco_d[li_i].dzcc001
                 AND dzco002 = l_dgenv
                 AND dzco003 = g_dzco_d[li_i].dzcc002
               IF SQLCA.sqlcode THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = "lib-00101"
                  LET g_errparam.popup = TRUE
                  LET g_errparam.replace[1] = g_dzco_m.dzco001
                  LET g_errparam.replace[2] ="dzco_t"
                  LET g_errparam.extend = ""
                  LET g_errparam. sqlerr = SQLCA.SQLERRD[2]
                  CALL cl_err()
                  RETURN FALSE
               END IF
            END IF
         ELSE
            #無勾選
            IF li_cnt = 0 THEN
               #do nothing
            ELSE
               #刪除模糊查詢設定
               DELETE FROM dzco_t 
                WHERE dzco001 = g_dzco_d[li_i].dzcc001
                  AND dzco002 = l_dgenv
                  AND dzco003 = g_dzco_d[li_i].dzcc002
               IF SQLCA.sqlcode THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = "lib-00102"
                  LET g_errparam.popup = TRUE
                  LET g_errparam.replace[1] = g_dzco_m.dzco001
                  LET g_errparam.replace[2] ="dzco_t"
                  LET g_errparam.extend = ""
                  LET g_errparam. sqlerr = SQLCA.SQLERRD[2]
                  CALL cl_err()
                  RETURN FALSE
               END IF
            END IF
         END IF
      END IF
   END FOR
   
   RETURN TRUE
END FUNCTION

#+ 複製dzco_t資料,標準->客製
PRIVATE FUNCTION adzi210_02_copy_dzco_t_data_std_to_cust(p_dzco001)
   DEFINE p_dzco001       LIKE dzco_t.dzco001
   DEFINE l_new_cust_flag LIKE dzco_t.dzco002
   DEFINE li_cnt          INTEGER
   DEFINE ls_sql          STRING
   DEFINE l_dzco_t        type_g_dzco_data
   
   LET l_new_cust_flag = "c"
   
   SELECT COUNT(1) INTO li_cnt
     FROM dzco_t
    WHERE dzco001=p_dzco001
      AND dzco002=l_new_cust_flag
   
   IF li_cnt > 0 THEN
      #存在客製資料則不複製
      RETURN
   END IF
   
   LET ls_sql = "SELECT dzco001,dzco002,dzco003,dzco004,dzco005,           ",
                "       dzcoownid,dzcoowndp,dzcocrtid,dzcocrtdp,dzcocrtdt, ",
                "       dzcomodid,dzcomoddt                                ",
                "  FROM dzco_t                                             ",
                " WHERE dzco001 = '",p_dzco001,"'",
                "   AND dzco002 = 's'"
 
   DECLARE adzi210_02_cp_dzco_t CURSOR FROM ls_sql
   FOREACH adzi210_02_cp_dzco_t INTO l_dzco_t.dzco001,l_dzco_t.dzco002,l_dzco_t.dzco003,l_dzco_t.dzco004,l_dzco_t.dzco005,
                                     l_dzco_t.dzcoownid,l_dzco_t.dzcoowndp,l_dzco_t.dzcocrtid,l_dzco_t.dzcocrtdp,l_dzco_t.dzcocrtdt,
                                     l_dzco_t.dzcomodid,l_dzco_t.dzcomoddt
                                     
      LET l_dzco_t.dzco002 = l_new_cust_flag
      
      INSERT INTO dzco_t (dzco001,dzco002,dzco003,dzco004,dzco005,
                          dzcoownid,dzcoowndp,dzcocrtid,dzcocrtdp,dzcocrtdt,
                          dzcomodid,dzcomoddt)
      VALUES (l_dzco_t.dzco001,l_dzco_t.dzco002,l_dzco_t.dzco003,l_dzco_t.dzco004,l_dzco_t.dzco005,
              l_dzco_t.dzcoownid,l_dzco_t.dzcoowndp,l_dzco_t.dzcocrtid,l_dzco_t.dzcocrtdp,l_dzco_t.dzcocrtdt,
              l_dzco_t.dzcomodid,l_dzco_t.dzcomoddt)
      IF SQLCA.sqlcode THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = "lib-00100"
         LET g_errparam.popup = TRUE
         LET g_errparam.replace[1] = g_dzco_m.dzco001
         LET g_errparam.replace[2] ="dzco_t"
         LET g_errparam.extend = ""
         LET g_errparam. sqlerr = SQLCA.SQLERRD[2]
         CALL cl_err()
         RETURN
      END IF
   END FOREACH
   
END FUNCTION


