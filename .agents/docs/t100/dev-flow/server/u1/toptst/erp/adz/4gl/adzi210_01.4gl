#+ Version..: T100-ERP-1.00.00 Build-0140 at 2017/10/1l_cnt  
#+ Filename......: adzi210_01.4gl
#+ Buildtype..: 
#+ Memo.......: 開窗帶出資料設定 
# Modify.........: 20180725 180720-00033 by 02785 創建程式


IMPORT os
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"
 
#單頭 type 宣告
PRIVATE TYPE type_g_dzcf_m RECORD
   dzcf001        LIKE dzcf_t.dzcf001,
   dzcf001_desc   STRING
   END RECORD
 
#單身 type 宣告
PRIVATE TYPE type_g_dzcf_d RECORD
   dzcf001        LIKE dzcf_t.dzcf001, 
   dzcf002        LIKE dzcf_t.dzcf002, 
   dzcf003        LIKE dzcf_t.dzcf003, 
   dzcf004        LIKE dzcf_t.dzcf004, 
   dzcf005        LIKE dzcf_t.dzcf005, 
   dzcf006        LIKE dzcf_t.dzcf006,
   dzcf007        LIKE dzcf_t.dzcf007, 
   dzcf008        LIKE dzcf_t.dzcf008, 
   dzcf009        LIKE dzcf_t.dzcf009  
   END RECORD

#單身 type 宣告
PRIVATE TYPE type_g_dzcf1_info_d RECORD
   dzcf001        LIKE dzcf_t.dzcf001, 
   dzcf002        LIKE dzcf_t.dzcf002, 
   dzcf003        LIKE dzcf_t.dzcf003, 
   dzcfmodid      LIKE dzcf_t.dzcfmodid,
   dzcfmodid_desc LIKE type_t.chr500,
   dzcfmoddt      DATETIME YEAR TO SECOND, 
   dzcfownid      LIKE dzcf_t.dzcfownid,
   dzcfownid_desc LIKE type_t.chr500,
   dzcfowndp      LIKE dzcf_t.dzcfowndp,
   dzcfowndp_desc LIKE type_t.chr500,
   dzcfcrtid      LIKE dzcf_t.dzcfcrtid,
   dzcfcrtid_desc LIKE type_t.chr500,
   dzcfcrtdp      LIKE dzcf_t.dzcfcrtdp,
   dzcfcrtdp_desc LIKE type_t.chr500,
   dzcfcrtdt      DATETIME YEAR TO SECOND 
   END RECORD

#dzcf完整type 宣告 
PRIVATE TYPE type_g_dzcf_data      RECORD
   dzcf001        LIKE dzcf_t.dzcf001, 
   dzcf002        LIKE dzcf_t.dzcf002, 
   dzcf003        LIKE dzcf_t.dzcf003, 
   dzcf004        LIKE dzcf_t.dzcf004, 
   dzcf005        LIKE dzcf_t.dzcf005, 
   dzcf006        LIKE dzcf_t.dzcf006, 
   dzcf007        LIKE dzcf_t.dzcf007, 
   dzcf008        LIKE dzcf_t.dzcf008, 
   dzcf009        LIKE dzcf_t.dzcf009, 
   dzcfownid      LIKE dzcf_t.dzcfownid,
   dzcfowndp      LIKE dzcf_t.dzcfowndp,
   dzcfcrtid      LIKE dzcf_t.dzcfcrtid,
   dzcfcrtdp      LIKE dzcf_t.dzcfcrtdp,
   dzcfcrtdt      LIKE dzcf_t.dzcfcrtdt,
   dzcfmodid      LIKE dzcf_t.dzcfmodid,
   dzcfmoddt      LIKE dzcf_t.dzcfmoddt
   END RECORD
 
