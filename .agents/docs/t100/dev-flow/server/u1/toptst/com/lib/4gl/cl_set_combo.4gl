#該程式未解開Section, 採用最新樣板產出!
#該程式為freestyle程式!
{<section id="cl_set_combo.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0023(1900-01-01 00:00:00), PR版次:0023(2024-06-04 15:01:45)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000699
#+ Filename...: cl_set_combo
#+ Description: 調整COMBOBOX選項功能
#+ Creator....: 01258(2013-08-16 10:03:30)
#+ Modifier...: 00000 -SD/PR- 00824
 
{</section>}
 
{<section id="cl_set_combo.global" type="s" >}
#應用 p00 樣板自動產生(Version:6)
#add-point:填寫註解說明 name="main.memo"
#160525-00015#1 2016/05/25 by jrg542 cl_set_combo.4gl 增加cl_set_combo_scc_exclude()
#160818-00016#1 2016/08/18 by jrg542 修正行業別下拉式選單 只能是stus = 'Y'
#160822-00034#1 2016/08/24 by jrg542 lang要存在cl_ap_avaliable_lang才可以拿來用
#160822-00034#1 2016/08/30 by jrg542 取消 lib 內的星號
#160930-00007#1 2016/09/30 by jrg542 修正 選擇語言別資料 下拉式選單
#160930-00038#1 2016/10/04 by jrg542 修正 cl_set_combo內的PUBLIC FUNCTION cl_set_combo_dlang 不可以直接拿註冊介面語系來用，應該是取到介面語系之後，在轉去gzzy001 撈出對應的 gzzy003 組合出來，注意會有重複的要自行濾除
#170101-00001#1 2017/01/01 by hjwang 調整cl_set_combo
#170103-00045#1 2017/01/04 by hjwang 調整cl_set_combo_lang/cl_set_combo_dlang,新增cl_set_combo_azzi060
#170209-00031#1 2017/02/09 by jrg542 修正 cl_set_combo_scc_exclude()  關閉錯的 cursor
#171225-00046#1 2017/12/25 by 01856  修正 cl_set_combo 切換據點改呼叫 cl_auth_get_user_site_for_trans
#171227-00047#1 2017/12/27 by 08146  增加 cl_set_combo_open_combo 可連動式 comboBox
#171227-00047#1 2018/01/08 by 08146  選擇資料庫編號ComboBox選項 濾除 'ds' 
#180507-00044#1 2018/05/07 by 01856  軟代需求環境變數T100DEBUG>=6來判斷是否要在run time show hint SCC資訊, 例如cmt_xmda005,scc=2501.
#180808-00068#1 2018/08/08 by 01856  azzi060設置了無效的語言別，在aooi030多語言維護時下拉選項有空白
#180907-00006#1 2018/09/07 by 01856  dsstd 要可以在azzi500 顯示但不能挑選
#200713-00033#1 2020/07/13 by 02667  行為優化
#220817-00017#1 2022/09/02 by 00845  cl_set_combo_scc可以用加號CALL cl_set_combo_scc('b_xmbt007','3084+20002')
#240221-00009#3 2024/06/04 By 00824  修正自訂語系的combobox選單，應與標準語系一樣，呈現語系代碼
#end add-point
#add-point:填寫註解說明(客製用) name="main.memo_customerization"

#end add-point
#(ver:6) ---start---
#add-point:填寫註解說明(行業用) name="global.memo_industry"

#end add-point
#(ver:6) --- end ---
 
IMPORT os
#add-point:增加匯入項目 name="main.import"

#end add-point
 
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"
#add-point:增加匯入變數檔 name="global.inc"
GLOBALS
   DEFINE g_notneed_labeltag   BOOLEAN
   DEFINE mi_return_array      BOOLEAN
END GLOBALS
DEFINE mi_show_lang_init_directly  LIKE type_t.num5  #0:關掉被disable的 1:顯示全部註冊 2:顯示全部註冊+自定義 #170101-00001#1
DEFINE g_gzca001                   STRING   #LIKE  gzca_t.gzca001   #180507-00044#1  add
#end add-point
 
{</section>}
 
{<section id="cl_set_combo.free_style_variable" type="s" >}
#add-point:free_style模組變數(Module Variable) name="free_style.variable"

#end add-point
 
{</section>}
 
{<section id="cl_set_combo.global_variable" type="s" >}
#add-point:自定義模組變數(Module Variable) name="global.variable"

#end add-point
 
{</section>}
 
{<section id="cl_set_combo.other_dialog" type="s" >}

 
{</section>}
 
{<section id="cl_set_combo.other_function" readonly="Y" type="s" >}
############################################################
#+ @code
#+ 函式目的  動態設定有選擇SCC資料的ComboBox選項
#+ @param    ps_field_name  STRING
############################################################
PUBLIC FUNCTION cl_set_combo_scc(ps_field_name,ps_gzca001)
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_field_name  STRING
   DEFINE pc_gzca001     LIKE gzca_t.gzca001      #系統分類碼
   DEFINE ps_gzca001     STRING                   #系統分類碼 220817-00017#1
   DEFINE lt_token       base.StringTokenizer
   DEFINE pc_gzcb002     LIKE gzcb_t.gzcb002      #系統分類值
   DEFINE pc_gzcbl004    LIKE gzcbl_t.gzcbl004    #說明
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt LIKE type_t.num5

   WHENEVER ERROR CALL cl_err_msg_log

   #220817-00017#1 傳入的SCC號碼可能是組裝起來的,利用token切割
   LET lt_token = base.StringTokenizer.create(ps_gzca001, "+")
   CALL pa_array.clear()
   WHILE lt_token.hasMoreTokens()  
      LET pc_gzca001 = lt_token.nextToken()
      
   #減少異動, 下方不做新縮排 220817-00017#1
   SELECT gzca001 INTO pc_gzca001 FROM gzca_t
    WHERE gzca001 = pc_gzca001 AND gzcastus = "Y"

   IF NOT cl_null(pc_gzca001) THEN
      DECLARE p_scc_item_cs CURSOR FOR
       SELECT gzcb002, gzcbl004
         FROM gzcb_t LEFT JOIN gzcbl_t ON gzcb002 = gzcbl002
                                      AND gzcb001 = gzcbl001
                                      AND gzcb001 = pc_gzca001
                                      AND gzcbl003 = g_dlang
        WHERE gzcb001 IN (SELECT gzcb001
                            FROM gzcb_t
                           WHERE gzcb001 = pc_gzca001)
        ORDER BY gzcb012
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "lib-00068"
         LET g_errparam.extend = "gzcb_t"
         LET g_errparam.popup = TRUE
         CALL cl_err()
      ELSE
         #將選項填入陣列
         LET li_cnt = 1
         #220817-00017#1 調整編號
         IF pa_array.getLength() > 0 THEN
            LET li_cnt = pa_array.getLength() + 1
         END IF

         FOREACH p_scc_item_cs INTO pc_gzcb002, pc_gzcbl004
            LET pa_array[li_cnt].value = pc_gzcb002 CLIPPED
            IF NOT g_notneed_labeltag THEN
               LET pa_array[li_cnt].label_tag = pc_gzcb002 CLIPPED
            END IF
            LET pa_array[li_cnt].label = pc_gzcbl004 CLIPPED
            LET li_cnt = li_cnt + 1
         END FOREACH
        #CALL cl_set_combo_detail(ps_field_name, pa_array)  #移動到最後再呼叫
      END IF
      CLOSE p_scc_item_cs
      FREE p_scc_item_cs
   END IF

   LET g_gzca001 = ""    #180507-00044#1    add
   END WHILE

   LET g_gzca001 = ps_gzca001    #180507-00044#1   add
   CALL cl_set_combo_detail(ps_field_name, pa_array)  #移動到最後再呼叫

   IF mi_return_array THEN
      LET mi_return_array = FALSE
      RETURN pa_array
   END IF
END FUNCTION

################################################################################
# Descriptions...: 動態設定有選擇ACC資料的ComboBox選項
# Memo...........:
# Usage..........: cl_set_combo_acc(ps_field_name,pc_oocq001)
#                  RETURNING pa_array
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
################################################################################
PUBLIC FUNCTION cl_set_combo_acc(ps_field_name,pc_oocq001)
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_field_name  STRING
   DEFINE pc_oocq001     LIKE oocq_t.oocq001      #系統分類碼
   DEFINE pc_oocq002     LIKE oocq_t.oocq002      #系統分類值
   DEFINE pc_oocql004    LIKE oocql_t.oocql004    #說明
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt LIKE type_t.num5

   WHENEVER ERROR CALL cl_err_msg_log

   SELECT DISTINCT oocq001 INTO pc_oocq001 FROM oocq_t
    WHERE oocq001 = pc_oocq001 
     AND oocqent = g_enterprise                                     #180507-00044#1 add

   IF NOT cl_null(pc_oocq001) THEN
      DECLARE p_acc_item_cs CURSOR FOR
       SELECT oocq002, oocql004
         FROM oocq_t LEFT JOIN oocql_t ON oocq002 = oocql002
                                      AND oocq001 = oocql001
                                      AND oocq001 = pc_oocq001
                                      AND oocql003 = g_dlang                                                                     
        WHERE oocq001 = pc_oocq001 AND oocqstus = "Y" 
         AND oocqent = oocqlent         #180507-00044#1 add 
         AND oocqent =  g_enterprise    #180507-00044#1 add   
        ORDER BY oocq002
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "lib-00068"
         LET g_errparam.extend = "oocq_t"
         LET g_errparam.popup = TRUE
         CALL cl_err()
      ELSE
         #將選項填入陣列
         LET li_cnt = 1
         FOREACH p_acc_item_cs INTO pc_oocq002, pc_oocql004
            LET pa_array[li_cnt].value = pc_oocq002 CLIPPED
            IF NOT g_notneed_labeltag THEN
               LET pa_array[li_cnt].label_tag = pc_oocq002 CLIPPED
            END IF
            LET pa_array[li_cnt].label = pc_oocql004 CLIPPED
            LET li_cnt = li_cnt + 1
         END FOREACH
         CALL cl_set_combo_detail(ps_field_name, pa_array)
      END IF
      CLOSE p_acc_item_cs
      FREE p_acc_item_cs
   END IF
   
   IF mi_return_array THEN
      LET mi_return_array = FALSE
      RETURN pa_array
   END IF

END FUNCTION
############################################################
#+ @code
#+ 函式目的  動態設定有選擇模組資料的ComboBox語言選項
#+ @param    ps_field_name  STRING
#+ @param    pi_type        NUMBER(5)  pi_type = 1 時輸出大寫
############################################################
PUBLIC FUNCTION cl_set_combo_module(ps_field_name,pi_type)
   DEFINE ps_field_name  STRING
   DEFINE pi_type        LIKE type_t.num5
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_sql         STRING
   DEFINE pi_i           LIKE type_t.num5
   #DEFINE pc_gzzj        RECORD LIKE gzzj_t.*
   #160822-00034 #1 --start
   DEFINE pc_gzzj        RECORD 
      gzzj001   LIKE  gzzj_t.gzzj001, 
      gzzj002   LIKE  gzzj_t.gzzj002,
      gzzj003   LIKE  gzzj_t.gzzj003,
      gzzjownid LIKE  gzzj_t.gzzjownid, 
      gzzjowndp LIKE  gzzj_t.gzzjowndp, 
      gzzjcrtid LIKE  gzzj_t.gzzjcrtid, 
      gzzjcrtdp LIKE  gzzj_t.gzzjcrtdp, 
      gzzjcrtdt LIKE  gzzj_t.gzzjcrtdt, 
      gzzjmodid LIKE  gzzj_t.gzzjmodid, 
      gzzjmoddt LIKE  gzzj_t.gzzjmoddt, 
      gzzjstus  LIKE  gzzj_t.gzzjstus  
      END RECORD 
   #160822-00034 #1 --end   
   DEFINE ls_gzzj001     STRING
   DEFINE ls_gzze003_b   LIKE gzze_t.gzze003
   DEFINE ls_gzze003_c   LIKE gzze_t.gzze003
   DEFINE ls_gzze003_d   LIKE gzze_t.gzze003
   DEFINE ls_gzzol003    LIKE gzzol_t.gzzol003
   
   # 取出所有現行模組編號
   LET ps_sql = "SELECT gzzj001,gzzj002,gzzj003,gzzjownid,gzzjowndp,",
                "       gzzjcrtid,gzzjcrtdp,gzzjcrtdt,gzzjmodid,gzzjmoddt,",
                "       gzzjstus FROM gzzj_t ORDER BY gzzj001"                       

   DECLARE p_module_item_cs CURSOR FROM ps_sql

   LET ps_values=''
   LET ps_items=''

   SELECT gzze003 INTO ls_gzze003_b FROM gzze_t
    WHERE gzze001 = "lib-488"
      AND gzze002 = g_lang

   SELECT gzze003 INTO ls_gzze003_c FROM gzze_t
    WHERE gzze001 = "lib-486"
      AND gzze002 = g_lang

   SELECT gzze003 INTO ls_gzze003_d FROM gzze_t
    WHERE gzze001 = "lib-487"
      AND gzze002 = g_lang

   #FOREACH p_module_item_cs INTO pc_gzzj.*
   FOREACH p_module_item_cs INTO pc_gzzj.gzzj001,pc_gzzj.gzzj002,pc_gzzj.gzzj003,pc_gzzj.gzzjownid,pc_gzzj.gzzjowndp,
                                 pc_gzzj.gzzjcrtid,pc_gzzj.gzzjcrtdp,pc_gzzj.gzzjcrtdt,pc_gzzj.gzzjmodid,pc_gzzj.gzzjmoddt,
                                 pc_gzzj.gzzjstus                                 
      IF pi_type = 1 THEN
         LET ps_values = ps_values,UPSHIFT(pc_gzzj.gzzj001) CLIPPED,","
      ELSE
         LET ps_values = ps_values,pc_gzzj.gzzj001 CLIPPED,","
      END IF
      
      # 取歸屬模組名稱
      SELECT gzzol003 INTO ls_gzzol003 FROM gzzol_t
       WHERE gzzol001 = pc_gzzj.gzzj003
         AND gzzol002 = g_lang

      LET ls_gzzj001 = pc_gzzj.gzzj001

      # 組合模組的顯示名稱
      # 1. ERP目錄下 -> A開頭:標準模組
      #              -> B開頭:行業模組
      #              -> C開頭:客製標準模組
      #              -> D開頭:客製行業模組
      #              -> E開頭:客製模組
      # 2. COM目錄下 -> LIB、SUB、QRY、WSS、... -> 標準共用模組
      #              -> B開頭:行業共用模組
      #              -> C開頭:客製共用模組
      #              -> D開頭:行業客製共用模組
      #              -> E開頭:客製共用模組
      CASE
         WHEN pc_gzzj.gzzj002 = "COM" AND ls_gzzj001.subString(1,1) = "B"   # 行業共用模組
            LET ps_items = ps_items,pc_gzzj.gzzj001,":",ls_gzze003_b,ls_gzzol003 CLIPPED,","

         WHEN ls_gzzj001.subString(1,1) = "C"   # 客製標準模組
            LET ps_items = ps_items,pc_gzzj.gzzj001,":",ls_gzze003_c,ls_gzzol003 CLIPPED,","

         WHEN ls_gzzj001.subString(1,1) = "D"   # 行業別客製模組
            LET ps_items = ps_items,pc_gzzj.gzzj001,":",ls_gzze003_d,ls_gzzol003 CLIPPED,","

         OTHERWISE   # 註冊模組
            LET ps_items = ps_items,pc_gzzj.gzzj001,":",ls_gzzol003 CLIPPED,","
      END CASE
   END FOREACH

   LET pi_i = ps_values.getLength()
   LET ps_values = ps_values.subString(1,pi_i-1)
   LET pi_i = ps_items.getLength()
   LET ps_items = ps_items.subString(1,pi_i-1)

   CALL cl_set_combo_items(ps_field_name, ps_values, ps_items)
END FUNCTION

################################################################################
#+ @code
#+ 函式目的  動態設定顯示所有註冊模組資料的ComboBox語言選項
#+ @param    ps_field_name  STRING     欄位名稱
#+ @param    pi_type        NUMBER(5)  pi_type = 1 時輸出大寫
################################################################################
PUBLIC FUNCTION cl_set_combo_module_reg(ps_field_name,pi_type)
   DEFINE ps_field_name  STRING
   DEFINE pi_type        LIKE type_t.num5
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_sql         STRING
   DEFINE pi_i           LIKE type_t.num5
   DEFINE pc_gzzo        RECORD 
          gzzo001        LIKE gzzo_t.gzzo001,
          gzzol003       LIKE gzzol_t.gzzol003
                         END RECORD
   
   # 取出所有註冊模組編號及名稱
   LET ps_sql = "SELECT gzzo001,t1.gzzol003 FROM gzzo_t", 
                " LEFT JOIN gzzol_t t1 ON t1.gzzol001 = gzzo001 AND t1.gzzol002 = '",g_lang,"'",
                " ORDER BY gzzo001"

   DECLARE p_module_reg_item_cs CURSOR FROM ps_sql

   LET ps_values=''
   LET ps_items=''

   FOREACH p_module_reg_item_cs INTO pc_gzzo.*
      IF pi_type = 1 THEN
         LET ps_values = ps_values,UPSHIFT(pc_gzzo.gzzo001) CLIPPED,","
      ELSE
         LET ps_values = ps_values,pc_gzzo.gzzo001 CLIPPED,","
      END IF

      LET ps_items = ps_items,pc_gzzo.gzzo001,":",pc_gzzo.gzzol003 CLIPPED,","
   END FOREACH

   LET pi_i = ps_values.getLength()
   LET ps_values = ps_values.subString(1,pi_i-1)
   LET pi_i = ps_items.getLength()
   LET ps_items = ps_items.subString(1,pi_i-1)

   CALL cl_set_combo_items(ps_field_name, ps_values, ps_items)
   CLOSE p_module_reg_item_cs
   FREE p_module_reg_item_cs
END FUNCTION
############################################################
#+ @code
#+ 函式目的  動態設定時區的ComboBox選項
#+ @param    ps_fieldname  STRING
############################################################
PUBLIC FUNCTION cl_set_combo_tzone(pc_fieldname)
   DEFINE pc_fieldname STRING
   DEFINE ls_sql       STRING
   DEFINE lc_gzot001   LIKE gzot_t.gzot001
   DEFINE lc_gzot002   LIKE gzot_t.gzot002
   DEFINE lc_gzot003   LIKE gzot_t.gzot003
   DEFINE ls_value     STRING
   DEFINE ls_desc      STRING
      
   LET ls_sql = "SELECT DISTINCT gzot001,gzot002,gzot003 FROM gzot_t ",
                " ORDER BY gzot001 "

   PREPARE gzot_pre FROM ls_sql
   DECLARE gzot_curs CURSOR FOR gzot_pre
   FOREACH gzot_curs INTO lc_gzot001,lc_gzot002,lc_gzot003
      LET ls_value = lc_gzot002 CLIPPED,",",ls_value
      LET ls_desc = lc_gzot001 CLIPPED,"(",lc_gzot003 CLIPPED,"),",ls_desc
   END FOREACH

   CALL cl_set_combo_items(pc_fieldname,ls_value.subString(1,ls_value.getLength()-1),ls_desc.subString(1,ls_desc.getLength()-1))
   CLOSE gzot_pre
   FREE gzot_pre
END FUNCTION

################################################################################
#+ @code
#+ 函式目的  動態設定顯示企業的ComboBox選項
#+ @param    ps_field_name  STRING
################################################################################
PUBLIC FUNCTION cl_set_combo_ent(ps_field_name)
   DEFINE ps_field_name  STRING
   DEFINE pc_gzou001     LIKE gzou_t.gzou001
   DEFINE pc_gzoul003    LIKE gzoul_t.gzoul003
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt LIKE type_t.num5

   WHENEVER ERROR CALL cl_err_msg_log

   DECLARE gzouitem_cs CURSOR FOR
    SELECT gzou001 FROM gzou_t
     WHERE gzoustus = "Y"
     ORDER BY gzou001
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "lib-00069"
      LET g_errparam.extend = "gzou_t"
      LET g_errparam.popup = TRUE
      CALL cl_err()
      RETURN
   END IF

   #將選項填入陣列
   LET li_cnt = 1
   FOREACH gzouitem_cs INTO pc_gzou001
      LET pa_array[li_cnt].value = pc_gzou001 CLIPPED
      SELECT gzoul003 INTO pc_gzoul003 FROM gzoul_t 
       WHERE gzoul001 = pc_gzou001 AND gzoul002 = g_lang
      LET pa_array[li_cnt].label = "(",pc_gzou001 USING "<<<<<",")",pc_gzoul003 CLIPPED
      LET li_cnt = li_cnt + 1
   END FOREACH
   CALL cl_set_combo_detail(ps_field_name, pa_array)
   CLOSE gzouitem_cs
   FREE gzouitem_cs
END FUNCTION
############################################################
#+ @code
#+ 函式目的  動態設定有選擇SCC資料的ComboBox選項
#+ @param    ps_field_name  STRING
############################################################
PUBLIC FUNCTION cl_set_combo_scc_part(ps_field_name,pc_gzca001,ls_token)
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_field_name  STRING
   DEFINE pc_gzca001     LIKE gzca_t.gzca001      #系統分類碼
   DEFINE pc_gzcb002     LIKE gzcb_t.gzcb002      #系統分類值
   DEFINE pc_gzcbl004    LIKE gzcbl_t.gzcbl004    #說明
   DEFINE ls_token       STRING
   DEFINE l_token        base.StringTokenizer
   DEFINE li_pos         LIKE type_t.num5
   DEFINE li_cnt         LIKE type_t.num5
   DEFINE l_array  DYNAMIC ARRAY OF STRING
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD

   WHENEVER ERROR CALL cl_err_msg_log

   #優先處理 token
   LET l_token = base.StringTokenizer.create(ls_token,",")
   LET li_cnt = 1
   WHILE l_token.hasMoreTokens()
      LET l_array[li_cnt] = l_token.nextToken()
      LET li_cnt = li_cnt + 1
   END WHILE

   SELECT gzca001 INTO pc_gzca001 FROM gzca_t
    WHERE gzca001 = pc_gzca001 AND gzcastus = "Y"
    
   LET g_gzca001 = pc_gzca001    #180507-00044#1   add   

   IF NOT cl_null(pc_gzca001) THEN
      DECLARE p_scc_itemp_cs CURSOR FOR
       SELECT gzcb002, gzcbl004
         FROM gzcb_t LEFT JOIN gzcbl_t ON gzcb002 = gzcbl002
                                      AND gzcb001 = gzcbl001
                                      AND gzcb001 = pc_gzca001
                                      AND gzcbl003 = g_dlang
        WHERE gzcb001 IN (SELECT gzcb001
                            FROM gzcb_t
                           WHERE gzcb001 = pc_gzca001)
        ORDER BY gzcb012 
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "lib-00068"
         LET g_errparam.extend = "gzcb_t"
         LET g_errparam.popup = TRUE
         CALL cl_err()
      ELSE
         LET ps_values = ''
         LET ps_items = ''

         #將選項填入陣列
         LET li_cnt = 1
         FOREACH p_scc_itemp_cs INTO pc_gzcb002, pc_gzcbl004
            FOR li_pos = 1 TO l_array.getLength()
               IF l_array[li_pos] = pc_gzcb002 THEN
                  LET pa_array[li_cnt].value = pc_gzcb002 CLIPPED
                  IF NOT g_notneed_labeltag THEN
                     LET pa_array[li_cnt].label_tag = pc_gzcb002 CLIPPED
                  END IF
                  #LET pa_array[li_cnt].label_tag = pc_gzcb002 CLIPPED
                  LET pa_array[li_cnt].label = pc_gzcbl004 CLIPPED
                  LET li_cnt = li_cnt + 1
                  CONTINUE FOREACH
               END IF
            END FOR
         END FOREACH
         CALL cl_set_combo_detail(ps_field_name, pa_array)
      END IF
      CLOSE p_scc_itemp_cs
      FREE p_scc_itemp_cs
   END IF
   LET g_gzca001 = ""   #180507-00044#1   add
END FUNCTION
############################################################
#+ @code
#+ 函式目的  動態設定有行業別資料的ComboBox選項
#+ @param    pc_fieldname  STRING
############################################################
PUBLIC FUNCTION cl_set_combo_industry(pc_fieldname)
   DEFINE pc_fieldname STRING
   DEFINE ls_sql       STRING
   DEFINE lc_gzoi001   LIKE gzoi_t.gzoi001
   DEFINE lc_gzoi002   LIKE gzoi_t.gzoi002
   DEFINE ls_value     STRING
   DEFINE ls_desc      STRING
      
   #LET ls_sql = "SELECT DISTINCT gzoi001,gzoi002 FROM gzoi_t "
   LET ls_sql = "SELECT DISTINCT gzoi001,gzoi002 FROM gzoi_t WHERE gzoistus = 'Y' " #160818-00016 

   PREPARE gzoi_pre FROM ls_sql
   DECLARE gzoi_curs CURSOR FOR gzoi_pre
   FOREACH gzoi_curs INTO lc_gzoi001,lc_gzoi002
      LET ls_value = lc_gzoi001 CLIPPED,",",ls_value
      LET ls_desc = lc_gzoi001 CLIPPED," : ",lc_gzoi002 CLIPPED,",",ls_desc
   END FOREACH
   CALL cl_set_combo_items(pc_fieldname,ls_value.subString(1,ls_value.getLength()-1),ls_desc.subString(1,ls_desc.getLength()-1))
   CLOSE gzoi_pre
   FREE gzoi_pre
END FUNCTION
############################################################
#+ @code
#+ 函式目的  動態設定有選擇語言別資料的ComboBox語言選項
#+           unique[註冊且生效的gzzy003+自定義生效]
#+ @param    ps_field_name  STRING
#+ @Modify  #170103-00045#1
############################################################
PUBLIC FUNCTION cl_set_combo_dlang(ps_field_name)
   DEFINE ps_field_name  STRING
   DEFINE pc_gzzy001     LIKE gzzy_t.gzzy001
   DEFINE pc_gzzy002     LIKE gzzy_t.gzzy002
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt LIKE type_t.num5
   DEFINE li_cnt2 LIKE type_t.num5
   DEFINE ls_lang  STRING  
   DEFINE la_arr_lang DYNAMIC ARRAY OF RECORD
             lc_gzzy001  LIKE gzzy_t.gzzy001,
             lc_gzzy002  LIKE gzzy_t.gzzy002
                  END RECORD   
   DEFINE lc_gzzy003     LIKE gzzy_t.gzzy003
   DEFINE la_gzzy003 DYNAMIC ARRAY OF RECORD
             lc_gzzy003  LIKE gzzy_t.gzzy001,
             lc_gzzy002  LIKE gzzy_t.gzzy002
                  END RECORD
   DEFINE lc_gzor001     LIKE gzor_t.gzor001
   DEFINE lc_gzor004     LIKE gzor_t.gzor004
   DEFINE li_pos         LIKE type_t.num5

   WHENEVER ERROR CALL cl_err_msg_log

   #CALL cl_set_combo_lang_init(ps_field_name) #160822-00034#1
   #160930-00038 start
   LET ls_lang = cl_ap_avaliable_lang()
   CALL cl_set_combo_token(ls_lang) RETURNING la_arr_lang  #取得註冊語系

   #去gzzy001 撈出對應的 gzzy003 組合出來
   FOR li_cnt = 1 TO la_arr_lang.getLength()
     SELECT gzzy003 INTO la_gzzy003[li_cnt].lc_gzzy003 FROM gzzy_t  #此處指的是資料多語言,因此為gzzy003
      WHERE gzzystus = 'Y' AND gzzy001 = la_arr_lang[li_cnt].lc_gzzy001
      ORDER BY gzzy003
   END FOR  

   #比對重複的語系
   FOR li_cnt = 1 TO la_gzzy003.getLength()
       FOR li_cnt2 = 1 TO la_gzzy003.getLength()
           #自己跟自己不比
           IF li_cnt = li_cnt2 THEN 
              CONTINUE FOR 
           END IF 
           IF la_gzzy003[li_cnt].lc_gzzy003 = la_gzzy003[li_cnt2].lc_gzzy003 THEN 
              #刪除重複語系
              CALL la_gzzy003.deleteElement(li_cnt2)
              LET li_cnt2 = 1
              CONTINUE FOR 
           END IF
           #180808-00068#1--start--
           #刪除NULL語系           
           IF cl_null(la_gzzy003[li_cnt2].lc_gzzy003) THEN
              CALL la_gzzy003.deleteElement(li_cnt2)
              LET li_cnt2 = 1
              CONTINUE FOR               
           END IF
           #180808-00068#1--end--           
       END FOR
   END FOR 

   #放入下拉式選單
   FOR li_cnt = 1 TO la_gzzy003.getLength()
       #取出說明
       SELECT gzzy002 INTO la_gzzy003[li_cnt].lc_gzzy002 FROM gzzy_t 
        WHERE gzzy001 = la_gzzy003[li_cnt].lc_gzzy003
       
       IF SQLCA.SQLCODE THEN
          LET pa_array[li_cnt].label = la_gzzy003[li_cnt].lc_gzzy003
       ELSE
          LET pa_array[li_cnt].label = la_gzzy003[li_cnt].lc_gzzy002 CLIPPED
       END IF
       LET pa_array[li_cnt].value = la_gzzy003[li_cnt].lc_gzzy003 CLIPPED
   END FOR

   #170103-00045#1   -start
   #填寫自定義項目
   DECLARE p_dlang_gzor_cs CURSOR FOR
    SELECT gzor001, gzor004 FROM gzor_t WHERE gzorstus = 'Y'
     ORDER BY gzor001
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "lib-00069"
      LET g_errparam.extend = "gzor_t"
      LET g_errparam.popup = TRUE
      CALL cl_err()
   ELSE
      #將自定義選項填入陣列
      FOREACH p_dlang_gzor_cs INTO lc_gzor001,lc_gzor004
         FOR li_cnt = 1 TO pa_array.getLength()
            IF pa_array[li_cnt].value = lc_gzor001 THEN
               CONTINUE FOREACH
            END IF
         END FOR
         LET li_pos = pa_array.getLength()+1
         LET pa_array[li_pos].value = lc_gzor001 CLIPPED
         LET pa_array[li_pos].label = lc_gzor004 CLIPPED
      END FOREACH
   END IF
   CLOSE p_dlang_gzor_cs
   FREE p_dlang_gzor_cs
   
   
   CALL cl_set_combo_detail(ps_field_name, pa_array)
   #170103-00045#1   -end
   #160930-00038 end
#160822-00034 #1 start
#   DECLARE p_dlang_item_cs CURSOR FOR
#    SELECT DISTINCT gzzy003 FROM gzzy_t    #此處指的是資料多語言,因此為gzzy003
#     WHERE gzzystus = "Y"
#     ORDER BY gzzy003
#   IF SQLCA.SQLCODE THEN
#      INITIALIZE g_errparam TO NULL
#      LET g_errparam.code =  "lib-00069"
#      LET g_errparam.extend = "gzzy_t"
#      LET g_errparam.popup = TRUE
#      CALL cl_err()
#   ELSE
#      #將選項填入陣列
#      LET li_cnt = 1
#      FOREACH p_dlang_item_cs INTO pc_gzzy001
#
#         SELECT gzzy002 INTO pc_gzzy002 FROM gzzy_t
#          WHERE gzzy001 = pc_gzzy001
#
#         LET pa_array[li_cnt].value = pc_gzzy001 CLIPPED
#      #  LET pa_array[li_cnt].label_tag = pc_gzzy001 CLIPPED
#         LET pa_array[li_cnt].label = pc_gzzy002 CLIPPED
#         LET li_cnt = li_cnt + 1
#      END FOREACH
#      CALL cl_set_combo_detail(ps_field_name, pa_array)
#   END IF
#   CLOSE p_dlang_item_cs
#   FREE p_dlang_item_cs
#160822-00034 #1 end
END FUNCTION
############################################################
#+ @code
#+ 函式目的  動態設定有選擇語言別資料的ComboBox語言選項
#+ @param    ps_field_name  STRING
############################################################
PUBLIC FUNCTION cl_set_combo_lang(ps_field_name)
   DEFINE ps_field_name  STRING
   DEFINE pc_gzzy001     LIKE gzzy_t.gzzy001
   DEFINE pc_gzzy002     LIKE gzzy_t.gzzy002
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt LIKE type_t.num5

   WHENEVER ERROR CALL cl_err_msg_log

   CALL cl_set_combo_lang_init(ps_field_name) #160822-00034 #1
#160822-00034 #1 start
#   DECLARE p_lang_item_cs CURSOR FOR
#    SELECT gzzy001, gzzy002 FROM gzzy_t
#     WHERE gzzystus = 'Y'
#     ORDER BY gzzy001
#   IF SQLCA.SQLCODE THEN
#      INITIALIZE g_errparam TO NULL
#      LET g_errparam.code =  "lib-00069"
#      LET g_errparam.extend = "gzzy_t"
#      LET g_errparam.popup = TRUE
#      CALL cl_err()
#   ELSE
#      #將選項填入陣列
#      LET li_cnt = 1
#      FOREACH p_lang_item_cs INTO pc_gzzy001,pc_gzzy002
#         LET pa_array[li_cnt].value = pc_gzzy001 CLIPPED
#      #  LET pa_array[li_cnt].label_tag = pc_gzzy001 CLIPPED
#         LET pa_array[li_cnt].label = pc_gzzy002 CLIPPED
#         LET li_cnt = li_cnt + 1
#      END FOREACH
#      CALL cl_set_combo_detail(ps_field_name, pa_array)
#   END IF
#   CLOSE p_lang_item_cs
#   FREE p_lang_item_cs
#160822-00034 #1 end
END FUNCTION

################################################################################
# Descriptions...: 語言別初始lang要存在cl_ap_avaliable_lang才可以拿來用
#                  [註冊且生效+自定義生效]
# Usage..........: CALL cl_set_combo_lang_init(ps_field_name)
#                  RETURNING 回传参数
# Input parameter: ps_field_name STRING 欄位名稱 
# Return code....: 回传参数变量1   回传参数变量说明1
# Date & Author..: 日期 By jrg542
# Modify.........: #170101-00001#1
################################################################################
PUBLIC FUNCTION cl_set_combo_lang_init(ps_field_name)
   DEFINE ps_field_name  STRING 
   DEFINE pc_gzzy001     LIKE gzzy_t.gzzy001
   DEFINE pc_gzzy002     LIKE gzzy_t.gzzy002
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                     END RECORD
   DEFINE li_cnt         LIKE type_t.num5
   DEFINE li_cn2         LIKE type_t.num5
   DEFINE ls_lang        STRING 
   DEFINE la_arr_lang    DYNAMIC ARRAY OF RECORD
             lc_gzzy001  LIKE gzzy_t.gzzy001,
             lc_gzzy002  LIKE gzzy_t.gzzy002
                     END RECORD
   DEFINE lc_gzor001     LIKE gzor_t.gzor001
   DEFINE lc_gzor004     LIKE gzor_t.gzor004
   DEFINE li_pos         LIKE type_t.num5

   LET ls_lang = cl_ap_avaliable_lang()
   CALL cl_set_combo_token(ls_lang) RETURNING la_arr_lang

   FOR li_cnt = 1 TO la_arr_lang.getLength()
      SELECT gzzy002 INTO pc_gzzy002 FROM gzzy_t
       WHERE gzzystus = 'Y' 
         AND gzzy001 = la_arr_lang[li_cnt].lc_gzzy001 
       ORDER BY gzzy001

      #160930-00007 #1 start
      #取不到說明就以原來的標籤顯示
      IF SQLCA.SQLCODE THEN
         IF NOT mi_show_lang_init_directly THEN   #170101-00001#1
            CONTINUE FOR
         END IF      
         LET la_arr_lang[li_cnt].lc_gzzy002 = la_arr_lang[li_cnt].lc_gzzy001
      ELSE          
         LET la_arr_lang[li_cnt].lc_gzzy002 = pc_gzzy002
      END IF
      #160930-00007 #1 end
      LET li_cn2 = pa_array.getLength() + 1
      LET pa_array[li_cn2].value = la_arr_lang[li_cnt].lc_gzzy001 CLIPPED
      IF NOT mi_show_lang_init_directly THEN   #170101-00001#1
         LET pa_array[li_cn2].label = la_arr_lang[li_cnt].lc_gzzy002 CLIPPED
      END IF
   END FOR

   #大於1的時候要加上自定義資料
   IF mi_show_lang_init_directly <> 1 THEN
      #填寫自定義項目
      DECLARE p_dlang_gzor_init CURSOR FOR
       SELECT gzor001, gzor004 FROM gzor_t WHERE gzorstus = 'Y'
        ORDER BY gzor001
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "lib-00069"
         LET g_errparam.extend = "gzor_t"
         LET g_errparam.popup = TRUE
         CALL cl_err()
      ELSE
         #將自定義選項填入陣列
         FOREACH p_dlang_gzor_init INTO lc_gzor001,lc_gzor004
            FOR li_cnt = 1 TO pa_array.getLength()
               IF pa_array[li_cnt].value = lc_gzor001 THEN
                  CONTINUE FOREACH
               END IF
            END FOR
            LET li_pos = pa_array.getLength()+1
            LET pa_array[li_pos].value = lc_gzor001 CLIPPED
            IF NOT mi_show_lang_init_directly THEN   #170101-00001#1   #240221-00009
               LET pa_array[li_pos].label = lc_gzor004 CLIPPED
            END IF   #240221-00009
         END FOREACH
      END IF
      CLOSE p_dlang_gzor_init
      FREE p_dlang_gzor_init
   END IF

   CALL cl_set_combo_detail(ps_field_name, pa_array)
   LET mi_show_lang_init_directly = 0   #170101-00001#1
END FUNCTION

################################################################################
# Descriptions...: 準備讓combo做顯示只有註冊
# Memo...........:
# Usage..........: cl_set_combo_lang_init_withreg()
# Modify.........: #170101-00045#1
################################################################################
PUBLIC FUNCTION cl_set_combo_lang_init_withreg()
   LET mi_show_lang_init_directly = 1
END FUNCTION

################################################################################
# Descriptions...: 準備讓combo做顯示只有註冊+自定義
# Memo...........:
# Usage..........: cl_set_combo_lang_init_withdefine()
# Modify.........: #170101-00045#1
################################################################################
PUBLIC FUNCTION cl_set_combo_lang_init_withdefine()
   LET mi_show_lang_init_directly = 2
END FUNCTION
############################################################
#+ @code
#+ 函式目的  設定ComboBox的Item
#+ @param    ps_field_name  STRING  ComboBox所對應的欄位名稱
#+ @param    ps_values      STRING  Item所對應的儲存值字串(中間以逗點分隔)
#+ @param    ps_items       STRING  Item字串(中間以逗點分隔)
############################################################
PUBLIC FUNCTION cl_set_combo_items(ps_field_name,ps_values,ps_items)
   DEFINE ps_field_name  STRING
   DEFINE ps_items       STRING
   DEFINE ps_values      STRING
   DEFINE lcbo_target    ui.ComboBox
   DEFINE l_token1       base.StringTokenizer
   DEFINE l_token2       base.StringTokenizer
   DEFINE ls_temp1       STRING
   DEFINE ls_temp2       STRING
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt LIKE type_t.num5

   WHENEVER ERROR CALL cl_err_msg_log

   LET ps_values = ps_values.trim()
   LET ps_items = ps_items.trim()

   LET l_token1 = base.StringTokenizer.create(ps_values,",")
   LET l_token2 = base.StringTokenizer.create(ps_items,",")
   CALL pa_array.clear()
   LET li_cnt = 1
   WHILE l_token1.hasMoreTokens()
      LET ls_temp1 = l_token1.nextToken()
      LET ls_temp2 = l_token2.nextToken()
      LET pa_array[li_cnt].value = ls_temp1 #值
      LET pa_array[li_cnt].label = ls_temp2 #label
      #DISPLAY "combo_items pa_array[li_cnt].value:",pa_array[li_cnt].value," li_cnt:",li_cnt
      LET li_cnt = li_cnt + 1
   END WHILE
   CALL pa_array.deleteElement(li_cnt)
   CALL cl_set_combo_detail(ps_field_name, pa_array)
END FUNCTION
############################################################
#+ @code
#+ 函式目的  設定ComboBox的Item (以array形式傳入)
#+ @param    ps_field_name  STRING  ComboBox所對應的欄位名稱
#+ @param    pa_array
#+ @param    value      STRING  value所對應的儲存值字串
#+ @param    value_tag  STRING  tag組成字串1 (可保留為NULL)
#+ @param    tag        STRING  tag組成字串2 (組合為tag1:tag2)
############################################################
PUBLIC FUNCTION cl_set_combo_detail(ps_field_name,pa_array)
   DEFINE ps_field_name  STRING
   DEFINE lcbo_target    ui.ComboBox
   DEFINE ls_temp        STRING
   DEFINE lwin_curr      ui.Window
   DEFINE f              ui.form
   DEFINE r              om.DomNode
   DEFINE c              om.domnode
   DEFINE lc_gztz001     LIKE gztz_t.gztz001
   DEFINE lc_gztz002     LIKE gztz_t.gztz002
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                     END RECORD
   DEFINE li_cnt LIKE type_t.num5
   #180507-00044#1--start--
   DEFINE l_node_1           om.DomNode 
   DEFINE l_nodelist         om.NodeList 
   DEFINE l_comment          STRING 
   DEFINE l_node_2           om.DomNode
   #180507-00044#1--end--   

   WHENEVER ERROR CALL cl_err_msg_log

   IF g_bgjob = 'Y' AND g_gui_type NOT MATCHES "[13]" THEN
      RETURN
   END IF

   LET ps_field_name = ps_field_name.trim()
   CALL lcbo_target.clear()
   LET lcbo_target = ui.ComboBox.forName(ps_field_name)
   #200713-00033#1 -S-
   #180507-00044#1--start--
   #LET lwin_curr = ui.Window.getCurrent()
   #LET f = lwin_curr.getForm()
   #180507-00044#1--end--
   #200713-00033#1 -E-   
   #判斷是Combobox 或是 RadioGroup (NULL即為RadioGroup)
   IF lcbo_target IS NULL THEN
      #以下是RadioGroup 的處理
      #LET lwin_curr = ui.Window.getCurrent()   #180507-00044#1  移到上面
      #LET f = lwin_curr.getForm()              #180507-00044#1  移到上面
      #200713-00033#1-S-
      LET lwin_curr = ui.Window.getCurrent()   
      LET f = lwin_curr.getForm()              
      #200713-00033#1-E-
      IF f IS NOT NULL THEN
         LET lc_gztz002 = ps_field_name CLIPPED
         SELECT gztz001 INTO lc_gztz001 FROM gztz_t
          WHERE gztz002 = lc_gztz002
         IF SQLCA.SQLCODE THEN
            IF NOT ps_field_name.getIndexof("formonly",1) THEN
               LET ps_field_name = "formonly.",lc_gztz002
            END IF
         ELSE
            LET ps_field_name = lc_gztz001,".",lc_gztz002
         END IF
         LET r = f.findNode("FormField", ps_field_name)
         LET r = r.getfirstchild()
         FOR li_cnt = 1 TO pa_array.getLength()
            LET c = r.createChild("Item")
            CALL c.setattribute("name", pa_array[li_cnt].value)
            CALL c.setattribute("text", pa_array[li_cnt].label)
         END FOR
      ELSE
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "lib-00070"
         LET g_errparam.extend = ps_field_name
         LET g_errparam.popup = TRUE
         CALL cl_err()
  #欄位不存在此畫面中
      END IF
      RETURN
   ELSE
      CALL lcbo_target.clear()
   END IF
   CALL lcbo_target.clear()
   #以下是Combobox的處理
   FOR li_cnt = 1 TO pa_array.getLength()
       IF cl_null(pa_array[li_cnt].label_tag) THEN
          LET ls_temp = pa_array[li_cnt].label
       ELSE
          LET ls_temp = pa_array[li_cnt].label_tag,":",pa_array[li_cnt].label
       END IF
       #display "combo_detail pa_array[li_cnt].value:",pa_array[li_cnt].value , " li_cnt:",li_cnt
      CALL lcbo_target.addItem(pa_array[li_cnt].value,ls_temp)
   END FOR

   #180507-00044#--start--
   #軟代需求 環境變數T100DEBUG>=6來判斷是否要在run time show hint SCC資訊, 例如cmt_xmda005,scc=2501.
   IF g_t100debug >= 6 THEN 
      #200713-00033#1-S-
      LET lwin_curr = ui.Window.getCurrent()   
      LET f = lwin_curr.getForm()              
      #200713-00033#1-E-
      LET l_node_1 = f.getNode()
      LET l_nodelist = l_node_1.selectByTagName("ComboBox")
      FOR li_cnt = 1 TO l_nodelist.getLength() 
         LET l_node_1 = l_nodelist.item(li_cnt)
         LET l_comment = "" 
         IF l_node_1.getTagName() = "ComboBox" THEN 
            LET l_node_2 = l_node_1.getParent() 
            IF l_node_2.getAttribute("colName") = ps_field_name THEN 
               LET l_comment = l_node_1.getAttribute("comment")
               IF NOT cl_null(g_gzca001) THEN 
                  IF cl_null(l_comment) THEN 
                     LET l_comment = "cmt_",ps_field_name
                  END IF 
                  LET l_comment = l_comment,",scc=",g_gzca001 USING "<<<<<<" 
                  CALL l_node_1.setAttribute("comment",l_comment) 
               END IF                             
            END IF 
         END IF  
      END FOR 
   END IF 
   #180507-00044#--end--    
END FUNCTION
############################################################
#+ @code
#+ 函式目的  動態設定有選擇資料庫編號ComboBox選項
#+ @param    ps_field_name  STRING
############################################################
PUBLIC FUNCTION cl_set_combo_dbno(ps_field_name)
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_field_name  STRING
   DEFINE ps_sql         STRING
   DEFINE pc_gzda001     LIKE gzda_t.gzda001
   DEFINE pi_i           LIKE type_t.num5
 
   LET ps_sql = "SELECT gzda001 FROM gzda_t ",
                " WHERE gzdastus = 'Y' and gzda005 = 'Y' ",
                "   AND gzda001 <> 'ds'",                     #171227-00047#1 add
                "   OR gzda001 = 'dsstd'"                     #180907-00006#1 add
   DECLARE p_dbno_item_cs CURSOR FROM ps_sql
 
   LET ps_values=''
   LET ps_items=''
 
   FOREACH p_dbno_item_cs INTO pc_gzda001
      LET ps_values = ps_values,pc_gzda001 CLIPPED,','
      LET ps_items = ps_items,pc_gzda001 CLIPPED,','
   END FOREACH

   LET pi_i = ps_values.getLength()
   LET ps_values = ps_values.subString(1,pi_i-1)
   LET pi_i = ps_items.getLength()
   LET ps_items = ps_items.subString(1,pi_i-1)

   CALL cl_set_combo_items(ps_field_name, ps_values, ps_items)
   CLOSE p_dbno_item_cs
   FREE p_dbno_item_cs
END FUNCTION
################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL s_aooi150_ins (传入参数)
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_setpic(ps_field_name)
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_field_name  STRING
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt   LIKE type_t.num5
   DEFINE li_pos   LIKE type_t.num5
   DEFINE ls_child STRING
   DEFINE ls_path  STRING

   WHENEVER ERROR CALL cl_err_msg_log

   CALL pa_array.clear()

   #定義查看目錄
   LET ls_path = os.Path.join(os.Path.join(FGL_GETENV("TOP"),"res"),"img")
   LET ls_path = os.Path.join(os.Path.join(ls_path,"ui"),"32")
   CALL os.Path.dirsort("name", 1)
   LET li_cnt = os.Path.diropen(ls_path)
   WHILE li_cnt > 0
     LET ls_child = os.Path.dirnext(li_cnt)
     IF ls_child IS NULL THEN EXIT WHILE END IF
     IF ls_child == "." OR ls_child == ".." THEN CONTINUE WHILE END IF
     IF ls_child.subString(1,2) = "s_" AND os.Path.extension(ls_child) = "png" THEN
        LET ls_child = ls_child.subString(3,ls_child.getIndexOf(".png",1)-1)
        LET li_pos = pa_array.getLength()+1
        LET pa_array[li_pos].value = ls_child
        LET pa_array[li_pos].label = ls_child
     END IF
  END WHILE

  CALL os.Path.dirclose(li_cnt)
  CALL cl_set_combo_detail(ps_field_name, pa_array)
END FUNCTION

################################################################################
# Descriptions...: 動態設定有選擇模組資料的ComboBox語言選項
# Usage..........: CALL cl_set_combo_datamask(ps_field_name)
# Input parameter: ps_field_name  STRING
################################################################################
PUBLIC FUNCTION cl_set_combo_datamask(ps_field_name)
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_field_name  STRING
   DEFINE pc_gzye001     LIKE gzye_t.gzye001    #遮罩樣式
   DEFINE pc_gzye002     LIKE gzye_t.gzye002    #遮罩說明
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD
   DEFINE li_cnt LIKE type_t.num5

   WHENEVER ERROR CALL cl_err_msg_log

   DECLARE p_datamask_cs CURSOR FOR
    SELECT gzye001,gzye002 FROM gzye_t
     WHERE gzyeent = g_enterprise
       AND gzyestus = "Y"
     ORDER BY gzye001
   IF SQLCA.SQLCODE THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "lib-00068"
      LET g_errparam.extend = "gzye_t"
      LET g_errparam.popup = TRUE
      CALL cl_err()
   ELSE
      #將選項填入陣列
      LET li_cnt = 1
      FOREACH p_datamask_cs INTO pc_gzye001, pc_gzye002
         LET pa_array[li_cnt].value = pc_gzye001 CLIPPED
         LET pa_array[li_cnt].label = pc_gzye002 CLIPPED
         LET li_cnt = li_cnt + 1
      END FOREACH
      CALL pa_array.deleteElement(li_cnt)
      CALL cl_set_combo_detail(ps_field_name, pa_array)
   END IF
   CLOSE p_datamask_cs
   FREE p_datamask_cs
END FUNCTION

################################################################################
# Descriptions...: 動態設定使用者可以登入的營運據點的ComboBox選項
# Memo...........:
# Usage..........: CALL cl_set_combo_authed_site(ps_field_name)
# Input parameter: ps_field_name  欄位代碼
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_authed_site(ps_field_name)
   DEFINE ps_field_name   STRING
   DEFINE ld_site         DYNAMIC ARRAY OF LIKE gzxc_t.gzxc004  #可用據點陣列
   DEFINE ls_i            LIKE type_t.num5
   DEFINE ls_sql          STRING
   DEFINE lc_ooefl003     LIKE ooefl_t.ooefl003
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value        STRING,
             label_tag    STRING,
             label        STRING
                   END RECORD

   CALL ld_site.clear()
   #CALL cl_auth_user_site() RETURNING ld_site                     #171225-00046#1    mark
   CALL cl_auth_get_user_site_for_trans() RETURNING ld_site        #171225-00046#1    add
   IF ld_site.getLength() = 0 THEN
      RETURN
   END IF

   LET ls_sql = "SELECT ooefl003 FROM ooefl_t",
                " WHERE ooeflent = ",g_enterprise,
                  " AND ooefl001 = ?",
                  " AND ooefl002 = '",g_lang,"'"
   PREPARE cl_set_combo_ooefl003_pre FROM ls_sql

   #將選項填入陣列
   FOR ls_i = 1 TO ld_site.getLength()
      IF cl_null(ld_site[ls_i]) THEN
         EXIT FOR
      END IF
      INITIALIZE lc_ooefl003 TO NULL
      EXECUTE cl_set_combo_ooefl003_pre INTO lc_ooefl003 USING ld_site[ls_i]
      LET pa_array[ls_i].value = ld_site[ls_i] CLIPPED
      LET pa_array[ls_i].label_tag = ld_site[ls_i] CLIPPED
      LET pa_array[ls_i].label = lc_ooefl003 CLIPPED
   END FOR
   CALL cl_set_combo_detail(ps_field_name, pa_array)

   FREE cl_set_combo_ooefl003_pre

END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL cl_set_combo_multi(传入参数)
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_multi_init(ps_field_name,pa_array)
   DEFINE ps_field_name  STRING
   DEFINE pa_array       DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                     END RECORD
   DEFINE li_cnt         LIKE type_t.num5
   DEFINE li_position    LIKE type_t.num5

   #調整選項說明
   FOR li_cnt = 1 TO pa_array.getLength()
       LET pa_array[li_cnt].label = 2 SPACES,pa_array[li_cnt].label
       LET pa_array[li_cnt].label_tag = ""
   END FOR
   LET pa_array[pa_array.getLength() + 1].value = "CLEAN"
   LET pa_array[pa_array.getLength()].label = "清除選擇"
   LET li_position = pa_array.getLength() + 1

   CALL cl_set_combo_detail(ps_field_name,pa_array)
   RETURN li_position
END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL s_aooi150_ins (传入参数)
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_multi_on_change(ps_field_name,pa_array,li_position,ls_choose,st_bak)
   DEFINE ps_field_name  STRING
   DEFINE ls_choose      LIKE type_t.chr30
   DEFINE st             STRING
   DEFINE slabel         STRING
   DEFINE st_bak         STRING
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                     END RECORD
   DEFINE li_position LIKE type_t.num5
   DEFINE li_cnt      LIKE type_t.num5

   IF ls_choose IS NOT NULL THEN
      LET slabel = ""
      CASE
         WHEN ls_choose = "CLEAN"
            FOR li_cnt = 1 TO li_position - 2
               LET pa_array[li_cnt].label = " ",pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength())
            END FOR
            LET st = ""

         OTHERWISE
            LET st = ""
            FOR li_cnt = 1 to li_position - 2
               IF ls_choose = pa_array[li_cnt].value OR st_bak = pa_array[li_cnt].value THEN
                  IF pa_array[li_cnt].label.substring(1,1) = "V" THEN
                     LET pa_array[li_cnt].label = " ",pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength())
                  ELSE
                      LET pa_array[li_cnt].label = "V",pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength())
                  END IF
               END IF
               IF pa_array[li_cnt].label.subString(1,1) = "V" THEN
                  LET st = st,pa_array[li_cnt].value,"|"
                  LET slabel = slabel,pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength()),"|"
               END IF
            END FOR
            IF st.getlength() >= 2 THEN
               LET st = st.subString(1,st.getLength()-1)
               LET slabel = slabel.subString(1,slabel.getLength()-1)
            END IF
      END CASE
      LET ls_choose = st
   END IF

   IF st IS NULL THEN
      IF pa_array.getLength() = li_position THEN
         CALL pa_array.deleteElement(li_position)
      END IF
      LET st_bak = ''
   ELSE
      LET pa_array[li_position].value = st
      IF st.getindexof("|",1) then
         LET pa_array[li_position].label_tag = "多選"
         LET pa_array[li_position].label = slabel
         LET st_bak = ''
      ELSE
         LET st_bak = st
         CALL pa_array.deleteElement(li_position)
         FOR li_cnt = 1 TO li_position - 2
             LET pa_array[li_cnt].label = " ",pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength())
         END FOR
      END IF
   END IF

   CALL cl_set_combo_detail(ps_field_name,pa_array)
   RETURN st_bak,st   
