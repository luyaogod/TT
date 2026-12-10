#該程式未解開Section, 採用最新樣板產出!
#該程式非freestyle程式!
{<section id="cl_ref.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0001(), PR版次:0001(2013-10-02 16:05:53)
#+ Customerized Version.: SD版次:(), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000636
#+ Filename...: cl_ref
#+ Description: 
#+ Creator....: 02669(2013-10-02 00:00:00)
#+ Modifier...: 00000 -SD/PR- 02669
 
{</section>}
 
{<section id="cl_ref.global" type="s" >}
#應用 p00 樣板自動產生(Version:6)
#add-point:填寫註解說明 name="main.memo"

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
 
{<section id="cl_ref.free_style_variable" type="s" >}
#add-point:free_style模組變數(Module Variable) name="free_style.variable"

#end add-point
 
{</section>}
 
{<section id="cl_ref.global_variable" type="s" >}
#add-point:自定義模組變數(Module Variable) name="global.variable"

#end add-point
 
{</section>}
 
{<section id="cl_ref.other_dialog" type="s" >}

 
{</section>}
 
{<section id="cl_ref.other_function" readonly="Y" type="s" >}
############################################################
#+ @code
#+ 函式目的  帶值：根據其SQL(l_dzcd003)帶出參照的欄位值並存至g_chkgaram.return1 ~ g_chkgaram.return9
#+          ,若資料筆數不唯一則顯示錯誤訊息(l_dzcd004),然後帶回預設值存至g_chkgaram.return1 ~ g_chkgaram.return9
#+ 演算方法     
#+ 假設         
#+ 影響         
#+ @param    p_chk_id   CHAR(20)    校驗帶值識別碼
#+
############################################################
PUBLIC FUNCTION cl_ref_val(p_chk_id)
   DEFINE p_chk_id      LIKE dzcd_t.dzcd001 

   CALL cl_chk_validate_ref_val(p_chk_id)
END FUNCTION

 
{</section>}
 