DEFINE g_dzcf_m            type_g_dzcf_m
DEFINE g_dzcf_d            DYNAMIC ARRAY OF type_g_dzcf_d
DEFINE g_dzcf_d_t          type_g_dzcf_d
DEFINE g_dzcf1_info_d      DYNAMIC ARRAY OF type_g_dzcf1_info_d
DEFINE g_dzcf1_info_d_t    type_g_dzcf1_info_d
 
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
PUBLIC FUNCTION adzi210_01(p_dzcf001)
   DEFINE p_dzcf001 LIKE dzcf_t.dzcf001
 
   LET g_dzcf_m.dzcf001 = p_dzcf001 
   CALL adzi210_01_get_qry_name(p_dzcf001) RETURNING g_dzcf_m.dzcf001_desc 

  ##定義在其他link的程式則無效
  #WHENEVER ERROR CALL cl_err_msg_log
   
   #畫面開啟 (identifier)
   OPEN WINDOW w_adzi210_01 WITH FORM cl_ap_formpath("adz","adzi210_01")
      ATTRIBUTE(STYLE="openwin")
 
   CALL adzi210_01_ui_init()
 
   #程式初始化
   CALL adzi210_01_init()
 
   #進入編輯
   CALL adzi210_01_ui_dialog() 
 
   #畫面關閉
   CLOSE WINDOW w_adzi210_01
 
   #作業離開前

END FUNCTION

 
PRIVATE FUNCTION adzi210_01_ui_init()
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
   LET ls_4st_path = os.Path.join(os.Path.join(ls_cfg_path, "4st"),"adzi210_01.4st")
   CALL ui.Interface.loadStyles(ls_4st_path)

   #toolbar
   LET ls_path = os.Path.join(os.Path.join(FGL_GETENV("ERP"),"cfg"),"4tb")
   LET ls_path = os.Path.join(ls_path,"toolbar_lng.4tb")
   CALL lfrm_curr.loadToolBar(ls_path)


END FUNCTION   
 

#+ 畫面資料初始化
PRIVATE FUNCTION adzi210_01_init()

   LET g_dgenv = FGL_GETENV("DGENV")
   LET g_dgenv = IIF(g_dgenv.trim() IS NULL,"s",g_dgenv)
   
   LET l_ac = 0
   LET g_detail_idx = 0

   CALL cl_set_combo_scc('dzcf_t.dzcf002','98')     #使用標示
   CALL cl_set_combo_scc('dzcf002_s_detail2','98')  #使用標示
   CALL cl_set_combo_scc('dzcf_t.dzcf003','324')    #是否帶出
   CALL cl_set_combo_scc('dzcf003_s_detail2','324') #是否帶出

END FUNCTION
 
 
#+ 選單功能實際執行處
PRIVATE FUNCTION adzi210_01_ui_dialog() 

   #進行資料讀取                                                                                               
   CALL adzi210_01_query()

   #進入修改模式
   CALL adzi210_01_modify()

END FUNCTION 
 
#+ 資料查詢QBE功能準備
PRIVATE FUNCTION adzi210_01_query()
   LET INT_FLAG = 0
   CLEAR FORM
   CALL g_dzcf_d.clear()
   CALL g_dzcf1_info_d.clear()
   CALL adzi210_01_show()     # 重新顯示
    