END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL s_aooi150_ins (传入参数)
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_multi_show(ps_field_name,pa_array,li_position,ls_choose)
   DEFINE ps_field_name  STRING
   DEFINE pa_array       DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                     END RECORD
   DEFINE li_cnt         LIKE type_t.num5
   DEFINE li_position    LIKE type_t.num5
   DEFINE ls_choose      STRING
   DEFINE tok            base.StringTokenizer
   DEFINE slabel         STRING

   #清除
   FOR li_cnt = 1 to li_position - 2
      LET pa_array[li_cnt].label = " ",pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength())
   END FOR
   CALL pa_array.deleteElement(li_position)

   #比對並增加選項 (多選時)
   IF ls_choose.getIndexOf("|",1) THEN
      LET tok = base.StringTokenizer.create(ls_choose,"|")
      WHILE tok.hasMoreTokens()
         FOR li_cnt = 1 to li_position - 2
            IF tok.nextToken() = pa_array[li_cnt].value THEN
               LET pa_array[li_cnt].label = "V",pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength())
            END IF
         END FOR
      END WHILE
   
      #準備新選項
      FOR li_cnt = 1 to li_position - 2
         IF pa_array[li_cnt].label.subString(1,1) = "V" THEN
            LET slabel = slabel,pa_array[li_cnt].label.subString(2,pa_array[li_cnt].label.getLength()),"|"
         END IF
      END FOR

      LET slabel = slabel.subString(1,slabel.getLength()-1)
   
      LET pa_array[li_position].value = ls_choose
      LET pa_array[li_position].label_tag = "多選"
      LET pa_array[li_position].label = slabel
   END IF
