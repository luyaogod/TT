#該程式未解開Section, 採用最新樣板產出!
#該程式為freestyle程式!
{<section id="cl_err.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0024(1900-01-01 00:00:00), PR版次:0024(2025-06-05 10:00:02)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000897
#+ Filename...: cl_err
#+ Description: 錯誤訊息處理功能
#+ Creator....: 01258(2013-08-16 09:59:20)
#+ Modifier...: 00000 -SD/PR- 21035
 
{</section>}
 
{<section id="cl_err.global" type="s" >}
#應用 p00 樣板自動產生(Version:6)
#add-point:填寫註解說明 name="main.memo"
# Modify......: 2014/08/22 By tsai_yen
#               cl_err3              ╳ 已改名XX_cl_err3
#               cl_err_msg           ╳ 內容已mark
#+ Modifier...: 2014/9/26  若按視窗右上角的"x",要還原值,避免下一個function誤判
#+ Modifier...: 2015/05/28 動態設定建議執行作業編號exeprog,top_global.inc增加變數欄位
#+ Modifier...: 2015/08/19 刪除cl_err3,改名 cl_err_chk_setting
#+ Modifier...: 2015/11/09 取消WHENEVER ERROR CALL 的背景log,因為若沒錯誤也會產生size 0的檔案,
#                          無窮迴圈的程式在前景執行,使用者會有警覺,但在背景執行會默默造成 error log 爆炸,
#                          gc_cron_job似乎T100沒使用了,可與g_bgjob合併
#160127-00006#1 2016/03/04 By tsai_yen No. 搭配整合接口調整功能
#                          1.因整合會設g_gui_type = 0 不可直接跳出. 2.背景作業訊息log的g_errlog_arr被拿去放在cfg/top_ws.inc,若要改資料型態要注意影響範圍
#160321-00009#1 2016/03/21 By tsai_yen 當有需要顯示sqlerr時,程式人員詳細訊息自動加上SQLERRMESSAGE讓訊息更詳細,避免trigger錯誤時只看到錯誤碼100
#160715-00013#1 2016/07/15 By tsai_yen 錯誤訊息LOG檔大小上限(KB),取自azzs010的A-SYS-0055設定
#170206-00008#1 2017/02/09 By 00768 当汇总显示错误讯息时，并g_errparam.popup为FALSE时，修改将错误资料也显示出来
#170829-00016#1 2017/08/29 By frank0521 錯誤訊息顯示時增加資訊，顯示錯誤定位程式代號、行號
#171003-00006#1 2017/10/03 By 08146 調整 trigger的錯誤訊息提示
#180530-00009#1 2018/05/30 By 08146 調整cl_err (extend,顯示函式資訊,反映問題 移入 進階訊息, 資訊為!時extend不動)
#190104-00002#2 2019/01/04 By 01856 增加資料已經被鎖住,無法修改!請離開程式,稍後再進行資料處理! ，聲音提示
#200109-00024#1 2020/01/09 By 08145 ( #210511-00011#5 代追單 ) 3.0預設不走 gwc，所以建議執行的 action 拿掉 gwc 的判斷
#200414-00058#1 2020/04/21 By 04013 增加閒置控管
#220930-00015#1 2022/10/31 by 00845 用cat null取代砍檔案
#221214-00035#9 2022/10/31 by 01856 是否要清空g_errparam
#230809-00001#12 2023/11/25 by 01856 log 出現#console: missing capability=cm TERM=(null)
#231220-00001#1 2023/12/20 by 20992 調整發生異常 CURSOR 中斷的時候把原有的 error code 和 SQLERRMESSAGE 透通出來
#240305-00015#1 2024/03/05 by 20992 調整 cl_err_collect 多次呼叫同樣錯誤代碼方式優化
#240726-00003#1 2024/08/06 by 21035 导出excel增加poi樣板（.xlsx）
#250526-00007#1 2025/06/05 by 21035 200414-00058改A错B：警告页面会不停调用闲置卡控 导致警告页面无法直接一次关掉 需点击多次
#end add-point
#add-point:填寫註解說明(客製用) name="main.memo_customerization"

#end add-point
#(ver:6) ---start---
#add-point:填寫註解說明(行業用) name="global.memo_industry"

#end add-point
#(ver:6) --- end ---
 
IMPORT os
#add-point:增加匯入項目 name="main.import"
IMPORT util
IMPORT JAVA com.fourjs.fgl.lang.FglRecord #240726-00003#1 -add
#end add-point
 
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"
#add-point:增加匯入變數檔 name="global.inc"
GLOBALS
   #單身匯excel POI變數
   TYPE rec_arr_type             ARRAY [] OF com.fourjs.fgl.lang.FglRecord
   DEFINE g_export_tag           DYNAMIC ARRAY OF rec_arr_type                 #畫面欄位數
   DEFINE g_export_tabname       DYNAMIC ARRAY OF STRING                       #畫面名稱
END GLOBALS
#end add-point
 
{</section>}
 
{<section id="cl_err.free_style_variable" type="s" >}
#add-point:free_style模組變數(Module Variable) name="free_style.variable"
 
#end add-point
 
{</section>}
 
{<section id="cl_err.global_variable" type="s" >}
#add-point:自定義模組變數(Module Variable) name="global.variable"
GLOBALS
   TYPE type_errlog DYNAMIC ARRAY OF RECORD
          groupid     LIKE type_t.num10,         #LIKE type_t.num5   #180530-00009#1 mod num5->num10      #訊息群組編號,用來分辨單一訊息或屬於同一個匯總訊息  
          logtime     STRING,                    #記錄時間
          code        STRING,                    #訊息代碼
          message     STRING,                    #訊息內容
          adv_msg     STRING,                    #進階訊息
          extra       DYNAMIC ARRAY OF STRING,   #額外欄位資訊
          gzze006     STRING,                    #程式人員詳細訊息
          sqlerrd2    LIKE type_t.num10,         #LIKE type_t.num5   #180530-00009#1 mod num5->num10           #SQLCA.SQLERRD[2] contains the last SERIAL or the native SQL error code.
          exeprog     LIKE type_t.chr20,         #建議執行作業編號
          param       STRING,                    #JSON格式的參數  (有需要再設定)
          coll_title  DYNAMIC ARRAY OF STRING    #匯總訊息額外欄位 - 標題(限定最多20個欄位) (有需要再設定)
          END RECORD
   DEFINE gi_logExist        LIKE type_t.num10
   DEFINE gc_cron_job        STRING
   DEFINE gi_no_auth         LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE g_errlog_name      STRING                 #錯誤訊息LOG檔名稱            #160715-00013#1
   DEFINE g_errlog_limit     LIKE type_t.num15_3    #錯誤訊息LOG檔大小上限(KB)     #160715-00013#1
   #DEFINE g_aza36        LIKE type_t.chr1
   #DEFINE g_aza37        LIKE type_t.num10
   #DEFINE g_need_err_log LIKE type_t.chr1
   DEFINE gi_err_code        STRING
   DEFINE gi_err_msg         STRING
   #DEFINE   g_system3      LIKE type_t.chr20
   DEFINE g_errlog_arr       type_errlog         #錯誤訊息log   #2016/03/04
   DEFINE g_errlog_groupid   LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10     #訊息群組編號
   DEFINE g_errlog_init      BOOLEAN             #錯誤訊息log是否初始化
   DEFINE g_err_collect      BOOLEAN             #是否要彙整訊息後再列表顯示
   #240305-00015#1 add --- start ---
   DEFINE g_err_old         RECORD    #儲存訊息資訊，重複時不重新讀取
            code            LIKE gzze_t.gzze001,
            ls_gzze003      STRING,   #錯誤訊息
            ls_gzze004      STRING,   #建議處理方式
            ls_gzze006      STRING,   #程式人員詳細訊息
            lc_gzze003      LIKE gzze_t.gzze003,   #錯誤訊息
            lc_gzze004      LIKE gzze_t.gzze004,   #建議處理方式
            lc_gzze005      LIKE gzze_t.gzze005,   #建議執行作業
            lc_gzze006      LIKE gzze_t.gzze006,   #程式人員詳細訊息
            lc_gzze007      LIKE gzze_t.gzze007,   #訊息類別
            lc_gzze008      LIKE gzze_t.gzze008,   #強制開窗
            gzze001_42s     LIKE gzzd_t.gzzd005,
            gzze006_42s     LIKE gzzd_t.gzzd005,
            sqlerrd2_42s    LIKE gzzd_t.gzzd005,
            str_gzze004     STRING,
            str_gzze003     STRING
   END RECORD
   #240305-00015#1 add --- end ---
END GLOBALS

DEFINE g_collect_idx    LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #用來判斷由collect哪一筆資料進入
TYPE type_errcollect_arr DYNAMIC ARRAY OF RECORD
       code       STRING,     #訊息代碼
       message    STRING,     #訊息內容[gzze003]
       adv_msg    STRING,     #進階訊息[gzze006]
       extra_1    STRING,     #額外欄位資訊
       extra_2    STRING,
       extra_3    STRING,
       extra_4    STRING,
       extra_5    STRING,
       extra_6    STRING,
       extra_7    STRING,
       extra_8    STRING,
       extra_9    STRING,
       extra_10   STRING,
       extra_11   STRING,
       extra_12   STRING,
       extra_13   STRING,
       extra_14   STRING,
       extra_15   STRING,
       extra_16   STRING,
       extra_17   STRING,
       extra_18   STRING,
       extra_19   STRING,
       extra_20   STRING,
       gzze006    STRING,     #程式人員詳細訊息
       sqlerrd2   INTEGER     #SQLCA.SQLERRD[2] contains the last SERIAL or the native SQL error code.
       END RECORD
DEFINE g_errcollect_arr type_errcollect_arr
DEFINE mi_clear_errparam  LIKE type_t.num5    #221214-00035#9 add
#end add-point
 
{</section>}
 
{<section id="cl_err.other_dialog" type="s" >}

 
{</section>}
 
{<section id="cl_err.other_function" readonly="Y" type="s" >}
############################################################
#  !勿再使用此FUNCTION!
#  這是舊功能,沒透過正規訊息匯總流程
#  無法支援:
#  1.在匯總訊息列，以滑鼠連點兩下，可另開視窗顯示訊息
#  2.背景作業訊息log
#+ @code
#+ 函式目的 錯誤訊息統整顯示
# Modify.........: 2015/10/23 By tsai_yen 因太多程式未移除此功能,暫時支援舊array資料顯示出來(會議人員:HJ,Hiko,Saki)
############################################################
PUBLIC FUNCTION cl_showmsg()
   DEFINE l_errcollect_arr type_errcollect_arr
   DEFINE l_coll_title DYNAMIC ARRAY OF STRING      #匯總訊息額外欄位 - 標題(限定最多20個欄位) (有需要再設定)
   DEFINE lwin_curr        ui.Window                #目前訊息的視窗
   DEFINE lfrm_curr        ui.Form
   DEFINE l_i              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_err_cnt        LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_extar_cnt      LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_main_hidden_t  LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10          #主頁摺疊備份 for匯出Excel
   DEFINE l_colname        STRING
   DEFINE l_comment        STRING
   
   LET l_err_cnt = g_err_msg.getLength()
   IF l_err_cnt > 0 THEN
      CALL s_azzi902_get_gzzd("cl_err_s02","lbl_collect_colname") RETURNING l_colname, l_comment
      LET l_coll_title[1] = l_colname   #"欄位名稱"
      CALL s_azzi902_get_gzzd("cl_err_s02","lbl_collect_colvalue") RETURNING l_colname, l_comment
      LET l_coll_title[2] = l_colname   #"欄位資料"
      LET l_extar_cnt = l_coll_title.getLength()
      FOR l_i = 1 TO l_err_cnt
         LET l_errcollect_arr[l_i].code = g_err_msg[l_i].fld4      #訊息代碼
         LET l_errcollect_arr[l_i].message = g_err_msg[l_i].fld5   #訊息內容
         LET l_errcollect_arr[l_i].extra_1 = g_err_msg[l_i].fld2   #額外欄位資訊-欄位名稱
         LET l_errcollect_arr[l_i].extra_2 = g_err_msg[l_i].fld3   #額外欄位資訊-欄位資料
      END FOR
       
      IF g_bgjob != "Y" THEN
         OPEN WINDOW w_err02_showmsg WITH FORM cl_ap_formpath("lib","cl_err_s02")
            ATTRIBUTE(STYLE="frm_list")
         CALL cl_ui_init()

         LET lwin_curr = ui.Window.getCurrent()
         LET lfrm_curr = lwin_curr.getForm()
         
         CALL lfrm_curr.setElementHidden("formonly.collect_gzze006", TRUE)   #舊的匯總訊息沒有進階訊息欄位

         IF l_extar_cnt > 0 THEN
            #若有設定額外的訊息內容（限定20個欄位）, 需先開放額外欄位(以l_coll_title數量), 並設定title
            FOR l_i = 1 TO l_extar_cnt
                LET l_colname = SFMT("formonly.extra_%1",l_i)
                IF NOT cl_null(l_coll_title[l_i]) THEN
                   CALL lfrm_curr.setElementHidden(l_colname, FALSE)
                   CALL lfrm_curr.setElementText(l_colname, l_coll_title[l_i])
                END IF
            END FOR
         END IF
         
         DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
            DISPLAY ARRAY l_errcollect_arr TO s_detail1.*
                  
               ON ACTION btn_exporttoexcel   #匯出Excel
                  LET l_main_hidden_t = g_main_hidden   #備份
                  LET g_main_hidden = 0
                  
                  CALL g_export_node.clear()
                  #非browser
                  LET g_export_node[1] = base.typeInfo.create(l_errcollect_arr)
                  LET g_export_id[1]   = "s_detail1"
                  CALL cl_export_to_excel_getpage()
                  CALL cl_export_to_excel()
                  
                  LET g_main_hidden = l_main_hidden_t   #還原
                  
            END DISPLAY

            ON ACTION ok      #確定(有快速鍵)
               EXIT DIALOG
            ON ACTION close   #在dialog 右上角 (X)
               EXIT DIALOG
            ON IDLE g_idle_seconds  #200414-00058 add 
               CALL cl_on_idle()    #200414-00058 add              
           
         END DIALOG
         
         CLOSE WINDOW w_err02_showmsg
      END IF
   END IF

   #還原設定值
   CALL l_coll_title.clear()  #匯總訊息欄位Title
   IF INT_FLAG THEN   #若按視窗右上角的"x",要還原值,避免下一個function誤判
      LET INT_FLAG = FALSE
   END IF
   
   

   #DEFINE l_msg    STRING
   #DEFINE l_msg2   STRING
   #DEFINE ls_gaq03 STRING
   #
   #LET g_bgerr=FALSE
   #IF g_err_msg.getLength() = 0 THEN
   #   RETURN
   #END IF
   #
   #LET ls_gaq03 = cl_get_feldname("gag08",g_lang)
   #LET l_msg2 = l_msg2.trim(),"|",ls_gaq03 CLIPPED
   #
   #LET ls_gaq03 = cl_get_feldname("gae04",g_lang)
   #LET l_msg2 = l_msg2.trim(),"|",ls_gaq03 CLIPPED
   #
   #LET ls_gaq03 = cl_get_feldname("gcd05",g_lang)
   #LET l_msg2 = l_msg2.trim(),"|",ls_gaq03 CLIPPED
   #
   #LET ls_gaq03 = cl_get_feldname("gai01",g_lang)
   #LET l_msg2 = l_msg2.trim(),"|",ls_gaq03 CLIPPED
   #
   #LET ls_gaq03 = cl_get_feldname("gai03",g_lang)
   #LET l_msg2 = l_msg2.trim(),"|",ls_gaq03 CLIPPED
   #
   #LET l_msg = cl_getmsg("lib-314",g_lang)
   #CALL cl_show_array(base.TypeInfo.create(g_err_msg),l_msg,l_msg2)
   
   
{#}END FUNCTION
############################################################
#  !勿再使用此FUNCTION!
#+ @code
#+ 函式目的 錯誤訊息統整顯示
############################################################
FUNCTION cl_err_showmsg()
   CALL cl_showmsg()
END FUNCTION
############################################################
#+ @code
#+ 函式目的 替換錯誤訊息.
#+ 範例  LET lc_gzze003 = cl_replace_err_msg(lc_gzze003, ps_replace_arg)
#+ @param  ps_err_msg       STRING   錯誤訊息來源
#+ @param  ps_replace_arg   STRING   欲替換的訊息字串(以'|'分隔字串)
#+ @return STRING   替換後的錯誤訊息
############################################################
PUBLIC FUNCTION cl_replace_err_msg(ps_err_msg,ps_replace_arg)
   DEFINE   ps_err_msg         STRING
   DEFINE   ps_replace_arg     STRING
   DEFINE   lst_replace_arg    base.StringTokenizer
   DEFINE   ls_arg             STRING
   DEFINE   li_index           LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE   li_replace_index   LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
 
   LET ps_err_msg = ps_err_msg.trim()
   LET lst_replace_arg = base.StringTokenizer.create(ps_replace_arg, "|")
   WHILE lst_replace_arg.hasMoreTokens()
      LET ls_arg = lst_replace_arg.nextToken()
      LET li_replace_index = ps_err_msg.getIndexOf("%" || li_index+1, 1)
      IF (li_replace_index > 0) THEN
         LET ps_err_msg = cl_str_replace_by_index(ps_err_msg, li_replace_index, li_replace_index+1, ls_arg)
      END IF
      LET li_index = li_index + 1   
   END WHILE
 
   RETURN ps_err_msg
END FUNCTION
############################################################
#+ @code
#+ 函式目的 設定錯誤訊息名稱
#+ 範例  CALL log_name = cl_err_get_log_name()
#+ @return  STRING 錯誤訊息名稱
############################################################
PUBLIC FUNCTION cl_err_get_log_name()
   DEFINE ls_err_log_dir    STRING
   DEFINE ls_err_log_cmd    STRING
   DEFINE ls_today          STRING
   DEFINE ls_err_log_name   STRING
   DEFINE ls_pid            STRING

   LET g_errlog_name = ""    #錯誤訊息LOG檔名稱   #160715-00013#1
   LET ls_err_log_dir = FGL_GETENV("LOGDIR")

   #請於安裝時確認,一般user在程式裡面修改目錄權限困難
   LET ls_today = cl_str_replace(g_today, "/", "")   #系統日期   #cl_str_replace(cl_get_today(), "/", "") #對方當地時間
   LET ls_pid = FGL_GETPID()
   #$LOG/log/日期_使用者員工編號_作業編號_ProcessID.log
   LET ls_err_log_name = ls_today.trim(),"_",g_user CLIPPED,"_",g_prog CLIPPED,"_",ls_pid CLIPPED,".log"
   LET ls_err_log_name = os.Path.join(ls_err_log_dir.trim(),ls_err_log_name.trim())

   LET g_errlog_name = ls_err_log_name    #錯誤訊息LOG檔名稱   #160715-00013#1

   RETURN ls_err_log_name
END FUNCTION
############################################################
#+ @code
#+ 函式目的 INSERT SQL 語句執行後判斷是否為 KEY value 重複錯誤
#+ 範例     CALL cl_err_sql_dup_value(SQLCA.SQLCODE)
#+ @param   ps_sqlcode  NUMBER(5)
#+ @return  number(5) TRUE(KEY 值重複錯誤) / FALSE(非 KEY 值重複錯誤)
############################################################
PUBLIC FUNCTION cl_err_sql_dup_value(ps_sqlcode)
   DEFINE ps_sqlcode   LIKE type_t.num10
 
   IF ps_sqlcode = -239 OR ps_sqlcode = -268 THEN
      RETURN TRUE
   ELSE
      RETURN FALSE
   END IF
END FUNCTION
############################################################
#  !勿再使用此FUNCTION,請使用正確的匯總錯誤訊息功能!
#+ @code
#+ 函式目的 錯誤訊息統整初始化函式
############################################################
PUBLIC FUNCTION cl_showmsg_init()
   CALL g_err_msg.clear()
   LET g_totsuccess=g_success

   #背景執行時，不呼叫 cl_showmsg() 顯示錯誤 ARRAY, 依舊維持 CALL cl_err().     #
   IF g_bgjob = 'Y' AND g_gui_type NOT MATCHES "[13]"  THEN    
       LET g_bgerr = FALSE
   ELSE
       LET g_bgerr = TRUE
   END IF
{#}END FUNCTION
############################################################
#  !勿再使用此FUNCTION,請使用正確的匯總錯誤訊息功能!
#+ @code
#+ 函式目的 錯誤訊息統整初始化函式
############################################################
FUNCTION cl_err_showmsg_init()
   CALL cl_showmsg_init()
END FUNCTION
############################################################
#  !勿再使用此FUNCTION!
#+ @code
#+ 函式目的 錯誤訊息統整
############################################################
PUBLIC FUNCTION cl_errmsg(p_field,p_data,p_msg,err_code,p_n)
   DEFINE p_field     STRING
   DEFINE p_data      STRING
   DEFINE g_field     STRING
   DEFINE l_field     STRING
   DEFINE p_msg       LIKE type_t.chr500
   DEFINE err_code    LIKE gzze_t.gzze001 
   DEFINE p_n         LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10  
   DEFINE ls_ze03     STRING
   DEFINE ls_name     STRING
   DEFINE li_newerrno LIKE type_t.num10
   DEFINE tok         base.StringTokenizer
   DEFINE ls_gaq03    STRING
 
   IF p_n = "0" THEN
      RETURN
   END IF
 
   #當 g_bgerr = FALSE 時，不需記錄並顯示錯誤 ARRAY                            #
   IF g_bgerr = FALSE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = err_code
      LET g_errparam.extend = p_msg
      LET g_errparam.popup = TRUE
      CALL cl_err()

      RETURN
   END IF
 
   LET ls_ze03 = cl_getmsg(err_code,g_lang)
 
   IF p_n = "1" THEN
      LET ls_name = cl_getmsg("aaz-200",g_lang)
   ELSE
      LET ls_name = cl_getmsg("aaz-199",g_lang)
   END IF
 
   LET g_field =""
   LET tok = base.StringTokenizer.create(p_field,",")
   WHILE tok.hasMoreTokens()
      LET l_field = tok.nextToken()
      LET ls_gaq03 = cl_get_feldname(l_field,g_lang)
      IF cl_null(g_field) THEN
         LET g_field = ls_gaq03,"(",l_field,")"
      ELSE
         LET g_field = g_field,"/",ls_gaq03,"(",l_field,")"
      END IF
   END WHILE
 
   LET li_newerrno = g_err_msg.getLength() + 1
   LET g_err_msg[li_newerrno].fld1 = ls_name
   LET g_err_msg[li_newerrno].fld2 = g_field
   LET g_err_msg[li_newerrno].fld3 = p_data
   LET g_err_msg[li_newerrno].fld4 = err_code
   LET g_err_msg[li_newerrno].fld5 = p_msg,ls_ze03
END FUNCTION

################################################################################
# Descriptions...: 顯示錯誤訊息
# Memo...........:
# Usage..........: CALL cl_err()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 2013/08/16 By 01258
# Modify.........: 2016/01/27 By tsai_yen 取消g_gui_type判斷
################################################################################
PUBLIC FUNCTION cl_err()
   DEFINE l_lang           LIKE gzze_t.gzze002   #語言別
   DEFINE l_sql            STRING
   DEFINE li_sql_err       LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE lc_gzze          RECORD
            gzze003        LIKE gzze_t.gzze003,   #錯誤訊息
            gzze004        LIKE gzze_t.gzze004,   #建議處理方式
            gzze005        LIKE gzze_t.gzze005,   #建議執行作業
            gzze006        LIKE gzze_t.gzze006,   #程式人員詳細訊息
            gzze007        LIKE gzze_t.gzze007,   #訊息類別
            gzze008        LIKE gzze_t.gzze008    #強制開窗
            END RECORD
   DEFINE ls_gzze          RECORD
            gzze003        STRING,   #錯誤訊息
            gzze004        STRING,   #建議處理方式
            gzze006        STRING   #程式人員詳細訊息
            END RECORD
   DEFINE lc_gzze003       LIKE gzze_t.gzze003
   DEFINE lc_gzze004       LIKE gzze_t.gzze004
   DEFINE ls_gzze003       STRING
   DEFINE ls_main_msg      STRING
   DEFINE ls_gzze006_te    STRING   #程式人員詳細訊息,顯示在畫面上   #160321-00009#1

   DEFINE li_detail        LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   #DEFINE li_detail_exist  LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 

   DEFINE lwin_parent      ui.Window         #原本的視窗
   DEFINE lfrm_parent      ui.Form
   DEFINE lfrm_parent_node om.DomNode
   DEFINE lfrm_parent_name STRING            #原本的視窗名稱aitq202.tmp
   DEFINE lwin_curr        ui.Window         #目前訊息的視窗
   DEFINE lfrm_curr        ui.Form
   DEFINE ls_title         LIKE gzcbl_t.gzcbl004
   DEFINE l_i              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_j              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_str            STRING
   DEFINE l_str_new        STRING
   DEFINE l_gzcb003        LIKE gzcb_t.gzcb003
   DEFINE l_img            STRING
   DEFINE l_new_line       STRING            #換行符號
   DEFINE l_colname        STRING
   DEFINE l_comment        STRING
   DEFINE l_sqlerr         INTEGER           #SQLCA.SQLERRD[2] contains the last SERIAL or the native SQL error code.
   DEFINE la_param  RECORD
            prog     STRING,
            param    DYNAMIC ARRAY OF STRING
            END RECORD
   DEFINE l_url              STRING
   DEFINE l_gzze001_42s      LIKE gzzd_t.gzzd005
   DEFINE l_gzze006_42s      LIKE gzzd_t.gzzd005
   DEFINE l_sqlerrd2_42s     LIKE gzzd_t.gzzd005
   DEFINE l_exeprog          STRING               #建議執行作業編號
   DEFINE l_sqlperrmessage   STRING               #JSON格式的參數      #160321-00009#1
   DEFINE l_log_name         STRING               #錯誤訊息LOG檔名稱   #160321-00009#1
   #190104-00002#2--start--
   DEFINE ls_name            LIKE type_t.chr500   #varchar(500)
   DEFINE ls_pid             LIKE type_t.chr30    #varchar(30)
   DEFINE ls_filename        STRING
   DEFINE ls_urlfile         STRING
  #190104-00002#2--end--   
   

   WHENEVER ERROR CALL cl_err_msg_log

   IF SQLERRMESSAGE IS NOT NULL THEN  #160321-00009#1
      LET l_sqlperrmessage = SQLERRMESSAGE
   END IF

   LET l_sqlerr = g_errparam.sqlerr #SQLCA.SQLERRD[2]

   #171003-00006#1--start--
   IF SQLCA.SQLERRD[2] = -20100 AND cl_null(l_sqlerr) THEN
      LET l_sqlerr = SQLCA.SQLERRD[2]
   END IF
   #171003-00006#1--end--

   IF cl_null(g_errparam.code) OR g_errparam.code="0" THEN
      RETURN
   END IF

   IF FGL_GETENV("T100DEBUG") == "9" THEN   #for EasyFlow等背景作業
      DISPLAY "g_prog=",g_prog
   END IF
   
   #語言別沒有值的時候,預設為E-SYS-2007這個參數的值.參考azzi990中,gzsb_t的設定
   #ex.使用者帳號不存在,以r.r執行程式,在cl_ap_init處理中,還沒有抓到使用者的語言別時，訊息就完全顯示不出來了
   IF cl_null(g_lang) THEN
      CALL cl_get_para(g_enterprise,"","E-SYS-2007") RETURNING l_lang
   ELSE
      LET l_lang = g_lang
   END IF
   
   LET l_new_line = "\n"

   #240305-00015#1 add --- start ---
   #錯誤代碼資訊重複狀況讀取上次記錄結果
   IF g_err_collect AND NOT cl_null(g_err_old.lc_gzze003) AND g_errparam.code = g_err_old.code  THEN 
      LET ls_gzze.gzze003 = g_err_old.ls_gzze003
      LET ls_gzze.gzze004 = g_err_old.ls_gzze004
      LET ls_gzze.gzze006 = g_err_old.ls_gzze006
      LET lc_gzze.gzze003 = g_err_old.lc_gzze003
      LET lc_gzze.gzze004 = g_err_old.lc_gzze004
      LET lc_gzze.gzze005 = g_err_old.lc_gzze005
      LET lc_gzze.gzze006 = g_err_old.lc_gzze006
      LET lc_gzze.gzze007 = g_err_old.lc_gzze007
      LET lc_gzze.gzze008 = g_err_old.lc_gzze008
   ELSE
   #240305-00015#1 add --- end ---
      LET l_sql = "SELECT gzze003, gzze004, gzze005, gzze006, gzze007, gzze008 FROM gzze_t",
                       " WHERE gzze001 = ? AND gzze002 = ?"
      DECLARE cl_err_cur_01 CURSOR FROM l_sql
      OPEN cl_err_cur_01 USING g_errparam.code,l_lang
      FETCH cl_err_cur_01 INTO lc_gzze.gzze003,lc_gzze.gzze004,lc_gzze.gzze005,lc_gzze.gzze006,lc_gzze.gzze007,lc_gzze.gzze008
      IF (SQLCA.SQLCODE) THEN
         CASE SQLCA.SQLCODE
            WHEN 100 #在gzze_t內找不到錯誤代碼所對應的錯誤訊息.
               LET li_sql_err = TRUE
               #LET ls_gzze003 = "Error code : " || g_errparam.code || " not found." #231220-00001#1 mark
               LET ls_gzze003 = "Error:原始訊息", g_errparam.code," 暫時無法從 azzi920 查出" #231220-00001#1 add
   
            WHEN -400 #找不到 gzze_t.
               LET li_sql_err = TRUE
               #LET ls_gzze003 = "Error code : gzze_t not found." #231220-00001#1 mark
               LET ls_gzze003 = "Error: azzi920 表暫時無法查詢, 原始訊息為:", g_errparam.code #231220-00001#1 add
         END CASE
         #231220-00001#1 add --- start ---
         IF SQLERRMESSAGE IS NOT NULL THEN
            LET ls_gzze003 = ls_gzze003," (",SQLERRMESSAGE,")"
         END IF
         #231220-00001#1 add --- end ---
      END IF
      #190104-00002#2--start--
      #-263鎖定處理
      IF g_errparam.code = "-263" THEN
         LET l_sql = "SELECT SUBSTR(os_user_name,1,10)",
                    " FROM gv$locked_object,dba_objects,gv$session,gv$process,DS.GZWL_T",
                   " WHERE gv$locked_object.object_id=dba_objects.object_id",
                     " AND gv$locked_object.SESSION_ID=gv$session.SID",
                     " AND gv$process.addr = gv$session.paddr",
                     " AND gv$process.inst_id = gv$session.inst_id",
                     " AND DS.GZWL_T.GZWL008 = gv$locked_object.process",
                     " AND gv$session.type != 'BACKGROUND'",
                     " AND gv$locked_object.inst_id = gv$session.inst_id",
                     " AND gv$locked_object.process = gv$session.process",
                     " AND dba_objects.owner = '",UPSHIFT(g_dbs) CLIPPED,"'",
                     " AND DS.GZWL_T.GZWL003 = '",g_code CLIPPED,"'",
                     " AND gv$locked_object.process != '",FGL_GETPID() USING "<<<<<<<<<","'"
         DECLARE cl_err_cur_name CURSOR FROM l_sql
         OPEN cl_err_cur_name 
         FETCH cl_err_cur_name INTO ls_name
         CLOSE cl_err_cur_name
         LET ls_gzze.gzze003 = ls_gzze.gzze003,"(",ls_name,")"
      END IF
      #190104-00002#2--end--
   
      LET ls_gzze.gzze003 = lc_gzze.gzze003 CLIPPED
      LET ls_gzze.gzze004 = lc_gzze.gzze004 CLIPPED
      LET ls_gzze.gzze006 = lc_gzze.gzze006 CLIPPED
      CLOSE cl_err_cur_01
   #240305-00015#1 add --- start ---
      LET g_err_old.code = g_errparam.code
      LET g_err_old.ls_gzze003 = ls_gzze.gzze003
      LET g_err_old.ls_gzze004 = ls_gzze.gzze004
      LET g_err_old.ls_gzze006 = ls_gzze.gzze006
      LET g_err_old.lc_gzze003 = lc_gzze.gzze003
      LET g_err_old.lc_gzze004 = lc_gzze.gzze004
      LET g_err_old.lc_gzze005 = lc_gzze.gzze005
      LET g_err_old.lc_gzze006 = lc_gzze.gzze006
      LET g_err_old.lc_gzze007 = lc_gzze.gzze007
      LET g_err_old.lc_gzze008 = lc_gzze.gzze008
   END IF
   #240305-00015#1 add --- end ---

   IF li_sql_err THEN
      LET ls_gzze.gzze003 = ls_gzze003   #錯誤訊息
   END IF

   #Window Title多語系顯示：0:警告、1:錯誤、2:資訊
   #若沒有特別指定訊息類別,依azzi920預設
   IF cl_null(g_errparam.type) THEN
      LET g_errparam.type = lc_gzze.gzze007
   END IF

   IF g_errparam.replace.getLength() > 0 THEN   #取替代
      LET ls_gzze.gzze003 = cl_err_replace_msg(lc_gzze.gzze003)   #錯誤訊息
      LET ls_gzze.gzze004 = cl_err_replace_msg(lc_gzze.gzze004)   #建議處理方式
      LET ls_gzze.gzze006 = cl_err_replace_msg(lc_gzze.gzze006)   #程式人員詳細訊息
   END IF
   #當有需要顯示sqlerr時,程式人員詳細訊息自動加上SQLERRMESSAGE讓訊息更詳細,避免trigger錯誤時只看到錯誤碼100   #160321-00009#1
   IF l_sqlerr AND NOT cl_null(l_sqlperrmessage) THEN
      LET ls_gzze.gzze006 = ls_gzze.gzze006 CLIPPED," SQLERRMESSAGE:",l_sqlperrmessage CLIPPED
   END IF

   #背景作業:不開窗
   #非背景作業:若訊息設定要求開窗，則不論作業指定甚麼popup的值，都必須開窗
   IF g_bgjob = "Y" THEN
      LET g_errparam.popup = FALSE
   ELSE
      IF lc_gzze.gzze008 = "Y" THEN
         LET g_errparam.popup = TRUE
      END IF
   END IF
   IF cl_null(g_errparam.popup) THEN
      LET g_errparam.popup = FALSE
   END IF

   CALL cl_err_log_init()   #背景作業訊息log

   IF ( g_bgjob = "Y" ) OR ( gc_cron_job = "Y" ) THEN
      LET lfrm_parent_name = g_code   #程式編號
   ELSE
      TRY
         LET lwin_parent = ui.Window.getCurrent()
         LET lfrm_parent = lwin_parent.getForm()
         LET lfrm_parent_node = lfrm_parent.getNode()
         #畫面名稱可能含有 .tmp
         LET lfrm_parent_name = lfrm_parent_node.getAttribute("name")   #ex. aitq202.tmp
         LET l_str = lfrm_parent_name
         LET l_i = l_str.getIndexOf(".tmp", 1)
         IF l_i >0 THEN
            LET lfrm_parent_name = l_str.subString(1,l_i -1)   #ex. aitq202
         END IF
      CATCH
         LET lfrm_parent_name = g_code   #程式編號
      END TRY
   END IF
   

   IF NOT cl_null(g_errparam.extend) THEN   #出現在開頭的延伸訊息字串
      #180530-00009#1 --start--
      #延伸訊息字串改為顯示在進階訊息中
#      LET ls_main_msg = g_errparam.extend CLIPPED,l_new_line CLIPPED
      IF g_errparam.code = '!' THEN
         LET ls_main_msg = g_errparam.extend CLIPPED,l_new_line CLIPPED
      ELSE
         LET ls_gzze.gzze006 = g_errparam.extend CLIPPED,l_new_line CLIPPED,ls_gzze.gzze006 CLIPPED
      END IF 
      #180530-00009#1 --end-- 
   END IF


   #171003-00006#1--start--
   IF l_sqlerr = -20100 AND cl_null(ls_main_msg) THEN
      LET ls_main_msg = l_sqlperrmessage CLIPPED,l_new_line CLIPPED
   END IF
   #171003-00006#1--end--

   LET l_j = g_errparam.columns.getLength()
   IF l_j > 0 AND g_errparam.values.getLength() > 0 THEN
      FOR l_i = 1 TO l_j
         CALL s_azzi902_get_gzzd(lfrm_parent_name, g_errparam.columns[l_i]) RETURNING l_colname, l_comment
         IF cl_null(l_colname) THEN
            LET l_colname = g_errparam.columns[l_i]
         END IF
         LET ls_main_msg = ls_main_msg CLIPPED,l_colname CLIPPED," : ",g_errparam.values[l_i] CLIPPED,l_new_line CLIPPED
      END FOR
   END IF

   #錯誤訊息
   IF NOT cl_null(ls_gzze.gzze003) THEN
      LET ls_main_msg = ls_main_msg CLIPPED,ls_gzze.gzze003 CLIPPED,l_new_line CLIPPED,l_new_line CLIPPED
   END IF
   #建議處理方式
   IF NOT cl_null(ls_gzze.gzze004) THEN
      #CALL s_azzi902_get_gzzd("cl_err_s01","lbl_gzze004") RETURNING l_str, l_comment #240305-00015#1 mark
      #240305-00015#1 add --- start ---
      IF g_err_collect AND  NOT cl_null(g_err_old.str_gzze004) THEN 
         LET l_str = g_err_old.str_gzze004
      ELSE
         CALL s_azzi902_get_gzzd("cl_err_s01","lbl_gzze004") RETURNING l_str, l_comment
         LET g_err_old.str_gzze004 = l_str
      END IF
      #240305-00015#1 add --- end ---
      LET ls_main_msg = ls_main_msg CLIPPED,l_str CLIPPED,l_new_line CLIPPED,ls_gzze.gzze004 CLIPPED
   END IF
   #240305-00015#1 mark--- start ---
   #CALL s_azzi902_get_gzzd("cl_err_s01","lbl_gzze001") RETURNING l_gzze001_42s, l_comment
   #CALL s_azzi902_get_gzzd("cl_err_s01","lbl_gzze006") RETURNING l_gzze006_42s, l_comment
   #CALL s_azzi902_get_gzzd("cl_err_s01","lbl_sqlerrd2") RETURNING l_sqlerrd2_42s, l_comment
   #240305-00015#1 mark--- end ---
   #240305-00015#1 add --- start ---
   IF g_err_collect AND  NOT cl_null(g_err_old.gzze001_42s) THEN 
      LET l_gzze001_42s = g_err_old.gzze001_42s
      LET l_gzze006_42s = g_err_old.gzze006_42s
      LET l_sqlerrd2_42s = g_err_old.sqlerrd2_42s
   ELSE
      CALL s_azzi902_get_gzzd("cl_err_s01","lbl_gzze001") RETURNING l_gzze001_42s, l_comment
      CALL s_azzi902_get_gzzd("cl_err_s01","lbl_gzze006") RETURNING l_gzze006_42s, l_comment
      CALL s_azzi902_get_gzzd("cl_err_s01","lbl_sqlerrd2") RETURNING l_sqlerrd2_42s, l_comment
      
      LET g_err_old.gzze001_42s = l_gzze001_42s
      LET g_err_old.gzze006_42s = l_gzze006_42s
      LET g_err_old.sqlerrd2_42s = l_sqlerrd2_42s
   END IF
   #240305-00015#1 add --- end ---

   IF ( g_need_err_log = "Y" ) OR ( g_bgjob = "Y" ) OR ( gc_cron_job = "Y" ) THEN   #for EasyFlow等背景作業
      IF NOT gi_logExist THEN
         CALL cl_err_chk_setting()
      END IF
      
      CALL cl_err_chk_log(g_errlog_name,g_errlog_limit,gi_no_auth) RETURNING l_log_name,gi_no_auth   #160715-00013#1
      IF (NOT gi_no_auth) THEN
         LET l_str_new = "T100 error message : ", g_prog CLIPPED,l_new_line CLIPPED,
                         l_gzze001_42s,g_errparam.code CLIPPED,l_new_line CLIPPED
         CALL s_azzi902_get_gzzd("cl_err_s02","lbl_collect_gzze003") RETURNING l_str, l_comment
         LET l_str_new = l_str_new CLIPPED, l_str CLIPPED,": ",ls_main_msg CLIPPED,l_new_line CLIPPED
         IF NOT (l_sqlerr = "0" OR cl_null(l_sqlerr)) THEN
            LET l_str_new = l_str_new CLIPPED, l_sqlerrd2_42s CLIPPED,g_errparam.sqlerr CLIPPED,l_new_line CLIPPED
         END IF
         LET l_str_new = l_str_new CLIPPED,l_new_line CLIPPED,"-------------------------------------------------------------------"
         CALL ERRORLOG(l_str_new)
      END IF
      #IF (( g_bgjob = "Y" ) OR ( gc_cron_job = "Y")) AND g_gui_type NOT MATCHES "[13]"  THEN   #160127-00006#1 mark
      #   LET gi_err_code = g_errparam.code
      #   LET gi_err_msg  = ls_main_msg
      #   RETURN
      #END IF
   END IF

   #錯誤訊息log
   IF g_errlog_init THEN
      LET l_i = g_errlog_arr.getLength() + 1
      
      IF g_err_collect THEN
         LET l_j = g_coll_title.getLength()
         IF l_j > 0 THEN
            FOR l_j = 1 TO g_coll_title.getLength()
               LET g_errlog_arr[l_i].coll_title[l_j] = g_coll_title[l_j]
            END FOR
         END IF
      ELSE
         LET g_errlog_groupid = g_errlog_groupid + 1
      END IF
      LET g_errlog_arr[l_i].groupid = g_errlog_groupid
      LET g_errlog_arr[l_i].logtime = cl_get_current()      #記錄時間
      LET g_errlog_arr[l_i].code = g_errparam.code
      LET g_errlog_arr[l_i].message = ls_main_msg
      LET g_errlog_arr[l_i].adv_msg = SFMT("%1%2%3%4%5%6%7%8",l_gzze001_42s,g_errparam.code,l_new_line,l_gzze006_42s,ls_gzze.gzze006,l_new_line,l_sqlerrd2_42s,l_sqlerr)
      LET g_errlog_arr[l_i].sqlerrd2 = l_sqlerr
      LET g_errlog_arr[l_i].gzze006 = ls_gzze.gzze006 CLIPPED
      LET g_errlog_arr[l_i].exeprog = g_errparam.exeprog
      IF g_errparam.coll_vals.getLength() > 0 THEN
         FOR l_j = 1 TO g_errparam.coll_vals.getLength()
            LET g_errlog_arr[l_i].extra[l_j] = g_errparam.coll_vals[l_j]   #額外欄位資訊
         END FOR
      END IF
   END IF

   IF g_err_collect THEN
      #將訊息寫入g_errcollect[n]，不開窗
      #若是訊息匯總模式下，接收額外訊息欄位值
      LET l_i = g_errcollect.getLength() + 1
      LET g_errcollect[l_i].code = g_errparam.code
      LET g_errcollect[l_i].message = ls_main_msg
      LET g_errcollect[l_i].adv_msg = SFMT("%1%2%3%4%5%6%7%8",l_gzze001_42s,g_errparam.code,l_new_line,l_gzze006_42s,ls_gzze.gzze006,l_new_line,l_sqlerrd2_42s,l_sqlerr)
      LET g_errcollect[l_i].sqlerrd2 = l_sqlerr
      LET g_errcollect[l_i].gzze006 = ls_gzze.gzze006 CLIPPED
      LET g_errcollect[l_i].exeprog = g_errparam.exeprog
      IF g_errparam.coll_vals.getLength() > 0 THEN
         FOR l_j = 1 TO g_errparam.coll_vals.getLength()
            LET g_errcollect[l_i].extra[l_j] = g_errparam.coll_vals[l_j]   #額外欄位資訊
         END FOR
      END IF
   ELSE
      IF g_errparam.popup THEN
        OPEN WINDOW w_err WITH FORM cl_ap_formpath("lib","cl_err_s01")
           ATTRIBUTE(STYLE="layoutwin")
        CALL cl_ui_init()
        LET lwin_curr = ui.Window.getCurrent()
        LET lfrm_curr = lwin_curr.getForm()

        #Title可由azzi600 [106] gzcbl004抓出
        #取得SCC紀錄的說明, 圖片名稱.
        LET l_sql = "SELECT gzcbl004,gzcb003 FROM gzcb_t",
                    " LEFT JOIN gzcbl_t ON gzcb001 = gzcbl001 AND gzcb002 = gzcbl002 AND gzcbl003 = ?",
                    " WHERE gzcb001 = '106' AND gzcb002 = ?"
        PREPARE cl_err_pre_01 FROM l_sql
        EXECUTE cl_err_pre_01 USING l_lang,g_errparam.type INTO ls_title,l_gzcb003
        #0:警告warning,1:錯誤error,2:資訊info
        CALL lwin_curr.setText(ls_title)
        LET l_img = "32/" || l_gzcb003 CLIPPED || ".png"
        DISPLAY l_img TO FORMONLY.signal

        IF g_collect_idx > 0 THEN
           LET ls_main_msg = g_errcollect[g_collect_idx].message
           LET l_exeprog = g_errcollect[g_collect_idx].exeprog
           LET ls_gzze006_te = g_errcollect[g_collect_idx].gzze006   #160321-00009#1
           LET l_sqlerr = g_errcollect[g_collect_idx].sqlerrd2       #160321-00009#1
           DISPLAY g_errcollect[g_collect_idx].code TO gzze001
        ELSE
           LET l_exeprog = g_errparam.exeprog
           LET ls_gzze006_te = ls_gzze.gzze006                       #160321-00009#1
           DISPLAY g_errparam.code TO gzze001
           #DISPLAY ls_gzze.gzze006 TO gzze006_te
           #DISPLAY l_sqlerr TO sqlerrd2
        END IF
        DISPLAY ls_main_msg TO gzze003
        #190104-00002#2--start--
        #設定可讀出語音
        IF FGL_GETENV("T100_SPEAKOUT") IS NOT NULL THEN
           IF FGL_GETENV("T100_SPEAKOUT") = "Y" THEN
              LET ls_filename = cl_getenv_gdc_version()
              IF ls_filename.subString(1,3) = "3.1" OR ls_filename.subString(1,3) = "3.2" THEN
                 LET ls_filename = cl_resource_voice_mp3(ls_gzze.gzze003 CLIPPED)
                 LET ls_urlfile = os.Path.basename(ls_filename)
                 IF cl_client_download_file(ls_filename, ls_urlfile) THEN
                    DISPLAY 'INFO:播放:',ls_urlfile
                    CALL ui.Interface.frontCall("standard", "playSound",[ls_urlfile], [])
                    DISPLAY 'INFO:播放結束'
                 END IF
                 LET ls_filename = "rm -rf ",ls_filename
                 RUN ls_filename
              END IF
           END IF
        END IF
       #190104-00002#2--end--        
        #隱藏
        IF cl_null(ls_gzze006_te) THEN   #160321-00009#1
           CALL lfrm_curr.setElementHidden("lbl_gzze006", TRUE)
           CALL lfrm_curr.setElementHidden("formonly.gzze006_te", TRUE)
        ELSE
           DISPLAY ls_gzze006_te TO gzze006_te
        END IF

        IF l_sqlerr = "0" OR cl_null(l_sqlerr) THEN   #160321-00009#1
           CALL lfrm_curr.setElementHidden("lbl_sqlerrd2", TRUE)
           CALL lfrm_curr.setElementHidden("formonly.sqlerrd2", TRUE)
        ELSE
           DISPLAY l_sqlerr TO sqlerrd2
        END IF

        #IF NOT cl_null(ls_gzze.gzze006) THEN
        #   LET li_detail_exist = TRUE
        #END IF

        MENU ""
           #BEFORE MENU
           #   IF NOT li_detail_exist THEN
           #      HIDE OPTION "err_detail"
           #   END IF
           ON ACTION err_detail
              IF li_detail THEN
                 CALL lfrm_curr.setElementHidden("group_cl_err_s01", TRUE)
                 CALL lfrm_curr.setElementImage("err_detail","16/arrow_down.png")
                 LET li_detail = FALSE
              ELSE
                 CALL lfrm_curr.setElementHidden("group_cl_err_s01", FALSE)
                 CALL lfrm_curr.setElementImage("err_detail","16/arrow_up.png")
                 LET li_detail = TRUE
              END IF
           ON ACTION suggest_exe   #建議執行
              LET la_param.prog = ""
              CASE
                 WHEN lc_gzze.gzze005 = ":EXEPROG"   #建議執行作業編號由程式設定
                    LET la_param.prog = l_exeprog
                 WHEN NOT cl_null(lc_gzze.gzze005)
                    LET la_param.prog = lc_gzze.gzze005
              END CASE
              IF NOT cl_null(la_param.prog) THEN
                 LET l_url = cl_ap_url("", util.JSON.stringify(la_param))
                 &ifdef v1  #200109-00024#1 -s-
                 IF FGL_GETENV("GUIMODE") == "GWC" THEN
                    CALL ui.interface.frontCall("standard","launchurl",[l_url, ""],[])
                 ELSE
                 &endif  #200109-00024#1  -e-                 
                    CALL cl_cmdrun(la_param.prog)
                 &ifdef v1  #200109-00024#1 -s-   
                 END IF
                 &endif  #200109-00024#1  -e-
              END IF
#              IF NOT cl_null(lc_gzze.gzze005) THEN
#                 LET la_param.prog = lc_gzze.gzze005
#                 LET l_url = cl_ap_url("", util.JSON.stringify(la_param))
#                 IF FGL_GETENV("GUIMODE") == "GWC" THEN
#                    CALL ui.interface.frontCall("standard","launchurl",[l_url, ""],[])
#                 ELSE
#                    CALL cl_cmdrun(la_param.prog)
#                 END IF
#              END IF

           #聯絡方式
           ON ACTION err_contact   #反應問題   #function cl_err
              CALL cl_help_prog_url()
              
          ON ACTION chk_stack        #170829-00016#1 add
              CALL cl_about_stack()  #170829-00016#1 add   

           #ON ACTION accept  #確定
           #   EXIT MENU
           ON ACTION ok      #確定(有快速鍵)
              EXIT MENU
               
           ON ACTION close
              EXIT MENU
              
           #ON IDLE g_idle_seconds  #200414-00058 add #250526-00007 mark 
              #CALL cl_on_idle()    #200414-00058 add #250526-00007 mark  
              
        END MENU

        CLOSE WINDOW w_err
     ELSE
        IF g_bgjob <> "Y" THEN  #230809-00001#12 add(s)
           #170206-00008#1 mod--s
           #ERROR "(" ,g_errparam.code CLIPPED,")",ls_gzze.gzze003 ATTRIBUTE(BLINK) #230809-00001#12 mark
           IF NOT cl_null(g_errparam.extend) THEN   #出現在開頭的延伸訊息字串
              ERROR "(" ,g_errparam.code CLIPPED,")",g_errparam.extend CLIPPED,' : ',ls_gzze.gzze003 ATTRIBUTE(BLINK)
           ELSE
              ERROR "(" ,g_errparam.code CLIPPED,")",ls_gzze.gzze003 ATTRIBUTE(BLINK)
           END IF
           #170206-00008#1 mod--e
        END IF                  #230809-00001#12 add(e)
     END IF
   END IF

   #還原
   #INITIALIZE g_errparam TO NULL #221214-00035#9 mark
   #221214-00035#9 add(s)
   IF NOT mi_clear_errparam THEN 
      INITIALIZE g_errparam TO NULL
   END IF  
   #221214-00035#9 add(e)
   IF INT_FLAG THEN   #若按視窗右上角的"x",要還原值,避免下一個function誤判
      LET INT_FLAG = FALSE
   END IF
END FUNCTION

################################################################################
# Descriptions...: 判斷是否需要產生SQL錯誤記錄檔
# Memo...........:
# Usage..........: CALL cl_err_chk_setting()
#                  RETURNING 
# Input parameter: 
#                : 
# Return code....: 
#                : 
# Date & Author..: 
# Modify.........: 2014/08/18 By tsai_yen 函式正名
#                  有使用的程式已修改,cl_chk_err_setting() -> cl_err_chk_setting()
#                  cl_set.4gl, adz/4gl/sadzi440_tool_init.4gl
################################################################################
PUBLIC FUNCTION cl_err_chk_setting()
   DEFINE ls_err_log_cmd    STRING
   DEFINE ls_err_log_name   STRING
   DEFINE li_result         STRING
   DEFINE l_gzsz008         LIKE gzsz_t.gzsz008   #參數設定預設值   #160715-00013#1
   DEFINE l_cnt             LIKE type_t.num10     #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #160715-00013#1
   DEFINE l_i               LIKE type_t.num10     #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #160715-00013#1
   DEFINE l_sql             STRING                #160715-00013#1
   DEFINE l_status_t        LIKE type_t.num10     #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #STATUS備份,避免被此函式覆蓋  #160715-00013#1
   DEFINE l_sqlca_t RECORD                        #SQLCA備份,避免被此函式覆蓋   #160715-00013#1
     sqlcode  INTEGER,
     sqlerrm  CHAR(71),
     sqlerrp  CHAR(8),
     sqlerrd  ARRAY[6] OF INTEGER,
     sqlawarn CHAR(7)
   END RECORD

   #備份原本程式的STATUS,SQLCA   #160715-00013#1
   LET l_status_t = STATUS
   TRY
      LET l_sqlca_t.sqlcode  = SQLCA.SQLCODE
      LET l_sqlca_t.sqlerrm  = SQLCA.SQLERRM
      LET l_sqlca_t.sqlerrp  = SQLCA.SQLERRP
      LET l_cnt = SQLCA.SQLERRD.getLength()
      FOR l_i = 1 TO l_cnt
         LET l_sqlca_t.sqlerrd[l_i] = SQLCA.SQLERRD[l_i]
      END FOR
      LET l_sqlca_t.sqlawarn = SQLCA.SQLAWARN
   END TRY

   WHENEVER ERROR CALL cl_err_msg_log

   LET gi_logExist = FALSE
   LET gc_cron_job = 'N'

   IF FGL_GETENV("BGJOB") = '1' THEN
      LET gc_cron_job = 'Y'
   END IF

   #若 強制需要紀錄 或 是背景作業 或 是排程作業 就要進行錯誤紀錄
   IF ( g_need_err_log = 'Y' ) OR ( g_bgjob = 'Y' ) OR ( gc_cron_job = 'Y' ) THEN
      LET ls_err_log_name = cl_err_get_log_name()
      ###160715-00013#1 START ###
      #錯誤訊息LOG檔大小上限(KB)
      LET g_errlog_limit = cl_get_para(g_enterprise,"",'A-SYS-0055')
      IF cl_null(g_errlog_limit) THEN   #azzs010沒設參數設定，就取預設值
         LET l_sql = "SELECT gzsz008 FROM gzsz_t",
                     " WHERE gzsz001='gzsa_t' AND gzsz002='A-SYS-0055'"
         PREPARE cl_err_chk_setting_default FROM l_sql
         EXECUTE cl_err_chk_setting_default INTO l_gzsz008
         IF cl_null(l_gzsz008) THEN
            LET g_errlog_limit = 1024   #1MB
         ELSE
            LET g_errlog_limit = l_gzsz008
         END IF
      END IF

      IF g_errlog_limit <= 0 THEN
         LET g_errlog_limit = NULL
      END IF
      ###160715-00013#1 END ###

      CALL STARTLOG(ls_err_log_name)
      LET gi_logExist = TRUE

      IF NOT os.Path.exists(ls_err_log_name) THEN
         LET gi_no_auth = TRUE
      ELSE
         LET gi_no_auth = FALSE
         IF os.Path.separator() = "/" THEN
            IF os.Path.chrwx(ls_err_log_name CLIPPED,511) THEN
            END IF
         END IF
      END IF
   END IF

   #還原原本程式的STATUS,SQLCA   #160715-00013#1
   LET STATUS = l_status_t
   TRY
      LET SQLCA.SQLCODE = l_sqlca_t.sqlcode
      LET SQLCA.SQLERRM = l_sqlca_t.sqlerrm
      LET SQLCA.SQLERRP = l_sqlca_t.sqlerrp
      FOR l_i = 1 TO l_cnt
         LET SQLCA.SQLERRD[l_i] = l_sqlca_t.sqlerrd[l_i]
      END FOR
      LET SQLCA.SQLAWARN = l_sqlca_t.sqlawarn
   END TRY
END FUNCTION
############################################################
#+ @code
#+ 函式目的
############################################################
PUBLIC FUNCTION cl_err_numchk(err_code)
   DEFINE err_code LIKE gzze_t.gzze001
   DEFINE i        LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10   

   FOR i = 1 TO 7
      IF cl_null(err_code[i,i]) OR err_code[i,i] MATCHES "[-0123456789]" THEN
         CONTINUE FOR
      ELSE
         RETURN FALSE
      END IF
   END FOR
   RETURN TRUE
END FUNCTION
############################################################
#+ @code
#+ 函式目的 紀錄錯誤訊息
#+ @param  none
#+ @return  void
#+ 範例  WHENEVER ERROR CALL cl_err_msg_log
############################################################
PUBLIC FUNCTION cl_err_msg_log()
   DEFINE ls_msg_code       STRING
   DEFINE l_status_t        LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10      #STATUS備份,避免被此函式覆蓋  #160715-00013#1
   DEFINE l_log_name        STRING               #錯誤訊息LOG檔名稱            #160321-00009#1
   
   LET l_status_t = STATUS   #160715-00013#1
 
   IF STATUS=-1109 THEN   #清單與記錄欄位計數不同
      LET ls_msg_code = STATUS
      CALL ERR_QUIT(ls_msg_code)
   END IF
 
   #IF ( g_need_err_log = 'Y' ) OR ( g_bgjob = 'Y' ) OR ( gc_cron_job = 'Y' ) THEN
   IF ( g_need_err_log = 'Y' ) THEN
      IF NOT gi_logExist THEN
         CALL cl_err_chk_setting()
      END IF

      CALL cl_err_chk_log(g_errlog_name,g_errlog_limit,gi_no_auth) RETURNING l_log_name,gi_no_auth   #160715-00013#1
      IF (NOT gi_no_auth) THEN 
         CALL ERRORLOG(NULL)
         CALL ERRORLOG(base.Application.getStackTrace())
      END IF
   END IF
   
   LET STATUS = l_status_t   #160715-00013#1
END FUNCTION
############################################################
#  !勿再使用此FUNCTION!
#+ @code
#+ 函式目的 顯現錯誤訊息.
#+ 範例  若需要替換錯誤訊息內的變數(%1,%2...),則第三個參數要以'|'當作分隔字串.
#                  1.不需替換參數:CALL cl_err_msg(NULL, "asf001", NULL, 5)
#                  2.需替換參數  :CALL cl_err_msg(NULL, "asf001", g_user || "|" || "oea01", 10)
#+ @param  ps_title         STRING     錯誤訊息視窗的Title
#                  ps_err_code      STRING     錯誤訊息代碼
#                  ps_replace_arg   STRING     欲替換的訊息字串(以'|'分隔字串)
#                  pi_idle_sec      SMALLINT   IDLE秒數
############################################################
PUBLIC FUNCTION cl_err_msg(ps_title,ps_err_code,ps_replace_arg,pi_idle_sec)
   DEFINE ps_title         STRING               #錯誤訊息視窗標題
   DEFINE ps_err_code      STRING               #錯誤訊息代碼 (mapping gzze001)
   DEFINE ps_replace_arg   STRING               #替換訊息組合
   DEFINE pi_idle_sec      LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10      #允許閒置的秒數
   
   DEFINE ps_replace_str   STRING
   DEFINE pi_open          LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 

#   DEFINE lwin_curr        ui.Window
#   DEFINE lfrm_curr        ui.Form
#   DEFINE ls_err_sql       STRING
#   DEFINE li_sql_err       LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
#   DEFINE lc_gzze003       LIKE gzze_t.gzze003
#   DEFINE lc_gzze004       LIKE gzze_t.gzze004
#   DEFINE ls_gzze003       STRING
#   DEFINE ls_gzze004       STRING
#   DEFINE ls_main_msg      STRING
#   DEFINE ls_detail_msg    STRING
#   DEFINE ls_title         STRING
#   DEFINE ls_server        STRING            
#   DEFINE ls_context       STRING
#   DEFINE ls_temp_path     STRING
#   DEFINE ls_context_file  STRING
#   DEFINE l_cmd            STRING
#   DEFINE l_filename       STRING
#   DEFINE ls_image         STRING
#   DEFINE li_detail        LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
#   DEFINE li_detail_exist  LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
#   #DEFINE l_42s LIKE gzzd_t.gzzd005 #todo
# 
#   WHENEVER ERROR CALL cl_err_msg_log
#
#   # 暫時轉換
#   LET ps_replace_str = ps_replace_arg
#   LET pi_open = pi_idle_sec
#
#   LET ps_err_code = ps_err_code.trim()
#
#   #訊息代碼為空值時離開
#   IF cl_null(ps_err_code) THEN
#      RETURN
#   END IF
# 
#   #預設語言別為 繁體中文
#   IF cl_null(g_lang) THEN
#      LET g_lang = 0
#   END IF
# 
#   LET ls_err_sql = "SELECT gzze003,gzze004 FROM gzze_t ",
#                    " WHERE gzze001 = '" || ps_err_code || "' AND gzze002 = '" || g_lang || "'"
#   DECLARE lcurs_cl_err_msg CURSOR FROM ls_err_sql
#   OPEN lcurs_cl_err_msg
#   FETCH lcurs_cl_err_msg INTO lc_gzze003,lc_gzze004
#
#   IF (SQLCA.SQLCODE) THEN
#      CASE SQLCA.SQLCODE
#         WHEN 100 #在gzze_t內找不到錯誤代碼所對應的錯誤訊息.
#            LET li_sql_err = TRUE
#            LET lc_gzze003 = "Error code : " || ps_err_code || " not found in gzze_t."
#
#         WHEN -400 #找不到 gzze_t.
#            LET li_sql_err = TRUE
#            LET lc_gzze003 = "Error code : gzze_t not found."
#      END CASE
#   END IF
#   CLOSE lcurs_cl_err_msg
# 
#   IF (ps_replace_str IS NOT NULL) THEN
#      IF (NOT li_sql_err) THEN
#         LET ls_gzze003 = cl_replace_err_msg(lc_gzze003, ps_replace_str)
#         LET ls_gzze004 = cl_replace_err_msg(lc_gzze004, ps_replace_str)
#      END IF
#   ELSE
#      LET ls_gzze003 = lc_gzze003
#      LET ls_gzze004 = lc_gzze004
#   END IF
#   
#   IF NOT cl_null(ls_gzze004) THEN
#      LET li_detail_exist = TRUE
#   END IF
#   
#   #將錯誤訊息記錄至 run log
#   IF (FGL_GETENV("EASYFLOW") = "1" OR FGL_GETENV("SPC") = "1" OR
#      FGL_GETENV("TPGateWayErr") = "1" OR FGL_GETENV("WSBGJOB")) AND 
#      g_gui_type = 0 THEN  
#      display "prog:",g_prog
#      display "error:", ps_title.trim()," ", ps_err_code CLIPPED , " " , ls_gzze003 CLIPPED
#   END IF
# 
#   IF (FGL_GETENV("EASYFLOW")="1" OR FGL_GETENV("SPC")="1" OR FGL_GETENV("TPGateWayErr")="1")
#      AND g_gui_type = 0
#   THEN
#      LET ls_server = FGL_GETENV("FGLAPPSERVER")
#      IF cl_null(ls_server) THEN
#         LET ls_server = FGL_GETENV("FGLSERVER")
#      END IF
#      LET ls_temp_path = FGL_GETENV("TEMPDIR")
#
#      CASE  
#        WHEN FGL_GETENV("EASYFLOW") = "1" 
#          LET l_filename = "aws_efsrv2"
#        WHEN FGL_GETENV("SPC") = "1" 
#          LET l_filename = "aws_spcsrv"
#        WHEN FGL_GETENV("TPGateWayErr") = "1" 
#          LET l_filename = "aws_ttsrv2"
#      END CASE
# 
#      LET ls_context_file = l_filename,"_",ls_server CLIPPED,"_",g_user CLIPPED,"_",g_prog CLIPPED,".txt"
#      LET ls_context_file = os.Path.join(ls_temp_path,ls_context_file)
# 
#      LET ls_context = ps_title.trim(), " ", ps_err_code CLIPPED , " " , ls_gzze003 CLIPPED
#      LET l_cmd = "echo '" || ls_context || "' > " || ls_context_file
#      RUN l_cmd
# 
#      IF os.Path.separator() = "/" THEN 
#         IF os.Path.chrwx(ls_context_file CLIPPED,511) THEN
#         END IF
#      END IF
#   END IF
# 
#   IF ( g_need_err_log = 'Y' ) OR ( g_bgjob = 'Y' ) OR ( gc_cron_job = 'Y' ) THEN
#      IF NOT gi_logExist THEN
#         CALL cl_chk_err_setting()
#      END IF
#       IF (NOT gi_no_auth) THEN
#         CALL ERRORLOG("TIPTOP error message :\n" || ls_gzze003 CLIPPED || "\n")
#      END IF
#      IF (( g_bgjob = 'Y' ) OR ( gc_cron_job = 'Y')) 
#         AND g_gui_type NOT MATCHES "[13]"  THEN 
#         LET gi_err_code = ps_err_code
#         LET gi_err_msg  = ls_gzze003
#         RETURN
#      END IF
#   END IF
# 
#   #可以自行popup訊息, 所以ERROR擺入全文字
#   ERROR "(" ,ps_err_code CLIPPED,")",ls_gzze003 CLIPPED
# 
#   #只有背景執行的程式才不需顯現錯誤訊息.
#   IF (cl_null(g_bgjob) OR g_bgjob != "Y") AND (gc_cron_job != "Y") OR g_gui_type MATCHES "[13]"  THEN
#      #如果指定不開窗, 就只需要顯示ERROR即可
#      IF pi_open THEN
#         LET li_detail = FALSE
# 
#         #調出畫面
#         OPEN WINDOW w_err WITH FORM cl_ap_formpath("lib","cl_err_s01")
#            ATTRIBUTE(STYLE="layoutwin")
#         LET lwin_curr = ui.Window.getCurrent()
#         LET lfrm_curr = lwin_curr.getForm()
#         
#        
#         #設定警示圖片, 順便處理Window Title文字
#         CASE ps_title.toLowerCase()
#            WHEN "warning"
#               LET ls_image = "32/warning.png"
#               LET ls_title = "Warning"
#            WHEN "error"
#               LET ls_image = "32/error.png"
#               LET ls_title = "Error"
#            WHEN "information"
#               LET ls_image = "32/info.png"
#               LET ls_title = "Information"
#            OTHERWISE
#               LET ls_image = "32/warning"
#               LET ls_title = "Warning"
#         END CASE
#         DISPLAY ls_image TO FORMONLY.signal
#
#         #設定Window Title
#         LET ls_title = ls_title," (",ps_err_code CLIPPED,")"
#         CALL lwin_curr.setText(ls_title)
#
#         #顯示主訊息
#         IF (ps_title IS NULL) THEN
#            DISPLAY ls_gzze003 TO gzze003
#            LET ls_main_msg = ls_gzze003 CLIPPED
#         ELSE
#            LET ls_main_msg = ps_title, "\n", ls_gzze003 CLIPPED
#         END IF
#         DISPLAY ls_main_msg TO gzze003
#
#         #整理顯示訊息
#         LET ls_detail_msg = 
#                      "代碼/技術訊息: ",ps_err_code.trim(),"\n",
#                      "建議處理方法: ",ls_gzze004
#
#         DISPLAY ls_detail_msg CLIPPED TO gzze004
# 
#         MENU "" 
#            BEFORE MENU
#               IF NOT li_detail_exist THEN
#                  HIDE OPTION "err_detail"
#               END IF
#            ON ACTION err_detail
#               IF li_detail THEN
#                  CALL lfrm_curr.setFieldHidden("gzze_t.gzze004", TRUE)
#                  CALL lfrm_curr.setElementImage("err_detail","16/arrow_down.png")
#                  LET li_detail = FALSE
#               ELSE
#                  CALL lfrm_curr.setFieldHidden("gzze_t.gzze004", FALSE)
#                  CALL lfrm_curr.setElementImage("err_detail","16/arrow_up.png")
#                  LET li_detail = TRUE
#               END IF
#            #聯絡方式
#            ON ACTION err_contact   #FUNCTION cl_err_msg
#            ON ACTION accept
#               EXIT MENU
#            ON ACTION close
#               EXIT MENU
#            #之後要加入idle控管
#         END MENU
# 
#         CLOSE WINDOW w_err
#      END IF
#   ELSE
#      IF (g_bgjob = "Y") THEN
#         CALL cl_batch_bg_msg_log(ls_gzze003)
#      END IF
#   END IF

END FUNCTION

################################################################################
# Descriptions...: 替換錯誤訊息
# Memo...........:
# Usage..........: CALL cl_err_replace_msg(ps_err_msg)
#                  RETURNING 回传参数
# Input parameter: ps_err_msg      錯誤訊息來源
#                : ps_replace_arg  欲替換的訊息字串(以'|'分隔字串)
# Return code....: l_str_new       替換後的錯誤訊息
# Date & Author..: 2014/05/20 By tsai_yen
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_err_replace_msg(ps_err_msg)
   DEFINE ps_err_msg       STRING
   DEFINE l_i              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_j              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_str            STRING
   DEFINE l_str_new        STRING 

   LET l_str_new = ps_err_msg
   #注意replace的array位置=%後面的變數值, 可能訊息中有多次使用%1的情況
   LET l_j = g_errparam.replace.getLength()
   IF l_j > 0 THEN 
      CALL cl_str_replace_init()   #全部取代
      #%1,%2 ... %19 從大數字%19開始取代,避免把%19誤判成"%1"      
      FOR l_i = l_j TO 1 STEP -1
         LET l_str = l_i
         LET l_str = "%",l_str CLIPPED
         LET l_str_new = cl_str_replace(l_str_new,l_str,g_errparam.replace[l_i])
      END FOR 
   END IF 

   RETURN l_str_new
END FUNCTION

################################################################################
# Descriptions...: 匯總錯誤訊息初始化
# Memo...........:
# Usage..........: CALL cl_err_collect_init()
# Input parameter: 
# Return code....: 
# Date & Author..: 2014/05/27 By tsai_yen
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_err_collect_init()

      LET g_err_collect = TRUE
      LET g_collect_idx = 0
      CALL g_errcollect.clear()   #清空匯總訊息
      IF g_errlog_init THEN
         LET g_errlog_groupid = g_errlog_groupid + 1
      END IF
END FUNCTION

################################################################################
# Descriptions...: 顯示匯總錯誤訊息
# Memo...........:
# Usage..........: CALL cl_err_collect_show()
# Input parameter: 
# Return code....: 
# Date & Author..: 2014/05/27 By tsai_yen
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_err_collect_show()
   #DEFINE l_lang           LIKE gzze_t.gzze002   #語言別
   DEFINE l_err_collect_t  LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #是否要彙整訊息後再列表顯示(備份)
   DEFINE l_i              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_k              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_colname        STRING
   DEFINE l_comment        STRING
   DEFINE lwin_curr        ui.Window         #目前訊息的視窗
   DEFINE lfrm_curr        ui.Form
   DEFINE l_sql            STRING
   DEFINE l_err_name  RECORD
          code       LIKE dzebl_t.dzebl003,   #訊息代碼
          message    LIKE dzebl_t.dzebl003,   #訊息內容[gzze003]
          adv_msg    LIKE dzebl_t.dzebl003,   #進階訊息[gzze006]
          extra_1    LIKE dzebl_t.dzebl003,   #額外欄位資訊
          extra_2    LIKE dzebl_t.dzebl003,   #
          extra_3    LIKE dzebl_t.dzebl003,   #
          extra_4    LIKE dzebl_t.dzebl003,   #
          extra_5    LIKE dzebl_t.dzebl003,   #
          extra_6    LIKE dzebl_t.dzebl003,   #
          extra_7    LIKE dzebl_t.dzebl003,   #
          extra_8    LIKE dzebl_t.dzebl003,   #
          extra_9    LIKE dzebl_t.dzebl003,   #
          extra_10   LIKE dzebl_t.dzebl003,   #
          extra_11   LIKE dzebl_t.dzebl003,   #
          extra_12   LIKE dzebl_t.dzebl003,   #
          extra_13   LIKE dzebl_t.dzebl003,   #
          extra_14   LIKE dzebl_t.dzebl003,   #
          extra_15   LIKE dzebl_t.dzebl003,   #
          extra_16   LIKE dzebl_t.dzebl003,   #
          extra_17   LIKE dzebl_t.dzebl003,   #
          extra_18   LIKE dzebl_t.dzebl003,   #
          extra_19   LIKE dzebl_t.dzebl003,   #
          extra_20   LIKE dzebl_t.dzebl003,   #
          gzze006    LIKE dzebl_t.dzebl003,   #程式人員詳細訊息
          sqlerrd2   LIKE dzebl_t.dzebl003    #SQLCA.SQLERRD[2]
          END RECORD
   DEFINE l_err_cnt              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_extar_cnt            LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_html                 STRING
   DEFINE ls_pid                 STRING
   DEFINE ls_file                STRING
   DEFINE ls_filename            STRING
   DEFINE l_str                  STRING
   DEFINE lc_channel             base.Channel
   DEFINE li_stat                LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_main_hidden_t        LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10    #主頁摺疊備份 for匯出Excel
   #240726-00003#1 -add -s
   DEFINE lb_get_type            LIKE type_t.chr20  
   DEFINE l_arr_len              LIKE type_t.num10
   DEFINE l_arr_cnt              LIKE type_t.num10   
   #240726-00003#1 -add -e

#   #語言別沒有值的時候,預設為E-SYS-2007這個參數的值.參考azzi990中,gzsb_t的設定
#   #ex.使用者帳號不存在,以r.r執行程式,在cl_ap_init處理中,還沒有抓到使用者的語言別時，訊息就完全顯示不出來了
#   IF cl_null(g_lang) THEN
#      CALL cl_get_para(g_enterprise,"","E-SYS-2007") RETURNING l_lang
#   ELSE
#      LET l_lang = g_lang
#   END IF

   CALL g_errcollect_arr.clear()
   LET l_err_cnt = g_errcollect.getLength()
   IF l_err_cnt > 0 THEN
      LET l_extar_cnt = g_coll_title.getLength()
      IF l_extar_cnt > 20 THEN
         LET l_extar_cnt = 20
      END IF

      FOR l_i = 1 TO l_err_cnt
         LET g_errcollect_arr[l_i].code = g_errcollect[l_i].code
         LET g_errcollect_arr[l_i].message = g_errcollect[l_i].message
         LET g_errcollect_arr[l_i].adv_msg = g_errcollect[l_i].adv_msg
         LET g_errcollect_arr[l_i].gzze006 = g_errcollect[l_i].gzze006
         LET g_errcollect_arr[l_i].sqlerrd2 = g_errcollect[l_i].sqlerrd2

         LET l_k = 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_1 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_2 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_3 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_4 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_5 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_6 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_7 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_8 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_9 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_10 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_11 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_12 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_13 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_14 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_15 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_16 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_17 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_18 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_19 = g_errcollect[l_i].extra[l_k]
         END IF
         LET l_k = l_k + 1
         IF l_k <= l_extar_cnt THEN
            LET g_errcollect_arr[l_i].extra_20 = g_errcollect[l_i].extra[l_k]
         END IF
      END FOR

      #背景作業不開窗，將g_errcollect資料寄給背景作業通知人員信箱(結合排程)
      IF g_bgjob != "Y" THEN
         OPEN WINDOW w_err02 WITH FORM cl_ap_formpath("lib","cl_err_s02")
            ATTRIBUTE(STYLE="frm_list")
         CALL cl_ui_init()

         LET lwin_curr = ui.Window.getCurrent()
         LET lfrm_curr = lwin_curr.getForm()
         #CALL lfrm_curr.setElementHidden("s_detail1", FALSE)   #todo 4fd要改成不隱藏
         #CALL lfrm_curr.setElementHidden("grid_1", FALSE)      #todo 4fd要改成不隱藏
         #CALL lfrm_curr.setElementHidden("gr3671", TRUE)
         #CALL lfrm_curr.setElementHidden("gr3672", TRUE)
         #CALL lfrm_curr.setElementHidden("gr3673", TRUE)

         IF l_extar_cnt > 0 THEN
            #若有設定額外的訊息內容（限定20個欄位）, 需先開放額外欄位(以g_coll_title數量), 並設定title
            FOR l_i = 1 TO l_extar_cnt
                LET l_colname = SFMT("formonly.extra_%1",l_i)
                IF NOT cl_null(g_coll_title[l_i]) THEN
                   CALL lfrm_curr.setElementHidden(l_colname, FALSE)
                   CALL lfrm_curr.setElementText(l_colname, g_coll_title[l_i])
                END IF
            END FOR
         END IF

         DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
            DISPLAY ARRAY g_errcollect_arr TO s_detail1.*
               ON ACTION modify_detail
                  INITIALIZE g_errparam TO NULL
                  LET g_collect_idx = ARR_CURR()
                  LET g_errparam.code = g_errcollect_arr[g_collect_idx].code
                  LET g_errparam.sqlerr = g_errcollect_arr[g_collect_idx].sqlerrd2
                  LET g_errparam.popup = TRUE
                  LET l_err_collect_t = g_err_collect   #備份
                  LET g_err_collect = FALSE
                  CALL cl_err()
                  LET g_err_collect = l_err_collect_t   #還原
                  
               ON ACTION btn_exporttoexcel   #匯出Excel
                  LET l_main_hidden_t = g_main_hidden   #備份
                  LET g_main_hidden = 0
                  #240726-00003#1 -add -s
                  LET lb_get_type = cl_get_exporttoexcel_type()
                  DISPLAY "lb_get_type:",lb_get_type
 
                  CASE
                     WHEN lb_get_type = "poi"   #使用poi樣板
                     CALL g_export_node.clear()
                     LET l_arr_len = g_errcollect_arr.getLength()
                     LET g_export_tag[1] = rec_arr_type.create(l_arr_len)
                     LET g_export_tabname[1] = "s_detail1"
                     FOR l_arr_cnt = 1 TO l_arr_len
                        LET g_export_tag[1][l_arr_cnt] = g_errcollect_arr[l_arr_cnt]
                     END FOR
 
                     CALL cl_export_to_excel_getpage()
                     CALL cl_export_poi()
                  OTHERWISE #使用原始樣板
                     #240726-00003#1 -add -e
                     CALL g_export_node.clear()
                     #非browser
                     LET g_export_node[1] = base.typeInfo.create(g_errcollect_arr)
                     LET g_export_id[1]   = "s_detail1"
                     CALL cl_export_to_excel_getpage()
                     CALL cl_export_to_excel()
                  END CASE  #240726-00003#1 -add   
                  
                  LET g_main_hidden = l_main_hidden_t   #還原
                  
            END DISPLAY

            ON ACTION ok      #確定(有快速鍵)
               EXIT DIALOG
            ON ACTION close   #在dialog 右上角 (X)
               EXIT DIALOG
            ON IDLE g_idle_seconds  #200414-00058 add 
               CALL cl_on_idle()    #200414-00058 add  
               
         END DIALOG
         
         CLOSE WINDOW w_err02
      END IF
   END IF

   #還原設定值
   LET g_err_collect = FALSE
   LET g_collect_idx = 0
   CALL g_coll_title.clear()  #匯總訊息欄位Title
   IF INT_FLAG THEN   #若按視窗右上角的"x",要還原值,避免下一個function誤判
      LET INT_FLAG = FALSE
   END IF
END FUNCTION

################################################################################
# Descriptions...: 背景作業訊息log初始化
# Memo...........:
# Usage..........: CALL cl_err_log_init()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 2014/08/18 By tsai_yen
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_err_log_init()
   DEFINE l_needinit   BOOLEAN   #是否需要初始化

   IF g_bgjob = "Y" THEN
      LET l_needinit = FALSE
      
      #只能初始化一次,因為要收集全部的訊息
      IF g_errlog_init = FALSE THEN
         LET l_needinit = TRUE
      END IF
      
      IF l_needinit THEN
         CALL g_errlog_arr.clear()   #清空錯誤訊息log
         LET g_errlog_init = TRUE    #錯誤訊息log初始化
         LET g_errlog_groupid = 0    #訊息群組編號
      END IF
   END IF
END FUNCTION

################################################################################
# Descriptions...: 背景作業訊息log
# Memo...........:
# Usage..........: CALL cl_err_log()
#                  RETURNING l_chk,l_result
# Input parameter: 
#                : 
# Return code....: l_chk         是否有錯誤訊息
#                : l_result      檔案路徑與訊息資料
# Date & Author..: 2014/08/18 By tsai_yen
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_err_log()
   DEFINE l_chk      BOOLEAN             #是否有錯誤訊息
   DEFINE l_result   STRING              #檔案路徑與訊息資料
   DEFINE l_rec      RECORD
          ls_file    STRING,             #檔案路徑
          errlog     type_errlog         #訊息資料
          END RECORD
   DEFINE l_lang           LIKE gzze_t.gzze002   #語言別
   DEFINE l_i              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_j              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_k              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_colname        STRING
   DEFINE l_comment        STRING
   DEFINE l_progname       STRING
   DEFINE l_err_name  RECORD
          logtime    STRING,
          code       LIKE dzebl_t.dzebl003,   #訊息代碼
          message    LIKE dzebl_t.dzebl003,   #訊息內容[gzze003]
          adv_msg    LIKE dzebl_t.dzebl003,   #進階訊息[gzze006]
          extra_1    LIKE dzebl_t.dzebl003,   #額外欄位資訊
          extra_2    LIKE dzebl_t.dzebl003,   #
          extra_3    LIKE dzebl_t.dzebl003,   #
          extra_4    LIKE dzebl_t.dzebl003,   #
          extra_5    LIKE dzebl_t.dzebl003,   #
          extra_6    LIKE dzebl_t.dzebl003,   #
          extra_7    LIKE dzebl_t.dzebl003,   #
          extra_8    LIKE dzebl_t.dzebl003,   #
          extra_9    LIKE dzebl_t.dzebl003,   #
          extra_10   LIKE dzebl_t.dzebl003,   #
          extra_11   LIKE dzebl_t.dzebl003,   #
          extra_12   LIKE dzebl_t.dzebl003,   #
          extra_13   LIKE dzebl_t.dzebl003,   #
          extra_14   LIKE dzebl_t.dzebl003,   #
          extra_15   LIKE dzebl_t.dzebl003,   #
          extra_16   LIKE dzebl_t.dzebl003,   #
          extra_17   LIKE dzebl_t.dzebl003,   #
          extra_18   LIKE dzebl_t.dzebl003,   #
          extra_19   LIKE dzebl_t.dzebl003,   #
          extra_20   LIKE dzebl_t.dzebl003,   #
          gzze006    LIKE dzebl_t.dzebl003,   #程式人員詳細訊息
          sqlerrd2   LIKE dzebl_t.dzebl003    #SQLCA.SQLERRD[2]
          END RECORD
   DEFINE l_err_cnt              LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_extar_cnt            LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10 
   DEFINE l_html                 STRING
   DEFINE ls_pid                 STRING
   DEFINE ls_file                STRING
   DEFINE ls_filename            STRING
   DEFINE l_str                  STRING
   DEFINE lc_channel             base.Channel
   DEFINE l_groupid_t            LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10     #訊息群組編號備份
   DEFINE l_groupid_new          BOOLEAN             #是否為新群組

   LET l_err_cnt = g_errlog_arr.getLength()
   IF l_err_cnt > 0 AND g_errlog_init THEN
      LET l_chk = TRUE

      #語言別沒有值的時候,預設為E-SYS-2007這個參數的值.參考azzi990中,gzsb_t的設定
      #ex.使用者帳號不存在,以r.r執行程式,在cl_ap_init處理中,還沒有抓到使用者的語言別時，訊息就完全顯示不出來了
      IF cl_null(g_lang) THEN
         CALL cl_get_para(g_enterprise,"","E-SYS-2007") RETURNING l_lang
      ELSE
         LET l_lang = g_lang
      END IF

      CALL s_azzi902_get_gzzd("azzi920","lbl_crtdt") RETURNING l_err_name.logtime, l_comment   #資料建立日期
      CALL s_azzi902_get_gzzd("cl_err_s02","lbl_collect_gzze001") RETURNING l_err_name.code, l_comment
      CALL s_azzi902_get_gzzd("cl_err_s02","lbl_collect_gzze003") RETURNING l_err_name.message, l_comment
      CALL s_azzi902_get_gzzd("cl_err_s02","lbl_collect_gzze006") RETURNING l_err_name.adv_msg, l_comment
      CALL cl_get_feldname("gzze006",l_lang) RETURNING l_err_name.gzze006
      CALL s_azzi902_get_gzzd("cl_err_s01","lbl_sqlerrd2") RETURNING l_err_name.sqlerrd2, l_comment
      
      CALL cl_get_progname(g_prog,l_lang,2) RETURNING l_progname
      
      LET l_html = '<html>',
         '<head>',
         '    <meta content="text/html; charset=UTF-8" http-equiv="content-type">',
         '    <title></title>',
         '</head>',
         '<body>',
         l_progname CLIPPED,'<br/>',
         cl_get_username(g_user) CLIPPED,"(",g_user CLIPPED,")"

      FOR l_i = 1 TO l_err_cnt
         IF l_i = 1 THEN
            LET l_groupid_t = g_errlog_arr[l_i].groupid
            LET l_groupid_new = TRUE
         ELSE
            IF l_groupid_t != g_errlog_arr[l_i].groupid THEN
               LET l_groupid_new = TRUE
               LET l_groupid_t = g_errlog_arr[l_i].groupid
            END IF
         END IF

         #Title
         IF l_groupid_new THEN
            LET l_groupid_new = FALSE

            IF l_i > 1 THEN   #結束上一個訊息群組
               LET l_html = l_html CLIPPED,
                  '</table>'
            END IF

            LET l_html = l_html CLIPPED,
               '<br/>',
               '<table border="1" borderColor="black" style="border-collapse:collapse;">',
               '   <tr>',
               '      <td width="80">',l_err_name.logtime CLIPPED,'</td>',   #記錄時間
               '      <td width="80">',l_err_name.code CLIPPED,'</td>',      #訊息代碼
               '      <td width="350">',l_err_name.message CLIPPED,'</td>',   #訊息內容
               '      <td width="150">',l_err_name.adv_msg CLIPPED,'</td>'    #進階訊息

            #額外欄位資訊
            LET l_extar_cnt = g_errlog_arr[l_i].coll_title.getLength()
            IF l_extar_cnt > 0 THEN
               IF l_extar_cnt > 20 THEN
                  LET l_extar_cnt = 20
               END IF
               FOR l_j = 1 TO l_extar_cnt
                   #IF NOT cl_null(g_errlog_arr[l_i].coll_title[l_j]) THEN
                      LET l_html = l_html CLIPPED,
                      '      <td>',g_errlog_arr[l_i].coll_title[l_j] CLIPPED,'</td>'
                   #END IF
               END FOR
            END IF

            LET l_html = l_html CLIPPED,
               '      <td>',l_err_name.gzze006 CLIPPED,'</td>',     #程式人員詳細訊息
               '      <td>',l_err_name.sqlerrd2 CLIPPED,'</td>',
               '   </tr>'
         END IF

         LET l_html = l_html CLIPPED,
            '   <tr>',
            '      <td>',g_errlog_arr[l_i].logtime CLIPPED,'</td>',
            '      <td>',g_errlog_arr[l_i].code CLIPPED,'</td>',
            '      <td>',cl_str_replace(g_errlog_arr[l_i].message, "\n", "<br/>"),'</td>',
            '      <td>',cl_str_replace(g_errlog_arr[l_i].adv_msg, "\n", "<br/>"),'</td>'
         #額外欄位資訊
         IF l_extar_cnt > 0 THEN
            IF l_extar_cnt > 20 THEN
               LET l_extar_cnt = 20
            END IF
            FOR l_j = 1 TO l_extar_cnt
                #IF NOT cl_null(g_errlog_arr[l_i].extra[l_j]) THEN
                   LET l_html = l_html CLIPPED,
                   '      <td>',g_errlog_arr[l_i].extra[l_j] CLIPPED,'</td>'
                #END IF
            END FOR
         END IF

         LET l_html = l_html CLIPPED,
            '      <td>',cl_str_replace(g_errlog_arr[l_i].gzze006, "\n", "<br/>"),'</td>',
            '      <td>',g_errlog_arr[l_i].sqlerrd2 CLIPPED,'</td>',
            '   </tr>'
      END FOR

      LET l_html = l_html CLIPPED,
         '</table>',   #結束上一個訊息群組
         '</body>',
         '</html>'

      LET ls_pid = FGL_GETPID()
      LET l_str = cl_get_current()
      LET l_str = cl_str_replace(l_str, "-", "")
      LET l_str = cl_str_replace(l_str, ":", "")
      LET l_str = cl_str_replace(l_str, ".", "")
      LET l_str = cl_str_replace(l_str, " ", "")
      #$TEMPDIR/errlog_作業編號_ProcessID_時間.html
      LET ls_filename = "errlog_",g_prog CLIPPED,"_",ls_pid CLIPPED,"_",l_str CLIPPED,".html"
      LET ls_file = os.Path.join( FGL_GETENV("TEMPDIR"),ls_filename)
      IF os.Path.exists(ls_file) THEN
         #220930-00015#1 用cat null取代砍檔案
        #IF os.Path.delete(ls_file) THEN END IF   #刪除檔案
         LET l_str = "cat '' > ",ls_file
         RUN l_str
      END IF
      LET lc_channel = base.Channel.create()
      #修改權限,避免由GDC Active登入是tiptop帳號,之後以自己身分會無法刪除
      IF NOT os.Path.chrwx(ls_file,511) THEN   #chmod 777 => 7*8^2 +7*8^1 +7*8^
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = "adz-00174"   #檔案操作%1失敗,請確認%2檔案權限是否正確.
         LET g_errparam.extend = ""
         LET g_errparam.popup = TRUE
         LET g_errparam.replace[1] = "chmod"
         LET g_errparam.replace[2] = ls_file
         CALL cl_err()
      END IF
      CALL lc_channel.openFile(ls_file, "w")
      CALL lc_channel.setDelimiter("")
      CALL lc_channel.write(l_html)

      LET l_rec.ls_file = ls_file
      LET l_rec.errlog = g_errlog_arr
   ELSE
      LET l_chk = FALSE
   END IF

   TRY
      LET l_result = util.JSON.stringify( l_rec )
   CATCH
      LET l_chk = FALSE
   END TRY

   CALL g_errlog_arr.clear()   #清空錯誤訊息log
   LET g_errlog_init = FALSE   #錯誤訊息log初始化
   LET g_errlog_groupid = 0    #訊息群組編號

   RETURN l_chk,l_result
END FUNCTION

################################################################################
# Descriptions...: 限制錯誤訊息LOG檔案大小
# Memo...........: 超過檔案大小上限則把檔名改成*.limit
# Usage..........: CALL cl_err_chk_log(p_log_name,p_errlog_limit,p_no_auth)
#                  RETURNING l_log_name,l_no_auth
# Input parameter: p_log_name     錯誤訊息LOG檔名稱
#                : p_errlog_limit 錯誤訊息LOG檔大小上限(KB)
#                : p_no_auth      是否不可以寫LOG TRUE:不可 FALSE:可
# Return code....: l_log_name     錯誤訊息LOG檔名稱
#                : l_no_auth      是否不可以寫LOG TRUE:不可 FALSE:可
# Date & Author..: 2016/07/15 By tsai_yen No.160715-00013#1
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_err_chk_log(p_log_name,p_errlog_limit,p_no_auth)
   DEFINE p_log_name        STRING                #錯誤訊息LOG檔名稱
   DEFINE p_errlog_limit    LIKE type_t.num15_3   #錯誤訊息LOG檔大小上限(KB)
   DEFINE p_no_auth         LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #是否不可以寫LOG TRUE:不可 FALSE:可
   DEFINE l_log_name        STRING                #錯誤訊息LOG檔名稱
   DEFINE l_no_auth         LIKE type_t.num10  #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #是否不可以寫LOG TRUE:不可 FALSE:可
   DEFINE l_fileszie        INTEGER               #檔案大小   #The value range is from -2,147,483,647 to +2,147,483,647.
   DEFINE l_fileszie_kb     LIKE type_t.num15_3   #檔案大小(KB)
   DEFINE l_status_t        LIKE type_t.num10     #LIKE type_t.num5   #180530-00009#1 mod num5->num10       #STATUS備份,避免被此函式覆蓋ex.DISPLAY會把STATUS變成0
   DEFINE l_msg             STRING
   DEFINE l_str             STRING

   LET l_log_name = p_log_name       #錯誤訊息LOG檔名稱
   LET l_no_auth  = p_no_auth        #是否可以寫LOG

   IF NOT cl_null(p_errlog_limit) AND os.Path.exists(p_log_name) THEN   #沒設定錯誤訊息LOG檔大小上限(KB)，表示無上限
      LET l_status_t = STATUS
      LET l_fileszie = os.Path.size(p_log_name)      #檔案大小bytes 檔案不存在=-1
      LET l_fileszie_kb = l_fileszie / 1024          #檔案大小byte轉KB

      IF l_fileszie_kb >= p_errlog_limit THEN
         IF gi_logExist THEN
            IF (NOT l_no_auth) THEN
               LET l_no_auth = TRUE
               LET l_str = l_fileszie_kb
               LET l_msg = "cl_err_chk_log():",p_log_name CLIPPED," size ",l_str CLIPPED," KB"
               LET l_str = p_errlog_limit
               LET l_msg = l_msg CLIPPED," > ",l_str CLIPPED," KB. Close the log."
               CALL ERRORLOG(l_msg)
               TRY
                  LET l_log_name = p_log_name CLIPPED,".limit"
                  #220930-00015#1 用rename 取代 複製加刪除檔案
                 #IF os.Path.copy(p_log_name,l_log_name) THEN
                  IF os.Path.rename(p_log_name,l_log_name) THEN
                    #IF os.Path.delete(p_log_name) THEN END IF
                  END IF
               END TRY
            END IF
         END IF
      END IF

      LET STATUS = l_status_t
   END IF

   RETURN l_log_name,l_no_auth
END FUNCTION

################################################################################
# Descriptions...: 是否要清空g_errparam
# Memo...........:
# Usage..........: CALL cl_err_g_errparam_clear(pi_clear)
#                  RETURNING 回传参数
# Input parameter: FALSE  清空g_errparam
#                : TRUE   不清空g_errparam
# Return code....: 回传参数变量1   回传参数变量说明1
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_err_g_errparam_clear(pi_clear)
   #221214-00035#9 add(s) 
   DEFINE pi_clear LIKE type_t.num5
   LET mi_clear_errparam = pi_clear
   #221214-00035#9 add(e) 
END FUNCTION

 
{</section>}
 