END FUNCTION
 
 
#+ 資料修改
PRIVATE FUNCTION adzi210_01_modify()
   DEFINE l_ac_t          LIKE type_t.num5   #未取消的ARRAY CNT 
   DEFINE l_cnt           LIKE type_t.num5   #檢查重複用  
   DEFINE l_lock_sw       LIKE type_t.chr1   #單身鎖住否  
   DEFINE li_cnt          LIKE type_t.num5
   DEFINE l_i             LIKE type_t.num5
   DEFINE l_zh_lang       LIKE type_t.chr10
   DEFINE g_dzcf_d_add       type_g_dzcf_d
   DEFINE l_ac_old        LIKE type_t.num5
   DEFINE ls_trans        LIKE type_t.num5
   DEFINE l_cmd           LIKE type_t.chr1
   DEFINE l_insert        BOOLEAN
   DEFINE lc_dzcf001      LIKE dzcf_t.dzcf001
   DEFINE lc_dzcf002      LIKE dzcf_t.dzcf002

  #TRY 
      WHENEVER ERROR CONTINUE

      BEGIN WORK
      LET INT_FLAG = FALSE  
      LET l_insert = FALSE
      
      LET g_forupd_sql = 
          "select dzcf001,dzcf002,dzcf003,dzcf004,dzcf005,dzcf006,dzcf007,dzcf008,dzcf009,",  
           "      dzcfownid,dzcfowndp,dzcfcrtid,dzcfcrtdp,dzcfcrtdt,dzcfmodid,dzcfmoddt",
           " from dzcf_t where dzcf001= ? and dzcf002=? for update" 
      LET g_forupd_sql = cl_sql_forupd(g_forupd_sql)
      DECLARE adzi210_01_bcl CURSOR FROM g_forupd_sql      # LOCK CURSOR

      DISPLAY g_dzcf_m.dzcf001,g_dzcf_m.dzcf001_desc TO s_q_id,s_q_name
      DIALOG ATTRIBUTE(UNBUFFERED)

         INPUT ARRAY g_dzcf_d FROM s_detail1.*
            ATTRIBUTE(COUNT = g_detail_cnt,MAXCOUNT = g_max_rec,WITHOUT DEFAULTS, 
                      INSERT ROW = 1, DELETE ROW = 1, APPEND ROW = 1)
      
            BEFORE INPUT
               INITIALIZE g_dzcf_d_t TO NULL
               IF g_detail_cnt != 0 THEN
                  CALL fgl_set_arr_curr(l_ac)
               END IF
           
            BEFORE ROW
               LET g_current_page = 1
               CALL adzi210_01_idx_chk()
               LET g_detail_idx = DIALOG.getCurrentRow("s_detail1")
               LET l_ac = g_detail_idx
               LET l_lock_sw = 'N'            #DEFAULT
               IF g_detail_cnt >= l_ac AND NOT cl_null(g_dzcf_d[l_ac].dzcf002) THEN
                  LET g_dzcf_d_t.*       = g_dzcf_d[l_ac].*        #BACKUP
                  LET g_dzcf1_info_d_t.* = g_dzcf1_info_d[l_ac].*  #BACKUP
                  OPEN adzi210_01_bcl USING g_dzcf_m.dzcf001,g_dzcf_d[l_ac].dzcf002
                  IF SQLCA.sqlcode THEN
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "OPEN adzi210_01_bcl:" 
                     LET g_errparam.code   =  STATUS 
                     LET g_errparam.popup  = TRUE 
                     CALL cl_err()
                     LET l_lock_sw='Y'
                  ELSE
                     FETCH adzi210_01_bcl INTO g_dzcf_d[l_ac].*
                     IF SQLCA.sqlcode THEN
                       INITIALIZE g_errparam TO NULL 
                       LET ls_msg = cl_getmsg(SQLCA.sqlcode,g_lang),ASCII(10),g_dzcf_m.dzcf001,":",g_dzcf_d_t.dzcf002 
                       LET g_errparam.code   = "adz-00023"
                       LET g_errparam.replace[1]  = ls_msg
                       LET g_errparam.popup  = TRUE 
                       CALL cl_err()
                       LET l_lock_sw = "Y"
                     END IF
                     CALL cl_show_fld_cont()
                  END IF
               END IF
      
            BEFORE INSERT
               #檢查存在
               LET lc_dzcf001 = g_dzcf_m.dzcf001
               LET lc_dzcf002 = g_dgenv
               LET li_cnt = 0
               SELECT COUNT(1) INTO li_cnt FROM dzcf_t WHERE dzcf001=lc_dzcf001 AND dzcf002=lc_dzcf002
               IF li_cnt > 0 THEN
                  INITIALIZE g_errparam TO NULL 
                  LET ls_msg = cl_getmsg("std-00006",g_lang),ASCII(10),cl_replace_err_msg(cl_getmsg("adz-01419",g_lang),lc_dzcf002)
                  LET g_errparam.code   = "adz-00023" 
                  LET g_errparam.replace[1]  = ls_msg
                  LET g_errparam.popup  = TRUE 
                  CALL cl_err()
                  CANCEL INSERT
               END IF

               LET l_insert = TRUE
               INITIALIZE g_dzcf_d[l_ac].* TO NULL 
               INITIALIZE g_dzcf1_info_d[l_ac].* TO NULL 
      
               #一般欄位給值
               LET g_dzcf_d[l_ac].dzcf002 = g_dgenv #使用標示
           		
               CALL adzi210_01_detail_show()
               CALL cl_show_fld_cont()

            BEFORE FIELD dzcf003 
      
            AFTER FIELD dzcf003 
               #卡控此欄位能否被異動
               IF (NOT cl_null(g_dzcf_d[l_ac].dzcf003)) AND 
                  (NOT cl_null(g_dzcf_d_t.dzcf003))
               THEN
                  IF g_dzcf_d[l_ac].dzcf003 == g_dzcf_d_t.dzcf003 THEN
                     #沒更動
                  ELSE  
                     #有更動
                     CASE g_dgenv
                        WHEN "s"
                           IF g_dzcf_d[l_ac].dzcf002 = "c" THEN
                              #標準環境下不允許異動客製資料。
                              INITIALIZE g_errparam TO NULL
                              LET g_errparam.code = "adz-01202"
                              LET g_errparam.popup = TRUE
                              CALL cl_err()
                              LET g_dzcf_d[l_ac].dzcf003 = g_dzcf_d_t.dzcf003 #還原
                              NEXT FIELD CURRENT
                           END IF
                        WHEN "c"
                           IF g_dzcf_d[l_ac].dzcf002 = "s" THEN
                              #此為標準資料，不可修改或刪除！
                              INITIALIZE g_errparam TO NULL
                              LET g_errparam.code = "azz-00751"
                              LET g_errparam.popup = TRUE
                              CALL cl_err()
                              LET g_dzcf_d[l_ac].dzcf003 = g_dzcf_d_t.dzcf003 #還原
                              NEXT FIELD CURRENT
                           END IF
                     END CASE
                  END IF
               END IF

            AFTER INSERT
               LET l_insert = FALSE
               IF INT_FLAG THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = '' 
                  LET g_errparam.code   = 9001 
                  LET g_errparam.popup  = FALSE 
                  CALL cl_err()
      
                  LET INT_FLAG = 0
                  CANCEL INSERT
               END IF
               
               LET li_cnt = 1 
                SELECT COUNT(1) INTO li_cnt FROM dzcf_t 
                 WHERE dzcf001 = g_dzcf_m.dzcf001
                   AND dzcf002 = g_dzcf_d[l_ac].dzcf002
      
               #資料未重複, 插入新增資料
               IF li_cnt = 0 THEN 
                  #公用欄位新增給值  
                  LET g_dzcf1_info_d[l_ac].dzcfownid = g_user
                  LET g_dzcf1_info_d[l_ac].dzcfowndp = g_dept
                  LET g_dzcf1_info_d[l_ac].dzcfcrtid = g_user
                  LET g_dzcf1_info_d[l_ac].dzcfcrtdp = g_dept 
                  LET g_dzcf1_info_d[l_ac].dzcfcrtdt = cl_get_current()
                  LET g_dzcf1_info_d[l_ac].dzcfmodid = g_user
                  LET g_dzcf1_info_d[l_ac].dzcfmoddt = cl_get_current()

                  INSERT INTO dzcf_t(dzcf001,dzcf002,dzcf003,dzcf004,dzcf005,dzcf006,dzcf007,dzcf008,dzcf009,
                                     dzcfownid,dzcfowndp,dzcfcrtid,dzcfcrtdp,dzcfcrtdt,dzcfmodid,dzcfmoddt) 
                        VALUES(g_dzcf_m.dzcf001,g_dzcf_d[l_ac].dzcf002,g_dzcf_d[l_ac].dzcf003,g_dzcf_d[l_ac].dzcf004,g_dzcf_d[l_ac].dzcf005,g_dzcf_d[l_ac].dzcf006,g_dzcf_d[l_ac].dzcf007,g_dzcf_d[l_ac].dzcf008,g_dzcf_d[l_ac].dzcf009,
                               g_dzcf1_info_d[l_ac].dzcfownid,g_dzcf1_info_d[l_ac].dzcfowndp,g_dzcf1_info_d[l_ac].dzcfcrtid,g_dzcf1_info_d[l_ac].dzcfcrtdp,g_dzcf1_info_d[l_ac].dzcfcrtdt,g_dzcf1_info_d[l_ac].dzcfmodid,g_dzcf1_info_d[l_ac].dzcfmoddt)
               ELSE    
                  INITIALIZE g_errparam TO NULL 
                  LET ls_msg = cl_getmsg("std-00006",g_lang),ASCII(10),cl_replace_err_msg(cl_getmsg("adz-01419",g_lang),g_dzcf_d[l_ac].dzcf002)
                  LET g_errparam.code   = "adz-00023" 
                  LET g_errparam.replace[1]   = ls_msg
                  LET g_errparam.popup  = TRUE 
                  CALL cl_err()
      
                  INITIALIZE g_dzcf_d[l_ac].* TO NULL
                  INITIALIZE g_dzcf1_info_d[l_ac].* TO NULL
                  CANCEL INSERT
               END IF
      
               IF SQLCA.SQLcode  THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = "lib-00102"
                  LET g_errparam.popup = TRUE
                  LET g_errparam.replace[1] = ""
                  LET g_errparam.replace[2] = "dzcf_t"
                  LET g_errparam.extend = SQLCA.sqlcode
                  LET g_errparam.sqlerr = SQLCA.SQLERRD[2]
                  CALL cl_err()
                  CANCEL INSERT
               ELSE
                   MESSAGE "INSERT OK"
                   LET g_detail_cnt = g_detail_cnt +1
               END IF
                  
            BEFORE DELETE                        #是否取消單身
               IF NOT cl_null(g_dzcf_d_t.dzcf003) THEN
                  #卡控此欄位能否被異動
                  IF (NOT cl_null(g_dzcf_d[l_ac].dzcf003)) AND 
                     (NOT cl_null(g_dzcf_d_t.dzcf003))
                  THEN
                     CASE g_dgenv
                        WHEN "s"
                           IF g_dzcf_d[l_ac].dzcf002 = "c" THEN
                              #標準環境下不允許異動客製資料。
                              INITIALIZE g_errparam TO NULL
                              LET g_errparam.code = "adz-01202"
                              LET g_errparam.popup = TRUE
                              CALL cl_err()
                              CANCEL DELETE
                           END IF
                        WHEN "c"
                           IF g_dzcf_d[l_ac].dzcf002 = "s" THEN
                              #此為標準資料，不可修改或刪除！
                              INITIALIZE g_errparam TO NULL
                              LET g_errparam.code = "azz-00751"
                              LET g_errparam.popup = TRUE
                              CALL cl_err()
                              CANCEL DELETE
                           END IF
                     END CASE
                  END IF

                  IF NOT cl_ask_del_detail() THEN
                     CANCEL DELETE
                  END IF
                  IF l_lock_sw = "Y" THEN
                     INITIALIZE g_errparam TO NULL 
                     LET ls_msg = cl_getmsg("-263",g_lang),ASCII(10),g_dzcf_m.dzcf001
                     LET g_errparam.code   = "adz-00023"
                     LET g_errparam.replace[1]  = ls_msg
                     LET g_errparam.popup  = TRUE 
                     CALL cl_err()
      
                     CANCEL DELETE
                  END IF
                  IF adzi210_01_before_delete() THEN 
                  ELSE
                     CANCEL DELETE   
                  END IF 
                  CLOSE adzi210_01_bcl
                  LET g_detail_cnt = g_detail_cnt-1
               END IF 
      
            ON ROW CHANGE
               IF INT_FLAG THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = '' 
                  LET g_errparam.code   = 9001 
                  LET g_errparam.popup  = FALSE 
                  CALL cl_err()
      
                  LET INT_FLAG = 0
                  LET g_dzcf_d[l_ac].* =g_dzcf_d_t.*
                  LET g_dzcf1_info_d[l_ac].* =g_dzcf1_info_d_t.*
                  CLOSE adzi210_01_bcl
                  EXIT DIALOG 
               END IF
                
               IF l_lock_sw = 'Y' THEN
                  INITIALIZE g_errparam TO NULL 
                  LET ls_msg = cl_getmsg("-263",g_lang),ASCII(10),g_dzcf_m.dzcf001
                  LET g_errparam.code   = "adz-00023"
                  LET g_errparam.replace[1]  = ls_msg
                  LET g_errparam.popup  = TRUE 
                  CALL cl_err()
      
                  LET g_dzcf_d[l_ac].* = g_dzcf_d_t.*
                  LET g_dzcf1_info_d[l_ac].* = g_dzcf1_info_d_t.*
               ELSE
                  LET g_dzcf1_info_d[l_ac].dzcfmodid = g_user
                  LET g_dzcf1_info_d[l_ac].dzcfmoddt = cl_get_current()
                  UPDATE dzcf_t
                     SET (dzcf003,dzcf004,dzcf005,dzcf006,dzcf007,dzcf008,dzcf009,dzcfmodid,dzcfmoddt) = 
                         (g_dzcf_d[l_ac].dzcf003,g_dzcf_d[l_ac].dzcf004,g_dzcf_d[l_ac].dzcf005,g_dzcf_d[l_ac].dzcf006,g_dzcf_d[l_ac].dzcf007,g_dzcf_d[l_ac].dzcf008,g_dzcf_d[l_ac].dzcf009,
                          g_dzcf1_info_d[l_ac].dzcfmodid,g_dzcf1_info_d[l_ac].dzcfmoddt)
                   WHERE dzcf001 = g_dzcf_m.dzcf001 
                     AND dzcf002 = g_dzcf_d_t.dzcf002
                  IF SQLCA.sqlcode THEN
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code = "lib-00102"
                     LET g_errparam.popup = TRUE
                     LET g_errparam.replace[1] = g_dzcf_d[l_ac].dzcf002
                     LET g_errparam.replace[2] = "dzcf_t"
                     LET g_errparam.extend = SQLCA.sqlcode
                     LET g_errparam.sqlerr = SQLCA.SQLERRD[2]
                     CALL cl_err()
                     LET g_dzcf_d[l_ac].* = g_dzcf_d_t.*
                     LET g_dzcf1_info_d[l_ac].* = g_dzcf1_info_d_t.*
                  END IF
               END IF
         END INPUT
         
         DISPLAY ARRAY g_dzcf1_info_d TO s_detail2.* ATTRIBUTES(COUNT=g_detail_cnt)  
            BEFORE DISPLAY 
               CALL FGL_SET_ARR_CURR(g_detail_idx)      
         
            BEFORE ROW
               LET g_detail_idx = DIALOG.getCurrentRow("s_detail2")
               LET l_ac = g_detail_idx
               LET g_curr_diag = ui.DIALOG.getCurrent()
               LET g_current_page = 2
               CALL adzi210_01_idx_chk()
            
         END DISPLAY

         ON ACTION accept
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

  #CATCH
  #   LET gs_sqlerrmessage = SQLERRMESSAGE
  #   LET ls_msg = cl_getmsg(SQLCA.SQLCODE,g_lang)," :",gs_sqlerrmessage
  #   INITIALIZE g_errparam TO NULL
  #   LET g_errparam.code =  "adz-00023"
  #   LET g_errparam.popup = TRUE
  #   LET g_errparam.replace[1] = ls_msg
  #   CALL cl_err()
  #   ROLLBACK WORK
  #END TRY 
 