END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL s_aooi150_ins (传入参数)
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_return_array(li_status)
   DEFINE li_status  LIKE type_t.num5

   IF li_status IS NULL THEN LET li_status = FALSE END IF
   IF li_status THEN
      LET mi_return_array = TRUE
   ELSE
      LET mi_return_array = FALSE
   END IF
END FUNCTION

################################################################################
# Descriptions...: 動態設定排除指定不要的SCC資料,留下剩餘的ComboBox選項
# Memo...........:
# Usage..........: CALL cl_set_combo_scc_exclude()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
# Return code....: 
# Date & Author..: 2016/05/25 By jrg542
# Modify.........: 160525-00015 #1
################################################################################
PUBLIC FUNCTION cl_set_combo_scc_exclude(ps_field_name,pc_gzca001,ls_token)
   DEFINE ps_values      STRING
   DEFINE ps_items       STRING
   DEFINE ps_field_name  STRING
   DEFINE pc_gzca001     LIKE gzca_t.gzca001      #系統分類碼
   DEFINE pc_gzcb002     LIKE gzcb_t.gzcb002      #系統分類值
   DEFINE pc_gzcbl004    LIKE gzcbl_t.gzcbl004    #說明
   DEFINE ls_token       STRING
   DEFINE l_token        base.StringTokenizer
   DEFINE li_pos         LIKE type_t.num5
   DEFINE li_cnt         LIKE type_t.num5
   DEFINE l_array  DYNAMIC ARRAY OF STRING
   DEFINE pa_array DYNAMIC ARRAY OF RECORD
             value       STRING,
             label_tag   STRING,
             label       STRING
                   END RECORD

   WHENEVER ERROR CALL cl_err_msg_log

   #優先處理 token
   LET l_token = base.StringTokenizer.create(ls_token,",")
   LET li_cnt = 1
   WHILE l_token.hasMoreTokens()
      LET l_array[li_cnt] = l_token.nextToken()
      LET li_cnt = li_cnt + 1
   END WHILE

   SELECT gzca001 INTO pc_gzca001 FROM gzca_t
    WHERE gzca001 = pc_gzca001 AND gzcastus = "Y"

   IF NOT cl_null(pc_gzca001) THEN
      DECLARE p_scc_iteme_cs CURSOR FOR
       SELECT gzcb002, gzcbl004
         FROM gzcb_t LEFT JOIN gzcbl_t ON gzcb002 = gzcbl002
                                      AND gzcb001 = gzcbl001
                                      AND gzcb001 = pc_gzca001
                                      AND gzcbl003 = g_dlang
        WHERE gzcb001 IN (SELECT gzcb001
                            FROM gzcb_t
                           WHERE gzcb001 = pc_gzca001)
        ORDER BY gzcb012 
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "lib-00068"
         LET g_errparam.extend = "gzcb_t"
         LET g_errparam.popup = TRUE
         CALL cl_err()
      ELSE
         LET ps_values = ''
         LET ps_items = ''

         #將選項填入陣列
         LET li_cnt = 1
         FOREACH p_scc_iteme_cs INTO pc_gzcb002, pc_gzcbl004

            LET pa_array[li_cnt].value = pc_gzcb002 CLIPPED
            IF NOT g_notneed_labeltag THEN
               LET pa_array[li_cnt].label_tag = pc_gzcb002 CLIPPED
            END IF
            LET pa_array[li_cnt].label = pc_gzcbl004 CLIPPED
            LET li_cnt = li_cnt + 1
            CONTINUE FOREACH
         END FOREACH

         LET li_pos = 1
         WHILE TRUE
            IF l_array.getLength() < li_pos THEN
               EXIT WHILE
            END IF
            FOR li_cnt = 1 TO pa_array.getLength()
               IF l_array[li_pos] = pa_array[li_cnt].value THEN
                  CALL pa_array.deleteElement(li_cnt)
                  EXIT FOR
               END IF
            END FOR
            LET li_pos = li_pos + 1
         END WHILE

         CALL cl_set_combo_detail(ps_field_name, pa_array)
      END IF
      #CLOSE p_scc_itemp_cs     #170209-00031
      #FREE p_scc_itemp_cs      #170209-00031  
      CLOSE p_scc_iteme_cs      #170209-00031 
      FREE p_scc_iteme_cs       #170209-00031
   END IF
