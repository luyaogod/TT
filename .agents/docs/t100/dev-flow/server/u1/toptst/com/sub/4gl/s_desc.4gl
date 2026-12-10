#該程式未解開Section, 採用最新樣板產出!
#該程式為freestyle程式!
{<section id="s_desc.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0028(1900-01-01 00:00:00), PR版次:0028(2024-03-18 16:34:28)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000813
#+ Filename...: s_desc
#+ Description: T100取說明應用元件集合
#+ Creator....: 00378(2013-12-17 16:28:14)
#+ Modifier...: 00000 -SD/PR- 06978
 
{</section>}
 
{<section id="s_desc.global" type="s" >}
#應用 p00 樣板自動產生(Version:6)
#add-point:填寫註解說明 name="main.memo"
#150130-00002#3             By Reanna    改寫直接SQL抓desc不透過cl_ref_val()抓取(改善效能)
#151013-00019#7  2015/10/28 By Reanna    撈取銀存檔名異常
#160819-00043#1  2016/08/23 By lixiang   增加抓取產品特徵說明的function
#161024-00051#1  2016/10/31 By 02599     增加抓取预算交易对象简称function、增加抓取预算管理组织说明function
#140306-00003#15 2016/12/02 By Reanna    增加取得工資方案說明、依照來源作業編號取得該作業項目的說明
#161207-00033#29 2016/12/19 By dorislai  多新增FUNCTION - 取得一次性交易對象名稱(axm專用)
#161207-00033#37 2016/12/28 By dorislai  s_desc_axm_get_oneturn_guest_desc :
#                                        1.type='4'，多加抓取無訂單出貨的一次性交易對象
#                                        2.多新增一種type=>7.Invoice單
#                                        3.原先只有抓單身的資料取得說明，多加以單頭抓取一次性交易對象的說明
#161031-00024#10 2017/01/25 By 06137     新增取額外品名規格類型的說明
#200724-00053#1  2021/02/24              新增时，项目编号开窗，项目编号2015110001对应的说明 是2015年範本專案，选择后，单身带出的项目说明是TEST
#210908-00016#1  2021/09/08 By 06978     修正取得收付款條件說明時，需增加判斷收付款類型(ooib001)
#211013-00029#21 2021/11/12 By 12133     專案編號說明pjbal003沒有就抓pjabl003
#220125-00006#1  2022/01/25 By 06978     修正抓取一次性交易對象，當為無來源銷退單會找不到交易對象說明問題
#240318-00031#1  2024/03/18 By 06978     修正還量單無法正確顯示內部員工名稱的問題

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
 
{<section id="s_desc.free_style_variable" type="s" >}
#add-point:free_style模組變數(Module Variable) name="free_style.variable"

#end add-point
 
{</section>}
 
{<section id="s_desc.global_variable" type="s" >}
#add-point:自定義模組變數(Module Variable) name="global.variable"
DEFINE g_ref_fields          DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_ref_vars            DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_rtn_fields          DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
#end add-point
 
{</section>}
 
{<section id="s_desc.other_dialog" type="s" >}

 
{</section>}
 
{<section id="s_desc.other_function" readonly="Y" type="s" >}
################################################################################
# Descriptions...: 取人员姓名
# Memo...........:
# Usage..........: s_desc_get_person_desc(p_ooag001)
#                       RETURNING r_ooag011
# Input parameter: p_ooag001 人员代号
# Return code....: r_ooag011 人员姓名
# Date & Author..: 203-12-17 By Carrier
# Modify.........: 140704 By earl 因應oofa011修改為ooag011
################################################################################
PUBLIC FUNCTION s_desc_get_person_desc(p_ooag001)
   DEFINE p_ooag001      LIKE ooag_t.ooag001
   DEFINE r_ooag011      LIKE ooag_t.ooag011
   WHENEVER ERROR CONTINUE 
   
   #150130-00002#3 mark
   #INITIALIZE g_chkparam.* TO NULL
   #LET g_chkparam.arg1 = p_ooag001
   #CALL cl_ref_val("v_ooag011")
   #LET r_ooag011 = g_chkparam.return1
   
   #150130-00002#3 add
   SELECT ooag011 INTO r_ooag011
     FROM ooag_t
    WHERE ooagent = g_enterprise
      AND ooag001 = p_ooag001
   
   RETURN r_ooag011   
   
END FUNCTION
################################################################################
# Descriptions...: 取部门名称
# Memo...........:
# Usage..........: s_desc_get_department_desc(p_ooefl001)
#                       RETURNING r_ooefl003
# Input parameter: p_ooefl001 部门代号
# Return code....: r_ooefl003 部门名称
# Date & Author..: 203-12-17 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_department_desc(p_ooefl001)
   DEFINE p_ooefl001         LIKE ooefl_t.ooefl001
   DEFINE r_ooefl003         LIKE ooefl_t.ooefl003
   WHENEVER ERROR CONTINUE
   
   #150130-00002#3 mark
   #INITIALIZE g_chkparam.* TO NULL   
   #LET g_chkparam.arg1 = p_ooefl001
   ##CALL cl_ref_val("v_ooefl003")
   #CALL cl_ref_val("v_ooef001_10")
   #LET r_ooefl003 = g_chkparam.return1 
   
   #150130-00002#3 add
   SELECT ooefl003 INTO r_ooefl003
     FROM ooefl_t
    WHERE ooeflent = g_enterprise
      AND ooefl001 = p_ooefl001
      AND ooefl002 = g_dlang

   RETURN r_ooefl003
END FUNCTION
################################################################################
# Descriptions...: 取料件品名/规格
# Memo...........:
# Usage..........: s_desc_get_item_desc(p_imaal001)
#                       RETURNING r_imaal003,r_imaal004
# Input parameter: p_imaal001 料件编号
# Return code....: r_imaal003 品名
#                : r_imaal004 规格
# Date & Author..: 203-12-17 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_item_desc(p_imaal001)
   DEFINE p_imaal001         LIKE imaal_t.imaal001
   DEFINE r_imaal003         LIKE imaal_t.imaal003
   DEFINE r_imaal004         LIKE imaal_t.imaal004   
   WHENEVER ERROR CONTINUE  
   
   #150130-00002#3 mark
   #INITIALIZE g_chkparam.* TO NULL   
   #LET g_chkparam.arg1 = p_imaal001
   #CALL cl_ref_val("v_imaa001_1")
   #LET r_imaal003 = g_chkparam.return1 
   #LET r_imaal004 = g_chkparam.return2 
   
   #150130-00002#3 add
   SELECT imaal003,imaal004 INTO r_imaal003,r_imaal004
     FROM imaal_t
    WHERE imaalent = g_enterprise
      AND imaal001 = p_imaal001
      AND imaal002 = g_dlang

   RETURN r_imaal003,r_imaal004
END FUNCTION
################################################################################
# Descriptions...: 取仓库说明
# Memo...........:
# Usage..........: s_desc_get_stock_desc(p_site,p_inay001)
#                       RETURNING r_inayl003
# Input parameter: p_site      营运据点
#                : p_inay001   仓库编号
# Return code....: r_inayl003  仓库说明
# Date & Author..: 2013-12-17 By Carrier
# Modify.........: 2014-08-01 By Belle
################################################################################
PUBLIC FUNCTION s_desc_get_stock_desc(p_site,p_inay001)
   DEFINE p_site            LIKE ooef_t.ooef001
   DEFINE p_inay001         LIKE inay_t.inay001
   DEFINE r_inayl003        LIKE inayl_t.inayl003
   
   WHENEVER ERROR CONTINUE

   LET r_inayl003 = ''
  
  #2014-08-01 --Begin Mark--
  #IF cl_null(p_site) THEN LET p_site = g_site END IF
  #IF NOT cl_null(p_inaa001) THEN
  #   SELECT inaa002 INTO r_inaa002 FROM inaa_t 
  #    WHERE inaaent  = g_enterprise
  #      AND inaasite = p_site
  #      AND inaa001  = p_inaa001
  #END IF
  #2014-08-01 ---End Mark---
  #倉庫資料改由據點及提升至集團級
   IF NOT cl_null(p_inay001) THEN
      SELECT inayl003 INTO r_inayl003
        FROM inay_t LEFT OUTER JOIN inayl_t ON inayent = inaylent AND inay001 = inayl001 AND inayl002 = g_dlang
       WHERE inayent  = g_enterprise
         AND inay001  = p_inay001
   END IF
   
   RETURN r_inayl003
END FUNCTION
################################################################################
# Descriptions...: 取储位说明
# Memo...........:
# Usage..........: s_desc_get_locator_desc(p_site,p_inab001,p_inab002)
#                       RETURNING r_inab003
# Input parameter: p_site     营运据点
#                : p_inab001  仓库编号
#                : p_inab002  储位编号
# Return code....: r_inab003  储位说明
# Date & Author..: 2013-12-17 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_locator_desc(p_site,p_inab001,p_inab002)
   DEFINE p_site            LIKE ooef_t.ooef001
   DEFINE p_inab001         LIKE inab_t.inab001
   DEFINE p_inab002         LIKE inab_t.inab002
   DEFINE r_inab003         LIKE inab_t.inab003
   
   WHENEVER ERROR CONTINUE   
   
   LET r_inab003 = ''
   
   IF cl_null(p_site) THEN LET p_site = g_site END IF
   
   IF NOT cl_null(p_inab001) AND (NOT cl_null(p_inab002)) THEN
      SELECT inab003 INTO r_inab003 FROM inab_t
       WHERE inabent  = g_enterprise
         AND inabsite = p_site
         AND inab001  = p_inab001
         AND inab002  = p_inab002
   END IF
     
   RETURN r_inab003
   
END FUNCTION
################################################################################
# Descriptions...: 取单位说明
# Memo...........:
# Usage..........: s_desc_get_unit_desc(p_oocal001)
#                       RETURNING r_oocal003
# Input parameter: p_oocal001  单位编号
# Return code....: r_oocal003  单位说明
# Date & Author..: 2013/12/24 By zhangllc
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_unit_desc(p_oocal001)
   DEFINE p_oocal001         LIKE oocal_t.oocal001
   DEFINE r_oocal003         LIKE oocal_t.oocal003
   WHENEVER ERROR CONTINUE   
   
   #150130-00002#3 mark
   #INITIALIZE g_chkparam.* TO NULL
   #LET g_chkparam.arg1 = p_oocal001
   #CALL cl_ref_val("v_oocal003")
   #LET r_oocal003 = g_chkparam.return1 
   
   #150130-00002#3 add
   SELECT oocal003 INTO r_oocal003
     FROM oocal_t
    WHERE oocalent = g_enterprise
      AND oocal001 = p_oocal001
      AND oocal002 = g_dlang

   RETURN r_oocal003
END FUNCTION
################################################################################
# Descriptions...: 取WBS说明
# Memo...........:
# Usage..........: s_desc_get_wbs_desc(p_pjbbl001,p_pjbbl002)
#                       RETURNING r_pjbbl004
# Input parameter: p_pjbbl001  项目编号
#                : p_pjbbl002  WBS编号
# Return code....: r_pjbbl004  WBS说明
# Date & Author..: 2014/01/07 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_wbs_desc(p_pjbbl001,p_pjbbl002)
   DEFINE p_pjbbl001         LIKE pjbbl_t.pjbbl001
   DEFINE p_pjbbl002         LIKE pjbbl_t.pjbbl002
   DEFINE r_pjbbl004         LIKE pjbbl_t.pjbbl004
   WHENEVER ERROR CONTINUE   
   
   #150130-00002#3 mark
   #INITIALIZE g_chkparam.* TO NULL
   #LET g_chkparam.arg1 = p_pjbbl001
   #LET g_chkparam.arg2 = p_pjbbl002
   #CALL cl_ref_val("v_pjbbl004")
   #LET r_pjbbl004 = g_chkparam.return1
   
   #150130-00002#3 add
   SELECT pjbbl004 INTO r_pjbbl004
     FROM pjbbl_t
    WHERE pjbblent = g_enterprise
      AND pjbbl001 = p_pjbbl001
      AND pjbbl002 = p_pjbbl002
      AND pjbbl003 = g_dlang
   
   RETURN r_pjbbl004
END FUNCTION
################################################################################
# Descriptions...: 取项目说明
# Memo...........:
# Usage..........: s_desc_get_project_desc(p_pjbal001)
#                       RETURNING r_pjbal003
# Input parameter: p_pjbal001  项目编号
# Return code....: r_pjbal003  项目说明
# Date & Author..: 2014/01/07 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_project_desc(p_pjbal001)
   DEFINE p_pjbal001         LIKE pjbal_t.pjbal001
   DEFINE r_pjbal003         LIKE pjbal_t.pjbal003
   WHENEVER ERROR CONTINUE   
   
   #150130-00002#3 mark
   #INITIALIZE g_chkparam.* TO NULL
   #LET g_chkparam.arg1 = p_pjbal001
   #CALL cl_ref_val("v_pjbal003")
   #LET r_pjbal003 = g_chkparam.return1 
   
   #add by lixiang 2015/11/21--begin---
   #先從apjm100，pjabl_t中抓資料
   
   
   
   #SELECT pjabl003 INTO r_pjbal003    #200724-00053#1#mark
     #FROM pjabl_t                     #200724-00053#1#mark
    #WHERE pjablent = g_enterprise     #200724-00053#1#mark
     # AND pjabl001 = p_pjbal001       #200724-00053#1#mark
     # AND pjabl002 = g_dlang          #200724-00053#1#mark
     
#200724-00053#1-s-add  
     SELECT pjbal003 INTO r_pjbal003   
     FROM pjbal_t                     
    WHERE pjbalent = g_enterprise     
      AND pjbal001 = p_pjbal001      
      AND pjbal002 = g_dlang  
#200724-00053#1-e-add      
     
     
     
     
      
   IF cl_null(r_pjbal003) THEN
   #add by lixiang 2015/11/21--end---
   
      #150130-00002#3 add
      #211013-00029#21 mark -S-
      #SELECT pjbal003 INTO r_pjbal003
      #  FROM pjbal_t
      # WHERE pjbalent = g_enterprise
      #   AND pjbal001 = p_pjbal001
      #   AND pjbal002 = g_dlang
      #211013-00029#21 mark -E-
      #211013-00029#21 add -S-
      SELECT pjabl003 INTO r_pjbal003
        FROM pjabl_t
       WHERE pjablent = g_enterprise
         AND pjabl001 = p_pjbal001
         AND pjabl002 = g_dlang
      #211013-00029#21 add -E-
   END IF
   
   
   RETURN r_pjbal003
END FUNCTION
################################################################################
# Descriptions...: 稅別說明
# Memo...........:
# Usage..........: CALL s_desc_get_tax_desc(p_oodbl001,p_oodbl002)
#                  RETURNING r_ref
# Input parameter: p_oodbl001     稅區
#                : p_p_oodbl002   稅別編號
# Return code....: r_ref          稅別說明
# Date & Author..: 14/03/14  By albireo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_tax_desc(p_oodbl001,p_oodbl002)
   DEFINE p_oodbl001 LIKE oodbl_t.oodbl001
   DEFINE p_oodbl002 LIKE oodbl_t.oodbl002
   DEFINE r_ref      LIKE type_t.chr500
   WHENEVER ERROR CONTINUE

   LET r_ref = NULL
   SELECT oodbl004 INTO r_ref 
    FROM oodbl_t
    WHERE oodblent = g_enterprise
      AND oodbl001 = p_oodbl001
      AND oodbl002 = p_oodbl002
      AND oodbl003 = g_dlang
      
   RETURN r_ref
END FUNCTION
################################################################################
# Descriptions...: 一次性交易對象名稱
# Memo...........:
# Usage..........: CALL s_desc_get_oneturn_guest_desc(p_pmak001)
#                  RETURNING r_pmak003
# Input parameter: p_pmak001     一次性交易對象編號
#                                或稱交易對象識別碼
# Return code....: r_pmak003     一次性交易對象名稱
# Date & Author..: 14/03/14 By albireo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_oneturn_guest_desc(p_pmak001)
   DEFINE p_pmak001   LIKE pmak_t.pmak001
   DEFINE r_pmak003   LIKE type_t.chr500
   WHENEVER ERROR CONTINUE
   
   LET r_pmak003    =  NULL
   SELECT pmak003 INTO r_pmak003  FROM pmak_t
    WHERE pmak001 = p_pmak001
      AND pmakent = g_enterprise

   RETURN r_pmak003
END FUNCTION
################################################################################
# Descriptions...: 取QC判定说明
# Memo...........:
# Usage..........: s_desc_get_qc_desc(p_site,p_qcaol002)
#                       RETURNING r_qcaol004
# Input parameter: p_site      营运据点
#                : p_qcaol002  判定结果编号
# Return code....: r_qcaol004  判定结果说明
# Date & Author..: 2014/01/08 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_qc_desc(p_site,p_qcaol002)
   DEFINE p_site             LIKE ooef_t.ooef001
   DEFINE p_qcaol002         LIKE qcaol_t.qcaol002
   DEFINE r_qcaol004         LIKE qcaol_t.qcaol004
   DEFINE l_qcaol001         LIKE qcaol_t.qcaol001
   
   WHENEVER ERROR CONTINUE
   
   #160218-00016#1-mod-(S)
   #ooef025應抓S-MFG-0046參數值
#   SELECT ooef025 INTO l_qcaol001 FROM ooef_t
#    WHERE ooefent = g_enterprise
#      AND ooef001 = p_site
   CALL cl_get_para(g_enterprise,g_site,'S-MFG-0046') RETURNING l_qcaol001
   #160218-00016#1-mod-(E)
   
   #150130-00002#3 mark
   #INITIALIZE g_chkparam.* TO NULL
   #LET g_chkparam.arg1 = l_qcaol001
   #LET g_chkparam.arg2 = p_qcaol002
   #CALL cl_ref_val("v_qcaol004")
   #LET r_qcaol004 = g_chkparam.return1 
   
   #150130-00002#3 add
   SELECT qcaol004 INTO r_qcaol004
     FROM qcaol_t
    WHERE qcaolent = g_enterprise
      AND qcaol001 = l_qcaol001
      AND qcaol002 = p_qcaol002
      AND qcaol003 = g_dlang
   
   RETURN r_qcaol004
END FUNCTION
################################################################################
# Descriptions...: 發票類別說明(帳套所屬法人的稅區的)
# Memo...........:
# Usage..........: CALL s_desc_get_invoice_type_desc(p_ld,p_isac002)
#                  RETURNING r_ref
# Input parameter: p_ld           帳套
#                : p_isac002      發票類型
# Return code....: r_ref          發票類型說明
# Date & Author..: 14/03/14  By albireo
# Modify.........:
############################################################
PUBLIC FUNCTION s_desc_get_invoice_type_desc(p_ld,p_isac002)
   DEFINE p_ld      LIKE glaa_t.glaald
   DEFINE p_isac002 LIKE isac_t.isac002
   DEFINE r_ref     LIKE type_t.chr500
   WHENEVER ERROR CONTINUE
   
   LET r_ref = NULL
   SELECT isacl004 INTO r_ref FROM isacl_t,glaa_t,ooef_t
    WHERE glaald = p_ld
      AND glaaent = g_enterprise
      AND ooefent = glaaent
      AND ooef001 = glaacomp
      AND isacl001 = ooef019
      AND isaclent = ooefent
      AND isacl002 = p_isac002
      AND isacl003 = g_dlang
      
   RETURN r_ref
END FUNCTION
################################################################################
# Descriptions...: 會計科目說明(對應輸入帳套)
# Memo...........:
# Usage..........: CALL s_desc_get_account_desc(p_ld,p_glac002)
#                  RETURNING r_ref
# Input parameter: p_ld           帳套
#                : p_glac002      會計科目
# Return code....: r_ref          會計科目名稱
# Date & Author..: 14/03/14   By  albireo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_account_desc(p_ld,p_glac002)
   DEFINE p_ld      LIKE glaa_t.glaald
   DEFINE p_glac002 LIKE glac_t.glac002
   DEFINE r_ref     LIKE type_t.chr500
   WHENEVER ERROR CONTINUE
   
   LET r_ref = NULL
   
   #串到帳套對應的會計科目參照表得此會計科目名稱
   SELECT glacl004 INTO r_ref FROM glacl_t,glaa_t
    WHERE glaclent = g_enterprise
      AND glacl001 = glaa004
      AND glacl002 = p_glac002
      AND glacl003 = g_dlang
      AND glaald   = p_ld
      AND glaaent  = glaclent
      
   RETURN r_ref
END FUNCTION
################################################################################
# Descriptions...: 預算說明
# Memo...........:
# Usage..........: CALL s_desc_get_budget_desc(p_bgaa001)
# Input parameter: p_bgaa001      預算編號
# Return code....: r_ref          預算編號名稱
# Date & Author..: 14/03/14 By albireo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_budget_desc(p_bgaa001)
   DEFINE p_bgaa001   LIKE bgaa_t.bgaa001
   DEFINE r_bgaal003  LIKE type_t.chr500
   WHENEVER ERROR CONTINUE
   
   LET r_bgaal003 = NULL
   SELECT bgaal003 INTO r_bgaal003 FROM bgaal_t
    WHERE bgaalent = g_enterprise
      AND bgaal001 = p_bgaa001
      AND bgaal002 = g_dlang
   
   RETURN r_bgaal003
END FUNCTION
################################################################################
# Descriptions...: 收付款條件說明
# Memo...........:
# Usage..........: CALL s_desc_get_ooib002_desc(p_ooib002)
#                  RETURNING r_ref
# Input parameter: p_ooib002 收付款條件編號
# Return code....: r_ref     收付款條件說明
# Date & Author..: 14/03/14  by albireo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_ooib002_desc(p_ooib002)
   DEFINE p_ooib002   LIKE ooib_t.ooib002
   DEFINE r_ref       LIKE type_t.chr500
   WHENEVER ERROR CONTINUE
   
   LET r_ref = NULL
   SELECT ooibl004 INTO r_ref FROM ooibl_t 
    WHERE ooiblent = g_enterprise
      AND ooibl002 = p_ooib002 
      AND ooibl003 = g_dlang
   RETURN r_ref
END FUNCTION

################################################################################
# Descriptions...: 收付款條件說明(新)
# Memo...........:
# Usage..........: CALL s_desc_get_ooib002_desc1(p_ooib001,p_ooib002)
#                  RETURNING r_ref
# Input parameter: p_ooib001      類型(1.付款 2.收款)
#                : p_ooib002      收付款條件編號
# Return code....: r_ref          收付款條件說明
# Date & Author..: 2021/09/08  BY 06978
# Modify.........: 210908-00016#1 add
################################################################################
PUBLIC FUNCTION s_desc_get_ooib002_desc1(p_ooib001,p_ooib002)
   DEFINE p_ooib001   LIKE ooib_t.ooib001
   DEFINE p_ooib002   LIKE ooib_t.ooib002
   DEFINE r_ref       LIKE type_t.chr500
   WHENEVER ERROR CONTINUE
   
   LET r_ref = NULL
   SELECT ooibl004 INTO r_ref FROM ooibl_t 
    WHERE ooiblent = g_enterprise
      AND ooibl001 = p_ooib001
      AND ooibl002 = p_ooib002 
      AND ooibl003 = g_dlang
   RETURN r_ref
END FUNCTION
################################################################################
# Descriptions...: 帳套名稱
# Memo...........:
# Usage..........: CALL s_desc_get_ld_desc(p_ld)
#                  RETURNING r_ref 
# Input parameter: p_ld           帳套
# Return code....: r_ref          帳套名稱
# Date & Author..: 14/03/14 By albireo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_ld_desc(p_ld)
   DEFINE p_ld   LIKE glaa_t.glaald
   DEFINE r_ref  LIKE type_t.chr500
   WHENEVER ERROR CONTINUE

   LET r_ref   = NULL
   SELECT glaal002 INTO r_ref FROM glaal_t
    WHERE glaalld = p_ld
      AND glaal001 = g_dlang
      AND glaalent = g_enterprise
   RETURN r_ref
END FUNCTION
################################################################################
# Descriptions...: 取交易对象简称说明
# Memo...........:
# Usage..........: s_desc_get_trading_partner_abbr_desc(p_pmaal001)
#                       RETURNING r_pmaal004
# Input parameter: p_pmaal001 交易对象
# Return code....: r_pmaal004 交易对象简称
# Date & Author..: 2014-03-24 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_trading_partner_abbr_desc(p_pmaal001)
   DEFINE p_pmaal001         LIKE pmaal_t.pmaal001
   DEFINE r_pmaal004         LIKE pmaal_t.pmaal004   
   WHENEVER ERROR CONTINUE   
   
   SELECT pmaal004 INTO r_pmaal004 FROM pmaal_t
    WHERE pmaalent = g_enterprise
      AND pmaal001 = p_pmaal001
      AND pmaal002 = g_dlang
   
   RETURN r_pmaal004
END FUNCTION
################################################################################
# Descriptions...: 取交易对象说明
# Memo...........:
# Usage..........: s_desc_get_trading_partner_full_desc(p_pmaal001)
#                       RETURNING r_pmaal003
# Input parameter: p_pmaal001 交易对象
# Return code....: r_pmaal003 交易对象简称
# Date & Author..: 2014-03-24 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_trading_partner_full_desc(p_pmaal001)
   DEFINE p_pmaal001         LIKE pmaal_t.pmaal001
   DEFINE r_pmaal003         LIKE pmaal_t.pmaal003   
   WHENEVER ERROR CONTINUE   
   
   SELECT pmaal003 INTO r_pmaal003 FROM pmaal_t
    WHERE pmaalent = g_enterprise
      AND pmaal001 = p_pmaal001
      AND pmaal002 = g_dlang
   
   RETURN r_pmaal003
END FUNCTION
################################################################################
# Descriptions...: ACC說明抓取
# Memo...........:
# Usage..........: CALL s_desc_get_acc_desc(p_oocq001,p_oocq002)
#                  RETURNING r_ref
# Input parameter: p_oocq001      ACC碼(表)
#                : p_oocq002      ACC碼值
# Return code....: r_ref
# Date & Author..: 14/03/14 By albireo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_acc_desc(p_oocq001,p_oocq002)
   DEFINE p_oocq001   LIKE oocq_t.oocq001
   DEFINE p_oocq002   LIKE oocq_t.oocq002
   DEFINE r_ref       LIKE type_t.chr500
   WHENEVER ERROR CONTINUE

   LET r_ref = NULL

   SELECT oocql004 INTO r_ref FROM oocql_t
    WHERE oocqlent = g_enterprise
      AND oocql001 = p_oocq001
      AND oocql002 = p_oocq002
      AND oocql003 = g_dlang

   RETURN r_ref
END FUNCTION

################################################################################
# Descriptions...: 取程序名称
# Memo...........:
# Usage..........: CALL s_desc_get_prog_desc(p_gzzal001)
#                       RETURNING r_gzzal003
# Input parameter: p_gzzal001     作业代号
# Return code....: r_gzzal003     作业说明
# Date & Author..: 2014-04-04 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_prog_desc(p_gzzal001)
   DEFINE p_gzzal001       LIKE gzzal_t.gzzal001
   DEFINE r_gzzal003       LIKE gzzal_t.gzzal003
   
   LET r_gzzal003 = NULL
   SELECT gzzal003 INTO r_gzzal003 FROM gzzal_t
    WHERE gzzal001 = p_gzzal001
      AND gzzal002 = g_dlang
      
   RETURN r_gzzal003   
END FUNCTION

################################################################################
# Descriptions...: 取价方式说明
# Memo...........:
# Usage..........: s_desc_get_price_type_desc(p_pmaml001)
#                       RETURNING r_pmaml003
# Input parameter: p_pmaml001     取价方式编号
# Return code....: r_pmaml003     取价方式说明
# Date & Author..: 2014-04-13 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_price_type_desc(p_pmaml001)
   DEFINE p_pmaml001       LIKE pmaml_t.pmaml001
   DEFINE r_pmaml003       LIKE pmaml_t.pmaml003
   
   LET r_pmaml003 = NULL
   
   SELECT pmaml003 INTO r_pmaml003 FROM pmaml_t
    WHERE pmamlent = g_enterprise
      AND pmaml001 = p_pmaml001
      AND pmaml002 = g_dlang
      
   RETURN r_pmaml003
END FUNCTION

################################################################################
# Descriptions...: 取繳款條件說明
# Memo...........:
# Usage..........: s_desc_ooid001_desc(p_ooid001)
#                  RETURNING r_ref
# Input parameter: p_ooid001 繳款條件編號
# Return code....: r_ref     繳款條件說明
# Date & Author..: 14/04/07 by Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_ooid001_desc(p_ooid001)
   DEFINE p_ooid001   LIKE ooid_t.ooid001
   DEFINE r_ref       LIKE type_t.chr500
   WHENEVER ERROR CONTINUE
   
   LET r_ref = NULL
   SELECT ooidl003 INTO r_ref FROM ooidl_t 
    WHERE ooidlent = g_enterprise
      AND ooidl001 = p_ooid001 
      AND ooidl002 = g_dlang
   RETURN r_ref
   
END FUNCTION

################################################################################
# Descriptions...: 取程序名称
# Memo...........:
# Usage..........: CALL s_desc_get_error_desc(p_gzze001)
#                       RETURNING r_gzze003
# Input parameter: p_gzze001     作业代号
# Return code....: r_gzze003     作业说明
# Date & Author..: 2014-04-04 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_error_desc(p_gzze001)
   DEFINE p_gzze001       LIKE gzze_t.gzze001
   DEFINE r_gzze003       LIKE gzze_t.gzze003
   
   LET r_gzze003 = NULL
   SELECT gzze003 INTO r_gzze003 FROM gzze_t
    WHERE gzze001 = p_gzze001
      AND gzze002 = g_dlang
      
   RETURN r_gzze003   
END FUNCTION

################################################################################
# Descriptions...: 币种说明
# Memo...........:
# Usage..........: s_desc_get_currency_desc(p_ooail001)
#                       RETURNING r_ooail003
# Input parameter: p_ooail001     币种编号
# Return code....: r_ooail003     币种说明
# Date & Author..: 2014-04-13 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_currency_desc(p_ooail001)
   DEFINE p_ooail001       LIKE ooail_t.ooail001
   DEFINE r_ooail003       LIKE ooail_t.ooail003
   
   LET r_ooail003 = NULL
   
   SELECT ooail003 INTO r_ooail003 FROM ooail_t
    WHERE ooailent = g_enterprise
      AND ooail001 = p_ooail001
      AND ooail002 = g_dlang
      
   RETURN r_ooail003
END FUNCTION

################################################################################
# Descriptions...: 税种说明(按营运据点)
# Memo...........:
# Usage..........: s_desc_get_tax_desc1(p_site,p_oodbl002)
#                       RETURNING r_oodbl004
# Input parameter: p_site         营运据点
#                : p_oodbl002     税种编号
# Return code....: r_oodbl004     税种说明
# Date & Author..: 2014-04-13 By Carrier
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_tax_desc1(p_site,p_oodbl002)
   DEFINE p_site           LIKE ooef_t.ooef001
   DEFINE p_oodbl002       LIKE oodbl_t.oodbl002   
   DEFINE r_oodbl004       LIKE oodbl_t.oodbl004
   
   LET r_oodbl004 = NULL
   
   SELECT oodbl004 INTO r_oodbl004 FROM oodbl_t,ooef_t
    WHERE oodblent = g_enterprise AND ooefent = oodblent
      AND ooef001  = p_site
      AND ooef019  = oodbl001
      AND oodbl002 = p_oodbl002      
      AND oodbl003 = g_dlang
      
   RETURN r_oodbl004
END FUNCTION

################################################################################
# Descriptions...: 取得產品類別
# Memo...........:
# Usage..........: CALL s_desc_get_rtaxl003_desc(p_rtaxl001)
#                  RETURNING rtaxl003
# Input parameter: p_rtaxl001     代號
# Return code....: r_rtaxl003     名稱
# Date & Author..: 14/04/14 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_rtaxl003_desc(p_rtaxl001)
DEFINE p_rtaxl001   LIKE rtaxl_t.rtaxl001
DEFINE r_rtaxl003   LIKE rtaxl_t.rtaxl003

   WHENEVER ERROR CONTINUE

   LET r_rtaxl003 = NULL
   SELECT rtaxl003 INTO r_rtaxl003
     FROM rtaxl_t
    WHERE rtaxlent = g_enterprise 
      AND rtaxl001 = p_rtaxl001 AND rtaxl002= g_dlang
   
   RETURN r_rtaxl003

END FUNCTION

################################################################################
# Descriptions...: 取得自由核算項名稱
# Memo...........:
# Usage..........: CALL s_desc_get_glaf002_desc(p_glaf001,p_glaf002)
#                  RETURNING r_glafl004
# Input parameter: p_glaf001      類型編號
#                : p_glaf002      核算項值
# Return code....: r_glafl004     核算項說明
# Date & Author..: 14/05/26 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_glaf002_desc(p_glaf001,p_glaf002)
DEFINE p_glaf001   LIKE glaf_t.glaf001
DEFINE p_glaf002   LIKE glaf_t.glaf002
DEFINE r_glafl004  LIKE glafl_t.glafl004

   WHENEVER ERROR CONTINUE

   LET r_glafl004 = NULL
  
   SELECT glafl004 INTO r_glafl004
     FROM glafl_t
    WHERE glaflent = g_enterprise 
      AND glafl001 = p_glaf001
      AND glafl002 = p_glaf002
      AND glafl003 = g_dlang
   
   RETURN r_glafl004

END FUNCTION

################################################################################
# Descriptions...: 發票類別說明
# Memo...........:
# Usage..........: CALL s_desc_get_invoice_type_desc1(p_ooef001,p_isac002)
#                  RETURNING r_ref
# Input parameter: p_ooef001      組織編號
#                : p_isac002      發票類型
# Return code....: r_ref          發票類型說明
# Date & Author..: 14/06/04  By pomelo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_invoice_type_desc1(p_ooef001,p_isac002)
   DEFINE p_ooef001 LIKE ooef_t.ooef001
   DEFINE p_isac002 LIKE isac_t.isac002
   DEFINE r_ref     LIKE type_t.chr500
   WHENEVER ERROR CONTINUE

   LET r_ref = NULL
   SELECT isacl004 INTO r_ref FROM isacl_t,ooef_t
    WHERE ooefent = g_enterprise
      AND ooef001 = p_ooef001
      AND isacl001 = ooef019
      AND isaclent = ooefent
      AND isacl002 = p_isac002
      AND isacl003 = g_dlang

   RETURN r_ref
END FUNCTION

################################################################################
# Descriptions...: 款別說明
# Memo...........:
# Usage..........: CALL s_desc_get_ooial_desc(p_ooial001)
#                  RETURNING r_ooial003
# Input parameter: p_ooial001     款別
# Return code....: r_ooail003     款別說明
# Date & Author..: 2014/06/23 By pomelo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_ooial_desc(p_ooial001)
DEFINE p_ooial001     LIKE ooial_t.ooial001
DEFINE r_ooial003     LIKE ooial_t.ooial003

   WHENEVER ERROR CONTINUE

   LET r_ooial003 = NULL
   SELECT ooial003 INTO r_ooial003
     FROM ooial_t
    WHERE ooialent = g_enterprise
      AND ooial001 = p_ooial001
      AND ooial002 = g_dlang
   RETURN r_ooial003
END FUNCTION

################################################################################
# Descriptions...: 卡種編號說明
# Memo...........:
# Usage..........: CALL s_desc_get_mman_desc(p_mmanl001)
#                  RETURNING r_mmanl003
# Input parameter: p_mmanl001     卡種編號
# Return code....: r_mmanl003     卡種說明
# Date & Author..: 2014/06/23 By pomelo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_mman_desc(p_mmanl001)
DEFINE p_mmanl001     LIKE mmanl_t.mmanl001
DEFINE r_mmanl003     LIKE mmanl_t.mmanl003

   WHENEVER ERROR CONTINUE

   LET r_mmanl003 = NULL
   SELECT mmanl003 INTO r_mmanl003
     FROM mmanl_t
    WHERE mmanlent = g_enterprise
      AND mmanl001 = p_mmanl001
      AND mmanl002 = g_dlang
   RETURN r_mmanl003
END FUNCTION

################################################################################
# Descriptions...: 券種編號帶出券種名稱
# Memo...........:
# Usage..........: CALL s_deac_get_gcaf_desc(p_gcafl001)
#                  RETURNING r_gcafl003
# Input parameter: p_gcafl001     券種編號
# Return code....: r_gcafl003     券種說明
# Date & Author..: 2014/06/23 By pomelo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_deac_get_gcaf_desc(p_gcafl001)
DEFINE p_gcafl001     LIKE gcafl_t.gcafl001
DEFINE r_gcafl003     LIKE gcafl_t.gcafl003

   WHENEVER ERROR CONTINUE

   LET r_gcafl003 = NULL
   SELECT gcafl003 INTO r_gcafl003
     FROM gcafl_t
    WHERE gcaflent = g_enterprise
      AND gcafl001 = p_gcafl001
      AND gcafl002 = g_dlang
   RETURN r_gcafl003
END FUNCTION

################################################################################
# Descriptions...: 取得SCC/ACC說明
# Memo...........:
# Usage..........: CALL s_desc_gzcbl004_desc(p_gzcb001)
#                  RETURNING r_desc
# Input parameter: p_gzcb001      原因碼/SCC/ACC
#                : p_gzcb002      KEY值
# Return code....: r_desc         說明
# Date & Author..: 14/07/01 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_gzcbl004_desc(p_gzcb001,p_gzcb002)
DEFINE p_gzcb001  LIKE gzcb_t.gzcb001
DEFINE p_gzcb002  LIKE gzcb_t.gzcb002
DEFINE r_desc     LIKE gzcbl_t.gzcbl004
   WHENEVER ERROR CONTINUE
   SELECT gzcbl004
     INTO r_desc
     FROM gzcb_t,gzcbl_t
    WHERE gzcb001 = p_gzcb001 AND gzcb002 = p_gzcb002
      AND gzcb001 = gzcbl001  AND gzcb002 = gzcbl002
      AND gzcbl003 = g_dlang

   RETURN r_desc

END FUNCTION

################################################################################
# Descriptions...: 取得交易帳戶說明
# Memo...........:
# Usage..........: s_desc_get_nmas002_desc(p_nmas002)
#                  RETURNING r_ref
# Input parameter: p_nmas002      交易帳戶
# Return code....: r_ref          交易帳戶說明
# Date & Author..: 14/07/23 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_nmas002_desc(p_nmas002)
DEFINE p_nmas002  LIKE nmas_t.nmas002
DEFINE r_desc     LIKE gzcbl_t.gzcbl004

   WHENEVER ERROR CONTINUE
   SELECT nmaal003
     INTO r_desc
   #151013-00019#7 add ------
     FROM nmas_t LEFT OUTER JOIN nmaal_t ON nmasent = nmaalent AND nmas001 = nmaal001 AND nmaal002 = g_dlang
    WHERE nmasent = g_enterprise
      AND nmas002 = p_nmas002
   #151013-00019#7 add end---
   #151013-00019#7 mark ------
   #  FROM nmas_t LEFT OUTER JOIN nmaal_t ON nmasent = g_enterprise AND nmasent = nmaalent AND nmas001 = nmaal001 AND nmaal002 = g_dlang
   # WHERE nmas002 = p_nmas002
   #151013-00019#7 mark end---
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 取得存提碼
# Memo...........:
# Usage..........: CALL s_desc_get_nmajl003_desc(p_nmajl001)
#                  RETURNING r_desc
# Input parameter: p_nmajl001     存提碼
# Date & Author..: 14/08/04 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_nmajl003_desc(p_nmajl001)
DEFINE p_nmajl001 LIKE nmajl_t.nmajl001
DEFINE r_desc     LIKE nmajl_t.nmajl003

   WHENEVER ERROR CONTINUE
   
   SELECT nmajl003 
      INTO r_desc
     FROM nmajl_t WHERE nmajlent=g_enterprise AND nmajl001 = p_nmajl001 AND nmajl002 = g_dlang
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 收支項目說明
# Memo...........:
# Usage..........: CALL s_desc_get_nmbd002_desc(p_nmbd001,p_nmbd002)
#                  RETURNING r_desc
# Input parameter: p_nmbd001      版本
#                : p_nmbd002      收支項目代碼
# Date & Author..: 14/08/15 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_nmbd002_desc(p_nmbd001,p_nmbd002)
DEFINE p_nmbd001  LIKE nmbd_t.nmbd001
DEFINE p_nmbd002  LIKE nmbd_t.nmbd002
DEFINE r_desc     LIKE nmajl_t.nmajl003

   WHENEVER ERROR CONTINUE
   
   SELECT nmbdl004 
     INTO r_desc
     FROM nmbdl_t
    WHERE nmbdlent=g_enterprise
      AND nmbdl001 = p_nmbd001
      AND nmbdl002 = p_nmbd002
      AND nmbdl003 = g_dlang

   RETURN r_desc
   
END FUNCTION

################################################################################
# Descriptions...: 地域編號說明
# Memo...........: 
# Usage..........: CALL s_desc_get_dbaa001_desc(p_dbaal001)
#                :    RETURNING r_dbaal003
# Input parameter: p_dbaal001   地區編號
# Return code....: r_dbaal003   地區說明
# Date & Author..: 2014/08/07 By pomelo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_dbaa001_desc(p_dbaal001)
   DEFINE p_dbaal001         LIKE dbaal_t.dbaal001
   DEFINE r_dbaal003         LIKE dbaal_t.dbaal003

   LET r_dbaal003 = ''

   SELECT dbaal003 INTO r_dbaal003
     FROM dbaal_t
    WHERE dbaalent = g_enterprise
      AND dbaal001 = p_dbaal001
      AND dbaal002 = g_dlang

   RETURN r_dbaal003
END FUNCTION

################################################################################
# Descriptions...: 運輸路線说明
# Memo...........: 
# Usage..........: CALL s_desc_dbab001_desc(p_dbab001)
#                : RETURNING r_dbabl003
# Input parameter: p_dbab001   路線編號
# Return code....: r_dbabl002  路線說明
# Date & Author..: 2014/05/28 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_dbab001_desc(p_dbab001)
   DEFINE p_dbab001   LIKE dbab_t.dbab001
   DEFINE r_dbabl003  LIKE dbabl_t.dbabl003
   
   LET r_dbabl003 = NULL
   
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_dbab001
   CALL ap_ref_array2(g_ref_fields,"SELECT dbabl003 FROM dbabl_t WHERE dbablent='"||g_enterprise||"' AND dbabl001=? AND dbabl002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_dbabl003 = '', g_rtn_fields[1] , ''
   
   RETURN r_dbabl003
END FUNCTION

################################################################################
# Descriptions...: 站點说明
# Memo...........: 
# Usage..........: CALL s_desc_get_dbad001_desc(p_dbad001)
#                  RETURNING r_dbadl003
# Input parameter: p_dbad001   站點編號
# Return code....: r_dbadl003  站點說明
# Date & Author..: 2014/05/28 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_dbad001_desc(p_dbad001)
   DEFINE p_dbad001   LIKE dbad_t.dbad001
   DEFINE r_dbadl003  LIKE dbadl_t.dbadl003
   
   LET r_dbadl003 = NULL
   
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_dbad001
   CALL ap_ref_array2(g_ref_fields,"SELECT dbadl003 FROM dbadl_t WHERE dbadlent='"||g_enterprise||"' AND dbadl001=? AND dbadl002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_dbadl003 = '', g_rtn_fields[1] , ''
   
   RETURN r_dbadl003
END FUNCTION

################################################################################
# Descriptions...: 裝載點说明
# Memo...........: 
# Usage..........: CALL s_desc_get_dbae001_desc(p_dbae001)
#                  RETURNING r_dbael003
# Input parameter: p_dbae001  裝載點編號
# Return code....: r_dbael003 裝載點說明
# Date & Author..: 2014/08/28 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_dbae001_desc(p_dbae001)
   DEFINE p_dbae001   LIKE dbae_t.dbae001
   DEFINE r_dbael003  LIKE dbael_t.dbael003
   
   LET r_dbael003 = NULL
   
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_dbae001
   CALL ap_ref_array2(g_ref_fields,"SELECT dbael003 FROM dbael_t WHERE dbaelent='"||g_enterprise||"' AND dbael001=? AND dbael002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_dbael003 = '', g_rtn_fields[1] , ''
   
   RETURN r_dbael003
END FUNCTION

################################################################################
# Descriptions...: 銷售渠道说明
# Memo...........: 
# Usage..........: CALL s_desc_get_oojdl003_desc(p_oojdl001)
#                  RETURNING r_oojdl003
# Input parameter: p_oojdl001  渠道編號
# Return code....: r_oojdl003  銷售渠道说明
# Date & Author..: 2014/07/03 By pomelo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_oojdl003_desc(p_oojdl001)
   DEFINE p_oojdl001         LIKE oojdl_t.oojdl001
   DEFINE r_oojdl003         LIKE oojdl_t.oojdl003

   LET r_oojdl003 = ''
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_oojdl001
   CALL ap_ref_array2(g_ref_fields,"SELECT oojdl003 FROM oojdl_t WHERE oojdlent='"||g_enterprise||"' AND oojdl001=? AND oojdl002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_oojdl003 = '', g_rtn_fields[1] , ''
   
   RETURN r_oojdl003
END FUNCTION

################################################################################
# Descriptions...: 取價方式说明
# Memo...........: 
# Usage..........: CALL s_desc_get_xmah001_desc(p_xmah001)
#                  RETURNING r_xmahl003
# Input parameter: p_xmah001   取價方式編號
# Return code....: r_xmahl003  取價方式說明
# Date & Author..: 2014/05/23 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_xmah001_desc(p_xmah001)
   DEFINE p_xmah001   LIKE xmah_t.xmah001
   DEFINE r_xmahl003  LIKE xmahl_t.xmahl003
   
   LET r_xmahl003 = NULL
   
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_xmah001
   CALL ap_ref_array2(g_ref_fields,"SELECT xmahl003 FROM xmahl_t WHERE xmahlent='"||g_enterprise||"' AND xmahl001=? AND xmahl002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_xmahl003 = '', g_rtn_fields[1] , ''
   
   RETURN r_xmahl003
END FUNCTION

################################################################################
# Descriptions...: 取產品組說明
# Memo...........: 
# Usage..........: CALL s_desc_get_prod_group_desc(p_group_id)
#                  RETURNING r_group_desc
# Input parameter: p_group_id   產品組編號
# Return code....: r_group_desc 產品組說明
# Date & Author..: 2014/06/09 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_prod_group_desc(p_group_id)
   DEFINE p_group_id   LIKE xmdd_t.xmdd219
   DEFINE r_group_desc LIKE dbbal_t.dbbal003
   
   LET r_group_desc = NULL
   
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] =  p_group_id
   CALL ap_ref_array2(g_ref_fields,"SELECT dbbal003 FROM dbbal_t WHERE dbbalent='"||g_enterprise||"' AND dbbal001=? AND dbbal002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_group_desc = '', g_rtn_fields[1] , ''
   
   RETURN r_group_desc
END FUNCTION

################################################################################
# Descriptions...: 取銷售範圍说明
# Memo...........: 
# Usage..........: CALL s_desc_get_sales_range_desc(p_range_id)
#                  RETURNING r_range_desc
# Input parameter: p_range_id   銷售範圍編號
# Return code....: r_range_desc 銷售範圍說明
# Date & Author..: 2014/06/09 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_sales_range_desc(p_range_id)
   DEFINE p_range_id   LIKE xmdd_T.xmdd220
   DEFINE r_range_desc LIKE dbbcl_t.dbbcl003
   
   LET r_range_desc = NULL
   
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] =  p_range_id
   CALL ap_ref_array2(g_ref_fields,"SELECT dbbcl003 FROM dbbcl_t WHERE dbbclent='"||g_enterprise||"' AND dbbcl001=? AND dbbcl002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_range_desc = '', g_rtn_fields[1] , ''
   
   RETURN r_range_desc
END FUNCTION

################################################################################
# Descriptions...: 片區说明
# Memo...........:
# Usage..........: CALL s_desc_get_dbad002_desc(p_dbad002)
#                  RETURNING r_dbad002_desc
# Input parameter: p_dbad002       片區編號
# Return code....: r_dbad002_desc  片區說明
# Date & Author..: 2014/05/05 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_dbad002_desc(p_dbad002)
   DEFINE p_dbad002      LIKE dbad_t.dbad002
   DEFINE r_dbad002_desc LIKE dbacl_t.dbacl003

   LET r_dbad002_desc = NULL

   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_dbad002
   CALL ap_ref_array2(g_ref_fields,"SELECT dbacl003 FROM dbacl_t WHERE dbaclent='"||g_enterprise||"' AND dbacl001=? AND dbacl002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_dbad002_desc = '', g_rtn_fields[1] , ''

   RETURN r_dbad002_desc
END FUNCTION
################################################################################
# Descriptions...: 取得現金異動碼說明
# Memo...........:
# Usage..........: CALL s_desc_get_nmail004_desc(p_nmail001,p_nmail002)
#                  RETURNING r_desc
# Input parameter: p_nmail001     現金異動碼表
#                  p_nmail002     現金異動碼 
# Date & Author..: 14/09/04 By apo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_nmail004_desc(p_nmail001,p_nmail002)
DEFINE p_nmail001 LIKE nmail_t.nmail001
DEFINE p_nmail002 LIKE nmail_t.nmail002
DEFINE r_desc     LIKE nmail_t.nmail004

   WHENEVER ERROR CONTINUE
   
   SELECT nmail004 INTO r_desc
     FROM nmail_t 
    WHERE nmailent = g_enterprise
      AND nmail001 = p_nmail001
      AND nmail002 = p_nmail002
      AND nmail003 = g_dlang
   
   RETURN r_desc
   
END FUNCTION

################################################################################
# Descriptions...: 字串顯示方式
# Memo...........: 部門編號(部門名稱)>例如:DC0300(資訊部)
# Usage..........: CALL s_desc_show1(p_field,p_desc)
#                  RETURNING r_desc
# Date & Author..: 14/09/21 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_show1(p_field,p_desc)
DEFINE p_field   LIKE type_t.chr500
DEFINE p_desc    LIKE type_t.chr500
DEFINE r_desc    LIKE type_t.chr500

   IF cl_null(p_desc)THEN
      LET r_desc = p_field
   ELSE
      LET r_desc = p_field CLIPPED,' (',p_desc,') '
   END IF
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 取得多角流程代碼說明
# Memo...........:
# Usage..........: CALL s_desc_get_icaa001_desc(p_icaa001)
#                  RETURNING r_icaal001
# Input parameter: p_icaa001         流程代碼
# Return code....: r_icaa001_desc    流程說明
# Date & Author..: 20141114 By Lori
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_icaa001_desc(p_icaa001)
   DEFINE p_icaa001       LIKE icaa_t.icaa001
   DEFINE r_icaa001_desc  LIKE icaal_t.icaal003
   
   LET r_icaa001_desc = NULL

   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_icaa001
   CALL ap_ref_array2(g_ref_fields,"SELECT icaal003 FROM icaal_t WHERE icaalent='"||g_enterprise||"' AND icaal001=? AND icaal002='"||g_dlang||"'","") RETURNING g_rtn_fields
   LET r_icaa001_desc = '', g_rtn_fields[1] , ''
   
   RETURN r_icaa001_desc
END FUNCTION

################################################################################
# Descriptions...: 組織法人名稱(對外全稱)
# Memo...........:
# Usage..........: CALL s_desc_get_ooefl006_desc(p_ooef001)
#                  RETURNING r_desc
# Input parameter: p_ooef001      組織編號
# Date & Author..: 15/01/19 By Reanna
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_ooefl006_desc(p_ooef001)
DEFINE p_ooef001   LIKE ooef_t.ooef001
DEFINE r_desc      LIKE ooefl_t.ooefl006
   
   LET r_desc = NULL
   
   SELECT ooefl006 INTO r_desc
     FROM ooefl_t
    WHERE ooeflent = g_enterprise
      AND ooefl001 = p_ooef001
      AND ooefl002 = g_dlang
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: WBS說明
# Memo...........:
# Usage..........: CALL s_desc_get_pjbbl004_desc(p_pjbb001,p_pjbb002)
# Date & Author..: 2015/02/26 By Reanna
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_pjbbl004_desc(p_pjbb001,p_pjbb002)
DEFINE p_pjbb001   LIKE pjbb_t.pjbb001    #專案編號
DEFINE p_pjbb002   LIKE pjbb_t.pjbb002    #WBS
DEFINE r_desc      LIKE pjbbl_t.pjbbl004
   
   LET r_desc = NULL
   
   SELECT pjbbl004 INTO r_desc
     FROM pjbbl_t
    WHERE pjbblent = g_enterprise
      AND pjbbl001 = p_pjbb001
      AND pjbbl002 = p_pjbb002
      AND pjbbl003 = g_dlang
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 企業編號說明
# Memo...........:
# Usage..........: CALL s_desc_glda001_desc(p_glda001)
# Input parameter: p_glda001      企業編號
# Return code....: r_desc         編號說明
# Date & Author..: 2015/03/09 By  Hans
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_glda001_desc(p_glda001)
DEFINE r_desc    LIKE type_t.chr100
DEFINE p_glda001 LIKE type_t.chr500

   WHENEVER ERROR CONTINUE

   LET r_desc = NULL
   SELECT gldal003 INTO r_desc
     FROM gldal_t
    WHERE gldalent = g_enterprise
      AND gldal001 = p_glda001
      AND gldal002 = g_dlang
      
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 帳齡說明
# Memo...........:
# Usage..........: CALL s_desc_get_xrad001_desc(p_xrad001)
# Date & Author..: 2015/03/17 By Hans
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_xrad001_desc(p_xrad001)
DEFINE r_desc    LIKE type_t.chr100
DEFINE p_xrad001 LIKE xrad_t.xrad001

   WHENEVER ERROR CONTINUE
   
   SELECT xradl003 INTO r_desc
     FROM xradl_t
    WHERE xradlent = g_enterprise
      AND xradl001 = p_xrad001
      AND xradl002 = g_dlang
    
    RETURN r_desc     
END FUNCTION

################################################################################
# Descriptions...: 參照表名稱
# Memo...........:
# Date & Author..: 15/04/28 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_ooal002_desc(p_ooal001,p_ooal002)
DEFINE p_ooal001 LIKE ooal_t.ooal001
DEFINE p_ooal002 LIKE ooal_t.ooal002
DEFINE r_desc    LIKE type_t.chr100

   WHENEVER ERROR CONTINUE
   SELECT ooall004 INTO r_desc
     FROM ooal_t 
     LEFT OUTER JOIN ooall_t ON ooallent = ooalent AND ooall001 = ooal001 AND ooall002 = ooal002 AND ooall003 = g_dlang
    WHERE ooalent = g_enterprise AND ooal001 = p_ooal001 AND ooal002 = p_ooal002

   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 投資類型說明
# Memo...........:
# Date & Author..: 15/04/28 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_fmma001_desc(p_fmma001)
DEFINE p_fmma001 LIKE fmma_t.fmma001
DEFINE r_desc    LIKE type_t.chr100

   WHENEVER ERROR CONTINUE

   SELECT fmmal003 INTO r_desc
     FROM fmmal_t
    WHERE fmmalent = g_enterprise
      AND fmmal001 = p_fmma001
      AND fmmal002 = g_dlang
   
   RETURN r_desc
   
END FUNCTION

################################################################################
# Descriptions...: 投資費用說明
# Memo...........:
# Date & Author..: 15/04/28 By Belle
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_fmmc001_desc(p_fmmc001)
DEFINE p_fmmc001 LIKE fmmc_t.fmmc001
DEFINE r_desc    LIKE type_t.chr100

   WHENEVER ERROR CONTINUE
   
   SELECT fmmcl003 INTO r_desc
     FROM fmmc_t 
     LEFT OUTER JOIN fmmcl_t ON fmmclent = fmmcent AND fmmcl001 = fmmc001 AND fmmcl002 = g_dlang
    WHERE fmmcent = g_enterprise AND fmmc001 = p_fmmc001 

   RETURN r_desc
END FUNCTION
################################################################################
# Descriptions...: 交易市場說明
# Memo...........:
# Date & Author..: 15/04/28 By apo
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_fmme001_desc(p_fmme001)
DEFINE p_fmme001 LIKE fmme_t.fmme001
DEFINE r_desc    LIKE type_t.chr100

   WHENEVER ERROR CONTINUE

   SELECT fmmel003 INTO r_desc
     FROM fmmel_t
    WHERE fmmelent = g_enterprise
      AND fmmel001 = p_fmme001
      AND fmmel002 = g_dlang
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 取專櫃說明
# Date & Author..: 2015/4/29 06814-BeckXie
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_counter_desc(p_rtbb120)
   DEFINE p_rtbb120  LIKE rtbb_t.rtbb120
   DEFINE r_desc     LIKE type_t.chr100
   DEFINE l_sql      STRING
   
   WHENEVER ERROR CONTINUE
   
   LET l_sql = "SELECT mhael023 FROM mhael_t WHERE mhaelent='",g_enterprise,"' AND mhael001='",p_rtbb120,"' AND mhael022='",g_dlang,"'"
   PREPARE l_sql_mhael FROM l_sql
   DECLARE l_sql_mhael_cr SCROLL CURSOR FOR l_sql_mhael
   OPEN l_sql_mhael_cr 
   FETCH FIRST l_sql_mhael_cr INTO r_desc
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 三方存管銀行說明
# Memo...........:
# Date & Author..: 15/04/29 By Reanna
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_fmmf004_desc(p_fmmf004)
DEFINE p_fmmf004 LIKE fmmf_t.fmmf004
DEFINE r_desc    LIKE type_t.chr100

   WHENEVER ERROR CONTINUE

   SELECT nmaal003 INTO r_desc
     FROM nmaal_t
    WHERE nmaalent = g_enterprise
      AND nmaal001 = p_fmmf004
      AND nmaal002 = g_dlang

   RETURN r_desc
END FUNCTION
################################################################################
# Descriptions...: 取活动编号说明
# Memo...........:
# Usage..........: s_desc_get_project_desc(p_pjbml001,p_pjbml002)
#                       RETURNING r_pjbal003
# Input parameter: p_pjbml001  项目编号
#                  p_pjbml002  活动编号
# Return code....: r_pjbml004  活动编号说明
# Date & Author..: 2015/06/09 By lixiang
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_activity_desc(p_pjbml001,p_pjbml002)
DEFINE p_pjbml001   LIKE pjbml_t.pjbml001    #专案编号
DEFINE p_pjbml002   LIKE pjbml_t.pjbml002    #活动编号
DEFINE r_desc       LIKE pjbml_t.pjbml004
   
   WHENEVER ERROR CONTINUE
   LET r_desc = NULL
   
   SELECT pjbml004 INTO r_desc
     FROM pjbml_t
    WHERE pjbmlent = g_enterprise
      AND pjbml001 = p_pjbml001
      AND pjbml002 = p_pjbml002
      AND pjbml003 = g_dlang
   
   RETURN r_desc
   
END FUNCTION

################################################################################
# Descriptions...: 銀行說明
# Memo...........:
# Date & Author..: 16/04/13 By 02097
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_nmabl003(p_nmab001)
DEFINE p_nmab001    LIKE nmab_t.nmab001
DEFINE r_desc       LIKE nmabl_t.nmabl003
   
   WHENEVER ERROR CONTINUE
   LET r_desc = NULL
   
   SELECT nmabl003 INTO r_desc
     FROM nmabl_t
    WHERE nmablent = g_enterprise
      AND nmabl001 = p_nmab001
      AND nmabl002 = g_dlang
  
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 取得觸屏分類說明
# Memo...........:
# Usage..........: CALL s_desc_pcba001_desc(p_pcba001)
#                  RETURNING r_desc
# Input parameter: p_pcba001      觸屏編號
# Return code....: r_desc         觸屏說明
# Date & Author..: 2016/07/12 By Lori    #160705-00013#4
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_pcba001_desc(p_pcba001)
   DEFINE p_pcba001      LIKE pcba_t.pcba001
   DEFINE r_desc         LIKE pcbal_t.pcbal003

   WHENEVER ERROR CONTINUE
   LET r_desc = ''
   
   SELECT pcbal003 INTO r_desc
     FROM pcbal_t
    WHERE pcbalent = g_enterprise
      AND pcbal001 = p_pcba001
      AND pcbal002 = g_dlang
      
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 抓取產品特徵的說明
# Memo...........:
# Usage..........: CALL s_desc_get_feature_description(p_item,p_feature)
#                  RETURNING r_feature_desc
# Input parameter: p_item           料件編號
#                : p_feature        產品特徵
# Return code....: r_feature_desc   產品特徵說明字串
# Date & Author..: 2016/08/23 By lixiang
# Modify.........: #160819-00043#1
################################################################################
PUBLIC FUNCTION s_desc_get_feature_description(p_item,p_feature)
DEFINE p_item         LIKE inaml_t.inaml001,
       p_feature      LIKE inaml_t.inaml002,
       r_feature_desc LIKE inaml_t.inaml004
       
   WHENEVER ERROR CONTINUE
   LET r_feature_desc = ''
   
   SELECT inaml004 INTO r_feature_desc
     FROM inaml_t
    WHERE inamlent = g_enterprise
      AND inaml001 = p_item
      AND inaml002 = p_feature
      AND inaml003 = g_dlang
      
   RETURN r_feature_desc
   
END FUNCTION

################################################################################
# Descriptions...: 预算交易对象说明
# Memo...........: #161024-00051#1
# Usage..........: CALL s_desc_get_bgap001_desc(p_bgap001)
#                  RETURNING r_desc
# Input parameter: p_bgap001      预算交易对象编号
# Return code....: r_desc         交易对象简称
# Date & Author..: 2016/10/31 By 02599
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_bgap001_desc(p_bgap001)
   DEFINE p_bgap001        LIKE bgap_t.bgap001
   DEFINE r_desc           LIKE bgapl_t.bgapl005
   
   LET r_desc = ''
   SELECT bgapl005 INTO r_desc
     FROM bgapl_t
    WHERE bgaplent=g_enterprise
      AND bgapl001=p_bgap001
      AND bgapl002=g_dlang
    
   RETURN r_desc    
END FUNCTION

################################################################################
# Descriptions...: 抓取管理預算組織說明
# Memo...........: #161024-00051#1
# Usage..........: CALL s_desc_get_bgai002_desc(p_bgai001,p_bgai002)
#                  RETURNING r_desc
# Input parameter: p_bgai001      預算編號
#                : p_bgai002      預算管理組織編號
# Return code....: r_desc         管理組織說明
# Date & Author..: 2016/10/31 By 02599
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_bgai002_desc(p_bgai001,p_bgai002)
   DEFINE p_bgai001           LIKE bgai_t.bgai001
   DEFINE p_bgai002           LIKE bgai_t.bgai002
   DEFINE r_desc              LIKE bgail_t.bgail004
   
   LET r_desc = ''
   SELECT bgail004 INTO r_desc FROM bgail_t
    WHERE bgailent=g_enterprise 
      AND bgail001=p_bgai001
      AND bgail002=p_bgai002
      AND bgail003=g_dlang
      
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 获取预算料件的品名和规格
# Memo...........: #161024-00051#1
# Usage..........: CALL s_desc_get_bgas001_desc(p_bgas001)
#                  RETURNING r_bgasl003,r_bgasl004
# Input parameter: p_bgas001      预算料号
# Return code....: r_bgasl003     品名
#                : r_bgasl004     规格
# Date & Author..: 2016/10/31 By 02599
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_bgas001_desc(p_bgas001)
   DEFINE p_bgas001      LIKE bgas_t.bgas001
   DEFINE r_bgasl003     LIKE bgasl_t.bgasl003
   DEFINE r_bgasl004     LIKE bgasl_t.bgasl004
   
   LET r_bgasl003 = ''
   LET r_bgasl004 = ''
   SELECT bgasl003,bgasl004 INTO r_bgasl003,r_bgasl004
     FROM bgasl_t
    WHERE bgaslent = g_enterprise
      AND bgasl001 = p_bgas001
      AND bgasl002 = g_dlang
      
   RETURN r_bgasl003,r_bgasl004
END FUNCTION

################################################################################
# Descriptions...: 获取模拟收入项目说明
# Memo...........: #161024-00051#1
# Usage..........: CALL s_desc_get_bgcc001_desc(p_bgcc001)
#                  RETURNING r_desc
# Input parameter: p_bgcc001      模拟收入项目编号
# Return code....: r_desc         说明
# Date & Author..: 2016/10/31 By 02599
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_bgcc001_desc(p_bgcc001)
   DEFINE p_bgcc001       LIKE bgcc_t.bgcc001
   DEFINE r_desc          LIKE bgccl_t.bgccl003
   
   LET r_desc = ''
   
   SELECT bgccl003 INTO r_desc
     FROM bgccl_t
    WHERE bgcclent = g_enterprise
      AND bgccl001 = p_bgcc001
      AND bgccl002 = g_dlang
      
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 取得工資方案說明
# Memo...........: #140306-00003#15
# Usage..........: CALL s_desc_get_bggbl004_desc(p_bggbl001)
# Date & Author..: 2016/12/02 By Reanna
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_bggbl004_desc(p_bggbl001)
DEFINE p_bggbl001      LIKE bggbl_t.bggbl001
DEFINE r_desc          LIKE bggbl_t.bggbl004
   
   LET r_desc = ''
   SELECT bggbl004 INTO r_desc
     FROM bggbl_t
    WHERE bggblent = g_enterprise
      AND bggbl001 = p_bggbl001
      AND bggbl002 = 0
      AND bggbl003 = g_dlang
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 依照來源作業編號取得該作業項目的說明
# Memo...........: #140306-00003#15
#                  take from abgi710/abgi720/abgi730
# Usage..........: CALL s_desc_get_bggal004_desc(p_bgga001,p_bgga002)
# Input parameter: p_bgga001   來源作業編號
#                : p_bgga002   編號
# Date & Author..: 2016/12/02 By Reanna
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_bggal004_desc(p_bgga001,p_bgga002)
DEFINE p_bgga001       LIKE bgga_t.bgga001
DEFINE p_bgga002       LIKE bgga_t.bgga002
DEFINE r_desc          LIKE bggal_t.bggal004
   
   LET r_desc = ''
   SELECT bggal004 INTO r_desc
     FROM bggal_t
    WHERE bggalent = g_enterprise
      AND bggal001 = p_bgga001
      AND bggal002 = p_bgga002
      AND bggal003 = g_dlang
   
   RETURN r_desc
END FUNCTION

################################################################################
# Descriptions...: 一次性交易對象名稱(axm專用)
# Memo...........:
# Usage..........: CALL s_desc_axm_get_oneturn_guest_desc(p_type,p_docno)
#                  RETURNING r_pmak003
# Input parameter: p_type     類型-1.訂單   -2.出通單 -3.(無訂單)出貨單 -4.出貨簽收單.出貨簽退單.銷退單
#                :                -5.包裝單 -6.客訴單 -7.Invoice單
#                : p_docno    單號
# Return code....: r_pmak003  一次性交易對象名稱
# Date & Author..: 2016/12/19 By dorislai (161207-00033#29)
# Modify.........: #161207-00033#37 by dorislai 多新增Invoice單
################################################################################
PUBLIC FUNCTION s_desc_axm_get_oneturn_guest_desc(p_type,p_docno)
   DEFINE  p_type       LIKE   type_t.num5
   DEFINE  p_docno      LIKE   xmda_t.xmdadocno
   DEFINE  r_pmak003    LIKE   pmak_t.pmak003
   DEFINE  l_sql        STRING
   DEFINE  l_sql1       STRING
   DEFINE  l_sql2       STRING
   DEFINE  l_xmdk000    LIKE  xmdk_t.xmdk000
   DEFINE  l_xmdkdocno  LIKE  xmdk_t.xmdkdocno
   DEFINE  l_xmel004    LIKE  xmel_t.xmel004
   DEFINE  l_xmem001    LIKE  xmem_t.xmem001
   #161207-00033#37-s-add
   DEFINE  l_cnt        LIKE  type_t.num5
   DEFINE  l_xmdo004    LIKE  xmdo_t.xmdo004
   DEFINE  l_xmdo005    LIKE  xmdo_t.xmdo005
   DEFINE  l_xmdp003    LIKE  xmdp_t.xmdp003 
   DEFINE  l_xmdk005    LIKE  xmdk_t.xmdk005   
   DEFINE  l_xmdk006    LIKE  xmdk_t.xmdk006
   DEFINE  l_xmdk081    LIKE  xmdk_t.xmdk081
   #161207-00033#37-e-add
   
   WHENEVER ERROR CONTINUE
   
   LET r_pmak003 = ''
   
   IF cl_null(p_type) OR cl_null(p_docno) THEN
      RETURN r_pmak003
   END IF
   #---↓邏輯說明
   #主要以抓取訂單的一次性交易對象識別碼，串至pmak003取得名稱
   #大部分單據，皆能抓取訂單回串，僅無訂單出貨較特別
   #1.取得單據上的訂單，串回訂單；
   #  1-1.出通、出貨單、出貨簽收單、出貨簽退單、銷退單
   #      備註：因出貨簽收單、出貨簽退單、銷退單table相同，所以寫在一起
   #  1-2 包裝單：依包裝來源，更改p_type、p_docno，更改後，會依其單據類型，抓訂單，回串至pmak003取得名稱
   #2.無法取得單據上的訂單，取自己table的一次性交易對象識別碼：
   #  2-1無訂單出貨->xmdk047
   #---↑
   
   #一次性交易對象全名
   LET l_sql1 = "SELECT pmak003 FROM pmak_t ",
                " WHERE pmakent = '",g_enterprise,"'",
                "   AND pmak001 = "
   #訂單一次性交易對象識別碼
#   LET l_sql2 = "SELECT xmda028 FROM xmda_t WHERE xmdaent = '",g_enterprise,"' ",           #PGS(D)-01534 mark
   LET l_sql2 = "SELECT DISTINCT xmda028 FROM xmda_t WHERE xmdaent = '",g_enterprise,"' ",   #PGS(D)-01534 add
                "   AND xmdasite = '",g_site,"' AND xmdadocno IN "
   
   #161207-00033#37-s-mod
   #包裝單
   #IF p_type = '5' THEN  
   #   DECLARE s_desc_xmel_pre SCROLL CURSOR FOR SELECT xmel004,xmem001 
   #                                               FROM xmel_t,xmem_t
   #                                              WHERE xmelent = xmement AND xmelsite = xmelsite AND xmemdocno = xmeldocno
   #                                                AND xmelent = g_enterprise AND xmelsite = g_site AND xmeldocno = p_docno
   #   LET l_xmel004 = ''
   #   LET l_xmem001 = ''
   #   OPEN s_desc_xmel_pre
   #   FETCH FIRST s_desc_xmel_pre INTO l_xmel004,l_xmem001
   #   CLOSE s_desc_xmel_pre
   #   CASE l_xmel004
   #      WHEN '1' #出通
   #         LET p_type = '2'
   #         LET p_docno = l_xmem001
   #      WHEN '2' #出貨
   #         LET p_type = '3'
   #         LET p_docno = l_xmem001
   #      OTHERWISE
   #         RETURN r_pmak003
   #   END CASE
   #END IF
   CASE p_type 
      WHEN '3' #出貨單
         LET l_xmdk000 = ''
         LET l_xmdk005 = ''
         LET l_xmdk006 = ''
         SELECT xmdk000,xmdk005,xmdk006 INTO l_xmdk000,l_xmdk005,l_xmdk006
           FROM xmdk_t
          WHERE xmdkent = g_enterprise
            AND xmdksite = g_site
            AND xmdkdocno = p_docno
         IF l_xmdk000 = '1' THEN
            CASE
              WHEN NOT cl_null(l_xmdk006) #訂單
                 LET p_type = '1'
                 LET p_docno = l_xmdk006
              WHEN NOT cl_null(l_xmdk005) #出貨單
                 LET p_type = '2'
                 LET p_docno = l_xmdk005
            END CASE
         END IF
      WHEN '4'  #出貨簽收單.出貨簽退單.銷退單
         LET l_xmdk000 = ''
         LET l_xmdk005 = ''
         LET l_xmdk006 = ''
         LET l_xmdk081 = ''
         SELECT xmdk000,xmdk005,xmdk006,xmdk081 INTO l_xmdk000,l_xmdk005,l_xmdk006,l_xmdk081
           FROM xmdk_t
          WHERE xmdk000 IN ('4','5','6')
            AND xmdkent = g_enterprise AND xmdksite = g_site AND xmdkdocno = p_docno
         CASE l_xmdk000
            WHEN '4'  #出貨簽收單
               CASE
                  WHEN NOT cl_null(l_xmdk006) #訂單
                     LET p_type = '1'
                     LET p_docno = l_xmdk006
                  WHEN NOT cl_null(l_xmdk005) #出貨單
                     LET p_type = '3'
                     LET p_docno = l_xmdk005
               END CASE
            WHEN '5'  #出貨簽退單
               CASE
                  WHEN NOT cl_null(l_xmdk006) #訂單
                     LET p_type = '1'
                     LET p_docno = l_xmdk006
                  WHEN NOT cl_null(l_xmdk005) #出貨單
                     LET p_type = '3'
                     LET p_docno = l_xmdk005
                  WHEN NOT cl_null(l_xmdk081) #出貨簽收單
                     LET p_type = '4'
                     LET p_docno = l_xmdk081
               END CASE
            WHEN '6'  #銷退單
               #出貨單、出貨簽收單
               IF NOT cl_null(l_xmdk005) THEN
                  #判斷是否在出貨簽收單，'Y'->出貨簽收單,'N'->出貨單
                  LET l_cnt = 0
                  SELECT COUNT(1) INTO l_cnt
                   FROM xmdk_t
                  WHERE xmdk000  = '4'    AND xmdkent = g_enterprise
                    AND xmdksite = g_site AND xmdkdocno = l_xmdk005
                  IF l_cnt > 0 THEN
                     LET p_type = '4'  #出貨簽收單
                     LET p_docno = l_xmdk005
                  ELSE
                     LET p_type = '3'  #出貨單
                     LET p_docno = l_xmdk005
                  END IF
               END IF
         END CASE
         
      WHEN '5'  #包裝單
         DECLARE s_desc_xmel_pre SCROLL CURSOR FOR SELECT xmel004,xmem001 
                                                     FROM xmel_t,xmem_t
                                                    WHERE xmelent = xmement AND xmelsite = xmelsite AND xmemdocno = xmeldocno
                                                      AND xmelent = g_enterprise AND xmelsite = g_site AND xmeldocno = p_docno
         LET l_xmel004 = ''
         LET l_xmem001 = ''
         OPEN s_desc_xmel_pre
         FETCH FIRST s_desc_xmel_pre INTO l_xmel004,l_xmem001
         CLOSE s_desc_xmel_pre
         CASE l_xmel004
            WHEN '1' #出通
               LET p_type = '2'
               LET p_docno = l_xmem001
            WHEN '2' #出貨
               LET p_type = '3'
               LET p_docno = l_xmem001
            OTHERWISE
               RETURN r_pmak003
         END CASE
      
      WHEN '7'   #Invoice單
         DECLARE s_desc_xmdo_pre SCROLL CURSOR FOR SELECT xmdo004,xmdo005,xmdp003 
                                                     FROM xmdo_t,xmdp_t
                                                    WHERE xmdoent = xmdpent AND xmdosite = xmdpsite AND xmdodocno = xmdpdocno
                                                      AND xmdpent = g_enterprise AND xmdosite = g_site AND xmdodocno = p_docno
         LET l_xmdp003 = ''
         LET l_xmdo004 = ''
         LET l_xmdo005 = ''
         OPEN s_desc_xmdo_pre
         FETCH FIRST s_desc_xmdo_pre INTO l_xmdo004,l_xmdo005,l_xmdp003
         CLOSE s_desc_xmdo_pre
         IF cl_null(l_xmdo005) THEN
            LET p_type = '1'
            LET p_docno = l_xmdp003
         ELSE
            CASE l_xmdo004
               WHEN '1' #出通單
                  LET p_type = '2'
                  LET p_docno = l_xmdo005
               WHEN '2' #出貨單
                  LET p_type = '3'
                  LET p_docno = l_xmdo005
            END CASE
         END IF
   END CASE
   #161207-00033#37-e-mod
   
   #依類型組字串
   CASE p_type
      WHEN '1'  #訂單
#         LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," '",p_docno,"')"  #PGS(D)-01534 mark
         #PGS(D)-01534-S add
         LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," ('",p_docno,"') AND rownum = 1 )"
         
        #PGS(D)-01534-E add 
      WHEN '2'  #出通單
         #161207-00033#37-s-mod
         #LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," (SELECT xmdh001 FROM xmdh_t ",
         #                                               "   WHERE xmdhent = '",g_enterprise,"' AND xmdhsite = '",g_site,"'",
         #                                               "     AND xmdhdocno = '",p_docno,"' )) "
         #PGS(D)-01534-S mark
#         LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," (SELECT COALESCE(xmdg004,xmdh001) FROM xmdg_t,xmdh_t ",
#                                                        "   WHERE xmdgent=xmdhent AND xmdgsite=xmdhsite AND xmdgdocno=xmdhdocno ",
#                                                        "     AND xmdhent = '",g_enterprise,"' AND xmdhsite = '",g_site,"'",
#                                                        "     AND xmdhdocno = '",p_docno,"' )) "
         #PGS(D)-01534-E mark
         #PGS(D)-01534-S add
         LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," (SELECT COALESCE(xmdg004,xmdh001) FROM xmdg_t,xmdh_t ",
                                                        "   WHERE xmdgent=xmdhent AND xmdgsite=xmdhsite AND xmdgdocno=xmdhdocno ",
                                                        "     AND xmdhent = '",g_enterprise,"' AND xmdhsite = '",g_site,"'",
                                                        "     AND xmdhdocno = '",p_docno,"' ) AND rownum = 1 ) "   
        
        #PGS(D)-01534-E add
         #161207-00033#37-e-mod
      WHEN '3'  #(無訂單)出貨單
         LET l_xmdk000 = ''
#         SELECT xmdk000 INTO l_xmdk000          #PGS(D)-01534 mark
         SELECT DISTINCT xmdk000 INTO l_xmdk000  #PGS(D)-01534 add
           FROM xmdk_t
          WHERE xmdkent = g_enterprise
            AND xmdksite = g_site
            AND xmdkdocno = p_docno
         CASE l_xmdk000
            WHEN '1' #axmt540
            #PGS(D)-01534-S mark 
#             LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," (SELECT xmdl003 FROM xmdl_t",
#                                                            "    WHERE xmdlent = '",g_enterprise,"' AND xmdlsite = '",g_site,"'",
#                                                            "      AND xmdldocno = '",p_docno,"' )) "
            #PGS(D)-01534-E mark
            #PGS(D)-01534-S add
               LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," (SELECT xmdl003 FROM xmdl_t",
                                                              "    WHERE xmdlent = '",g_enterprise,"' AND xmdlsite = '",g_site,"'",
                                                              "      AND xmdldocno = '",p_docno,"' ) AND rownum = 1 ) "              
               
            
            #PGS(D)-01534-E add
            WHEN '2' #axmt541
            
            #PGS(D)-01534-S mark
#               LET l_sql = l_sql1 CLIPPED," (SELECT xmdk047 FROM xmdk_t ",
#                                          "   WHERE xmdkent = '",g_enterprise,"' AND xmdksite = '",g_site,"'",
#                                          "     AND xmdkdocno = '",p_docno,"' ) "
            #PGS(D)-01534-E mark
            #PGS(D)-01534-S add
               LET l_sql = l_sql1 CLIPPED," (SELECT DISTINCT xmdk047 FROM xmdk_t ",
                                          "   WHERE xmdkent = '",g_enterprise,"' AND xmdksite = '",g_site,"'",
                                          "     AND xmdkdocno = '",p_docno,"' AND rownum = 1 ) "              
               

            #PGS(D)-01534-E add
         END CASE
      WHEN '4' #出貨簽收單.出貨簽退單.銷退單
         #161207-00033#37-s-mod
         #LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," (SELECT xmdl003 FROM xmdl_t,xmdk_t",
         #                                                     "    WHERE xmdkent = xmdlent AND xmdksite = xmdlsite AND xmdkdocno = xmdldocno ",
         #                                                     "      AND xmdk000 IN ('4','5','6') ",
         #                                                     "      AND xmdlent = '",g_enterprise,"' AND xmdlsite = '",g_site,"'",
         #                                                     "      AND xmdldocno = '",p_docno,"' )) "
         LET l_sql = "SELECT pmak003 FROM pmak_t ",
                     " WHERE pmakent = '",g_enterprise,"'",
                     "   AND (pmak001 = (SELECT xmda028 FROM xmda_t WHERE xmdaent = '",g_enterprise,"' ",
                                        "   AND xmdasite = '",g_site,"' AND xmdadocno IN (SELECT xmdl003 FROM xmdl_t,xmdk_t",
                                                                                       "    WHERE xmdkent = xmdlent AND xmdksite = xmdlsite AND xmdkdocno = xmdldocno ",
                                                                                       #"      AND xmdk000 IN ('4','5','6') ",        #240318-00031#1 mark
                                                                                       "      AND xmdk000 IN ('4','5','6','8') ",     #240318-00031#1 add
                                                                                       "      AND xmdlent = '",g_enterprise,"' AND xmdlsite = '",g_site,"'",
                                                                                       "      AND xmdldocno = '",p_docno,"' ))",
                     "    OR pmak001 = (SELECT xmdk047 FROM xmdk_t WHERE xmdkent = '",g_enterprise,"' ",
                                        "   AND xmdksite = '",g_site,"' AND xmdkdocno IN (SELECT xmdl001 FROM xmdl_t,xmdk_t",
                                                                                       "    WHERE xmdkent = xmdlent AND xmdksite = xmdlsite AND xmdkdocno = xmdldocno ",
                                                                                       #"      AND xmdk000 IN ('4','5','6') ",        #240318-00031#1 mark
                                                                                       "      AND xmdk000 IN ('4','5','6','8') ",     #240318-00031#1 add
                                                                                       "      AND xmdlent = '",g_enterprise,"' AND xmdlsite = '",g_site,"'",
                                                                                       #"      AND xmdldocno = '",p_docno,"' )) )"         #220125-00006#1 mark
                     #220125-00006#1 add---start---
                     " AND xmdldocno = '",p_docno,"')) ",
                     " OR pmak001 = (SELECT xmdk047 FROM xmdk_t WHERE xmdkent = ",g_enterprise,
                     " AND xmdksite = '",g_site,"' AND xmdk000 = '6' AND xmdkdocno = '",p_docno,"') )"
                     #220125-00006#1 add---end---
                                                              
         #PGS(D)-01534-S add        
         #PGS(D)-01534-E add  
           
         #161207-00033#37-e-mod
      WHEN '6' #客訴單
         LET l_sql = l_sql1 CLIPPED," (",l_sql2 CLIPPED," (SELECT xmfo008 FROM xmfo_t WHERE xmfoent='",g_enterprise,"' ",
                                                        "   AND xmfosite='",g_site,"' AND xmfodocno='",p_docno,"'))"
      OTHERWISE
         RETURN r_pmak003   
   END CASE
   
   PREPARE s_desc_get_pmak003_pre FROM l_sql
   EXECUTE s_desc_get_pmak003_pre INTO r_pmak003
   
   RETURN r_pmak003
END FUNCTION

################################################################################
# Descriptions...: 取額外品名規格類型的說明
# Memo...........: #161031-00024#10
# Usage..........: CALL s_desc_get_imab004_desc(p_imab001,p_imab002)
#                  RETURNING r_imab004_desc
# Input parameter: p_imab001      料件編號
#                : p_imab002      額外品名規格類型
# Return code....: r_desc
# Date & Author..: 2017/01/25 By Ken
# Modify.........:
################################################################################
PUBLIC FUNCTION s_desc_get_imab004_desc(p_imab001,p_imab002)
DEFINE p_imab001          LIKE imab_t.imab001
DEFINE p_imab002          LIKE imab_t.imab002
DEFINE l_sql              STRING
DEFINE l_imab005          LIKE imab_t.imab005
DEFINE l_e                LIKE type_t.num10
DEFINE r_desc             STRING

   WHENEVER ERROR CONTINUE
   
   LET r_desc = ''
   LET l_imab005 = ''
   
   LET l_sql = " SELECT imab005 ",
               "   FROM imab_t ",
               "  WHERE imabent = ",g_enterprise,
               "    AND imab001 = '",p_imab001,"' ",
               "    AND imab002 = '",p_imab002,"' ",
               "    AND imabstus = 'Y' ",
               "    AND (imab005 IS NOT NULL OR imab005<>'') ",
               "  ORDER BY imab003 "
   PREPARE s_desc_get_imabl004_pre FROM l_sql
   DECLARE s_desc_get_imabl004_cur CURSOR FOR s_desc_get_imabl004_pre
   FOREACH s_desc_get_imabl004_cur INTO l_imab005
      IF NOT cl_null(l_imab005) THEN
         LET r_desc = r_desc , l_imab005 , '\n'
      END IF
   END FOREACH

   RETURN r_desc

END FUNCTION

 
{</section>}
 