END FUNCTION   
 
#+ 單頭資料重新顯示及單身資料重抓
PRIVATE FUNCTION adzi210_01_show() 
   DISPLAY g_dzcf_m.dzcf001,g_dzcf_m.dzcf001_desc TO s_q_id,s_q_name

   CALL adzi210_01_b_fill()              #單身
    
END FUNCTION
 
 
#+ 單身陣列填充
PRIVATE FUNCTION adzi210_01_b_fill()
   DEFINE l_ac_tmp    LIKE type_t.num5
 
   CALL g_dzcf_d.clear()
   CALL g_dzcf1_info_d.clear()
   
   TRY
      LET ls_sql= "select dzcf001,dzcf002,dzcf003,dzcf004,dzcf005,dzcf006,dzcf007,dzcf008,dzcf009,",
                  "       dzcf001 as dzcf001_1 ,dzcf002 as dzcf002_1 ,dzcf003 as dzcf003_1,",
                  "       dzcfmodid,dzcfmoddt,dzcfownid,dzcfowndp,dzcfcrtid,dzcfcrtdp,dzcfcrtdt,",
                  "       t2.ooag011,t3.ooag011,t4.ooag011,t5.ooefl003,t6.ooefl003",
                  "  from dzcf_t ",
                  " left join ooag_t t2 on t2.ooagent="||g_enterprise||" and t2.ooag001=dzcfmodid  ",
                  " left join ooag_t t3 on t3.ooagent="||g_enterprise||" and t3.ooag001=dzcfownid  ",
                  " left join ooag_t t4 on t4.ooagent="||g_enterprise||" and t4.ooag001=dzcfcrtid  ",
                  " left join ooefl_t t5 on t5.ooeflent="||g_enterprise||" and t5.ooefl001=dzcfowndp and t5.ooefl002='"||g_dlang||"' ",
                  " left join ooefl_t t6 on t6.ooeflent="||g_enterprise||" and t6.ooefl001=dzcfcrtdp and t6.ooefl002='"||g_dlang||"' ",
                  " where dzcf001= ?",
                  " order by dzcf002 desc"
      PREPARE adzi210_01_pb FROM ls_sql      #預備一下
      DECLARE b_fill_cs CURSOR FOR adzi210_01_pb
          
      LET l_ac_tmp = l_ac
      LET l_ac = 1
      
      OPEN b_fill_cs USING g_dzcf_m.dzcf001  
      FOREACH b_fill_cs INTO g_dzcf_d[l_ac].dzcf001,g_dzcf_d[l_ac].dzcf002,g_dzcf_d[l_ac].dzcf003,g_dzcf_d[l_ac].dzcf004,g_dzcf_d[l_ac].dzcf005,g_dzcf_d[l_ac].dzcf006,g_dzcf_d[l_ac].dzcf007,g_dzcf_d[l_ac].dzcf008,g_dzcf_d[l_ac].dzcf009,
                             g_dzcf1_info_d[l_ac].dzcf001,g_dzcf1_info_d[l_ac].dzcf002,g_dzcf1_info_d[l_ac].dzcf003,
                             g_dzcf1_info_d[l_ac].dzcfmodid,g_dzcf1_info_d[l_ac].dzcfmoddt,g_dzcf1_info_d[l_ac].dzcfownid,g_dzcf1_info_d[l_ac].dzcfowndp,g_dzcf1_info_d[l_ac].dzcfcrtid,g_dzcf1_info_d[l_ac].dzcfcrtdp,g_dzcf1_info_d[l_ac].dzcfcrtdt,
                             g_dzcf1_info_d[l_ac].dzcfmodid_desc,g_dzcf1_info_d[l_ac].dzcfownid_desc,g_dzcf1_info_d[l_ac].dzcfcrtid_desc,g_dzcf1_info_d[l_ac].dzcfowndp_desc,g_dzcf1_info_d[l_ac].dzcfcrtdp_desc
         IF SQLCA.sqlcode THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "FOREACH:" 
            LET g_errparam.code   = SQLCA.sqlcode 
            LET g_errparam.popup  = TRUE 
            CALL cl_err()
      
            EXIT FOREACH
         END IF
         CALL adzi210_01_detail_show()
      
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
      CALL g_dzcf_d.deleteElement(l_ac)
      CALL g_dzcf1_info_d.deleteElement(l_ac)
      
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
PRIVATE FUNCTION adzi210_01_detail_show()
   #show段define
 
   #detail_show段之前
 
   #帶出預設欄位之值

   #讀入ref值
    
   #detail_show段之後
 
