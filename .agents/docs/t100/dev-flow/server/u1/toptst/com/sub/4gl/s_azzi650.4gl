#該程式未解開Section, 採用最新樣板產出!
#該程式非freestyle程式!
{<section id="s_azzi650.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0007(1900-01-01 00:00:00), PR版次:0007(2020-05-21 09:45:03)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000653
#+ Filename...: s_azzi650
#+ Description: ACC類元件
#+ Creator....: 00768(2013-12-03 15:59:49)
#+ Modifier...: 00000 -SD/PR- 07804
 
{</section>}
 
{<section id="s_azzi650.global" type="s" >}
#應用 p00 樣板自動產生(Version:6)
#add-point:填寫註解說明 name="main.memo"
#170303-00027#2   2017/03/03 add by 06814          extend加上詳細訊息
#200520-00017#1   2020/05/20  By 07804    1.修正 200426-00004#1 7.應用元件/校驗,當資料為NULL時,不需往下檢查
#                                         2.修正 s_azzi650_chk_exist(),若p_oocq002為空,不需檢查 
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
 
{<section id="s_azzi650.free_style_variable" type="s" >}
#add-point:free_style模組變數(Module Variable) name="free_style.variable"

#end add-point
 
{</section>}
 
{<section id="s_azzi650.global_variable" type="s" >}
#add-point:自定義模組變數(Module Variable) name="global.variable"

#end add-point
 
{</section>}
 
{<section id="s_azzi650.other_dialog" type="s" >}

 
{</section>}
 
{<section id="s_azzi650.other_function" readonly="Y" type="s" >}
################################################################################
# Descriptions...: 獲取程式編號
# Memo...........:
# Usage..........: CALL s_azzi650_chk_exit_get_program(p_gzzz004)
#                  RETURNING r_msg
# Input parameter: p_gzzz004   應用分類
# Return code....: r_msg       程式編號
# Date & Author..: 2013/12/03 By zhangllc
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi650_chk_exit_get_program(p_gzzz004)
DEFINE p_gzzz004   LIKE gzzz_t.gzzz004
DEFINE l_gzzz001   LIKE gzzz_t.gzzz001   #作业编号
DEFINE l_gzzal003  LIKE gzzal_t.gzzal003 #作业名称
DEFINE r_msg       STRING
DEFINE l_sql       STRING

   #160310-00019#8 Add By Ken 160412(S) 使用實體4gl搭配ACC碼時，需自行到這裡新增對應的作業名稱回稱
   CASE
      WHEN p_gzzz004 = '2002'
         SELECT gzzal003 INTO l_gzzal003
           FROM gzzal_t
          WHERE gzzal001 = 'arti003'
            AND gzzal002 = g_lang 
          LET r_msg = l_gzzal003,'[arti003]' CLIPPED
          RETURN r_msg            
   END CASE
   #160310-00019#8 Add By Ken 160412(E) 

   CALL s_chr_add_quotes(p_gzzz004) RETURNING p_gzzz004

   LET l_sql = "SELECT gzzz001 FROM gzzz_t ",
               " WHERE (gzzz002 = 'aooi300' OR gzzz002 = 'aooi310' OR gzzz002 = 'aooi301' ) ",
               "   AND gzzz004 = '",p_gzzz004,"' "
   DECLARE s_azzi650_chk_exit_get_program_c SCROLL CURSOR FROM l_sql                                                                                    
   OPEN s_azzi650_chk_exit_get_program_c                                                        
   FETCH FIRST s_azzi650_chk_exit_get_program_c INTO l_gzzz001
   CLOSE s_azzi650_chk_exit_get_program_c

   IF cl_null(l_gzzz001) THEN
      LET r_msg = '[aooi301]'
      RETURN r_msg
   END IF
  
   LET r_msg = '[',l_gzzz001,']'
   SELECT gzzal003 INTO l_gzzal003
     FROM gzzal_t
    WHERE gzzal001=l_gzzz001
      AND gzzal002=g_lang
  
   IF cl_null(l_gzzal003) THEN RETURN r_msg END IF
   LET r_msg = l_gzzal003,r_msg CLIPPED
   RETURN r_msg
END FUNCTION
################################################################################
# Descriptions...: 檢查是否存在此應用分類碼(ACC)資料
# Memo...........:
# Usage..........: CALL s_azzi650_chk_exist(p_oocq001,p_oocq002)
#                  RETURNING r_success
# Input parameter: p_oocq001   應用分類
#                : p_oocq002   應用分類碼
# Return code....: r_success   處理狀態TRUE/FALSE
# Date & Author..: 2013/12/03 By zhangllc
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi650_chk_exist(p_oocq001,p_oocq002)
DEFINE p_oocq001   LIKE oocq_t.oocq001
DEFINE p_oocq002   LIKE oocq_t.oocq002
DEFINE r_success   LIKE type_t.num5
DEFINE l_oocqstus  LIKE oocq_t.oocqstus
DEFINE l_msg       STRING

   WHENEVER ERROR CONTINUE
   LET r_success = TRUE
   
   #200520-00017#1-(S) add
   #因應開帳,若分類碼為空,不需檢查
   IF cl_null(p_oocq002) THEN
      RETURN r_success 
   END IF
   #200520-00017#1-(E) add
   
   IF cl_null(p_oocq001) OR cl_null(p_oocq002) THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'sub-00001'
      LET g_errparam.extend = ''
      LET g_errparam.popup = TRUE
      CALL cl_err()

      LET r_success = FALSE
      RETURN r_success
   END IF
   
   SELECT oocqstus INTO l_oocqstus FROM oocq_t
    WHERE oocqent = g_enterprise
      AND oocq001 = p_oocq001
      AND oocq002 = p_oocq002
   CASE WHEN l_oocqstus = 'N'
             CALL s_azzi650_chk_exit_get_program(p_oocq001) RETURNING l_msg
             #资料在作业%1中无效,请检查！  请维护后,重新输入！
             INITIALIZE g_errparam TO NULL
             LET g_errparam.code = 'sub-00295'
             #LET g_errparam.extend = ''         #170303-00027#2 20170303 mark by beckxie
             LET g_errparam.extend = p_oocq002   #170303-00027#2 20170303 add by beckxie
             LET g_errparam.popup = TRUE
             LET g_errparam.replace[1] = l_msg
             #dorislai-20150630-add----(S)
             LET g_errparam.exeprog = l_msg.subString(l_msg.getIndexOf("[",1)+1,l_msg.getIndexOf("[",1)+7)
             #dorislai-20150630-add----(E)
             CALL cl_err()

             LET r_success = FALSE
        WHEN SQLCA.sqlcode = 100
             CALL s_azzi650_chk_exit_get_program(p_oocq001) RETURNING l_msg
             #资料不存在于作业%1中,请检查！  请维护后,重新输入！
             INITIALIZE g_errparam TO NULL
             LET g_errparam.code = 'sub-00294'
             #LET g_errparam.extend = ''         #170303-00027#2 20170303 mark by beckxie
             LET g_errparam.extend = p_oocq002   #170303-00027#2 20170303 add by beckxie
             LET g_errparam.popup = TRUE
             LET g_errparam.replace[1] = l_msg
             #dorislai-20150630-add----(S)
             LET g_errparam.exeprog = l_msg.subString(l_msg.getIndexOf("[",1)+1,l_msg.getIndexOf("[",1)+7)
             #dorislai-20150630-add----(E)
             CALL cl_err()

             LET r_success = FALSE
        WHEN SQLCA.SQLCODE != 0
             INITIALIZE g_errparam TO NULL
             LET g_errparam.code = SQLCA.SQLCODE
             #LET g_errparam.extend = ''         #170303-00027#2 20170303 mark by beckxie
             LET g_errparam.extend = p_oocq002   #170303-00027#2 20170303 add by beckxie
             LET g_errparam.popup = TRUE
             CALL cl_err()

             LET r_success = FALSE
   END CASE

   RETURN r_success
END FUNCTION
################################################################################
# Descriptions...: 檢查是否存在此應用分類碼(ACC)資料,并带出说明
# Memo...........:
# Usage..........: s_azzi650_chk_exist_and_desc(p_oocq001,p_oocq002)
#                  RETURNING r_success,r_oocql004
# Input parameter: p_oocq001   應用分類
#                : p_oocq002   應用分類碼
# Return code....: r_success   處理狀態TRUE/FALSE
#                : r_oocql004  應用分類說明
# Date & Author..: 2013/12/20 By zhangllc
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi650_chk_exist_and_desc(p_oocq001,p_oocq002)
DEFINE p_oocq001   LIKE oocq_t.oocq001
DEFINE p_oocq002   LIKE oocq_t.oocq002
DEFINE r_success   LIKE type_t.num5
DEFINE r_oocql004  LIKE oocql_t.oocql004
DEFINE l_oocqstus  LIKE oocq_t.oocqstus
DEFINE l_msg       STRING

   WHENEVER ERROR CONTINUE
   LET r_success = TRUE
   
   IF cl_null(p_oocq001) OR cl_null(p_oocq002) THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'sub-00001'
      LET g_errparam.extend = ''
      LET g_errparam.popup = TRUE
      CALL cl_err()

      LET r_success = FALSE
      RETURN r_success,r_oocql004
   END IF
   
   SELECT oocqstus,oocql004 INTO l_oocqstus,r_oocql004
     FROM oocq_t LEFT JOIN oocql_t ON oocqent = oocqlent AND oocq001 = oocql001 AND oocq002 = oocql002 AND oocql003 = g_dlang
    WHERE oocqent = g_enterprise
      AND oocq001 = p_oocq001
      AND oocq002 = p_oocq002
   CASE WHEN l_oocqstus = 'N'
             CALL s_azzi650_chk_exit_get_program(p_oocq001) RETURNING l_msg
             #资料在作业%1中无效,请检查！  请维护后,重新输入！
             INITIALIZE g_errparam TO NULL
             LET g_errparam.code = 'sub-00295'
             LET g_errparam.extend = ''
             LET g_errparam.popup = TRUE
             LET g_errparam.replace[1] = l_msg
             #dorislai-20150630-add----(S)
             LET g_errparam.exeprog = l_msg.subString(l_msg.getIndexOf("[",1)+1,l_msg.getIndexOf("[",1)+7)
             #dorislai-20150630-add----(E)
             CALL cl_err()

             LET r_success = FALSE
             LET r_oocql004= ''
        WHEN SQLCA.sqlcode = 100
             CALL s_azzi650_chk_exit_get_program(p_oocq001) RETURNING l_msg
             #资料不存在于作业%1中,请检查！  请维护后,重新输入！
             INITIALIZE g_errparam TO NULL
             LET g_errparam.code = 'sub-00294'
             LET g_errparam.extend = ''
             LET g_errparam.popup = TRUE
             LET g_errparam.replace[1] = l_msg
             #dorislai-20150630-add----(S)
             LET g_errparam.exeprog = l_msg.subString(l_msg.getIndexOf("[",1)+1,l_msg.getIndexOf("[",1)+7)
             #dorislai-20150630-add----(E)
             CALL cl_err()

             LET r_success = FALSE
             LET r_oocql004= ''
        WHEN SQLCA.SQLCODE != 0
             INITIALIZE g_errparam TO NULL
             LET g_errparam.code = SQLCA.SQLCODE
             LET g_errparam.extend = ''
             LET g_errparam.popup = TRUE
             CALL cl_err()

             LET r_success = FALSE
             LET r_oocql004= ''
   END CASE

   RETURN r_success,r_oocql004
END FUNCTION

 
{</section>}
 
