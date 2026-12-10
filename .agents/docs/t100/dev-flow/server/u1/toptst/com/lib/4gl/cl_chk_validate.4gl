#該程式未解開Section, 採用最新樣板產出!
#該程式為freestyle程式!
{<section id="cl_chk_validate.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0012(1900-01-01 00:00:00), PR版次:0012(2018-04-27 16:32:13)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000706
#+ Filename...: cl_chk_validate
#+ Description: r.v校驗帶值功能
#+ Creator....: 01258(2013-08-16 09:54:47)
#+ Modifier...: 00000 -SD/PR- 02785
 
{</section>}
 
{<section id="cl_chk_validate.global" type="s" >}
#應用 p00 樣板自動產生(Version:6)
#add-point:填寫註解說明 name="main.memo"
# Modify.........: 2015/08/17 by madey 1.錯誤是否彈窗一律改為參考g_errshow
#                                      2.將g_chkparam.ls_title值帶到g_errparam.extend
#                  2015/12/29 by madey 公用變數TODAY給值改為帶TO_DATE格式，解決DBDATE變更及資料型態為timestamp>時sql出錯
#                  20160321 160321-00003 by madey :1.支持設定"建議執行程式"g_errparam.exeprog
#                                                  2.修正bug:解決"檢查存在且帶值”模式下無法替換錯誤訊息代碼及%數字內容
#                                                  3.修正bug:解決呼叫檢查存在時，沒有r.v資料但是沒有報錯
#                  20160504 160504-00021 by madey :修正bug:檢查存在並帶值-吻合存在時的額外判斷條件時,布林值應該要是False才對
#                  20160623 160623-00003 by madey :1.修正bug:解決當檢查存在並帶值於r.v找不到時,導致呼叫端crash(回傳值個數不同)
#                                                  2.將錯誤訊息azz-00025改成adz-00884
#                  20161027 161027-00006 by madey :1.修正bug:解決標準轉客製後，存在時的額外條件抓取資料時全抓了(沒有區分標準或客製)
#                                                  2.註解已停用很久的function cl_chk_validate_judge_exist_condition()
#                  20180424 180319-00051 by 02785 :參數檔增加欄位收集是否由r.v自動加上日期函數語法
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

#end add-point
 
{</section>}
 
{<section id="cl_chk_validate.free_style_variable" type="s" >}
#add-point:free_style模組變數(Module Variable) name="free_style.variable"

#end add-point
 
{</section>}
 
{<section id="cl_chk_validate.global_variable" type="s" >}
#add-point:自定義模組變數(Module Variable) name="global.variable"
#定義SQL語法中使用的tag名稱常數
CONSTANT G_FIELD_START = "<field>"     #欄位代碼開始符   
CONSTANT G_FIELD_END   = "</field>"    #欄位代碼結束符
CONSTANT G_TABLE_START = "<table>"     #資料表代碼開始符  
CONSTANT G_TABLE_END   = "</table>"    #資料表代碼結束符
CONSTANT G_WHERE_START = "<wc>"        #Where條件開始符  
CONSTANT G_WHERE_END   = "</wc>"       #Where條件結束符
CONSTANT G_COUNT_START = "<count>"     #COUNT(*)開始符  
CONSTANT G_COUNT_END   = "</count>"    #COUNT(*)結束符

DEFINE  ms_title       STRING #統一顯示秀在錯誤訊息多語言前面的字串 #20150817 

#Bebin: 180319-00051
DEFINE  ms_chk_id      LIKE dzcd_t.dzcd001                  #校驗帶值識別碼
DEFINE  ms_chk_id_cust_flag LIKE dzcd_t.dzcd002             #客製註記
#End: 180319-00051
#end add-point
 
{</section>}
 
{<section id="cl_chk_validate.other_dialog" type="s" >}

 
{</section>}
 
{<section id="cl_chk_validate.other_function" readonly="Y" type="s" >}
############################################################
#+ @code
#+ 函式目的   根據其SQL(l_dzcd003)帶出參照的欄位值並存至g_chkgaram.return1 ~ g_chkgaram.return9
#+          ,若資料筆數不唯一則顯示錯誤訊息(l_dzcd004),然後帶回預設值存至g_chkgaram.return1 ~ g_chkgaram.return9
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_chk_id   CHAR(20)    校驗帶值識別碼
#+
############################################################
PUBLIC FUNCTION cl_chk_validate_ref_val(p_chk_id)
   DEFINE p_chk_id      LIKE dzcd_t.dzcd001                  #校驗帶值識別碼
   DEFINE p_chk_id_cust_flag      LIKE dzcd_t.dzcd002        #20141007:客製
   DEFINE l_cnt         LIKE type_t.num5                     #20141007
   DEFINE lb_have_cust  BOOLEAN                              #20141007
   DEFINE l_sql         STRING                               #執行的SQL語句
   DEFINE l_dzcd003     LIKE dzcd_t.dzcd003                  #資料庫內儲存的SQL語句
   DEFINE l_dzcd004     LIKE dzcd_t.dzcd004                  #搜尋失敗時的錯誤訊息
   DEFINE l_type        LIKE dzcd_t.dzcd005                  #檢查校驗帶值型態
   DEFINE l_exist_cdn   DYNAMIC ARRAY OF RECORD  #存在時的條件
	     dzch002   LIKE dzch_t.dzch002,
	     dzch003   LIKE dzch_t.dzch003,
	     dzch004   LIKE dzch_t.dzch004        
	         END RECORD
   
   #20141007
   #檢查是否被客製過
   CALL cl_chk_validate_chk_have_cust(p_chk_id) RETURNING l_cnt,lb_have_cust
   IF l_cnt > 0 THEN
      IF lb_have_cust THEN  
         LET p_chk_id_cust_flag = 'c' 
      ELSE
         LET p_chk_id_cust_flag = 's' 
      END IF
   
   ELSE
      #沒資料, 離開
      DISPLAY "no data in dzcd_t"
      INITIALIZE g_errparam TO NULL
     #LET g_errparam.code = "azz-00025"     #160623-00003 mark
      LET g_errparam.code = "adz-00884"     #160623-00003
      LET g_errparam.replace[1] = p_chk_id  #160623-00003
      LET g_errparam.EXTEND = NULL
      LET g_errparam.popup = g_errshow #20150817
      CALL cl_err()
      RETURN 
   END IF
   
   
   ## 檢查傳入校驗帶值識別碼的校驗帶值型態是否符合此函式使用
   SELECT dzcd005 INTO l_type FROM dzcd_t WHERE dzcd001 = p_chk_id
                                            AND dzcd002 = p_chk_id_cust_flag #20141007
   IF l_type ! = 2 THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "lib-00001"
      LET g_errparam.extend = ""
      LET g_errparam.popup = g_errshow
      CALL cl_err()

      RETURN
   END IF

   LET ms_title = g_chkparam.ls_title CLIPPED #20150817

   #Begin: 180319-00051
   LET ms_chk_id = p_chk_id
   LET ms_chk_id_cust_flag = p_chk_id_cust_flag
   #End: 180319-00051
   
   ### 1.載入 校驗帶值識別碼 在資料庫中對應的資料 - 呼叫函式
   CALL cl_chk_validate_load_db_data(p_chk_id) RETURNING l_dzcd003,l_dzcd004,l_exist_cdn

   ### 2.加入外部額外設定的WHERE條件到SQL語句中 - 呼叫函式
   LET l_dzcd003 = cl_chk_validate_add_where_condition(l_dzcd003)
   
   ### 3.將相關tag和外部參數的字元符先行剔除,才有辦法執行這句SQL - 呼叫函式
   LET l_sql = cl_chk_validate_replace_tag_para(l_dzcd003)
   DISPLAY "l_sql=",l_sql #180319-00051

   ### 4.驗證SQL語句的資料筆數是否為一筆，如果不為一筆顯示錯誤訊息 - 呼叫函式
   ### FALSE(資料筆數不唯一或SQL語句錯誤)/TRUE(資料筆數唯一)
   IF cl_chk_validate_chk_unique(l_sql,l_dzcd004,l_type) THEN# 如果資料為一筆的話再帶值
   
      ### 5.執行處理完的SQL語,傳不同數量的值到g_chkgaram.return1 ~ g_chkgaram.return9 - 呼叫函式
      CALL cl_chk_validate_fetch_sql_set_g_chkparam_return(l_sql)
   ELSE
      ### 資料筆數不唯一或SQL語句錯誤->傳回預設值
      LET g_chkparam.return1 = g_chkparam.default1
      LET g_chkparam.return2 = g_chkparam.default2
      LET g_chkparam.return3 = g_chkparam.default3
      LET g_chkparam.return4 = g_chkparam.default4
      LET g_chkparam.return5 = g_chkparam.default5
      LET g_chkparam.return6 = g_chkparam.default6
      LET g_chkparam.return7 = g_chkparam.default7
      LET g_chkparam.return8 = g_chkparam.default8
      LET g_chkparam.return9 = g_chkparam.default9
   END IF
END FUNCTION
############################################################
#+ @code
#+ 函式目的   載入 校驗帶值識別碼 在資料庫中對應的資料
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_chk_id   CHAR(20)    校驗帶值識別碼
#+
#+ @return   CHAR(255)  資料庫中對應的SQL語句(dzcd003)
#+ @return   CHAR(20)   資料庫中對應的錯誤訊息(dzcd004)
#+ @return   ARRAY      外部變數的動態陣列
############################################################
PRIVATE FUNCTION cl_chk_validate_load_db_data(p_chk_id)
   DEFINE p_chk_id      LIKE dzcd_t.dzcd001      #校驗帶值識別碼
   DEFINE p_chk_id_cust_flag      LIKE dzcd_t.dzcd002      #校驗帶值識別碼 #20141007
   DEFINE lb_have_cust  BOOLEAN                  #20141007
   DEFINE r_dzcd003     LIKE dzcd_t.dzcd003      #資料庫內儲存的SQL語句
   DEFINE r_dzcd004     LIKE dzcd_t.dzcd004      #搜尋失敗時的錯誤訊息
   DEFINE l_cnt         LIKE type_t.num10        #資料筆數
   DEFINE l_sql         STRING                   #執行的SQL語句
   DEFINE l_err_msg     STRING
   DEFINE l_i           LIKE type_t.num5
   DEFINE r_exist_cdn   DYNAMIC ARRAY OF RECORD  #存在時的條件
      dzch002   LIKE dzch_t.dzch002,
      dzch003   LIKE dzch_t.dzch003,
      dzch004   LIKE dzch_t.dzch004        
          END RECORD
   
   TRY
      
    #Begin: 180319-00051 -remark
    #  #20141007
    #  #檢查是否被客製過
    #  CALL cl_chk_validate_chk_have_cust(p_chk_id) RETURNING l_cnt,lb_have_cust
    #  IF l_cnt > 0 THEN
    #     IF lb_have_cust THEN  
    #        LET p_chk_id_cust_flag = 'c' 
    #     ELSE
    #        LET p_chk_id_cust_flag = 's' 
    #     END IF
    #  
    #  ELSE
    #     #沒資料, 離開
    #     DISPLAY  "no data in dzcd_t"
    #     INITIALIZE g_errparam TO NULL
    #    #LET g_errparam.code = "azz-00025"      #160623-00003 mark
    #     LET g_errparam.code = "adz-00884"      #160623-00003
    #     LET g_errparam.replace[1] = p_chk_id   #160623-00003
    #     LET g_errparam.EXTEND = NULL
    #     LET g_errparam.popup = g_errshow #20150817
    #     CALL cl_err()
    #    #RETURN                                 #160623-00003 mark
    #     RETURN r_dzcd003,r_dzcd004,r_exist_cdn #160623-00003
    #  END IF
    #End: 180319-00051 -remark 
      
      LET p_chk_id_cust_flag = ms_chk_id_cust_flag #180319-00051
      
      ### 1.載入 校驗帶值識別碼 在資料庫中(dzcd_t)對應的 SQL語句(l_dzcd003) 和 錯誤訊息(l_dzcd004) ###
      LET l_sql = " SELECT dzcd003,dzcd004 FROM dzcd_t WHERE dzcd001 = '",p_chk_id,"'"
                  ,"  AND dzcd002 = '",p_chk_id_cust_flag,"'" #20141007
      PREPARE load_db_data1 FROM l_sql
      EXECUTE load_db_data1 INTO r_dzcd003,r_dzcd004

      ### 2.載入 校驗帶值識別碼 在資料庫中(dzch_t)對應的 存在時的額外判斷條件
      #Begin: 161027-00006 -modify-
      #LET l_sql = " SELECT dzch002,dzch003,dzch004 FROM dzch_t WHERE dzch001 = '",p_chk_id,"' ORDER BY dzch002"
      LET l_sql = " SELECT dzch002,dzch003,dzch004 FROM dzch_t WHERE dzch001 = '",p_chk_id,"' AND dzch005 = '",p_chk_id_cust_flag,"' ORDER BY dzch002"
      #End: 161027-00006 -modify-
      PREPARE chk_exist_cdn FROM l_sql
      DECLARE chk_exitt1_cdn_cs CURSOR FOR chk_exist_cdn 
      
      LET l_i=1
      OPEN chk_exitt1_cdn_cs
      
      FOREACH chk_exitt1_cdn_cs INTO r_exist_cdn[l_i].dzch002,r_exist_cdn[l_i].dzch003,r_exist_cdn[l_i].dzch004
         LET l_i=l_i+1
      END FOREACH
      
      CALL r_exist_cdn.deleteElement(l_i)
      LET  l_i=l_i-1

   CATCH
      IF SQLCA.SQLCODE THEN #檢查SQL語句有無錯誤 - (防呆)
         LET l_err_msg = "SQL = ",l_sql,"/SQLCA.SQLCODE = ",SQLCA.SQLCODE
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "adz-00024"
         LET g_errparam.extend = l_err_msg
         LET g_errparam.popup = g_errshow
         CALL cl_err()

      END IF
   END TRY

   RETURN r_dzcd003,r_dzcd004,r_exist_cdn
END FUNCTION
############################################################
#+ @code
#+ 函式目的   移除SQL語句中 '<count>...</count>,' 的範圍
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_sql       STRING     處理前的SQL語句
#+
#+ @return   STRING      處理後的SQL語句
############################################################
PRIVATE FUNCTION cl_chk_validate_remove_count_tag_range(p_sql)
  DEFINE p_sql             STRING              #處理前的SQL語句
   DEFINE r_sql             STRING              #處理後的SQL語句
   DEFINE l_dzcd003_sb      base.StringBuffer   #替換SQL語句用
   DEFINE l_coun_tag_range  STRING              #'<count>...</count>,' 的範圍

   #找出'<count>...</count>,'的範圍
   LET l_coun_tag_range = p_sql.subString(p_sql.getIndexOf(G_COUNT_START,1), p_sql.getIndexOf(G_FIELD_START,1)-1)
  
   LET l_dzcd003_sb = base.StringBuffer.create()
   CALL l_dzcd003_sb.append(p_sql)
   
   #移除SQL語句中 '<count>...</count>,' 的範圍
   CALL l_dzcd003_sb.replace(l_coun_tag_range, "", 1)

   LET r_sql = l_dzcd003_sb.toString()

   RETURN r_sql
END FUNCTION
############################################################
#+ @code
#+ 函式目的   將相關tag的字元符剔除
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_dzcd003     CHAR(255)    欲處理的SQL語句
#+
#+ @return   STRING        處理後的SQL語句
############################################################
PRIVATE FUNCTION cl_chk_validate_replace_tag_para(p_dzcd003)
  DEFINE p_dzcd003      LIKE dzcd_t.dzcd003      #資料庫內儲存的SQL語句
   DEFINE l_dzcd003_sb   base.StringBuffer        #替換SQL語句用
   DEFINE l_tmp_str  STRING
   #Begin: 180319-00051
   DEFINE ls_date_format STRING
   DEFINE l_sql          STRING
   DEFINE l_i            LIKE type_t.num5
   DEFINE l_arg_value_d  DYNAMIC ARRAY OF STRING
   DEFINE l_dzce_d       DYNAMIC ARRAY OF RECORD
          dzce001        LIKE dzce_t.dzce001,
          dzce002        LIKE dzce_t.dzce002,
          dzce003        LIKE dzce_t.dzce003,
          dzce004        LIKE dzce_t.dzce004,
          dzce005        LIKE dzce_t.dzce005,
          dzce006        LIKE dzce_t.dzce006,
          dzce007        LIKE dzce_t.dzce007,
          dzcestus       LIKE dzce_t.dzcestus
                         END RECORD
   DEFINE l_i_str        STRING
   DEFINE l_old_str      STRING
   DEFINE l_new_str      STRING
   #End: 180319-00051

   LET l_dzcd003_sb = base.StringBuffer.create()
   CALL l_dzcd003_sb.append(p_dzcd003)
  
   #將相關tag的字元符先行剔除,才有辦法執行這句SQL
   CALL l_dzcd003_sb.replace(G_FIELD_START, "", 1)
   CALL l_dzcd003_sb.replace(G_FIELD_END, "", 1) 
   CALL l_dzcd003_sb.replace(G_TABLE_START, "", 1)
   CALL l_dzcd003_sb.replace(G_TABLE_END, "", 1) 
   CALL l_dzcd003_sb.replace(G_WHERE_START, "", 1)
   CALL l_dzcd003_sb.replace(G_WHERE_END, "", 1)
   CALL l_dzcd003_sb.replace(G_COUNT_START, "", 1)
   CALL l_dzcd003_sb.replace(G_COUNT_END, "", 1)
   
   #另外怕使用者輸入";"會影響SQL執行,因此也先行剔除
   CALL l_dzcd003_sb.replace(";", "", 1)

   ### 將外部參數值 替換到 SQL語句 ###
  #Begin: 180319-00051 remark
  #CALL l_dzcd003_sb.replace("arg1", g_chkparam.arg1, 0)
  #CALL l_dzcd003_sb.replace("arg2", g_chkparam.arg2, 0)
  #CALL l_dzcd003_sb.replace("arg3", g_chkparam.arg3, 0)
  #CALL l_dzcd003_sb.replace("arg4", g_chkparam.arg4, 0)
  #CALL l_dzcd003_sb.replace("arg5", g_chkparam.arg5, 0)
  #CALL l_dzcd003_sb.replace("arg6", g_chkparam.arg6, 0)
  #CALL l_dzcd003_sb.replace("arg7", g_chkparam.arg7, 0)
  #CALL l_dzcd003_sb.replace("arg8", g_chkparam.arg8, 0)
  #CALL l_dzcd003_sb.replace("arg9", g_chkparam.arg9, 0)
  #End: 180319-00051 remark
   
   #Begin: 180319-00051
   CALL l_arg_value_d.clear() 
   CALL l_dzce_d.clear() 

   LET l_arg_value_d[1] = g_chkparam.arg1   
   LET l_arg_value_d[2] = g_chkparam.arg2   
   LET l_arg_value_d[3] = g_chkparam.arg3   
   LET l_arg_value_d[4] = g_chkparam.arg4   
   LET l_arg_value_d[5] = g_chkparam.arg5   
   LET l_arg_value_d[6] = g_chkparam.arg6   
   LET l_arg_value_d[7] = g_chkparam.arg7   
   LET l_arg_value_d[8] = g_chkparam.arg8   
   LET l_arg_value_d[9] = g_chkparam.arg9   

   LET ls_date_format = cl_get_date_format() #日期格式

   LET l_sql = "SELECT dzce001,dzce002,dzce003,dzce004,dzce005,dzce006,dzce007,dzcestus ",
                "  FROM dzce_t",
                " WHERE dzce001 = ? AND dzce003 = ?",
                " ORDER BY dzce002"
   PREPARE get_dzce_pre FROM l_sql
   DECLARE get_dzce_cs CURSOR FOR get_dzce_pre
   LET l_i = 1
   OPEN  get_dzce_cs USING ms_chk_id, ms_chk_id_cust_flag
   FOREACH  get_dzce_cs INTO l_dzce_d[l_i].*
      LET l_i = l_i + 1
   END FOREACH
   CALL l_dzce_d.deleteElement(l_i) 

   FOR l_i = 1 TO l_dzce_d.getLength()
      LET l_i_str = l_dzce_d[l_i].dzce004 #參數名稱
      LET l_i_str = l_i_str.trim()

      CASE
         WHEN l_dzce_d[l_i].dzcestus = "1" #年月日
            LET l_old_str = "'arg",l_i_str,"'"
            LET l_new_str = "TO_DATE('",l_arg_value_d[l_i_str],"','",ls_date_format,"')"

         WHEN l_dzce_d[l_i].dzcestus = "2" #年月日時分秒
            LET l_old_str = "'arg",l_i_str,"'"
            LET l_new_str = "TO_DATE('",l_arg_value_d[l_i_str],"','",ls_date_format," HH24:MI:SS')"

         WHEN l_dzce_d[l_i].dzcestus = "3" #年月日時分秒毫秒
            LET l_old_str = "'arg",l_i_str,"'"
            LET l_new_str = "TO_TIMESTAMP('",l_arg_value_d[l_i_str],"','",ls_date_format," HH24:MI:SS.FF')"

         OTHERWISE
            LET l_old_str = "arg",l_i_str
            LET l_new_str = l_arg_value_d[l_i_str]
      END CASE
      IF g_t100debug >= 9 THEN
         DISPLAY "debug:l_old_str=",l_old_str,"<--"
         DISPLAY "debug:l_new_str=",l_new_str,"<--"
      END IF
      CALL l_dzcd003_sb.replace(l_old_str, l_new_str, 0)
   END FOR
   #End: 180319-00051

   ### 將公用變數值 替換到 SQL語句 ###
   LET l_tmp_str = "'",g_dept,"'"
   CALL l_dzcd003_sb.replace(":DEPT",l_tmp_str, 0)
   
   LET l_tmp_str = "'",g_dlang,"'"
   CALL l_dzcd003_sb.replace(":DLANG",l_tmp_str, 0)

   LET l_tmp_str = g_enterprise
   CALL l_dzcd003_sb.replace(":ENT",l_tmp_str, 0)

   LET l_tmp_str = "'",g_legal,"'"
   CALL l_dzcd003_sb.replace(":LEGAL",l_tmp_str, 0)

   LET l_tmp_str = "'",g_site,"'"
   CALL l_dzcd003_sb.replace(":SITE",l_tmp_str, 0)

   LET l_tmp_str =  "'",g_user,"'"
   CALL l_dzcd003_sb.replace(":USER",l_tmp_str, 0)

   LET l_tmp_str = "'",g_lang,"'"
   CALL l_dzcd003_sb.replace(":LANG",l_tmp_str, 0) 

   #20151229 by madey -modify-                                                                                 
   #LET l_tmp_str = "TO_DATE('",g_today,"','yyyy/mm/dd') "
   #LET l_tmp_str = "'",g_today,"'"
   LET l_tmp_str = cl_get_today_with_format() #ex TO_DATE('2015/01/23','YYYY/MM/DD') 
   #20151229 by madey -modify-
   CALL l_dzcd003_sb.replace(":TODAY",l_tmp_str, 0)

   #Begin: 180319-00051
   IF g_t100debug >= 9 THEN
      DISPLAY "debug:l_dzcd003=",l_dzcd003_sb.toString(),"<--"
   END IF
   #End: 180319-00051
   
   RETURN l_dzcd003_sb.toString()
END FUNCTION
############################################################
#+ @code
#+ 函式目的   1.執行處理完的SQL語句
#+           2.帶值到g_chkgaram.return1 ~ g_chkgaram.return5
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_sql       STRING      執行的SQL語句
#+
#+
############################################################
PRIVATE FUNCTION cl_chk_validate_fetch_sql_set_g_chkparam_return(p_sql)
  DEFINE p_sql         STRING                 #執行的SQL語句
   DEFINE l_cnt         LIKE type_t.num10      #資料筆數
   DEFINE l_err_msg     STRING

   #to do : 應該要限制會回傳值的長度？
   DEFINE l_get_val     RECORD
            return1     LIKE type_t.chr1000,   #校驗資料的回傳值1
            return2     LIKE type_t.chr1000,   #校驗資料的回傳值2
            return3     LIKE type_t.chr1000,   #校驗資料的回傳值3
            return4     LIKE type_t.chr1000,   #校驗資料的回傳值4
            return5     LIKE type_t.chr1000,   #校驗資料的回傳值5
            return6     LIKE type_t.chr1000,   #校驗資料的回傳值6
            return7     LIKE type_t.chr1000,   #校驗資料的回傳值7
            return8     LIKE type_t.chr1000,   #校驗資料的回傳值8
            return9     LIKE type_t.chr1000    #校驗資料的回傳值9
   END RECORD


   ### 執行處理完的SQL語句
   TRY
      PREPARE get_value1 FROM p_sql
      EXECUTE get_value1 INTO l_get_val.*  #使用record內的固定成員接收變數

      #資料存在時帶回record內固定成員所存的值
      LET g_chkparam.return1 = l_get_val.return1
      LET g_chkparam.return2 = l_get_val.return2
      LET g_chkparam.return3 = l_get_val.return3
      LET g_chkparam.return4 = l_get_val.return4
      LET g_chkparam.return5 = l_get_val.return5
      LET g_chkparam.return6 = l_get_val.return6
      LET g_chkparam.return7 = l_get_val.return7
      LET g_chkparam.return8 = l_get_val.return8
      LET g_chkparam.return9 = l_get_val.return9
     
   CATCH
      IF SQLCA.SQLCODE THEN #檢查SQL語句有無錯誤 - (防呆)
         LET l_err_msg = "SQL = ",p_sql,"/SQLCA.SQLCODE = ",SQLCA.SQLCODE
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "adz-00024"
         LET g_errparam.extend = l_err_msg
         LET g_errparam.popup = g_errshow
         CALL cl_err()

      END IF
   END TRY
   
   #DISPLAY "p_sql = ",p_sql
   
END FUNCTION

############################################################
#+ @code
#+ 函式目的   檢查是否存在,根據其SQL(l_dzcd003)進行檢查存在,若資料不存在則顯示錯誤訊息(l_dzcd004)
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_chk_id   CHAR(20)    校驗帶值識別碼
#+
#+ @return   BOOLEAN    FALSE(資料不存在或SQL語句錯誤或使用錯誤的校驗帶值識別碼)/TRUE(資料存在)
############################################################
PUBLIC FUNCTION cl_chk_validate_chk_exist(p_chk_id)
   DEFINE p_chk_id      LIKE dzcd_t.dzcd001      #校驗帶值識別碼
   DEFINE p_chk_id_cust_flag      LIKE dzcd_t.dzcd002      #客製否 #20141007
   DEFINE lb_have_cust  BOOLEAN                  #20141007
   DEFINE l_sql         STRING                   #執行的SQL語句
   DEFINE l_dzcd003     LIKE dzcd_t.dzcd003      #資料庫內儲存的SQL語句
   DEFINE l_dzcd004     LIKE dzcd_t.dzcd004      #不存在時的錯誤訊息
   DEFINE l_cnt         LIKE type_t.num5         #資料筆數
   DEFINE l_type        LIKE dzcd_t.dzcd005      #檢查校驗帶值型態
   DEFINE l_return      LIKE type_t.num5
   
   DEFINE l_i           LIKE type_t.num5
   DEFINE l_case_when   STRING
   DEFINE l_replace_str STRING
   DEFINE l_dzcd003_sb   base.StringBuffer        #替換SQL語句用
   DEFINE l_exist_cdn   DYNAMIC ARRAY OF RECORD   #存在時的條件
	     dzch002   LIKE dzch_t.dzch002,
	     dzch003   LIKE dzch_t.dzch003,
	     dzch004   LIKE dzch_t.dzch004        
	         END RECORD 

   #20141007
   #檢查是否被客製過
   CALL cl_chk_validate_chk_have_cust(p_chk_id) RETURNING l_cnt,lb_have_cust
   IF l_cnt > 0 THEN
      IF lb_have_cust THEN  
         LET p_chk_id_cust_flag = 'c' 
      ELSE
         LET p_chk_id_cust_flag = 's' 
      END IF

   ELSE
      #沒資料, 離開
      DISPLAY "no data in dzcd_t"
      INITIALIZE g_errparam TO NULL
     #LET g_errparam.code = "azz-00025"      #160623-00003 mark
      LET g_errparam.code = "adz-00884"      #160623-00003
      LET g_errparam.replace[1] = p_chk_id   #160623-00003
      LET g_errparam.EXTEND = NULL
      LET g_errparam.popup = g_errshow #20150817
      CALL cl_err()
     #RETURN
      RETURN FALSE #160321-00003
   END IF
   
   #檢查傳入校驗帶值識別碼的校驗帶值型態是否符合此函式使用
   SELECT dzcd005 INTO l_type FROM dzcd_t WHERE dzcd001 = p_chk_id
                                            AND dzcd002 = p_chk_id_cust_flag #20141007
   IF l_type ! = 1 THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "lib-00001"
      LET g_errparam.extend = ""
      LET g_errparam.popup = g_errshow
      CALL cl_err()

      RETURN FALSE
   END IF

   LET ms_title = g_chkparam.ls_title CLIPPED #20150817
   
   #Begin: 180319-00051
   LET ms_chk_id = p_chk_id
   LET ms_chk_id_cust_flag = p_chk_id_cust_flag
   #End: 180319-00051
   
   ### 1.載入 校驗帶值識別碼 在資料庫中對應的資料 - 呼叫函式
   CALL cl_chk_validate_load_db_data(p_chk_id) RETURNING l_dzcd003,l_dzcd004,l_exist_cdn

   ### 2.加入外部額外設定的WHERE條件到SQL語句中 - 呼叫函式
   LET l_dzcd003 = cl_chk_validate_add_where_condition(l_dzcd003)
   
   ### 3.當有設定存在時的條件判斷時,將SELECT COUNT(*)的語句改為SELECT CASE WHEN的語句
   IF l_exist_cdn.getLength() >0 THEN
	  ### 組合要取代的CASE WHEN 語句
	  LET l_case_when = "   CASE ",ASCII 10
	  FOR l_i = 1 TO l_exist_cdn.getLength()
	     LET  l_case_when = l_case_when,"      WHEN (",l_exist_cdn[l_i].dzch003,") THEN '",l_exist_cdn[l_i].dzch004,"' ",ASCII 10
	  END FOR
	  LET l_case_when = l_case_when,"      ELSE '1' END ",ASCII 10
	  #DISPLAY "l_case_when = ",l_case_when

      ### 組合要被取代的COUNT(*)字串
	  LET l_replace_str = l_dzcd003 CLIPPED
	  LET l_replace_str = l_replace_str.subString(l_replace_str.getIndexOf(G_COUNT_START,1)+7,l_replace_str.getIndexOf(G_COUNT_END,1)-1)
	  #DISPLAY "l_replace_str = ",l_replace_str
	  
	  ### 進行取代
	  LET l_dzcd003_sb = base.StringBuffer.create()
	  CALL l_dzcd003_sb.append(l_dzcd003)
	  CALL l_dzcd003_sb.replace(l_replace_str, l_case_when, 1)
	  LET l_dzcd003 = l_dzcd003_sb.toString()
	  #DISPLAY "l_dzcd003 = ",l_dzcd003
   END IF
   
   ### 3.將相關tag和外部參數的字元符先行剔除,才有辦法執行這句SQL - 呼叫函式
   LET l_sql = cl_chk_validate_replace_tag_para(l_dzcd003)
   
   #DISPLAY "l_sql FOR 檢查存在 = ",l_sql
   DISPLAY "l_sql=",l_sql  #180319-00051
   
   ### 4.執行處理完的SQL語句,回傳是否存在，如果不存在顯示錯誤訊息 - 呼叫函式
   ###   FALSE(資料不存在或SQL語句錯誤或使用錯誤的校驗帶值識別碼)/TRUE(資料存在)
   LET l_return = cl_chk_validate_fetch_sql_return_exist(l_sql,l_dzcd004,l_exist_cdn)
   
   RETURN l_return
END FUNCTION
############################################################
#+ @code
#+ 函式目的   加入額外的外部Where條件
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_dzcd003   CHAR(255)    校驗帶值識別碼
#+
#+ @return   STRING      處理後的SQL語句
############################################################
PRIVATE FUNCTION cl_chk_validate_add_where_condition(p_dzcd003)
   DEFINE p_dzcd003          LIKE dzcd_t.dzcd003      #資料庫內儲存的SQL語句
   DEFINE l_dzcd003_sb       base.StringBuffer        #替換SQL語句用
   DEFINE l_where_condition  STRING                   #額外加入的外部Where條件
   DEFINE r_sql              STRING                   #處理後的SQL語句
   
   IF g_chkparam.where IS NULL THEN
      LET g_chkparam.where="1=1"
   END IF
   
   LET l_where_condition = " AND ",g_chkparam.where,G_WHERE_END," "

   LET l_dzcd003_sb = base.StringBuffer.create()
   CALL l_dzcd003_sb.append(p_dzcd003)

   #以額外加入的外部Where條件取代Where條件結束符
   CALL l_dzcd003_sb.replace(G_WHERE_END, l_where_condition, 1)

   LET r_sql = l_dzcd003_sb.toString()
  
   RETURN r_sql

END FUNCTION
############################################################
#+ @code
#+ 函式目的   根據其SQL(l_dzcd003)檢查存在並帶出參照的欄位值,若資料筆數不唯一則顯示錯誤訊息(l_dzcd004)
#+           ,然後帶回預設值存至g_chkgaram.return1 ~ g_chkgaram.return9
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_chk_id   CHAR(20)    校驗帶值識別碼
#+
#+ @return   BOOLEAN    FALSE(資料筆數不唯一或SQL語句錯誤或使用錯誤的校驗帶值識別碼)/TRUE(資料筆數唯一且已帶值)
############################################################
PUBLIC FUNCTION cl_chk_validate_chk_exist_and_ref_val(p_chk_id)
   DEFINE p_chk_id        LIKE dzcd_t.dzcd001       #校驗帶值識別碼
   DEFINE p_chk_id_cust_flag        LIKE dzcd_t.dzcd002       #20141007:客製
   DEFINE l_sql           STRING                    #執行的SQL語句
   DEFINE l_dzcd003       LIKE dzcd_t.dzcd003       #資料庫內儲存的SQL語句
   DEFINE l_dzcd004       LIKE dzcd_t.dzcd004       #搜尋失敗時的錯誤訊息
   DEFINE l_type          LIKE dzcd_t.dzcd005       #檢查校驗帶值型態
   DEFINE l_return        LIKE type_t.num5
   
   DEFINE l_i             LIKE type_t.num5
   DEFINE l_case_when     STRING
   DEFINE l_replace_str   STRING
   DEFINE l_group_by_str   STRING
   DEFINE l_dzcd003_sb    base.StringBuffer        #替換SQL語句用
   DEFINE l_sql_cdn       STRING
   DEFINE l_exist_cdn     DYNAMIC ARRAY OF RECORD   #存在時的條件
      dzch002   LIKE dzch_t.dzch002,
      dzch003   LIKE dzch_t.dzch003,
      dzch004   LIKE dzch_t.dzch004        
          END RECORD
   DEFINE lb_have_cust  BOOLEAN
   DEFINE l_cnt         LIKE type_t.num5
   

   #檢查是否被客製過
   CALL cl_chk_validate_chk_have_cust(p_chk_id) RETURNING l_cnt,lb_have_cust
   IF l_cnt > 0 THEN
      IF lb_have_cust THEN  
         LET p_chk_id_cust_flag = 'c' 
      ELSE
         LET p_chk_id_cust_flag = 's' 
      END IF
   
   ELSE
      #沒資料, 離開
      DISPLAY "no data in dzcd_t"
      INITIALIZE g_errparam TO NULL
     #LET g_errparam.code = "azz-00025"      #160623-00003 mark
      LET g_errparam.code = "adz-00884"      #160623-00003
      LET g_errparam.replace[1] = p_chk_id   #160623-00003
      LET g_errparam.EXTEND = NULL
      LET g_errparam.popup = g_errshow #20150817
      CALL cl_err()
     #RETURN                                 #160623-00003 mark
      RETURN FALSE                           #160623-00003
   END IF

   #檢查傳入校驗帶值識別碼的校驗帶值型態是否符合此函式使用
   SELECT dzcd005 INTO l_type FROM dzcd_t WHERE dzcd001 = p_chk_id
                                            AND dzcd002 = p_chk_id_cust_flag #20141007
   IF l_type ! = 3 THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code =  "lib-00001"
      LET g_errparam.extend = ""
      LET g_errparam.popup = g_errshow
      CALL cl_err()

      RETURN FALSE
   END IF
   
   LET ms_title = g_chkparam.ls_title CLIPPED #20150817
   LET l_return = TRUE #160504-00021
   
   #Begin: 180319-00051
   LET ms_chk_id = p_chk_id
   LET ms_chk_id_cust_flag = p_chk_id_cust_flag
   #End: 180319-00051   

   ### 1.載入 校驗帶值識別碼 在資料庫中對應的資料 - 呼叫函式
   CALL cl_chk_validate_load_db_data(p_chk_id) RETURNING l_dzcd003,l_dzcd004,l_exist_cdn

   ### 2.加入外部額外設定的WHERE條件到SQL語句中 - 呼叫函式
   LET l_dzcd003 = cl_chk_validate_add_where_condition(l_dzcd003)
        
   ### 3.將相關tag和外部參數的字元符先行剔除,才有辦法執行這句SQL - 呼叫函式
   LET  l_sql = cl_chk_validate_replace_tag_para(l_dzcd003)
   DISPLAY "l_sql=",l_sql  #180319-00051

   ### 4.驗證SQL語句的資料筆數是否為一筆，如果不為一筆顯示錯誤訊息 - 呼叫函式
   ### FALSE(資料筆數不唯一或SQL語句錯誤或使用錯誤的校驗帶值識別碼)/TRUE(資料筆數唯一)
   IF cl_chk_validate_chk_unique(l_sql,l_dzcd004,l_type) THEN # 如果資料為一筆的話再帶值

      ### 5.判對資料存在時的判斷條件是否成立,如果成立顯示對應訊息
      #CALL cl_chk_validate_judge_exist_condition(p_chk_id,l_dzcd003) RETURNING l_return 
      
      ### 6.移除SQL語句中 '<count>...</count>,' 的範圍 - 呼叫函式
      LET l_sql = cl_chk_validate_remove_count_tag_range(l_dzcd003)
      
      ### 7.將相關tag的字元符先行剔除,才有辦法執行這句SQL - 呼叫函式
      LET l_sql = cl_chk_validate_replace_tag_para(l_sql)
      
      ### 8.執行處理完的SQL語,傳不同數量的值到g_chkgaram.return1 ~ g_chkgaram.return9 - 呼叫函式
      CALL cl_chk_validate_fetch_sql_set_g_chkparam_return(l_sql)
      
      ### 9.判斷存在時的判斷條件,並帶出對應錯誤訊息
      IF l_exist_cdn.getLength() >0 THEN
         LET l_sql_cdn = cl_chk_validate_remove_count_tag_range(l_dzcd003)
	     
	     ### 組合存在值的條件的CASE WHEN 語句
	     LET l_case_when = "   CASE ",ASCII 10
	     FOR l_i = 1 TO l_exist_cdn.getLength()
	        LET  l_case_when = l_case_when,"      WHEN (",l_exist_cdn[l_i].dzch003,") THEN '",l_exist_cdn[l_i].dzch004,"' ",ASCII 10
		 END FOR
		 LET l_case_when = l_case_when,"      ELSE '1' END ",ASCII 10
		 #DISPLAY "l_case_when = ",l_case_when
		 
		 ### 組合要被取代的COUNT(*)字串
		 LET l_replace_str = l_sql_cdn CLIPPED
		 LET l_replace_str = l_replace_str.subString(l_replace_str.getIndexOf(G_FIELD_START,1)+7,l_replace_str.getIndexOf(G_FIELD_END,1)-1)
		 #DISPLAY "l_replace_str = ",l_replace_str
		 
		 ### 組合要被消除的GROUP BY字串
		 LET l_group_by_str = l_sql_cdn CLIPPED
		 LET l_group_by_str = l_group_by_str.subString(l_group_by_str.getIndexOf(G_WHERE_END,1)+5,l_group_by_str.getLength())
		 #DISPLAY "l_group_by_str = ",l_group_by_str
		  
		 ### 進行取代
		 LET l_dzcd003_sb = base.StringBuffer.create()
		 CALL l_dzcd003_sb.append(l_sql_cdn)
		 CALL l_dzcd003_sb.replace(l_replace_str, l_case_when, 1)
		 CALL l_dzcd003_sb.replace(l_group_by_str, "", 1)
		 LET l_sql_cdn = l_dzcd003_sb.toString()
		 LET l_sql_cdn = cl_chk_validate_replace_tag_para(l_sql_cdn)
		 #DISPLAY "l_sql_cdn = ",l_sql_cdn
		 DISPLAY "l_sql2=",l_sql_cdn  #180319-00051
		 
		 ### 進行存在時的條件判斷
		 CALL cl_chk_validate_fetch_sql_return_exist(l_sql_cdn,l_dzcd004,l_exist_cdn) RETURNING l_return 
	  END IF
      
   ELSE
      ### 資料筆數不唯一或SQL語句錯誤->傳回預設值
      LET g_chkparam.return1 = g_chkparam.default1
      LET g_chkparam.return2 = g_chkparam.default2
      LET g_chkparam.return3 = g_chkparam.default3
      LET g_chkparam.return4 = g_chkparam.default4
      LET g_chkparam.return5 = g_chkparam.default5
      LET g_chkparam.return6 = g_chkparam.default6
      LET g_chkparam.return7 = g_chkparam.default7
      LET g_chkparam.return8 = g_chkparam.default8
      LET g_chkparam.return9 = g_chkparam.default9
      
     #Begin: 160504-00021 modify
     #RETURN FALSE
      LET l_return = FALSE
     #End: 160504-00021 modify
     
   END IF

  #Begin: 160504-00021 modify
  #RETURN TRUE 
   RETURN l_return
  #End: 160504-00021 modify
   
END FUNCTION
############################################################
#+ @code
#+ 函式目的   執行處理完的SQL語句,回傳是否存在，如果不存在顯示錯誤訊息
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_sql       STRING      執行的SQL語句
#+ @param    p_dzcd004   CHAR(20)    資料不存在時的錯誤訊息
#+ @param    p_exist_cdn ARRAY       存在時的判斷條件
#+
#+ @return   BOOLEAN     FALSE(資料不存在/SQL語句錯誤/存在時的判斷條件成立)/
#+                       TRUE(資料存在/資料存在且存在時的判斷條件不成立)
############################################################
PRIVATE FUNCTION cl_chk_validate_fetch_sql_return_exist(p_sql,p_dzcd004,p_exist_cdn)
   DEFINE p_sql           STRING                   #執行的SQL語句
   DEFINE p_dzcd004       LIKE dzcd_t.dzcd004      #資料不存在時的錯誤訊息
   DEFINE l_cnt           LIKE type_t.num10        #資料筆數
   DEFINE l_err_msg       STRING
   
   DEFINE l_i             LIKE type_t.num5
   DEFINE l_dzch004       DYNAMIC ARRAY OF LIKE dzch_t.dzch004
   DEFINE l_tmp           STRING
   
   DEFINE p_exist_cdn     DYNAMIC ARRAY OF RECORD  #存在時的條件
                dzch002     LIKE dzch_t.dzch002,
                dzch003     LIKE dzch_t.dzch003,
                dzch004     LIKE dzch_t.dzch004        
            END RECORD
  #DEFINE  ls_title       STRING #統一顯示秀在錯誤訊息多語言前面的字串 #20150817 mark
   DEFINE  ls_err_id      STRING #要置換的錯誤訊息
   DEFINE  ls_err_replace STRING #要換置的%1,%2,%3字串
   DEFINE  l_return       LIKE type_t.num5
   DEFINE l_tok          base.StringTokenizer #20140815:madey
   DEFINE l_tok_next     STRING               #20140815:madey
   DEFINE ls_err_exeprog STRING               #160321-00003 建議執行程式

   ### 1.執行處理完的SQL語句,得到存在筆數 - 呼叫函式
   TRY
      PREPARE chk_exist1 FROM p_sql
      DECLARE chk_exitt1_cs CURSOR FOR chk_exist1 
      
      LET l_i=1
      OPEN chk_exitt1_cs
      
      FOREACH chk_exitt1_cs INTO l_dzch004[l_i]
         IF l_dzch004[l_i] MATCHES "*.0" THEN
             LET l_tmp = l_dzch004[l_i]
             LET l_tmp = l_tmp.subString(1,l_tmp.getLength()-2)
             LET l_dzch004[l_i] = l_tmp
         END IF
         #DISPLAY "l_dzch004[l_i] = ",l_dzch004[l_i]
         LET l_i=l_i+1
      END FOREACH
      
      CALL l_dzch004.deleteElement(l_i)
      LET l_i=l_i-1
      #DISPLAY "sql = ",p_sql #180319-00051 remark:統一改在外層顯示sql
      #DISPLAY "存在筆數",l_dzch004[1]
   CATCH
      IF SQLCA.SQLCODE THEN #檢查SQL語句有無錯誤 - (防呆)
         LET l_err_msg = "SQL = ",p_sql,"/SQLCA.SQLCODE = ",SQLCA.SQLCODE
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "adz-00024"
         LET g_errparam.extend = l_err_msg
         LET g_errparam.popup = g_errshow
         CALL cl_err()

         RETURN FALSE
      END IF
   END TRY
   
   #DISPLAY "p_sql = ",p_sql

  #LET ls_title = g_chkparam.ls_title #20150817 mark
   
   ### 2.設定回傳值 ###
   IF p_exist_cdn.getLength()=0 THEN #無設定存在時的判斷條件時適用
      IF l_dzch004[1] = '0' THEN #資料不存在 FOR SQL語句為SELECT COUNT(*)的語句
         LET ls_err_id = p_dzcd004
         LET ls_err_replace = ""
         #抓取欲置換錯誤訊息的內容
         IF g_chkparam.err_str.getLength() > 0 THEN
           #CALL cl_chk_validate_get_err_str(ls_err_id) RETURNING ls_err_id,ls_err_replace
            CALL cl_chk_validate_get_err_str(ls_err_id) RETURNING ls_err_id,ls_err_replace,ls_err_exeprog #160321-00003
         END IF
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = ls_err_id
         LET g_errparam.extend = ms_title #20150817
         LET g_errparam.popup = g_errshow
         #20140815:madey -Begin-
         IF ls_err_replace.getLength() > 0 THEN
            LET l_i =1
            LET l_tok = base.StringTokenizer.CREATE(ls_err_replace,"|")
            WHILE l_tok.hasMoreTokens()
               LET l_tok_next = l_tok.nextToken()
               LET g_errparam.replace[l_i] = l_tok_next
               LET l_i = l_i + 1
               IF l_i > 7 THEN EXIT WHILE END IF #目前cl_err只有規畫7組replace變數
            END WHILE
         END IF
         #20140815:madey -End-
         LET g_errparam.exeprog = ls_err_exeprog #160321-00003
         CALL cl_err()
         #key值不存在時顯示的錯誤訊息
         LET l_return = FALSE
      ELSE
         LET l_return = TRUE
      END IF
   ELSE #有設定存在時的判斷條件時適用
      IF l_dzch004.getLength() = 0 THEN #資料不存在 FOR SQL語句為SELECT CASE WHEN的語句
         LET ls_err_id = p_dzcd004
         LET ls_err_replace = ""
         #抓取欲置換錯誤訊息的內容
         IF g_chkparam.err_str.getLength() > 0 THEN
           #CALL cl_chk_validate_get_err_str(ls_err_id) RETURNING ls_err_id,ls_err_replace
            CALL cl_chk_validate_get_err_str(ls_err_id) RETURNING ls_err_id,ls_err_replace,ls_err_exeprog #160321-00003
         END IF
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = ls_err_id
         LET g_errparam.extend = ms_title #20150817 
         LET g_errparam.popup = g_errshow
         #20140815:madey -Begin-
         IF ls_err_replace.getLength() > 0 THEN
            LET l_i =1
            LET l_tok = base.StringTokenizer.CREATE(ls_err_replace,"|")
            WHILE l_tok.hasMoreTokens()
               LET l_tok_next = l_tok.nextToken()
               LET g_errparam.replace[l_i] = l_tok_next
               LET l_i = l_i + 1
               IF l_i > 7 THEN EXIT WHILE END IF #目前cl_err只有規畫7組replace變數
            END WHILE
         END IF
         #20140815:madey -End-
         LET g_errparam.exeprog = ls_err_exeprog #160321-00003
         CALL cl_err()
         #key值不存在時顯示的錯誤訊息
         LET l_return = FALSE
      END IF

#20140508:madey 註解 -start-       
#檢查存在時,只要筆數>0就應該回傳True ,如果是多筆的話,帶值相關funciton會在前面就呼叫cl_chk_validate_chk_unique()確保唯一
#      IF l_dzch004.getLength() > 1 THEN #資料數大於一筆
#         CALL cl_err("資料數大於一筆","資料數大於一筆",g_errshow) 
#         LET l_return = FALSE
#      END IF
#      IF l_dzch004.getLength() = 1 THEN #資料等於一筆
#20140508:madey 註解 -end-       
       IF l_dzch004.getLength() > 0 THEN #資料大於0筆 #20140508:madey add
         IF l_dzch004[1] = '1' THEN #存在時的判斷條件皆不成立
            LET l_return = TRUE
         ELSE
            LET ls_err_id = l_dzch004[1]
            LET ls_err_replace = ""
            #抓取欲置換錯誤訊息的內容
            IF g_chkparam.err_str.getLength() > 0 THEN
              #CALL cl_chk_validate_get_err_str(ls_err_id) RETURNING ls_err_id,ls_err_replace
               CALL cl_chk_validate_get_err_str(ls_err_id) RETURNING ls_err_id,ls_err_replace,ls_err_exeprog #160321-00003
            END IF
            INITIALIZE g_errparam TO NULL
            LET g_errparam.code = ls_err_id
            LET g_errparam.extend = ms_title #20150817
            LET g_errparam.popup = g_errshow
            #20140815:madey -Begin-
            IF ls_err_replace.getLength() > 0 THEN
               LET l_i =1
               LET l_tok = base.StringTokenizer.CREATE(ls_err_replace,"|")
               WHILE l_tok.hasMoreTokens()
                  LET l_tok_next = l_tok.nextToken()
                  LET g_errparam.replace[l_i] = l_tok_next
                  LET l_i = l_i + 1
                  IF l_i > 7 THEN EXIT WHILE END IF #目前cl_err只有規畫7組replace變數
               END WHILE
            END IF
            #20140815:madey -End-
            LET g_errparam.exeprog = ls_err_exeprog #160321-00003
            CALL cl_err()
            #key值不存在時顯示的錯誤訊息
            LET l_return = FALSE
         END IF
      END IF
   END IF

   RETURN l_return
END FUNCTION
############################################################
#+ @code
#+ 函式目的   驗證SQL語句的資料筆數是否為一筆，如果資料筆數不唯一,顯示錯誤訊息(p_dzcd004)
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_sql       STRING      執行的SQL語句
#+
#+ @return   BOOLEAN     FALSE(資料筆數不唯一時或SQL語句錯誤)/TRUE(資料筆數唯一)
############################################################
PRIVATE FUNCTION cl_chk_validate_chk_unique(p_sql,p_dzcd004,p_type)
  DEFINE p_sql         STRING                #傳入的SQL語句
   DEFINE l_sql         STRING                #執行的SQL語句
   DEFINE l_cnt         LIKE type_t.num5      #資料筆數
   DEFINE p_dzcd004     LIKE dzcd_t.dzcd004   #不存在時的錯誤訊息
   DEFINE l_err_msg     STRING
   DEFINE p_type        LIKE dzcd_t.dzcd005   #檢查校驗帶值型態
   #Begin: 160321-00003
   DEFINE ls_err_id      STRING #要置換的錯誤訊息
   DEFINE ls_err_replace STRING #要換置的%1,%2,%3字串
   DEFINE l_tok          base.StringTokenizer
   DEFINE l_tok_next     STRING              
   DEFINE l_i            LIKE type_t.num5
   DEFINE ls_err_exeprog STRING               #建議執行程式
   #End: 160321-00003

   TRY 
      LET l_cnt = 0
      LET l_sql = "SELECT COUNT(*) FROM ( ", p_sql CLIPPED, ")"

      PREPARE chk_count_unique1 FROM l_sql
      EXECUTE chk_count_unique1 INTO l_cnt

   CATCH
      #檢查SQL語句有無錯誤 - (防呆)
      IF SQLCA.SQLCODE THEN
         LET l_err_msg = "SQL = ",l_sql,"/SQLCA.SQLCODE = ",SQLCA.SQLCODE
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code =  "adz-00024"
         LET g_errparam.extend = l_err_msg
         LET g_errparam.popup = g_errshow
         CALL cl_err()

         RETURN FALSE
      END IF
   END TRY
   
   IF l_cnt = 0 THEN
      IF p_type ! = 2 THEN #如果檢查校驗帶值型態為2帶值,則不顯示錯誤訊息
         #資料筆數不存在時,顯示錯誤訊息(p_dzcd004)
         
       #Begin :160321-00003
        #INITIALIZE g_errparam TO NULL
        #LET g_errparam.code =  p_dzcd004
        #LET g_errparam.extend = ms_title #20150817
        #LET g_errparam.popup = g_errshow
        #CALL cl_err()
         LET ls_err_id = p_dzcd004
         LET ls_err_replace = ""
         #抓取欲置換錯誤訊息的內容
         IF g_chkparam.err_str.getLength() > 0 THEN
            CALL cl_chk_validate_get_err_str(ls_err_id) RETURNING ls_err_id,ls_err_replace,ls_err_exeprog
         END IF
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = ls_err_id
         LET g_errparam.extend = ms_title
         LET g_errparam.popup = g_errshow
         IF ls_err_replace.getLength() > 0 THEN
            LET l_i =1
            LET l_tok = base.StringTokenizer.CREATE(ls_err_replace,"|")
            WHILE l_tok.hasMoreTokens()
               LET l_tok_next = l_tok.nextToken()
               LET g_errparam.replace[l_i] = l_tok_next
               LET l_i = l_i + 1
               IF l_i > 7 THEN EXIT WHILE END IF #目前cl_err只有規畫7組replace變數
            END WHILE
         END IF
         LET g_errparam.exeprog = ls_err_exeprog
         CALL cl_err()
      #End :160321-00003
      
      END IF
      RETURN FALSE
   ELSE
      ##資料筆數不唯一時,顯示錯誤訊息
      IF l_cnt > 1 THEN
         #IF p_type ! = 2 THEN #如果檢查校驗帶值型態為2帶值,則不顯示錯誤訊息
            INITIALIZE g_errparam TO NULL
            LET g_errparam.code =  "adz-00056"
            LET g_errparam.extend = ms_title #20150817
            LET g_errparam.popup = g_errshow
            CALL cl_err()

         #END IF
         RETURN FALSE
      END IF
   END IF
   
   RETURN TRUE
END FUNCTION
################################################################################
# Descriptions...: 檢查資料存在的判斷條件是否成立
# Memo...........:
# Usage..........: IF cl_chk_validate_judge_exist_condition (传入参数) THEN END IF
#                  
# Input parameter: p_chk_id   校驗帶值識別碼
#                : p_dzcd003   SQL語句(帶有TAG)
# Return code....: l_return    FALSE(存在的判斷條件皆不成立)/TRUE(存在的判斷條件至少一個成立)
# Date & Author..: 2013/11/08 By cch
# Modify.........:
################################################################################
PRIVATE FUNCTION cl_chk_validate_judge_exist_condition(p_chk_id,p_dzcd003)
   DEFINE p_chk_id           LIKE dzcd_t.dzcd001      #校驗帶值識別碼
   DEFINE p_dzcd003          LIKE dzcd_t.dzcd003      #資料庫內儲存的SQL語句
#Bebin:  161027-00006 -mark-  
#   DEFINE l_sql              STRING                   #執行的SQL語句
#   DEFINE l_cnt              LIKE type_t.num5         #資料筆數
#   DEFINE l_cnt2             LIKE type_t.num5         #資料筆數
#   DEFINE l_i                LIKE type_t.num5 
#   DEFINE l_dzch003          LIKE dzch_t.dzch003
#   DEFINE l_dzch004          LIKE dzch_t.dzch004
#   DEFINE l_where_condition  STRING              #額外加入的外部Where條件
#   DEFINE l_dzcd003_sb       base.StringBuffer   #替換SQL語句用
#   DEFINE l_err_msg          STRING
#   DEFINE l_return           LIKE type_t.num5
#
#   LET l_return = FALSE
#   
#   SELECT COUNT(1) INTO l_cnt FROM dzch_t WHERE dzch001=p_chk_id
#   FOR l_i = 1 TO l_cnt
#      #從dzch_t撈出判斷條件進行比對
#      SELECT dzch003,dzch004 INTO l_dzch003,l_dzch004 FROM dzch_t WHERE dzch001=p_chk_id AND dzch002=l_i
#
#      #將判斷條件和原本的SQL語句組合
#      LET l_where_condition = " AND ",l_dzch003,G_WHERE_END," " 
#      LET l_dzcd003_sb = base.StringBuffer.create()
#      CALL l_dzcd003_sb.append(p_dzcd003)
#      CALL l_dzcd003_sb.replace(G_WHERE_END, l_where_condition, 1)
#      LET l_sql = cl_chk_validate_replace_tag_para(l_dzcd003_sb.toString())#去除TAG
#    
#      ### 執行處理完的SQL語句,得到存在筆數
#      TRY
#         PREPARE chk_exist2 FROM l_sql
#         EXECUTE chk_exist2 INTO l_cnt2
#      CATCH
#       IF SQLCA.SQLCODE THEN #檢查SQL語句有無錯誤 - (防呆)
#          LET l_err_msg = "資料存在時的判斷/SQL = ",l_sql,"/SQLCA.SQLCODE = ",SQLCA.SQLCODE
#          INITIALIZE g_errparam TO NULL
#          LET g_errparam.code =  "adz-00024"
#          LET g_errparam.extend = l_err_msg
#          LET g_errparam.popup = g_errshow
#          CALL cl_err()
#
#       END IF
#      END TRY
#
#      #若存在的判斷條件成立則顯示對應的訊息
#      IF l_cnt2 > 0 THEN 
#         LET g_errno = l_dzch004 CLIPPED
#         INITIALIZE g_errparam TO NULL
#         LET g_errparam.code = l_dzch004
#         LET g_errparam.extend = "exist"
#         LET g_errparam.popup = g_errshow
#         CALL cl_err()
# #k存在時顯示的錯誤訊息
#         RETURN TRUE
#      END IF
#   END FOR
#
#   RETURN l_return
#End  161027-00006 -mark-
END FUNCTION
############################################################
#+ @code
#+ 函式目的   置換原本設定的錯誤訊息代碼和置換錯誤訊息多語言中的%1,%2,...
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_err_id       STRING   原本設定的錯誤訊息代號
#+
#+ @return   p_err_id       STRING   置換的錯誤訊息代號
#+ @return   ls_err_replace STRING   置換錯誤訊息多語言中的%1,%2,...
############################################################
PRIVATE FUNCTION cl_chk_validate_get_err_str(p_err_id)
   DEFINE p_err_id       STRING
   DEFINE l_str          STRING
   DEFINE l_arr          DYNAMIC ARRAY OF STRING
   DEFINE l_arr2          DYNAMIC ARRAY OF STRING  
   DEFINE ls_err_replace STRING
   DEFINE l_i            LIKE type_t.num5
   DEFINE l_tok          base.StringTokenizer
   DEFINE l_tok2         base.StringTokenizer
   DEFINE l_tok_next     STRING
   DEFINE li_pos_exe_prog  LIKE type_t.num5         #160321-00003
   DEFINE ls_err_exeprog   STRING                   #160321-00003

   LET l_str = ""
   LET ls_err_replace = ""
   LET ls_err_exeprog = "" #160321-00003

   #DISPLAY  "p_err_id = ",p_err_id
   #DISPLAY  "ls_err_replace = ",ls_err_replace
   
   #抓取有匹配的字串,ex: adz-aooi001|x|x|x|x 匹配 adz-aooi001*
   FOR l_i = 1 TO g_chkparam.err_str.getLength()
      IF g_chkparam.err_str[l_i] MATCHES p_err_id||"*" THEN
         LET l_str = g_chkparam.err_str[l_i]
         LET l_tok = base.StringTokenizer.create(l_str,"|")
         WHILE l_tok.hasMoreTokens()
            LET l_tok_next = l_tok.nextToken()
            CALL l_arr.appendElement()
            LET l_arr[l_arr.getLength()] = l_tok_next
         END WHILE
         EXIT FOR
      END IF
   END FOR

   #抓取 要置換的 錯誤訊息代號 和 要置換的錯誤訊息字串
   FOR l_i = 1 TO l_arr.getLength()
      IF l_i = 1 THEN
         LET l_tok2 = base.StringTokenizer.create(l_arr[l_i],":")
         WHILE l_tok2.hasMoreTokens()
            LET l_tok_next = l_tok2.nextToken()
            CALL l_arr2.appendElement()
            LET l_arr2[l_arr2.getLength()] = l_tok_next
         END WHILE

         IF l_arr2.getLength() = 2 THEN
            LET p_err_id = l_arr2[2] #要置換的 錯誤訊息代號
         END IF
      END IF

      IF l_i > 1 THEN
        #Begin: 160321-00003
        #LET ls_err_replace = ls_err_replace,l_arr[l_i],"|"
         LET li_pos_exe_prog = l_arr[l_i].getIndexOf(":EXEPROG",1)
         IF li_pos_exe_prog > 0 THEN
            LET ls_err_exeprog = l_arr[l_i].subString(li_pos_exe_prog+8,l_arr[l_i].getLength()) #要置換的 建議執行程式
         ELSE
            LET ls_err_replace = ls_err_replace,l_arr[l_i],"|"
         END IF
        #End: 160321-00003
      END IF
   END FOR

   #要置換的錯誤訊息字串
   LET ls_err_replace = ls_err_replace.subString(1,ls_err_replace.getLength()-1)

   #DISPLAY  "p_err_id = ",p_err_id
   #DISPLAY  "ls_err_replace = ",ls_err_replace
   #DISPLAY  "ls_err_exeprog=",ls_err_exeprog,"<---"  #160321-00003
   
  #RETURN p_err_id,ls_err_replace
   RETURN p_err_id,ls_err_replace,ls_err_exeprog #160321-00003
END FUNCTION

################################################################################
# Descriptions...: 檢查是否有存在且是否被客製過
# Memo...........:
# Usage..........: CALL s_aooi150_ins (传入参数)
#                  RETURNING 回传参数
# Input parameter: v_id
# Return code....: COUNT      0:根本沒有設計資料  1:1筆設計資料
#                : BOOLEAN    TRUE:有被客製 FALSE:沒有 
# Date & Author..: 20141007 By madey
# Modify.........:
################################################################################
PUBLIC FUNCTION cl_chk_validate_chk_have_cust(p_chk_id)
   DEFINE p_chk_id     LIKE dzcd_t.dzcd001
   DEFINE li_cnt       LIKE type_t.num5
   DEFINE li_cnt_cust  LIKE type_t.num5
   DEFINE lb_have_cust BOOLEAN


 TRY

   #確認v是否存在
   LET li_cnt = 0
   SELECT COUNT(1) INTO li_cnt FROM dzcd_t 
    WHERE dzcd001=p_chk_id
   IF li_cnt > 0 THEN
      LET li_cnt_cust = 0
      SELECT COUNT(1) INTO li_cnt_cust FROM dzcd_t 
       WHERE dzcd001=p_chk_id AND dzcd002='c'
      IF li_cnt_cust > 0 THEN
         LET lb_have_cust = TRUE
      ELSE
         LET lb_have_cust = FALSE
      END IF
   ELSE
      LET lb_have_cust = FALSE
   END IF
   
   RETURN li_cnt,lb_have_cust
 

 CATCH
    DISPLAY "ERROR:cl_chk_validate_chk_have_cust(",p_chk_id,"),SQLCA.sqlcode=",SQLCA.sqlcode
    RETURN FALSE
 END TRY
 
END FUNCTION

 
{</section>}
 