END FUNCTION
 
#+ 單身db資料刪除
PRIVATE FUNCTION adzi210_01_before_delete()  #單身刪除
   #before_delete段define

   DELETE FROM dzcf_t
    WHERE dzcf001 = g_dzcf_m.dzcf001 AND
          dzcf002 = g_dzcf_d_t.dzcf002   
   IF SQLCA.sqlcode THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = "lib-00102"
      LET g_errparam.popup = TRUE
      LET g_errparam.replace[1] = g_dzcf_m.dzcf001
      LET g_errparam.replace[2] = "dzcf_t"
      LET g_errparam.extend = SQLCA.sqlcode
      LET g_errparam.sqlerr = SQLCA.SQLERRD[2]
      CALL cl_err()
      RETURN FALSE 
   END IF
 
   RETURN TRUE
END FUNCTION

#-取得單筆dzcf資料
PUBLIC FUNCTION adzi210_01_get_dzcf_data_by_id(p_qry_id) 
   DEFINE p_qry_id         LIKE dzca_t.dzca001
   DEFINE lr_dzcf_data     type_g_dzcf_data
  
   TRY
      LET ls_sql =" SELECT DISTINCT dzcf001,dzcf002,dzcf003,dzcf004,dzcf005,dzcf006,dzcf007,dzcf008,dzcf009,",
                  "               dzcfownid,dzcfowndp,dzcfcrtid,dzcfcrtdp,dzcfcrtdt,dzcfmodid,dzcfmoddt",
                  " from dzcf_t ",
                  " inner join ", 
                      "(select distinct cf1.dzcf001 as dzcf001_1,                         ",
                      "       case                                                        ", #標準跟客製都有,只顯示客製
                      "         when exists (select 1                                     ",
                      "                 from dzcf_t cf2                                   ",
                      "                where cf2.dzcf001 = cf1.dzcf001                    ",
                      "                  and cf2.dzcf002 = 'c') then                      ",
                      "          'c'                                                      ",
                      "         else                                                      ",
                      "          's'                                                      ",
                      "       end as dzcf002_1                                            ",
                      "  FROM ( SELECT cf0.dzcf001, cf0.dzcf002 from dzcf_t cf0 where cf0.dzcf001 = ?) cf1) cf2  ",
                  " on dzcf001 = cf2.dzcf001_1 and dzcf002 = cf2.dzcf002_1                "
      INITIALIZE lr_dzcf_data TO NULL
      PREPARE get_dzcf_pre1 FROM ls_sql
      EXECUTE get_dzcf_pre1 USING p_qry_id INTO lr_dzcf_data.*
      FREE get_dzcf_pre1
      RETURN lr_dzcf_data.*

   CATCH 
      LET gs_sqlerrmessage = SQLERRMESSAGE
      LET ls_msg = cl_getmsg(SQLCA.SQLCODE,g_lang)," :",gs_sqlerrmessage
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "adz-00023"
      LET g_errparam.popup = TRUE
      LET g_errparam.replace[1] = ls_msg
      CALL cl_err()
      RETURN lr_dzcf_data.*
   END TRY

