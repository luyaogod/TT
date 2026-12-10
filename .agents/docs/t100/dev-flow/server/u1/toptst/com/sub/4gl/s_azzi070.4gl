#該程式未解開Section, 採用最新樣板產出!
#該程式為freestyle程式!
{<section id="s_azzi070.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0013(1900-01-01 00:00:00), PR版次:0013(2019-12-26 10:42:04)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000702
#+ Filename...: s_azzi070
#+ Description: azzi070用-模組建置及檢查
#+ Creator....: 00845(2013-12-11 11:46:34)
#+ Modifier...: 00000 -SD/PR- 01534
 
{</section>}
 
{<section id="s_azzi070.global" type="s" >}
#應用 p00 樣板自動產生(Version:6)
#add-point:填寫註解說明 name="main.memo"
#+ Modifier...: No.160506-00033#1  2016/05/06  By jrg542  azzi070 單身新增資料的時候，程式會掛掉
#+ Modifier...: No.170908-00029#1  2017/09/08  By frank0521 增加單據別參數(azzi991)有異動存檔時，幫忙gen出q_azzi991.4gl
#+ Modifier...: No.170830-00058#14 2017/10/25  by 02294   增加产出q_axci401.4gl
#+ Modifier...: No.180111-00029#1  2018/01/11  by 08146   azzi070 建立模組時，多增加建立fr 目錄 ，此目錄含有各語系目錄
#+ Modifier...: No.190806-00025#2  2019/12/11  by 01534   增加產出q_azzp999.4gl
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
 
{<section id="s_azzi070.free_style_variable" type="s" >}
#add-point:free_style模組變數(Module Variable) name="free_style.variable"

#end add-point
 
{</section>}
 
{<section id="s_azzi070.global_variable" type="s" >}
#add-point:自定義模組變數(Module Variable) name="global.variable"
DEFINE g_qry DYNAMIC ARRAY OF RECORD 
         dzca001   LIKE dzca_t.dzca001,   #開窗查詢程式編號
         dzca002   LIKE dzca_t.dzca002,   #客製標示         
         dzcastus  LIKE dzca_t.dzcastus,  #開窗查詢程式狀態碼
         pathstus  LIKE dzca_t.dzcastus,  #實際是否存在狀態碼(判斷實體4gl是否存在 存在pathstus = 'Y')
         gzzn003   LIKE gzzn_t.gzzn003    #azzi905 狀態碼
             END RECORD
DEFINE g_error   STRING
#end add-point
 
{</section>}
 
{<section id="s_azzi070.other_dialog" type="s" >}

 
{</section>}
 
{<section id="s_azzi070.other_function" readonly="Y" type="s" >}
#+ 產生 q_total 程式
PUBLIC FUNCTION s_azzi070_gen_qry()
   
   #產生準備寫入的清單
   CALL g_qry.clear()
   CALL s_azzi070_gen_q_total()
   #呼叫寫入
   CALL s_azzi070_gen_qryfunction("q_total.4gl")
END FUNCTION

################################################################################
# Descriptions...: 產生q_azzi650.4gl
# Memo...........:
# Usage..........: CALL s_azzi070_gen_azzi650()
#                   
# Input parameter: 
# Return code....: 
# Date & Author..: 2015/01/08 By jrg542
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_azzi650()
   #產生準備寫入的清單
   CALL g_qry.clear()
   CALL s_azzi070_gen_q_azzi650()
   #呼叫寫入
   CALL s_azzi070_gen_qryfunction("q_azzi650.4gl")
END FUNCTION

################################################################################
# Descriptions...: 產生q_agli041.4gl
# Memo...........:
# Usage..........: CALL s_azzi070_gen_agli041()
#                  
# Input parameter: 
# Return code....: 
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_agli041()
   #產生準備寫入的清單
   CALL g_qry.clear()
   CALL s_azzi070_gen_q_agli041()
   #呼叫寫入
   CALL s_azzi070_gen_qryfunction("q_agli041.4gl")
END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL s_azzi070_gen_q_total()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
# Return code....: 回传参数变量1   回传参数变量说明1
# Date & Author..: 2015/01/08 By jrg542
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_q_total()
    DEFINE li_cnt  LIKE type_t.num5
   DEFINE l_dzca  RECORD
            dzca001 LIKE dzca_t.dzca001,
            dzca002 LIKE dzca_t.dzca002
                END RECORD
   DEFINE lc_dzca001  LIKE dzca_t.dzca001

   CALL g_qry.clear()

   #抓取qry的設計資料
   DECLARE dzca_cs CURSOR FOR
    SELECT dzca001,dzca002,"","" FROM dzca_t
#    WHERE dzcastus = "Y"
     ORDER BY dzca001,dzca002

   LET li_cnt = 1

   FOREACH dzca_cs INTO g_qry[li_cnt].*
      #設定特殊需要濾除的項目
      IF g_qry[li_cnt].dzca001 = "q_common" THEN
         CONTINUE FOREACH
      END IF

      #假如有標準轉客製，以客製為主，濾掉標準的避免有重複在 q_qry
      IF (lc_dzca001 = g_qry[li_cnt].dzca001) AND g_qry[li_cnt].dzca002 = 's' THEN
         CALL g_qry.deleteElement(li_cnt)
         CONTINUE FOREACH
      END IF

      LET lc_dzca001 = g_qry[li_cnt].dzca001
      LET li_cnt = li_cnt + 1
   END FOREACH

   CALL g_qry.deleteElement(li_cnt)

   #檢查gzzn資料
   CALL s_azzi070_gen_chk_gzzn()
   #檢查路徑資料
   CALL s_azzi070_gen_chk_path()
   #檢查客製路徑資料
   CALL s_azzi070_gen_chk_cust_path()   
END FUNCTION

################################################################################
# Descriptions...: 準備要產生 q_azzi650 需要的資料
# Memo...........:
# Usage..........: CALL s_azzi070_gen_q_azzi650()
#                  RETURNING 回传参数
# Input parameter: 
# Return code....: 
# Date & Author..: 2015/01/08 By jrg542
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_q_azzi650()
   DEFINE li_cnt  LIKE type_t.num5
   DEFINE l_dzca  RECORD
            dzca001 LIKE dzca_t.dzca001,
            dzca002 LIKE dzca_t.dzca002
                END RECORD
   DEFINE lc_dzca001  LIKE dzca_t.dzca001

   CALL g_qry.clear()

   #抓取qry的設計資料
  
   DECLARE s_azzi070_azzi650_cs CURSOR FOR
   SELECT dzca001, dzca002, '', ''
    FROM dzca_t
     WHERE dzca001 IN
       (SELECT UNIQUE gzad007 FROM gzad_t WHERE gzad007 IS NOT NULL)
     OR    dzca001 IN
       (SELECT UNIQUE gzaj007 FROM gzaj_t WHERE gzaj007 IS NOT NULL)

     ORDER BY dzca001, dzca002

   LET li_cnt = 1

   FOREACH s_azzi070_azzi650_cs INTO g_qry[li_cnt].*
      #設定特殊需要濾除的項目
      IF g_qry[li_cnt].dzca001 = "q_common" THEN
         CONTINUE FOREACH 
      END IF

      #假如有標準轉客製，以客製為主，濾掉標準的避免有重複在 q_qry
      IF (lc_dzca001 = g_qry[li_cnt].dzca001) AND g_qry[li_cnt].dzca002 = 's' THEN
         CALL g_qry.deleteElement(li_cnt)
         CONTINUE FOREACH
      END IF

      LET g_qry[li_cnt].pathstus = "Y" 
      LET g_qry[li_cnt].gzzn003 = "Y" 
      LET lc_dzca001 = g_qry[li_cnt].dzca001
      LET li_cnt = li_cnt + 1
   END FOREACH
   CALL g_qry.deleteElement(li_cnt)

   FREE s_azzi070_azzi650_cs 
END FUNCTION

################################################################################
# Descriptions...: 準備要產生 q_agli041 需要的資料
# Memo...........:
# Usage..........: CALL s_azzi070_gen_q_agli041()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
# Return code....: 回传参数变量1   回传参数变量说明1
# Date & Author..: 日期 By 作者
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_q_agli041()
   DEFINE li_cnt  LIKE type_t.num5
   DEFINE l_dzca  RECORD
            dzca001 LIKE dzca_t.dzca001,
            dzca002 LIKE dzca_t.dzca002
                END RECORD
   DEFINE lc_dzca001  LIKE dzca_t.dzca001

   CALL g_qry.clear()

   #抓取qry的設計資料
   DECLARE s_azzi070_agli041_cs CURSOR FOR
    SELECT dzca001,dzca002,'','' FROM dzca_t
     WHERE dzca001 IN (SELECT UNIQUE gzag002 FROM gzag_t
                        WHERE gzag002 IS NOT NULL )
     ORDER BY dzca001,dzca002

   LET li_cnt = 1

   FOREACH s_azzi070_agli041_cs INTO g_qry[li_cnt].*
      #設定特殊需要濾除的項目
      IF g_qry[li_cnt].dzca001 = "q_common" THEN
         CONTINUE FOREACH 
      END IF

      #假如有標準轉客製，以客製為主，濾掉標準的避免有重複在 q_qry
      IF (lc_dzca001 = g_qry[li_cnt].dzca001) AND g_qry[li_cnt].dzca002 = 's' THEN
         CALL g_qry.deleteElement(li_cnt)
         CONTINUE FOREACH
      END IF

      LET g_qry[li_cnt].pathstus = "Y" 
      LET g_qry[li_cnt].gzzn003 = "Y" 
      LET lc_dzca001 = g_qry[li_cnt].dzca001
      LET li_cnt = li_cnt + 1
   END FOREACH

   CALL g_qry.deleteElement(li_cnt)
   FREE s_azzi070_agli041_cs
END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL s_azzi070_gen_qryfunction(ls_filename)
#                  RETURNING 回传参数
# Input parameter: ls_filename  STRING
# Return code....: 
# Date & Author..: 2015/01/08 By jrg542
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_qryfunction(ls_filename)
   DEFINE l_channel    base.Channel
   DEFINE ls_filename  STRING
   DEFINE ls_msg       STRING
   DEFINE ls_path      STRING
   DEFINE li_cnt       LIKE type_t.num5
   DEFINE ls_path_tmp  STRING
   DEFINE li_status    LIKE type_t.num5

   LET g_error = ""
   DISPLAY "ls_filename:",ls_filename  #lixhcs
   #產生路徑:$QRY/4gl
   LET ls_path = os.Path.join(FGL_GETENV("QRY"),"4gl") 
   LET ls_path_tmp = ls_path
   #準備寫入q_total.4gl
   LET ls_path = os.Path.join(ls_path,ls_filename)  #/u1/t10dev/com/qry/4gl

   IF os.Path.exists(ls_path) THEN
      IF NOT os.Path.delete(ls_path) THEN 
         INITIALIZE g_errparam TO NULL
         LET g_errparam.code = "-587"
         LET g_errparam.extend = "ERROR:"
         LET g_errparam.popup = TRUE
         CALL cl_err()
      END IF
   END IF

   #寫入檔案
   IF g_qry.getLength() > 0 THEN
      LET l_channel = base.Channel.create()
      CALL l_channel.openFile(ls_path,"w")
      CALL l_channel.setDelimiter("")

      #寫入
      CALL l_channel.writeLine("#+ Version..: T100-") 
      CALL l_channel.writeLine("#+ ") 
      LET ls_msg = "#+ 產生q_total的帳號:",FGL_GETENV("LOGNAME")
      CALL l_channel.writeLine(ls_msg) 
      LET ls_msg = "#+ 產生q_total的時間:",cl_get_current()
      CALL l_channel.writeLine(ls_msg)       

      LET ls_msg = "PUBLIC FUNCTION ",os.Path.rootname(ls_filename),"(lc_form)"
      CALL l_channel.writeLine(ls_msg) 
      CALL l_channel.writeLine("   DEFINE lc_form STRING") 
      CALL l_channel.writeLine("   CASE lc_form") 

      FOR li_cnt = 1 TO g_qry.getLength()
         #寫進q_total.4gl
         #pathstus 判斷實體4gl是否存在 存在pathstus = 'Y'
         IF g_qry[li_cnt].pathstus = "Y" AND g_qry[li_cnt].gzzn003 = "Y" THEN

            #檢查檔案是否存在
            LET li_status = s_azzi070_chk_q_exists(g_qry[li_cnt].dzca001,g_qry[li_cnt].dzca002)
            CASE  #0 正常/1 缺少4gl/2 缺少42m
               WHEN li_status = 0
                  LET ls_msg = '      WHEN "',g_qry[li_cnt].dzca001 CLIPPED,'" CALL ',g_qry[li_cnt].dzca001 CLIPPED,'()' 
                  CALL l_channel.writeLine(ls_msg)

               WHEN li_status = 1
                  LET ls_msg = "#     產生q_total時,設定在r.q的",g_qry[li_cnt].dzca001 CLIPPED," 4gl並未被正常產出,所以註解掉"
                  CALL l_channel.writeLine(ls_msg)
                  LET ls_msg = '#     WHEN "',g_qry[li_cnt].dzca001 CLIPPED,'" CALL ',g_qry[li_cnt].dzca001 CLIPPED,'()'
                  CALL l_channel.writeLine(ls_msg)

               WHEN li_status = 2
                  LET ls_msg = "#     產生q_total時,設定在r.q的",g_qry[li_cnt].dzca001 CLIPPED," 42m無法編譯成功,所以註解掉"
                  CALL l_channel.writeLine(ls_msg)
                  LET ls_msg = '#     WHEN "',g_qry[li_cnt].dzca001 CLIPPED,'" CALL ',g_qry[li_cnt].dzca001 CLIPPED,'()'
                  CALL l_channel.writeLine(ls_msg)
            END CASE

         ELSE
            IF NOT cl_null(g_qry[li_cnt].dzca001 CLIPPED) THEN
               CASE
                  WHEN g_qry[li_cnt].pathstus <> "Y"
                     LET g_error = g_error, g_qry[li_cnt].dzca001 CLIPPED,"檔案不存在,"
                  WHEN g_qry[li_cnt].gzzn003 <> "Y"
                     LET g_error = g_error, g_qry[li_cnt].dzca001 CLIPPED,"gzzn003未勾選,"                  
               END CASE
            END IF
         END IF
      END FOR

      #將結尾兩行寫入q_total.4gl
      CALL l_channel.writeLine("      WHEN \"no_show\" EXIT CASE") 
      CALL l_channel.writeLine("   END CASE") 
      CALL l_channel.writeLine("END FUNCTION") 

      #關閉寫檔功能
      CALL l_channel.close()

      IF g_error.getLength() > 0 THEN
         DISPLAY "WARNING:請關注列示出來 q_total 的問題:",g_error.subString(1,g_error.getLength()-1)
      END IF

      #加做 r.c q_total 及 r.l qry (使用 WAIT模式，不可以 RUN WITHOUT WAITING)
      IF os.Path.chdir(ls_path_tmp) THEN
         LET ls_msg = "r.c ",os.Path.rootname(ls_filename)
         RUN ls_msg
         CASE 
            WHEN ls_filename = "q_total.4gl"
               RUN "r.l qry"
               RUN "r.l cqry"
            OTHERWISE
               LET ls_msg = "r.l ",ls_filename.subString(1,ls_filename.getLength()-4) ," ALL" 
               #DISPLAY ls_msg 
               RUN ls_msg  WITHOUT WAITING        
         END CASE 
      END IF
   END IF
END FUNCTION

################################################################################
# Descriptions...: 描述说明
# Memo...........:
# Usage..........: CALL s_azzi070_chk_q_exists(ls_file,lc_dgenv)
#                  RETURNING 回传参数
# Input parameter: ls_file
#                : lc_dgenv
# Return code....: 
# Date & Author..: 2015/01/08 By jrg542
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_chk_q_exists(ls_file,lc_dgenv)
   DEFINE li_check  LIKE type_t.num5
   DEFINE ls_file   STRING
   DEFINE lc_dgenv  LIKE type_t.chr1
   DEFINE ls_path   STRING
   DEFINE ls_filename STRING
   DEFINE li_status LIKE type_t.num5  #0 正常/1 缺少4gl/2 缺少42m
   DEFINE lc_prefilename STRING

   LET li_status = 0
   IF lc_dgenv = "c" THEN
      LET ls_path = FGL_GETENV("CQRY")
      LET lc_prefilename = "cqry"
   ELSE
      LET ls_path = FGL_GETENV("QRY")
      LET lc_prefilename = "qry"
   END IF
   
   #查4gl
   LET ls_filename = os.Path.join(os.Path.join(ls_path,"4gl"),ls_file),".4gl"
   IF NOT os.Path.exists(ls_filename) THEN
      LET li_status = 1
      RETURN li_status
   END IF
   
   #查42m
   LET ls_file = lc_prefilename,"_",ls_file
   LET ls_filename = os.Path.join(os.Path.join(ls_path,"42m"),ls_file),".42m"
   IF NOT os.Path.exists(ls_filename) THEN
      LET li_status = 2
      RETURN li_status
   END IF

   RETURN li_status
END FUNCTION

################################################################################
# Descriptions...: 從設計資料抓取基本項目
################################################################################
PUBLIC FUNCTION s_azzi070_gen_chk_gzzn()
   DEFINE lc_gzzn002    LIKE gzzn_t.gzzn002
   DEFINE li_cnt        LIKE type_t.num5
   DEFINE li_stus       LIKE type_t.num5

   #從azzi070撈取qry的資料
   DECLARE gzzn_cs CURSOR FOR
    SELECT gzzn002 FROM gzzn_t
     WHERE gzzn001 = "QRY" OR gzzn001 = "CQRY"
#       AND gzzn003 = "Y"
     ORDER BY gzzn002

   FOREACH gzzn_cs INTO lc_gzzn002

      IF lc_gzzn002 IS NULL OR lc_gzzn002 = "q_total" OR lc_gzzn002 = "q_common" 
         OR lc_gzzn002 = "q_azzi650" OR lc_gzzn002 = "q_agli041" THEN
         CONTINUE FOREACH
      END IF

      #若不幸抓到不符規則的項目
      IF lc_gzzn002[1,2] <> "q_" AND lc_gzzn002[1,3] <> "cq_" THEN
         CONTINUE FOREACH
      END IF

      #正常狀態就填入gzznstus = "Y"
      LET li_stus = FALSE
      FOR li_cnt = 1 TO g_qry.getLength()
         #比對dzca001 跟 gzzn002 開窗id 是否一樣
         IF g_qry[li_cnt].dzca001 = lc_gzzn002 THEN
            LET g_qry[li_cnt].gzzn003 = "Y"
            LET li_stus = TRUE
         END IF
      END FOR
      
      #若搜尋完發現原來的陣列沒有,補上
      IF NOT li_stus THEN
         LET g_qry[g_qry.getLength()+1].dzca001 = lc_gzzn002
         #LET g_qry[g_qry.getLength()+1].dzcastus = "N"
         LET g_qry[g_qry.getLength()+1].gzzn003 = "Y"
      END IF
   END FOREACH

END FUNCTION

################################################################################
# Descriptions...: 檢查路徑上是否已經產出
################################################################################
PUBLIC FUNCTION s_azzi070_gen_chk_path()
   DEFINE li_pos        LIKE type_t.num5 
   DEFINE li_cnt        LIKE type_t.num5 
   DEFINE li_stus       LIKE type_t.num5
   DEFINE ls_qryname    STRING
   DEFINE ls_path       STRING

   #準備進行$QRY/4gl 的 ls搜尋，配置排序方式-by name
   CALL os.Path.dirsort("name",1)

   #開啟目錄，準備進行 ls
   LET ls_path = FGL_GETENV("QRY") CLIPPED,os.Path.separator(),"4gl"
   LET li_pos = os.Path.diropen(ls_path)

   WHILE li_pos > 0
      LET ls_qryname = os.Path.dirnext(li_pos)
      IF ls_qryname IS NULL THEN EXIT WHILE END IF
      IF ls_qryname = "." OR ls_qryname = ".." THEN CONTINUE WHILE END IF

      #踢除檔名為 q_total.4gl/q_common.4gl
      IF ls_qryname = "q_total.4gl" OR ls_qryname = "q_common.4gl" OR ls_qryname = "q_agli041.4gl " OR
         ls_qryname = "q_azzi650.4gl" THEN 
         CONTINUE WHILE
      END IF

      #指定副檔名一定要是 .4gl
      IF os.Path.extension(ls_qryname) <> "4gl" OR 
         os.Path.extension(ls_qryname) IS NULL THEN
         CONTINUE WHILE 
      END IF

      #檔案開頭一定要是 q_
      IF ls_qryname.subString(1,2) <> "q_" THEN
         CONTINUE WHILE
      END IF

      #將副檔名踢除
      LET ls_qryname = ls_qryname.subString(1,ls_qryname.getIndexOf(".4gl",1)-1)

      #正常狀態就填入gzznstus = "Y"
      LET li_stus = FALSE
      FOR li_cnt = 1 TO g_qry.getLength()
         IF g_qry[li_cnt].dzca001 = ls_qryname THEN
            #判斷實體4gl 是否存在 存在pathstus = 'Y'
            LET g_qry[li_cnt].pathstus = "Y"
            LET li_stus = TRUE
         END IF
      END FOR
      #若搜尋完發現原來的陣列沒有,補上
      IF NOT li_stus THEN
         LET g_qry[g_qry.getLength()+1].dzca001 = ls_qryname.trim()
         #LET g_qry[g_qry.getLength()+1].dzcastus = "N"
         LET g_qry[g_qry.getLength()+1].gzzn003 = "N"
         LET g_qry[g_qry.getLength()+1].pathstus = "Y"
      END IF
   END WHILE
  
   #關閉 ls功能
   CALL os.Path.dirclose(li_pos)
END FUNCTION

################################################################################
# Descriptions...: 取出語言別
################################################################################
PUBLIC FUNCTION s_azzi070_get_gzzy()
   DEFINE ld_lng_type   DYNAMIC ARRAY OF RECORD 
       gzzy001 LIKE gzzy_t.gzzy001
   END RECORD  

   DEFINE li_cnt LIKE type_t.num5

   LET li_cnt = 1
   DECLARE azzi950_cs CURSOR FOR 
      SELECT gzzy001 
         FROM gzzy_t WHERE gzzystus = 'Y'
   FOREACH azzi950_cs INTO ld_lng_type[li_cnt].gzzy001 
      LET li_cnt = li_cnt + 1 
   END FOREACH 
   CALL ld_lng_type.deleteElement(li_cnt)
   RETURN ld_lng_type
END FUNCTION

################################################################################
# Descriptions...: 檢查程式
################################################################################
PUBLIC FUNCTION s_azzi070_check_4gl(ps_module,ps_prog)
   DEFINE ps_prog    STRING 
   DEFINE ls_path    STRING 
   DEFINE li_rtn     LIKE type_t.num5
   DEFINE li_h       LIKE type_t.num5
   DEFINE ls_child   STRING
   DEFINE ps_module  STRING 

   LET li_rtn = FALSE 
   LET ps_prog = ps_prog.trim()

   #傳進來的是模組 就以模組 為主scan 模組/4gl 的4gl是否含有main 
   #傳進來的是子程式 scan 是否含有main
   IF ps_prog.getLength() > 3 THEN
      #160506-00033 #1 add
      LET ls_path = FGL_GETENV(UPSHIFT(ps_module))
      LET ps_prog = ps_prog,".4gl"  
      LET ls_path = os.Path.join(os.Path.join(ls_path,"4gl"),ps_prog) 
      #160506-00033 #1 end 
#160506-00033 #1 mark      
#      CASE 
#         WHEN ps_prog.subString(1,2) = "s_" 
#              LET ls_path = FGL_GETENV("SUB")
#              LET ls_path = os.Path.join(os.Path.join(ls_path,"4gl"),ps_prog||".4gl")
#         WHEN ps_prog.subString(1,3) = "cl_" 
#              LET ls_path = FGL_GETENV("LIB")
#              LET ls_path = os.Path.join(os.Path.join(ls_path,"4gl"),ps_prog||".4gl")
#         WHEN ps_prog.subString(1,2) = "q_"  
#              LET ls_path = FGL_GETENV("QRY")
#              LET ls_path = os.Path.join(os.Path.join(ls_path,"4gl"),ps_prog||".4gl")
#         WHEN ps_prog.subString(1,2) = "n_"
#              LET ls_path = FGL_GETENV("LNG")
#              LET ls_path = os.Path.join(os.Path.join(ls_path,"4gl"),ps_prog||".4gl")
#         WHEN ps_prog.subString(1,3) = "adz" OR ps_prog.subString(1,4) = "sadz" 
#              LET ls_path = FGL_GETENV("ADZ") 
#              LET ls_path = os.Path.join(os.Path.join(ls_path,"4gl"),ps_prog||".4gl")
#         OTHERWISE
#              LET ls_path = FGL_GETENV(UPSHIFT(ps_prog.subString(1,3)))
#              LET ls_path = os.Path.join(ls_path,"4gl") 
#              LET ls_path = os.Path.join(ls_path,ps_prog||".4gl" )   
#      END CASE 
# 
#END
      CALL s_azzi070_check_main_4gl(ls_path) RETURNING li_rtn 
      #li_rtn:TRUE:表示有main
      #li_rtn:FALSE:表示沒有main
   
   ELSE 

      CALL os.Path.dirsort("name", 1)
      LET li_h = os.Path.diropen(ls_path)
      WHILE li_h > 0
         IF INT_FLAG THEN EXIT WHILE  END IF
            LET ls_child = os.Path.dirnext(li_h)
            IF ls_child IS NULL THEN EXIT WHILE END IF
            IF ls_child == "." OR ls_child == ".." THEN CONTINUE WHILE END IF
            IF os.path.extension(ls_child) = "4gl" THEN
            LET ls_path = os.path.join(ls_path,ls_child)
            CALL s_azzi070_check_main_4gl(ls_path) RETURNING li_rtn 
            IF li_rtn THEN 
               EXIT WHILE 
            END IF 
         END IF
      END WHILE
   END IF 

   RETURN li_rtn
END FUNCTION

################################################################################
# Descriptions...: 檢查程式是否含有main
################################################################################
PUBLIC FUNCTION s_azzi070_check_main_4gl(ps_path)
   DEFINE ps_path          STRING 
   DEFINE lchannel_read    base.Channel
   DEFINE ls_source        STRING 
   DEFINE ls_tmp           STRING 
   DEFINE li_chk1          LIKE type_t.num5
   DEFINE li_chk2          LIKE type_t.num5
   DEFINE li_rtn           LIKE type_t.num5
   
   LET lchannel_read = base.Channel.create()
   CALL lchannel_read.setDelimiter("")

   CALL lchannel_read.openFile( ps_path CLIPPED, "r" )
  
   LET li_chk1 = FALSE 
   LET li_chk2 = FALSE 
   LET li_rtn = FALSE 
   WHILE TRUE    #ch_read.read(ls_source)

      LET ls_source = lchannel_read.readLine()
      IF lchannel_read.iseof() THEN EXIT WHILE END IF
      #LET li_line = li_line + 1
      LET ls_source = ls_source.trim()
      IF ls_source.subString(1,1) = "#" OR ls_source.subString(1,1) = "{" OR ls_source.subString(1,2) = "--" THEN
         #LET ls_source = ""
         CONTINUE WHILE
      ELSE
         LET ls_source = ls_source.tolowercase() #轉成小寫
      END IF
      IF ls_source.getIndexOf("#",1) THEN
         LET ls_source = ls_source.subString(1,ls_source.getIndexOf("#",1)-1)
      END IF

      IF ls_source.getLength()  = 0 THEN    
         CONTINUE WHILE
      END IF

      # 開始找到main 
      IF ls_source.getIndexOf("main",1) THEN  
         #確認是否是end main 
         IF ls_source.subString(1,3) = "end" THEN 
            LET li_chk1 = TRUE
            LET ls_tmp = ls_source.subString(ls_source.getIndexOf("main",1),ls_source.getLength())
            LET ls_tmp = ls_tmp.trim()  
         END IF

         # 找到 end main
         IF ls_tmp.getIndexOf("main",1) AND ls_tmp.subString(1,4) = "main" THEN 
            
            LET li_chk2 = TRUE
         END IF 
             
      END IF
      
      #找到end main
      IF li_chk1 AND li_chk2 THEN 
         LET li_rtn =  TRUE 
         #DISPLAY "WARNING 程式中有含MAIN:",ps_path 
         EXIT WHILE 
      END IF 
    
      LET li_chk1 = FALSE   
      LET li_chk2 = FALSE 
  END WHILE 

  CALL lchannel_read.close()
  RETURN li_rtn  
 
END FUNCTION

################################################################################
# Descriptions...: 目錄處理
################################################################################
PUBLIC FUNCTION s_azzi070_directory_process(ps_path,ps_str)
　 DEFINE ps_str        STRING
   DEFINE ps_path       STRING  
   DEFINE ld_lng_type   DYNAMIC ARRAY OF RECORD 
       gzzy001 LIKE gzzy_t.gzzy001
   END RECORD 
   DEFINE li            LIKE type_t.num5

   LET ld_lng_type = s_azzi070_get_gzzy()
   IF os.Path.chdir(ps_path) THEN END IF 
   IF os.Path.mkdir(ps_str)  THEN #建立該目錄
   ELSE 
      DISPLAY "WARNING 無法建立該目錄" , " 路徑:",ps_path, "目錄:",ps_str ," 該目錄已經存在"
   END IF   

   #建立語言別目錄 
   IF ps_str = "4tm" OR ps_str = "sch" OR ps_str = "42s" OR ps_str = "4ad" OR 
      ps_str = "str" OR ps_str = "tbl" OR ps_str = "4rp" OR ps_str = "back" OR ps_str = "fr" OR  #180111-00029#1 add fr目錄也需要語言別目錄
      ps_path.getIndexOf("www",1) THEN 
      
      LET ps_path = os.Path.join(ps_path,ps_str) 
      IF os.Path.chdir(ps_path) THEN END IF 
      FOR li = 1 TO ld_lng_type.getLength()
          IF os.Path.mkdir(ld_lng_type[li].gzzy001) THEN #建立對應語言別目錄
          ELSE 
             DISPLAY "WARNING 無法建立該語言別目錄:",ld_lng_type[li].gzzy001 , " 路徑:",ps_path , "目錄:",ps_str ," 該目錄已經存在"
          END IF 
      END FOR

   END IF  
END FUNCTION

################################################################################
# Descriptions...: 檢查路徑上是否已經產出
################################################################################
PUBLIC FUNCTION s_azzi070_gen_chk_cust_path()
   DEFINE li_pos        LIKE type_t.num5
   DEFINE li_cnt        LIKE type_t.num5
   DEFINE li_stus       LIKE type_t.num5
   DEFINE ls_qryname    STRING
   DEFINE ls_path       STRING

   #準備進行$QRY/4gl 的 ls搜尋，配置排序方式-by name
   CALL os.Path.dirsort("name",1)

   #開啟目錄，準備進行 ls
   LET ls_path = FGL_GETENV("CQRY") CLIPPED,os.Path.separator(),"4gl"
   LET li_pos = os.Path.diropen(ls_path)

   WHILE li_pos > 0
      LET ls_qryname = os.Path.dirnext(li_pos)
      IF ls_qryname IS NULL THEN EXIT WHILE END IF
      IF ls_qryname = "." OR ls_qryname = ".." THEN CONTINUE WHILE END IF

      #踢除檔名為 q_total.4gl/q_common.4gl
      #IF ls_qryname = "q_total.4gl" OR ls_qryname = "q_common" THEN
      #   CONTINUE WHILE
      #END IF

      #指定副檔名一定要是 .4gl
      IF os.Path.extension(ls_qryname) <> "4gl" OR
         os.Path.extension(ls_qryname) IS NULL THEN
         CONTINUE WHILE
      END IF

      #檔案開頭一定要是 cq_
      IF ls_qryname.subString(1,3) <> "cq_" THEN
         CONTINUE WHILE
      END IF

      #將副檔名踢除
      LET ls_qryname = ls_qryname.subString(1,ls_qryname.getIndexOf(".4gl",1)-1)

      #正常狀態就填入gzznstus = "Y"
      LET li_stus = FALSE
      FOR li_cnt = 1 TO g_qry.getLength()
         IF g_qry[li_cnt].dzca001 = ls_qryname THEN
            #判斷實體4gl 是否存在 存在pathstus = 'Y'
            LET g_qry[li_cnt].pathstus = "Y"
            LET li_stus = TRUE
         END IF
      END FOR
      #若搜尋完發現原來的陣列沒有,補上
      IF NOT li_stus THEN
         LET g_qry[g_qry.getLength()+1].dzca001 = ls_qryname.trim()
         #LET g_qry[g_qry.getLength()+1].dzcastus = "N"
         LET g_qry[g_qry.getLength()+1].gzzn003 = "N"
         LET g_qry[g_qry.getLength()+1].pathstus = "Y"
      END IF
   END WHILE

   #關閉 ls功能
   CALL os.Path.dirclose(li_pos)
END FUNCTION

################################################################################
# Descriptions...: 產生q_azzi991.4gl
# Memo...........:
# Usage..........: CALL s_azzi070_gen_azzi991()
#                  RETURNING 回传参数
# Input parameter:
# Return code....: 
# Date & Author..: 17/09/08 By frank0521 #170908-00029#1
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_azzi991()
   #產生準備寫入的清單
   CALL g_qry.clear()
   CALL s_azzi070_gen_q_azzi991()
   #呼叫寫入
   CALL s_azzi070_gen_qryfunction("q_azzi991.4gl")
END FUNCTION

################################################################################
# Descriptions...: 準備要產生q_azzi991的資料
# Memo...........:
# Usage..........: CALL s_azzi070_gen_q_azzi991()
#                  RETURNING 回传参数
# Input parameter: 
# Return code....: 
# Date & Author..: 17/09/08 by frank0521 #170908-00029#1
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_q_azzi991()
   DEFINE li_cnt  LIKE type_t.num5
   DEFINE l_dzca  RECORD
            dzca001 LIKE dzca_t.dzca001,
            dzca002 LIKE dzca_t.dzca002
                END RECORD
   DEFINE lc_dzca001  LIKE dzca_t.dzca001

   CALL g_qry.clear()

   #抓取qry的設計資料
  
   DECLARE s_azzi070_azzi991_cs CURSOR FOR
   SELECT dzca001, dzca002, '', ''
     FROM dzca_t
    WHERE dzca001 IN
       (SELECT DISTINCT gzsz014 
          FROM gzsz_t 
         WHERE gzsz001 = 'ooac_t' 
           AND gzsz014 IS NOT NULL 
           AND gzszstus = 'Y')
    ORDER BY dzca001, dzca002

   LET li_cnt = 1

   FOREACH s_azzi070_azzi991_cs INTO g_qry[li_cnt].*
#      #設定特殊需要濾除的項目
#      IF g_qry[li_cnt].dzca001 = "q_common" THEN
#         CONTINUE FOREACH 
#      END IF

      #假如有標準轉客製，以客製為主，濾掉標準的避免有重複在 q_qry
      IF (lc_dzca001 = g_qry[li_cnt].dzca001) AND g_qry[li_cnt].dzca002 = 's' THEN
         CALL g_qry.deleteElement(li_cnt)
         CONTINUE FOREACH
      END IF

      LET g_qry[li_cnt].pathstus = "Y" 
      LET g_qry[li_cnt].gzzn003 = "Y" 
      LET lc_dzca001 = g_qry[li_cnt].dzca001
      LET li_cnt = li_cnt + 1
   END FOREACH
   CALL g_qry.deleteElement(li_cnt)

   FREE s_azzi070_azzi991_cs 
END FUNCTION

################################################################################
# Descriptions...: 準備要產生q_axci401的資料
# Memo...........:
# Usage..........: CALL s_azzi070_gen_axci401() 
# Input parameter: 
# Return code....: 
# Date & Author..: 17/10/25 by 02294 #170830-00058#14
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_axci401()
   #產生準備寫入的清單
   CALL g_qry.clear()
   CALL s_azzi070_gen_q_axci401()
   #呼叫寫入
   CALL s_azzi070_gen_qryfunction("q_axci401.4gl")
END FUNCTION

################################################################################
# Descriptions...: 準備要產生q_axci401的資料
# Memo...........:
# Usage..........: CALL s_azzi070_gen_q_axci401() 
# Input parameter: 
# Return code....: 
# Date & Author..: 17/10/25 by 02294 #170830-00058#14
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_q_axci401()
   DEFINE li_cnt  LIKE type_t.num5
   DEFINE l_dzca  RECORD
            dzca001 LIKE dzca_t.dzca001,
            dzca002 LIKE dzca_t.dzca002
                END RECORD
   DEFINE lc_dzca001  LIKE dzca_t.dzca001

   CALL g_qry.clear()

   #抓取qry的設計資料
  
   DECLARE s_azzi070_axci401_cs CURSOR FOR
   SELECT dzca001, dzca002, '', ''
     FROM dzca_t
    WHERE dzca001 IN
       (SELECT UNIQUE gzav004 FROM gzav_t WHERE gzav004 IS NOT NULL)
    ORDER BY dzca001, dzca002

   LET li_cnt = 1

   FOREACH s_azzi070_axci401_cs INTO g_qry[li_cnt].*
      #設定特殊需要濾除的項目
      IF g_qry[li_cnt].dzca001 = "q_common" THEN
         CONTINUE FOREACH 
      END IF

      #假如有標準轉客製，以客製為主，濾掉標準的避免有重複在 q_qry
      IF (lc_dzca001 = g_qry[li_cnt].dzca001) AND g_qry[li_cnt].dzca002 = 's' THEN
         CALL g_qry.deleteElement(li_cnt)
         CONTINUE FOREACH
      END IF

      LET g_qry[li_cnt].pathstus = "Y" 
      LET g_qry[li_cnt].gzzn003 = "Y" 
      LET lc_dzca001 = g_qry[li_cnt].dzca001
      LET li_cnt = li_cnt + 1
   END FOREACH
   CALL g_qry.deleteElement(li_cnt)

   FREE s_azzi070_axci401_cs 
END FUNCTION

################################################################################
# Descriptions...: 準備要產生q_azzp999的資料
# Memo...........:
# Usage..........: CALL s_azzi070_gen_azzp999()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 2019/12/11 By lixh
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_azzp999()
   #產生準備寫入的清單
   CALL g_qry.clear()
   CALL s_azzi070_gen_q_azzp999()
   #呼叫寫入
   IF g_qry.getLength() > 0 THEN
      CALL s_azzi070_gen_qryfunction("q_azzp999.4gl")
   END IF    
END FUNCTION

################################################################################
# Descriptions...: 準備產生q_azzp999.4gl的資料
# Memo...........:
# Usage..........: CALL s_azzi070_gen_q_azzp999()
#                  RETURNING 回传参数
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 2019/12/11 By lixh
# Modify.........:
################################################################################
PUBLIC FUNCTION s_azzi070_gen_q_azzp999()
   DEFINE li_cnt  LIKE type_t.num5
   DEFINE l_dzca  RECORD
            dzca001 LIKE dzca_t.dzca001,
            dzca002 LIKE dzca_t.dzca002
                END RECORD
   DEFINE lc_dzca001  LIKE dzca_t.dzca001

   CALL g_qry.clear()

   #抓取qry的設計資料
  
   DECLARE s_azzi070_azzp999_cs CURSOR FOR
   SELECT dzca001, dzca002, '', ''
     FROM dzca_t
    WHERE dzca001 IN
       (SELECT UNIQUE gzay006 FROM gzay_t WHERE gzay006 IS NOT NULL AND gzay005 = '2')
    ORDER BY dzca001, dzca002

   LET li_cnt = 1

   FOREACH s_azzi070_azzp999_cs INTO g_qry[li_cnt].*
      #設定特殊需要濾除的項目
      IF g_qry[li_cnt].dzca001 = "q_common" THEN
         CONTINUE FOREACH 
      END IF

      #假如有標準轉客製，以客製為主，濾掉標準的避免有重複在 q_qry
      IF (lc_dzca001 = g_qry[li_cnt].dzca001) AND g_qry[li_cnt].dzca002 = 's' THEN
         CALL g_qry.deleteElement(li_cnt)
         CONTINUE FOREACH
      END IF

      LET g_qry[li_cnt].pathstus = "Y" 
      LET g_qry[li_cnt].gzzn003 = "Y" 
      LET lc_dzca001 = g_qry[li_cnt].dzca001
      LET li_cnt = li_cnt + 1
   END FOREACH
   CALL g_qry.deleteElement(li_cnt)

   FREE s_azzi070_azzp999_cs 
END FUNCTION

 
{</section>}
 