END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL cl_set_combo_token(ls_lang)
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
# Return code....: 回传参数变量1   回传参数变量说明1
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_token(ls_lang)
   DEFINE ls_lang          STRING 
   DEFINE l_token          base.StringTokenizer
   DEFINE la_arr DYNAMIC ARRAY OF RECORD
             lc_gzzy001   LIKE gzzy_t.gzzy001,
             lc_gzzy002   LIKE gzzy_t.gzzy002
                  END RECORD 
   DEFINE ls_token         STRING                

   CALL la_arr.clear()
   LET l_token = base.StringTokenizer.create(ls_lang,",")
   WHILE l_token.hasMoreTokens()
      LET ls_token = l_token.nextToken()
      LET la_arr[la_arr.getLength()+1].lc_gzzy001 = ls_token 
   END WHILE    

   RETURN la_arr
END FUNCTION

################################################################################
# Descriptions...: 開啟連動 combobox
# Memo...........:
# Usage..........: CALL cl_set_combo_open_combobox(ls_combo_list)
#                  RETURNING ls_value
# Input parameter: ls_combo_list   下拉式選單的值
# Return code....: ls_value        選擇的值
# Date & Author..: #171227-00047#1 by 08146
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_set_combo_open_combobox(ls_combo_list)
   DEFINE ls_combo_list    DYNAMIC ARRAY OF STRING
   DEFINE ls_value          STRING

   OPEN WINDOW w WITH FORM cl_ap_formpath("lib","cl_set_combo_s01")
      ATTRIBUTE(STYLE="double_combobox")
   DISPLAY ARRAY ls_combo_list TO s_detail1.* ATTRIBUTES (UNBUFFERED)   
      ON ACTION ACCEPT 
         LET ls_value = ls_combo_list[DIALOG.getCurrentRow("s_detail1")]
         EXIT DISPLAY
      ON ACTION CLOSE
         EXIT DISPLAY
   END DISPLAY
   CLOSE WINDOW w

   RETURN ls_value
END FUNCTION

 
{</section>}
 