END FUNCTION

#+ 取得開窗名稱
PUBLIC FUNCTION adzi210_01_get_qry_name(p_dzca001)
   DEFINE p_dzca001  LIKE dzca_t.dzca001
   DEFINE l_dzcal002 LIKE dzcal_t.dzcal002
   DEFINE l_dzcal003 LIKE dzcal_t.dzcal003
   
   TRY
     LET ls_sql =  "select dzcal003 from dzcal_t where dzcal001 = ? and dzcal002=?" 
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
PRIVATE FUNCTION adzi210_01_idx_chk()
 
   LET g_curr_diag = ui.DIALOG.getCurrent() 
  
   #判定目前選擇的頁面
   IF g_current_page = 1 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail1")
      #確保當下指標的位置未超過上限
      IF g_detail_idx > g_dzcf_d.getLength() THEN
         LET g_detail_idx = g_dzcf_d.getLength()
      END IF
      #確保資料位置不小於1
      IF g_detail_idx = 0 AND g_dzcf_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      #將位置顯示到正確筆數上
      CALL g_curr_diag.setCurrentRow("s_detail1",g_detail_idx)
   END IF
    
   #同第一個page的做法進行其他頁面的處理
   IF g_current_page = 2 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail2")
      #確保當下指標的位置未超過上限
      IF g_detail_idx > g_dzcf1_info_d.getLength() THEN
         LET g_detail_idx = g_dzcf1_info_d.getLength()
      END IF
      #確保資料位置不小於1
      IF g_detail_idx = 0 AND g_dzcf1_info_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      #將位置顯示到正確筆數上
      CALL g_curr_diag.setCurrentRow("s_detail2",g_detail_idx)
   END IF
   
END FUNCTION
