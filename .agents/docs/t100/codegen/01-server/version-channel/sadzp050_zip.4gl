# Modify         : 2015/12/22 by elena  : 1.修改檔案下載儲存路徑
#                : 2015/12/28 by elena  : 1.下載基礎資料，暫存檔名稱加入前置詞"basedata_"
#                : 2015/12/31 by elena  : 1.下載增加p_modulefolder參數，Y:下載至模組資料夾
#                : 2016/01/08 by elena  : 1.下載資料至各模組前先新增資料夾
#                                         2.修改下載基礎資料SQL，改由GZZO_T取模組資訊
#                : 2016/01/25 by ernest : 1.從 Tempdir抓tap,tsd,csd等檔案
# 161116-00032   : 2016/11/16 by ernest : 1.4ad複製失敗不出現錯誤
# 170111-00006   : 20170111   by ernest : 1.下載時同時賦予壓縮包 everyone 的權限
# 170208-00008   : 20170123   by ernest : 1.差異比對下載
#                                         2.adz-00952-找不到此程式 %1 的差異紀錄, 是否仍要繼續執行差異比對下載 ?
# 170124-00011   : 20170124   by madey  : 1.增加function sadzp050_zip_delete_4rp_files
# 170307-00058   : 20170307   by ernest : 1.差異比對追單工具_支持行業追單
# 170504-00039   : 20170504   by ernest : 1.找不到 .4gl.src 時, 從原始 4gl 上複製
# 170626-00037   : 20170626   by ernest : 1.下載 tsd/tap時, 擷取該兩檔案的前兩行內容成為 tsd2,tap2
#                                         2. tap2 檔結尾加上 </add_points>
#                                         3. tsd2 檔結尾加上 </spec>
#                                         4.類似差異比對下載4gl.src的做法, 將標準目錄下dzx/tap/xxx.tap複製成xxx.tap.src, 並且一起打包
#                                         5.patch時會紀錄新增的元件名稱與4fd類型,下載打包的時候, 去取得dzaw_t的資料, 沒有資料也是要產生4fd.merge這個xml檔.
# 170725-00043   : 20170725   by ernest : 1.行業平台下載S/B類行業程式，tzx檔內的xxx.4gl.src及xxx.tap.src要抓對應的標準程式(參考dzas_t) 
#                                         2.行業平台下載S/B類行業程式，std_prog仍是=prog，與M類強制引用(參考gzzb_t)不同，也不需要產生tmc檔 
#                                         3.dzx檔的xxx.tap.src改成呼叫adzp110重產後抓新的
# 170904-00004   : 20170918   by 02632  : 下載壓縮檔增加top_global.xml
# 171109-00012   : 20171109   by 02785  : 基礎資料停用subinfo.xml,std_label.xml
# 180418-00019   : 20180418   by 02160  : 1.修改 adzp050 及 adzp550 , 規則如下 :
#                                           [差異比對下載]產生tap.src的規則 : 在標準dzx/tap目錄下
#                                           a.若不存在標準tap.src, 則判斷是否存在標準tap : 若存在, 則將標準tap複製成tap.src, 若不存在, 則重新產生標準tap於$TEMPDIR目錄下, 更名成tap.src後, 移動到標準dzx/tap目錄下.
#                                           b.若存在標準tap.src就直接取得.
# 180427-00055   : 20180504   by 02160  : 1.支援產中也可以下載差異比對
# 180524-00003   : 20180524   by 02160  : 1.產生 tap.src 前先重產標準 tap
# 180613-00031   : 20180613   by 02160  : 1.下載的規格及程式檔備份份數增加 --> 參考 azzs010 的備份個數
# 180801-00013#2 : 20180801   by 02160  : 1.新增"產中4gl差異筆對"
# 180803-00013   : 20180803   by 02160  : 1.提供匯出清單功能功能.
#                                         2.free style剔除B類.
# 180913-00035   : 20180913   by 02160  : 1.呼叫 adzp400 時多傳入服務雲的登入帳密
# 180913-00050   : 20180913   by 02785  : 1.下載基礎資料增加languages.xml
# 180920-00010   : 20180920   by 02160  : 1.修正抓取標準模組時失誤的問題
# 190116-00076   : 20190116   by 02160  : 1.adzp050呼叫服務雲新增progType參數(adzp050、adzp400)
# 190529-00028   : 20190530   by 02160  : 1.當設計器簽出程式及規格時，r.r adzp178 判斷是否為報表工具
# 190618-00014   : 20190618   by 02160  : 1.下載畫面簽出規格時，查詢dzzc_t確認是否簽出規格是否存在簡易畫面，存在則提示"(adz-01593)程式存在簡易畫面設定，如有異動請同步調整簡易畫面規格"
#                                         2.mta加入about.xml，可記錄設計器所需相關資訊
# 190703-00005   : 20190703   by 02160  : 1.18 $GSTDIR = /u1/genero/t10gst
#                                           31 $GSTDIR = /u1/genero3/gst
#                                           $GSTDIR兩版的差別是在於有沒有gst資料夾，目前的想法是取得GSTDIR後檢查裡面是否包含gst目錄，包含的話就直接取conf裏面的檔案，不包含的話就在加gst/conf取檔
# 200215-00009   : 20200219   by 10553  : MSSQL Server相容性調整
# xxxxxx-yyyyy   : 20210421   by 02160  : 加入C/S檔案 md5sum 的判斷 
# xxxxxx-yyyyy   : 20210517   by 02160  : 檢核欲壓縮的檔案是否可寫入, 若不可寫入, 就有可能在上傳時就已經失敗
# 230109-00005#1 : 20230110   by 02160  : 新增支援 XR 報表
# 250110-00001#1 : 20250110   by 02160  : 1.a340.針對較新版的 Genero 環境(5.0), 在下載設計器相關基礎資料時, 判斷在 $MTA 下若有 spec 目錄, 則抓取中的mod-fd.spec 和 core-br.spec 做打包

&include "../4gl/sadzp000_mcr.inc" 

IMPORT OS
IMPORT UTIL
IMPORT xml
IMPORT security

SCHEMA ds

&include "../4gl/sadzp000_cnst.inc" 
&include "../4gl/sadzp200_cnst.inc" 
&include "../4gl/sadzp050_cnst.inc" 

CONSTANT cs_4gl_src_ext  STRING = ".4gl.src" #170504-00039
CONSTANT cs_orig_4gl_ext STRING = ".4gl" #170504-00039

CONSTANT cs_tap_src_ext  STRING = ".tap.src" #170626-00037
CONSTANT cs_orig_tap_ext STRING = ".tap" #170626-00037

CONSTANT cs_4fd_merge_ext  STRING = ".4fd.merge" #170626-00037

#180801-00013#2 begin
CONSTANT 
  cs_adzp400_message_tag STRING = "[adzp400_MESSAGE]",
  cs_adzp400_error_tag   STRING = "[adzp400_ERROR]",
  cs_adzp400_success_tag STRING = "[adzp400_SUCCESS]"

PRIVATE TYPE T_ADZP400_RESULT RECORD
               ar_result  BOOLEAN,
               ar_message STRING,
               ar_error   STRING,
               ar_success STRING
             END RECORD  
#180801-00013#2 end

#180803-00013 begin
PUBLIC TYPE T_FILE_DIALOG RECORD
              PATH       VARCHAR(1024),
              TYPE_DESC  VARCHAR(1024),
              TYPE_LIST  VARCHAR(50),
              CAPTION    VARCHAR(1024)
            END RECORD    

PUBLIC TYPE T_PUT_GET_FILE_PARA RECORD
              SERVER_FILE_PATH  VARCHAR(1024),
              SERVER_FILE_NAME  VARCHAR(1024),
              CLIENT_FILE_PATH  VARCHAR(1024),
              CLIENT_FILE_NAME  VARCHAR(1024)
            END RECORD
            
PRIVATE TYPE T_EXPORT_CSV_LIST RECORD
               ecl_industry_type  VARCHAR(10),   
               ecl_module_name    VARCHAR(50),
               ecl_spec_type      VARCHAR(02),  
               ecl_prog_name      VARCHAR(1024),
               ecl_prog_desc      VARCHAR(4000),
               ecl_version        INTEGER,
               ecl_sd_ver         INTEGER,
               ecl_pg_ver         INTEGER,
               ecl_check_out      VARCHAR(2)
             END RECORD
            
#180803-00013 end
            
&include "../4gl/sadzp000_type.inc" 
&include "../4gl/sadzp200_type.inc" 
&include "../4gl/sadzp050_type.inc" 

GLOBALS "../../cfg/top_global.inc"

#170208-00008 begin  
GLOBALS
  DEFINE gb_diff_download      BOOLEAN 
  DEFINE gb_pc_diff_download   BOOLEAN #180801-00013#2
  DEFINE gs_cloud_login_name   STRING #180913-00035
  DEFINE gs_cloud_login_passwd STRING #180913-00035
  DEFINE gs_download_type      STRING #190116-00076
  DEFINE gs_xp_lang            STRING #230109-00005#1 
END GLOBALS
#170208-00008 end  

FUNCTION sadzp050_zip_compress_to_program_zip(p_file_name,p_module_name,p_identity,p_module_path,p_lang,p_zip_ext_name,p_erpalm,p_readonly,p_must_exist)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_identity     STRING,
  p_module_path  STRING,
  p_lang         STRING,
  p_zip_ext_name STRING, 
  p_erpalm       STRING,
  p_readonly     BOOLEAN,
  p_must_exist   BOOLEAN 
DEFINE
  ls_file_name    STRING,
  ls_module_name  STRING, 
  ls_identity     STRING,
  ls_module_path  STRING,
  ls_lang         STRING, 
  ls_zip_ext_name STRING,
  ls_erpalm       STRING,
  lb_readonly     BOOLEAN, 
  lb_must_exist   BOOLEAN, 
  ls_zip_name    STRING,
  ls_zip_path    STRING,
  ls_zip_string  STRING,
  ls_random_path STRING,
  ls_module_env  STRING,
  ls_dir_pid     STRING,
  ls_src_path    STRING,
  ls_dst_path    STRING,
  li_chdir       INTEGER,
  li_mkdir       INTEGER,
  ls_return      STRING,
  ls_com_path    STRING,
  ls_run_command STRING,
  ls_separator   STRING,
  ls_identity_name STRING,
  lb_result      BOOLEAN 
DEFINE
  lb_return  BOOLEAN
  

  LET ls_file_name    = p_file_name
  LET ls_module_name  = p_module_name.toLowerCase()
  LET ls_identity     = p_identity
  LET ls_module_path  = p_module_path
  LET ls_lang         = p_lang
  LET ls_zip_ext_name = p_zip_ext_name
  LET ls_erpalm       = p_erpalm
  LET lb_readonly     = p_readonly
  LET lb_must_exist   = p_must_exist

  LET ls_separator  = os.Path.separator()
  
  LET ls_module_env = p_module_name.toUpperCase()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_com_path = FGL_GETENV("COM")

  #加入檔名加上 Identity Code
  IF (NVL(ls_identity.trim(),cs_null_default) <> cs_null_default) AND NOT sadzp050_zip_check_ext_is_standard(ls_zip_ext_name) THEN  
    LET ls_identity_name = ls_file_name,cs_open_paren,ls_identity,cs_close_paren
  ELSE
    LET ls_identity_name = ls_file_name
  END IF   
  
  LET ls_zip_name = ls_identity_name,".",ls_zip_ext_name
  
  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_dir_pid = ls_zip_path,ls_separator,ls_file_name,"_",ls_random_path

  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir

  CALL sadzp050_zip_get_dev_list("'ADZP050_DEV_PROG_LIST'",ls_file_name,ls_module_env,ls_dir_pid,ls_lang,ls_erpalm,lb_readonly,lb_must_exist) RETURNING lb_result
  IF NOT lb_result THEN GOTO _return END IF 
  
  LET ls_run_command = "cp ",ls_com_path,ls_separator,"mta",ls_separator,"ver ",ls_dir_pid 
  RUN ls_run_command

  LET ls_src_path  = FGL_GETENV(ls_module_env)
  LET ls_dst_path  = ls_dir_pid

  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  LET ls_zip_string = "zip '",ls_zip_name,"' *"
  RUN ls_zip_string  

  LABEL _return:
  
  LET ls_return = ls_dir_pid,ls_separator
  LET lb_return = lb_result 

  RETURN lb_result,ls_return,ls_identity_name
  
END FUNCTION

FUNCTION sadzp050_zip_compress_to_code_zip(p_file_name,p_module_name,p_identity,p_module_path,p_lang,p_zip_ext_name,p_erpalm,p_readonly,p_must_exist)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_identity     STRING, 
  p_module_path  STRING,
  p_lang         STRING,
  p_zip_ext_name STRING, 
  p_erpalm       STRING,
  p_readonly     BOOLEAN,
  p_must_exist   BOOLEAN   
DEFINE
  ls_file_name     STRING,
  ls_module_name   STRING, 
  ls_identity      STRING, 
  ls_module_path   STRING, 
  ls_lang          STRING,
  ls_zip_ext_name  STRING,  
  ls_erpalm        STRING,
  lb_readonly      BOOLEAN, 
  lb_must_exist    BOOLEAN,   
  ls_zip_name      STRING,
  ls_zip_path      STRING,
  ls_zip_string    STRING,
  ls_random_path   STRING,
  ls_module_env    STRING,
  ls_dir_pid       STRING,
  li_chdir         INTEGER,
  li_mkdir         INTEGER,
  ls_return        STRING,
  ls_com_path      STRING,
  ls_run_command   STRING,
  ls_separator     STRING, 
  ls_identity_name STRING,
  ls_temp_tap_path STRING, #170725-00043
  ls_apt_path      STRING, #170208-00008
  ls_src_path      STRING, #170208-00008
  ls_orig_src_path STRING, #170626-00037
  ls_orig_tap_src_path  STRING, #180418-00019
  ls_dst_path      STRING, #170208-00008
  ls_src_4gl       STRING, #170208-00008
  ls_src_prog_name STRING, #170208-00008
  ls_user_name     STRING, #170208-00008
  ls_dgenv         STRING, #170208-00008
  ls_topind        STRING, #170208-00008
  ls_web_4gl_path  STRING, #180801-00013#2
  ls_std_mod_name  STRING, #180801-00013#2
  lb_result        BOOLEAN 
DEFINE
  lb_return  BOOLEAN
  
  LET ls_file_name    = p_file_name
  LET ls_module_env   = p_module_name.toUpperCase()
  LET ls_module_name  = p_module_name.toLowerCase()
  LET ls_identity     = p_identity
  LET ls_module_path  = p_module_path
  LET ls_lang         = p_lang
  LET ls_zip_ext_name = p_zip_ext_name
  LET ls_erpalm       = p_erpalm
  LET lb_readonly     = p_readonly
  LET lb_must_exist   = p_must_exist

  LET ls_std_mod_name = sadzp050_zip_get_standard_module_name(ls_module_name) #180801-00013#2
  
  LET ls_separator = os.Path.separator()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_com_path = FGL_GETENV("COM")
  
  LET ls_user_name = g_account #170208-00008
  LET ls_dgenv     = FGL_GETENV("DGENV") #170208-00008
  LET ls_topind    = FGL_GETENV("TOPIND") #170208-00008

  #加入檔名加上 Identity Code
  IF (NVL(ls_identity.trim(),cs_null_default) <> cs_null_default) AND NOT sadzp050_zip_check_ext_is_standard(ls_zip_ext_name) THEN  
    LET ls_identity_name = ls_file_name,cs_open_paren,ls_identity,cs_close_paren
  ELSE
    LET ls_identity_name = ls_file_name
  END IF   
  
  LET ls_zip_name = ls_identity_name,".",ls_zip_ext_name

  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_dir_pid = ls_zip_path,ls_separator,ls_file_name,"_",ls_random_path
  DISPLAY "Component Generate Path : ",ls_dir_pid

  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir

  CALL sadzp050_zip_get_dev_list("'ADZP050_DEV_CODE_LIST'",ls_file_name,ls_module_env,ls_dir_pid,ls_lang,ls_erpalm,lb_readonly,lb_must_exist) RETURNING lb_result
  IF NOT lb_result THEN GOTO _return END IF 

  #170208-00008 begin
  IF gb_diff_download THEN
    LET ls_apt_path = ""

    #IF sadzp050_zip_get_program_ind_type(ls_file_name) <> cs_industry_type_standard THEN #170307-00058
    DISPLAY cs_information_tag,"TOPIND : ",ls_topind,"DGENV : ",ls_dgenv, " USER : ",ls_user_name   
    IF ls_dgenv = "c" OR ls_user_name = cs_topstd_user_name THEN
      DISPLAY cs_information_tag,"Get Customerize path ... "   
      CALL sadzp050_apt_get_path("cus_path", ls_file_name, cl_chk_spec_type(ls_file_name)) RETURNING ls_apt_path 
      DISPLAY cs_information_tag,"Customerize path : ",ls_apt_path
    ELSE
      IF ls_topind <> "sd" THEN 
        DISPLAY cs_information_tag,"Get Industry path ... "   
        CALL sadzp050_apt_get_path("ind_path", ls_file_name, cl_chk_spec_type(ls_file_name)) RETURNING ls_apt_path 
        DISPLAY cs_information_tag,"Industry path : ",ls_apt_path   
      ELSE
        DISPLAY cs_information_tag,"Get Customerize path ... "   
        CALL sadzp050_apt_get_path("cus_path", ls_file_name, cl_chk_spec_type(ls_file_name)) RETURNING ls_apt_path 
        DISPLAY cs_information_tag,"Customerize path : ",ls_apt_path
      END IF
    END IF
    
    IF ls_apt_path IS NOT NULL THEN
      #複製.apt檔
      LET ls_src_path = ls_apt_path
      LET ls_dst_path = ls_dir_pid,ls_separator,os.Path.basename(ls_apt_path)
      CALL sadzp050_zip_check_file_if_writable(ls_src_path) RETURNING lb_result #20210517
      CALL os.Path.copy(ls_src_path,ls_dst_path) RETURNING lb_result
      DISPLAY cs_message_tag,"Copy apt file from ",ls_src_path," to ",ls_dst_path," : ",IIF(lb_result,"OK","Fail")

      #複製.src檔, 不存在時直接抓 4gl 檔改名稱
      #170307-00058 begin
      #在行業開發環境下, 抓取標準程式的 src 檔
      IF (ls_topind <> "sd") AND (ls_dgenv <> "c") THEN
        CALL sadzp050_zip_get_standard_prog_name(ls_file_name) RETURNING ls_file_name
      END IF
      #170307-00058 end

      #複製標準 4gl 成為 4gl.src
      LET ls_src_path = FGL_GETENV(ls_std_mod_name.toUpperCase()),ls_separator,"4gl",ls_separator,ls_file_name,cs_4gl_src_ext
      #180801-00013#2 begin
      IF gb_pc_diff_download THEN
        #從產中服務雲取得4gl
        CALL sadzp050_zip_get_4gl_from_product_center(gs_download_type,ls_std_mod_name.toUpperCase(),ls_file_name,gs_cloud_login_name,gs_cloud_login_passwd) RETURNING lb_result,ls_web_4gl_path #180801-00013#2 #180913-00035 #190116-00076
        IF lb_result THEN
          CALL sadzp050_zip_check_file_if_writable(ls_web_4gl_path) RETURNING lb_result #20210517
          CALL os.Path.copy(ls_web_4gl_path,ls_src_path) RETURNING lb_result
        DISPLAY cs_message_tag,"Copy production center 4gl file from ",ls_web_4gl_path," to ",ls_src_path," : ",IIF(lb_result,"OK","Fail")
        ELSE
          DISPLAY cs_error_tag,"Can not get the 4gl file from production center !"   
          GOTO _return 
        END IF  
      END IF  
      #180801-00013#2 end
      IF NOT os.Path.exists(ls_src_path) THEN
        DISPLAY cs_error_tag,"The source file '",ls_file_name,cs_4gl_src_ext,"' not exists, can not download 4gl diff file."
        GOTO _return 
      ELSE
        LET ls_dst_path = ls_dir_pid,ls_separator,ls_file_name,cs_4gl_src_ext
        CALL sadzp050_zip_check_file_if_writable(ls_src_path) RETURNING lb_result #20210517
        CALL os.Path.copy(ls_src_path,ls_dst_path) RETURNING lb_result
        DISPLAY cs_message_tag,"Copy 4gl src file from ",ls_src_path," to ",ls_dst_path," : ",IIF(lb_result,"OK","Fail")
      END IF 

      IF ((ls_topind <> cs_industry_type_standard) OR (ls_dgenv = cs_dgenv_customize) OR (ls_user_name = cs_topstd_user_name)) THEN #180427-00055 add
        #170626-00037 begin
        LET ls_orig_src_path     = FGL_GETENV(ls_std_mod_name.toUpperCase()),ls_separator,"dzx",ls_separator,"tap",ls_separator,ls_file_name,cs_orig_tap_ext #180801-00013#2
        LET ls_temp_tap_path     = FGL_GETENV("TEMPDIR"),ls_separator,ls_file_name,cs_orig_tap_ext #170725-00043
        LET ls_orig_tap_src_path = FGL_GETENV(ls_std_mod_name.toUpperCase()),ls_separator,"dzx",ls_separator,"tap",ls_separator,ls_file_name,cs_tap_src_ext #180418-00019 #180801-00013#2
        LET ls_dst_path          = ls_dir_pid,ls_separator,ls_file_name,cs_tap_src_ext #180418-00019
  
        #180418-00019 begin
        #如果 .tap.src 已經存在 ...
        IF os.Path.exists(ls_orig_tap_src_path) THEN
          #將 .tap.src 複製到暫存目錄中待包裝壓縮
          CALL sadzp050_zip_check_file_if_writable(ls_orig_tap_src_path) RETURNING lb_result #20210517
          CALL os.Path.copy(ls_orig_tap_src_path,ls_dst_path) RETURNING lb_result
          DISPLAY cs_message_tag,"Copy ",cs_tap_src_ext," file from ",ls_orig_tap_src_path," to ",ls_dst_path," : ",IIF(lb_result,"OK","Fail")
        ELSE        
          #如果標準 .tap 不存在就產生 -- 180524-00003 改為直接產生
          --IF NOT os.Path.exists(ls_orig_src_path) THEN -- 180524-00003 marked
            CALL sadzp050_zip_gen_std_program_tap_file(ls_file_name) RETURNING lb_result
            DISPLAY cs_message_tag,"Generate standard program ",cs_orig_tap_ext," file : ",IIF(lb_result,"OK","Fail")
            IF NOT os.Path.exists(ls_temp_tap_path) THEN
              DISPLAY cs_error_tag,"The source file '",ls_file_name,cs_orig_tap_ext,"' not exists, can not download tap diff file."
              GOTO _return
            ELSE  
              #將暫存目錄中的 .tap 複製到標準中的 .tap
              CALL sadzp050_zip_check_file_if_writable(ls_temp_tap_path) RETURNING lb_result #20210517
              CALL os.Path.copy(ls_temp_tap_path,ls_orig_src_path) RETURNING lb_result
              DISPLAY cs_message_tag,"Copy ",cs_orig_tap_ext," file from ",ls_temp_tap_path," to ",ls_orig_src_path," : ",IIF(lb_result,"OK","Fail")
              #將暫存目錄中的 .tap 複製成暫存目錄中的 .tap.src 待包裝壓縮
              CALL sadzp050_zip_check_file_if_writable(ls_temp_tap_path) RETURNING lb_result #20210517
              CALL os.Path.copy(ls_temp_tap_path,ls_dst_path) RETURNING lb_result
              DISPLAY cs_message_tag,"Copy ",cs_tap_src_ext," file from ",ls_temp_tap_path," to ",ls_dst_path," : ",IIF(lb_result,"OK","Fail")
            END IF  
          --END IF -- 180524-00003 marked
          #將標準中 .tap 複製成 .tap.src
          CALL sadzp050_zip_check_file_if_writable(ls_orig_src_path) RETURNING lb_result #20210517
          CALL os.Path.copy(ls_orig_src_path,ls_orig_tap_src_path) RETURNING lb_result
          DISPLAY cs_message_tag,"Copy ",cs_orig_tap_ext," file from ",ls_orig_src_path," to ",ls_orig_tap_src_path," : ",IIF(lb_result,"OK","Fail")
          IF NOT os.Path.exists(ls_dst_path) THEN 
            #將標準中 .tap 複製成暫存目錄中的 .tap.src 待包裝壓縮
            CALL sadzp050_zip_check_file_if_writable(ls_orig_src_path) RETURNING lb_result #20210517
            CALL os.Path.copy(ls_orig_src_path,ls_dst_path) RETURNING lb_result
            DISPLAY cs_message_tag,"Copy ",cs_tap_src_ext," file from ",ls_orig_src_path," to ",ls_dst_path," : ",IIF(lb_result,"OK","Fail")
          END IF
        END IF
        #180418-00019 end
  
        #180418-00019 mark begin 
        {
        IF NOT os.Path.exists(ls_temp_tap_path) AND NOT os.Path.exists(ls_orig_src_path) THEN
          DISPLAY cs_error_tag,"The source file '",ls_file_name,cs_orig_tap_ext,"' not exists, can not download tap diff file."
          GOTO _return 
        ELSE
          LET ls_dst_path = ls_dir_pid,ls_separator,ls_file_name,cs_tap_src_ext
          #170725-00043 begin
          IF os.Path.exists(ls_temp_tap_path) THEN 
            CALL sadzp050_zip_check_file_if_writable(ls_temp_tap_path) RETURNING lb_result #20210517
            CALL os.Path.copy(ls_temp_tap_path,ls_dst_path) RETURNING lb_result
            DISPLAY cs_message_tag,"Copy tap src file from ",ls_temp_tap_path," to ",ls_dst_path," : ",IIF(lb_result,"OK","Fail")
          ELSE 
          #170725-00043 end
            CALL sadzp050_zip_check_file_if_writable(ls_orig_src_path) RETURNING lb_result #20210517
            CALL os.Path.copy(ls_orig_src_path,ls_dst_path) RETURNING lb_result
            DISPLAY cs_message_tag,"Copy tap src file from ",ls_orig_src_path," to ",ls_dst_path," : ",IIF(lb_result,"OK","Fail")
          END IF #170725-00043
          
        END IF
        } 
        #180418-00019 mark end 
        #170626-00037 end
        
      END IF  #180427-00055 add
      
    END IF
  END IF
  #170208-00008 end
  
  LET ls_run_command = "cp ",ls_com_path,ls_separator,"mta",ls_separator,"ver ",ls_dir_pid 
  RUN ls_run_command

  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  LET ls_zip_string = "zip '",ls_zip_name,"' *"
  RUN ls_zip_string  

  LABEL _return:

  LET ls_return = ls_dir_pid,ls_separator
  LET lb_return = lb_result 

  RETURN lb_result,ls_return,ls_identity_name
  
END FUNCTION

FUNCTION sadzp050_zip_compress_to_4rp_xrp_zip(p_file_name,p_module_name,p_type,p_version,p_identity,p_module_path,p_lang,p_dgenv,p_zip_ext_name,p_template_list,p_run_alm)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_type         STRING,
  p_version      STRING,
  p_identity     STRING,
  p_module_path  STRING,
  p_lang         STRING,
  p_dgenv        STRING,
  p_zip_ext_name STRING,
  p_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  p_run_alm       BOOLEAN
DEFINE
  ls_file_name    STRING,
  ls_module_name  STRING, 
  ls_type         STRING,
  ls_version      STRING,
  ls_identity     STRING,
  ls_module_path  STRING, 
  ls_lang         STRING,
  ls_dgenv        STRING,
  ls_zip_ext_name STRING,  
  lb_run_alm      BOOLEAN,
  ls_zip_name     STRING,
  ls_zip_path     STRING,
  ls_zip_string   STRING,
  ls_random_path  STRING,
  ls_module_env   STRING,
  ls_dir_pid      STRING,
  li_chdir        INTEGER,
  li_mkdir        INTEGER,
  ls_return       STRING,
  ls_com_path     STRING,
  ls_run_command  STRING,
  ls_separator    STRING, 
  lb_result       BOOLEAN, 
  li_lang_cnt     INTEGER,
  ls_identity_name STRING,
  ls_lang_temp_path STRING,
  ls_xdd_temp_path  STRING, #230109-00005#1
  lb_success      BOOLEAN,
  lo_lang_arr     DYNAMIC ARRAY OF T_LANGUAGE_TYPE
DEFINE
  lb_return  BOOLEAN
  
  LET ls_file_name    = p_file_name
  LET ls_module_env   = p_module_name.toUpperCase()
  LET ls_module_name  = p_module_name.toLowerCase()
  LET ls_type         = p_type -- G or K
  LET ls_version      = p_version 
  LET ls_identity     = p_identity
  LET ls_module_path  = p_module_path
  LET ls_lang         = p_lang
  LET ls_dgenv        = p_dgenv
  LET ls_zip_ext_name = p_zip_ext_name
  LET lb_run_alm      = p_run_alm

  LET ls_separator = os.Path.separator()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_com_path = FGL_GETENV("COM")
  #LET ls_zip_name = ls_file_name,".",cs_zip_name_tzc

  #加入檔名加上 Identity Code
  IF (NVL(ls_identity.trim(),cs_null_default) <> cs_null_default) AND NOT sadzp050_zip_check_ext_is_standard(ls_zip_ext_name) THEN  
    LET ls_identity_name = ls_file_name,cs_open_paren,ls_identity,cs_close_paren
  ELSE
    LET ls_identity_name = ls_file_name
  END IF   
  
  LET ls_zip_name = ls_identity_name,".",ls_zip_ext_name

  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_dir_pid = ls_zip_path,ls_separator,ls_file_name,"_",ls_random_path
  DISPLAY "Component Generate Path : ",ls_dir_pid

  #建立暫存目錄
  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir
  #display "li_mkdir:" , li_mkdir
  #建立暫存目錄中的語系目錄
  CALL sadzp050_zip_get_lang_type_list() RETURNING lo_lang_arr
  FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
    LET ls_lang_temp_path = ls_dir_pid,ls_separator,lo_lang_arr[li_lang_cnt]
    CALL os.Path.mkdir(ls_lang_temp_path) RETURNING lb_success    
    #230109-00005#1 begin
    IF ls_type = "K" THEN 
      LET ls_xdd_temp_path = ls_lang_temp_path,ls_separator,"xdd" 
      CALL os.Path.mkdir(ls_xdd_temp_path) RETURNING lb_success 
    END IF
    #230109-00005#1 end    
  END FOR 
  
  #230109-00005#1 begin  
  #暫時向下相容 for design_data begin
  {
  IF ls_type = "K" THEN
    LET ls_lang_temp_path = ls_dir_pid,ls_separator,cs_client_xr_design_data
    CALL os.Path.mkdir(ls_lang_temp_path) RETURNING lb_success    
  END IF
  }
  #暫時向下相容 for design_data end
  #230109-00005#1 end

  CALL sadzp050_zip_copy_4rp_xrp_list(ls_file_name,ls_module_env,ls_dir_pid,ls_lang,ls_type,p_template_list,TRUE,ls_version,ls_identity) RETURNING lb_result #230109-00005#1
  IF NOT lb_result THEN GOTO _return END IF
  
  #產生驗證檔
  CALL adzp050_zip_generate_verify_file(ls_file_name,ls_module_env,ls_type,ls_version,ls_identity,ls_dgenv,ls_dir_pid,p_template_list,lb_run_alm)
  
  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  LET ls_zip_string = "zip -r '",ls_zip_name,"' *"
  RUN ls_zip_string  

  LABEL _return:

  LET ls_return = ls_dir_pid,ls_separator
  LET lb_return = lb_result 

  RETURN lb_result,ls_return,ls_identity_name
  
END FUNCTION

FUNCTION adzp050_zip_generate_verify_file(p_file_name,p_module,p_type,p_version,p_identity,p_dgenv,p_temp_path,p_template_list,p_run_alm)
DEFINE 
  p_file_name     STRING,
  p_module        STRING,
  p_type          STRING,
  p_version       STRING,
  p_identity      STRING,
  p_dgenv         STRING,
  p_temp_path     STRING,
  p_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  p_run_alm       BOOLEAN
DEFINE 
  ls_file_name     STRING,
  ls_module        STRING,
  ls_type          STRING,
  ls_version       STRING,
  ls_identity      STRING,
  ls_dgenv         STRING,
  ls_temp_path     STRING,
  lo_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  lb_run_alm       BOOLEAN,
  ls_erpver        STRING,
  ls_zone          STRING,
  ls_vfy_filename  STRING,
  ls_separator     STRING,
  li_tple_cnt_all  INTEGER,
  li_tple_cnt      INTEGER,
  li_frp_cnt_all   INTEGER,
  li_frp_cnt       INTEGER,
  ls_component_name    STRING,
  lo_xml_tap_document  xml.DomDocument,
  lo_xml_tap_elements  xml.DomNode,
  lo_tap_node_xml      xml.DomNode

  LET ls_file_name     = p_file_name
  LET ls_module        = p_module
  LET ls_type          = p_type
  LET ls_version       = p_version
  LET ls_identity      = p_identity
  LET ls_dgenv         = p_dgenv
  LET ls_temp_path     = p_temp_path
  LET lo_template_list = p_template_list
  LET lb_run_alm       = p_run_alm

  LET ls_separator = os.Path.separator()

  LET ls_vfy_filename = ls_temp_path,ls_separator,ls_file_name,".vfy"
  
  LET ls_erpver = NVL(FGL_GETENV("ERPVER"),"NO DEFINE!!")
  LET ls_zone   = NVL(FGL_GETENV("ZONE"),"NO DEFINE!!")
  LET ls_dgenv  = NVL(NVL(ls_dgenv,FGL_GETENV("DGENV")),"NO DEFINE!!")
  
  #產出 XML 標頭
  LET lo_xml_tap_document = xml.DomDocument.CreateDocument("add_points")
  LET lo_xml_tap_elements = lo_xml_tap_document.getDocumentElement()
  CALL lo_xml_tap_elements.setAttribute("prog",ls_file_name)
  CALL lo_xml_tap_elements.setAttribute("std_prog",ls_file_name)
  CALL lo_xml_tap_elements.setAttribute("erpver",ls_erpver)
  CALL lo_xml_tap_elements.setAttribute("module",ls_module.toUpperCase())
  CALL lo_xml_tap_elements.setAttribute("ver",ls_version)
  CALL lo_xml_tap_elements.setAttribute("env",ls_dgenv)
  CALL lo_xml_tap_elements.setAttribute("zone",ls_zone)
  CALL lo_xml_tap_elements.setAttribute("type",ls_type)
  CALL lo_xml_tap_elements.setAttribute("booking", IIF(lb_run_alm,"Y","N"))
  CALL lo_xml_tap_elements.setAttribute("identity",ls_identity)

  #CALL sadzp050_zip_set_vfy_4rp_list(ls_file_name,p_template_list,lo_xml_tap_document)
  
  #抓取4rp相關檔名進 vfy 檔
  LET li_tple_cnt_all = lo_template_list.getLength()
  FOR li_tple_cnt = 1 TO li_tple_cnt_all
    LET ls_component_name = lo_template_list[li_tple_cnt].tl_COMPONENT
    IF ls_component_name = ls_file_name THEN 
      #Copy 4RP File
      LET li_frp_cnt_all = lo_template_list[li_tple_cnt].FRP_LIST.getLength()
      FOR li_frp_cnt = 1 TO li_frp_cnt_all 
        LET lo_tap_node_xml = lo_xml_tap_elements.appendChildElement(IIF(ls_type=="G","FRP","XRP")) #230109-00005#1
        CALL lo_tap_node_xml.setAttribute("name",lo_template_list[li_tple_cnt].FRP_LIST[li_frp_cnt].fl_NAME)
        CALL lo_tap_node_xml.setAttribute("exist",lo_template_list[li_tple_cnt].FRP_LIST[li_frp_cnt].fl_EXIST)
        CALL lo_tap_node_xml.setAttribute("template",lo_template_list[li_tple_cnt].tl_NAME)
      END FOR
    END IF 
  END FOR 
  
  #開檔將String Buffer寫入實體檔案
  CALL lo_xml_tap_document.setFeature("format-pretty-print", "TRUE")
  CALL lo_xml_tap_document.save(ls_vfy_filename)

END FUNCTION

FUNCTION sadzp050_zip_compress_to_form_zip(p_file_name,p_module_name,p_identity,p_module_path,p_lang,p_zip_ext_name,p_erpalm,p_readonly,p_must_exist)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_identity     STRING,
  p_module_path  STRING,
  p_lang         STRING,
  p_zip_ext_name STRING,
  p_erpalm       STRING,
  p_readonly     BOOLEAN,
  p_must_exist   BOOLEAN
DEFINE
  ls_file_name     STRING,
  ls_module_name   STRING, 
  ls_identity      STRING,
  ls_module_path   STRING,
  ls_lang          STRING, 
  ls_zip_ext_name  STRING, 
  ls_erpalm        STRING,
  lb_readonly      BOOLEAN, 
  lb_must_exist    BOOLEAN,
  ls_zip_name      STRING,
  ls_zip_path      STRING,
  ls_zip_string    STRING,
  ls_random_path   STRING,
  ls_module_env    STRING,
  ls_dir_pid       STRING,
  ls_src_path      STRING,
  ls_dst_path      STRING,
  li_chdir         INTEGER,
  li_mkdir         INTEGER,
  ls_return        STRING,
  ls_run_command   STRING,
  ls_separator     STRING,
  ls_com_path      STRING, 
  ls_identity_name STRING,
  lb_result        BOOLEAN 
DEFINE
  lb_return  BOOLEAN 

  LET ls_file_name    = p_file_name
  LET ls_module_name  = p_module_name.toLowerCase()
  LET ls_identity     = p_identity
  LET ls_module_path  = p_module_path
  LET ls_lang         = p_lang
  LET ls_zip_ext_name = p_zip_ext_name
  LET ls_erpalm       = p_erpalm
  LET lb_readonly     = p_readonly 
  LET lb_must_exist   = p_must_exist

  LET ls_separator = os.Path.separator()
  
  LET ls_module_env  = p_module_name.toUpperCase()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_com_path = FGL_GETENV("COM")
  
  #加入檔名加上 Identity Code
  IF (NVL(ls_identity.trim(),cs_null_default) <> cs_null_default) AND NOT sadzp050_zip_check_ext_is_standard(ls_zip_ext_name) THEN  
    LET ls_identity_name = ls_file_name,cs_open_paren,ls_identity,cs_close_paren
  ELSE
    LET ls_identity_name = ls_file_name
  END IF   
  
  LET ls_zip_name = ls_identity_name,".",ls_zip_ext_name
  
  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_dir_pid = ls_zip_path,ls_separator,ls_file_name,"_",ls_random_path

  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir

  CALL sadzp050_zip_get_dev_list("'ADZP050_DEV_FORM_LIST'",ls_file_name,ls_module_env,ls_dir_pid,ls_lang,ls_erpalm,lb_readonly,lb_must_exist) RETURNING lb_result
  IF NOT lb_result THEN GOTO _return END IF 
  
  LET ls_run_command = "cp ",ls_com_path,ls_separator,"mta",ls_separator,"ver "||ls_dir_pid 
  RUN ls_run_command

  LET ls_src_path  = FGL_GETENV(ls_module_env)
  LET ls_dst_path  = ls_dir_pid

  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  LET ls_zip_string = "zip '",ls_zip_name,"' *"
  RUN ls_zip_string  

  LABEL _return:

  LET ls_return = ls_dir_pid,ls_separator
  LET lb_return = lb_result 

  RETURN lb_result,ls_return,ls_identity_name
  
END FUNCTION

FUNCTION sadzp050_zip_compress_to_csd_zip(p_file_name,p_module_name,p_identity,p_module_path,p_lang,p_zip_ext_name,p_erpalm,p_readonly,p_must_exist)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_identity     STRING, 
  p_module_path  STRING,
  p_lang         STRING,
  p_zip_ext_name STRING, 
  p_erpalm       STRING,
  p_readonly     BOOLEAN,
  p_must_exist   BOOLEAN  
DEFINE
  ls_file_name    STRING,
  ls_module_name  STRING, 
  ls_identity     STRING, 
  ls_module_path  STRING,
  ls_lang         STRING, 
  ls_zip_ext_name STRING, 
  ls_erpalm       STRING,
  lb_readonly     BOOLEAN, 
  lb_must_exist   BOOLEAN,
  ls_zip_name    STRING,
  ls_zip_path    STRING,
  ls_zip_string  STRING,
  ls_random_path STRING,
  ls_module_env  STRING,
  ls_dir_pid     STRING,
  ls_src_path    STRING,
  ls_dst_path    STRING,
  li_chdir       INTEGER,
  li_mkdir       INTEGER,
  ls_return      STRING,
  ls_run_command STRING,
  ls_separator   STRING,
  ls_com_path    STRING, 
  ls_identity_name STRING,
  lb_result      BOOLEAN 
DEFINE
  lb_return  BOOLEAN   

  LET ls_file_name    = p_file_name
  LET ls_module_name  = p_module_name.toLowerCase()
  LET ls_identity     = p_identity
  LET ls_module_path  = p_module_path
  LET ls_lang         = p_lang
  LET ls_zip_ext_name = p_zip_ext_name
  LET ls_erpalm       = p_erpalm
  LET lb_readonly     = p_readonly
  LET lb_must_exist   = p_must_exist
  
  LET ls_separator = os.Path.separator()
  
  LET ls_module_env  = p_module_name.toUpperCase()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_com_path = FGL_GETENV("COM")

  #加入檔名加上 Identity Code
  IF (NVL(ls_identity.trim(),cs_null_default) <> cs_null_default) AND NOT sadzp050_zip_check_ext_is_standard(ls_zip_ext_name) THEN  
    LET ls_identity_name = ls_file_name,cs_open_paren,ls_identity,cs_close_paren
  ELSE
    LET ls_identity_name = ls_file_name
  END IF   
  
  LET ls_zip_name = ls_identity_name,".",ls_zip_ext_name
  
  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_dir_pid = ls_zip_path,ls_separator,ls_file_name,"_",ls_random_path

  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir

  CALL sadzp050_zip_get_dev_list("'ADZP050_DEV_CSD_LIST'",ls_file_name,ls_module_env,ls_dir_pid,ls_lang,ls_erpalm,lb_readonly,lb_must_exist) RETURNING lb_result
  IF NOT lb_result THEN GOTO _return END IF 
  
  LET ls_run_command = "cp ",ls_com_path,ls_separator,"mta",ls_separator,"ver "||ls_dir_pid 
  RUN ls_run_command

  LET ls_src_path  = FGL_GETENV(ls_module_env)
  LET ls_dst_path  = ls_dir_pid

  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  LET ls_zip_string = "zip '",ls_zip_name,"' *"
  RUN ls_zip_string  

  LABEL _return:

  LET ls_return = ls_dir_pid,ls_separator
  LET lb_return = lb_result 

  RETURN lb_result,ls_return,ls_identity_name
  
END FUNCTION

FUNCTION sadzp050_zip_compress_to_rsd_zip(p_file_name,p_module_name,p_identity,p_module_path,p_lang,p_zip_ext_name,p_erpalm,p_readonly,p_must_exist)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_identity     STRING,
  p_module_path  STRING,
  p_lang         STRING,
  p_zip_ext_name STRING, 
  p_erpalm       STRING,
  p_readonly     BOOLEAN, 
  p_must_exist   BOOLEAN
DEFINE
  ls_file_name    STRING,
  ls_module_name  STRING, 
  ls_identity     STRING,
  ls_module_path  STRING,
  ls_lang         STRING, 
  ls_zip_ext_name STRING, 
  ls_erpalm       STRING,
  lb_readonly     BOOLEAN, 
  lb_must_exist   BOOLEAN,
  ls_zip_name    STRING,
  ls_zip_path    STRING,
  ls_zip_string  STRING,
  ls_random_path STRING,
  ls_module_env  STRING,
  ls_dir_pid     STRING,
  ls_src_path    STRING,
  ls_dst_path    STRING,
  li_chdir       INTEGER,
  li_mkdir       INTEGER,
  ls_return      STRING,
  ls_run_command STRING,
  ls_separator   STRING,
  ls_com_path    STRING, 
  ls_identity_name STRING,
  lb_result      BOOLEAN 
DEFINE
  lb_return  BOOLEAN   

  LET ls_file_name    = p_file_name
  LET ls_module_name  = p_module_name.toLowerCase()
  LET ls_identity     = p_identity
  LET ls_module_path  = p_module_path
  LET ls_lang         = p_lang
  LET ls_zip_ext_name = p_zip_ext_name
  LET ls_erpalm       = p_erpalm
  LET lb_readonly     = p_readonly
  LET lb_must_exist   = p_must_exist
  
  LET ls_separator = os.Path.separator()
  
  LET ls_module_env  = p_module_name.toUpperCase()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_com_path = FGL_GETENV("COM")
  
  #加入檔名加上 Identity Code
  IF (NVL(ls_identity.trim(),cs_null_default) <> cs_null_default) AND NOT sadzp050_zip_check_ext_is_standard(ls_zip_ext_name) THEN  
    LET ls_identity_name = ls_file_name,cs_open_paren,ls_identity,cs_close_paren
  ELSE
    LET ls_identity_name = ls_file_name
  END IF   
  
  LET ls_zip_name = ls_identity_name,".",ls_zip_ext_name
  
  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_dir_pid = ls_zip_path,ls_separator,ls_file_name,"_",ls_random_path

  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir

  CALL sadzp050_zip_get_dev_list("'ADZP050_DEV_RSD_LIST'",ls_file_name,ls_module_env,ls_dir_pid,ls_lang,ls_erpalm,lb_readonly,lb_must_exist) RETURNING lb_result
  IF NOT lb_result THEN GOTO _return END IF 
  
  LET ls_run_command = "cp ",ls_com_path,ls_separator,"mta",ls_separator,"ver "||ls_dir_pid 
  RUN ls_run_command

  LET ls_src_path  = FGL_GETENV(ls_module_env)
  LET ls_dst_path  = ls_dir_pid

  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  LET ls_zip_string = "zip '",ls_zip_name,"' *"
  RUN ls_zip_string  

  LABEL _return:

  LET ls_return = ls_dir_pid,ls_separator
  LET lb_return = lb_result 

  RETURN lb_result,ls_return,ls_identity_name
  
END FUNCTION


#壓縮基礎資料為TT.zip
FUNCTION sadzp050_zip_compress_to_designer_zip(p_file_name,p_module_name,p_lang)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_lang         STRING
DEFINE
  ls_zip_name        STRING,
  ls_zip_path        STRING,
  ls_zip_string      STRING,
  ls_file_name       STRING,
  ls_module_env      STRING,
  ls_module_name     STRING, 
  ls_lang           STRING,
  ls_dir_pid         STRING,
  ls_src_path        STRING,
  ls_dst_path        STRING,
  ls_random_path     STRING,
  ls_module_path     STRING,
  ls_mta_path        STRING,
  ls_4tb_Path        STRING,
  ls_return          STRING,
  ls_mudule_zip_list STRING,
  ls_slice_Path      STRING, 
  ls_command         STRING,  
  ls_message         STRING, 
  ls_separator       STRING,
  ls_run_command     STRING,
  li_chdir           INTEGER,
  li_mkdir           INTEGER,
  ls_tmp_path        STRING, #180913-00050
  ls_spec_path       STRING  #250110-00001#1 

  LET ls_file_name   = p_file_name
  LET ls_module_env  = p_module_name.toUpperCase()
  LET ls_module_name = p_module_name.toLowerCase()
  LET ls_lang        = p_lang

  LET ls_random_path = ""
  LET ls_module_path = ""
  LET ls_mta_path    = ""
  LET ls_4tb_Path    = ""

  LET ls_separator = os.Path.separator()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_zip_name = ls_file_name,".zip"
  
  CALL cl_progress_bar(6)
  
  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_random_path = "basedata_",ls_random_path  #20151228 by elena

  LET ls_dir_pid = ls_zip_path,ls_separator,ls_random_path
  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir
  LET ls_run_command = "rm ",ls_dir_pid,ls_separator,"*" 
  RUN ls_run_command

  CALL sadzp050_zip_make_module_directory(ls_dir_pid,ls_lang) RETURNING ls_mudule_zip_list

  LET ls_message = 'Making directory ...'
  CALL cl_progress_ing(ls_message)
  LET ls_mta_path = ls_dir_pid,ls_separator,"mta"  
  CALL os.Path.mkdir(ls_mta_path) RETURNING li_mkdir

  LET ls_4tb_Path = ls_dir_pid,ls_separator,"4tb"
  CALL os.Path.mkdir(ls_4tb_Path) RETURNING li_mkdir

  LET ls_slice_Path = ls_dir_pid,ls_separator,"slice"
  CALL os.Path.mkdir(ls_slice_Path) RETURNING li_mkdir

  LET ls_message = 'Copying MTA files...'
  CALL cl_progress_ing(ls_message)
  LET ls_dst_path  = ls_dir_pid
  LET ls_src_path = FGL_GETENV("COM")
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"tsd.xsd "||ls_mta_path
  
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"checks.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"datatypes.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"items.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"libraries.xml "||ls_mta_path
  #2013.06.11 messages.xml 移除不下載
  #2013.09.06 messages.xml 恢復下載
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"messages.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"prog_rel.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"subroutines.xml "||ls_mta_path
  #RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"subinfo.xml "||ls_mta_path #171109-00012 mark
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"tree_kind.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"tables.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"zooms.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"code_sample.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"code_template.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"about.xml "||ls_mta_path #190618-00014
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"ver "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"top_global.xml "||ls_mta_path #170904-00004
  RUN "cp "||ls_src_path||ls_separator||"cfg"||ls_separator||"top_global.inc "||ls_mta_path
  #180913-00050 begin
  LET ls_tmp_path = ls_src_path ,ls_separator ,"mta",ls_separator,"languages.xml"
  IF os.path.exists(ls_tmp_path) THEN #向下相容
    LET ls_run_command = "cp ",ls_tmp_path," ",ls_mta_path
    RUN ls_run_command
  END IF
  #180913-00050 end
   
  LET ls_message = 'Copying GSTDIR files...'
  CALL cl_progress_ing(ls_message)
  LET ls_src_path = FGL_GETENV("GSTDIR")
  IF os.Path.exists(os.Path.join(os.Path.join(ls_src_path,'gst'),'conf')) THEN -- 190703-00005
    #250110-00001#1 begin
    LET ls_spec_path = os.Path.join(FGL_GETENV("COM"),"mta")
    IF os.Path.exists(os.Path.join(ls_spec_path,"mod-fd.spec")) AND 
       os.Path.exists(os.Path.join(ls_spec_path,"core-br.spec")) THEN
      DISPLAY cs_message_tag,"Low version spec files found." 
      RUN "cp "||ls_spec_path||ls_separator||"mod-fd.spec "||ls_mta_path
      RUN "cp "||ls_spec_path||ls_separator||"core-br.spec "||ls_mta_path
    ELSE 
      RUN "cp "||ls_src_path||ls_separator||"gst"||ls_separator||"conf"||ls_separator||"mod-fd.spec "||ls_mta_path
      RUN "cp "||ls_src_path||ls_separator||"gst"||ls_separator||"conf"||ls_separator||"core-br.spec "||ls_mta_path
    END IF
    #250110-00001#1 end
    #RUN "cp "||ls_src_path||ls_separator||"gst"||ls_separator||"conf"||ls_separator||"mod-fd.spec "||ls_mta_path  #250110-00001#1 marked
    #RUN "cp "||ls_src_path||ls_separator||"gst"||ls_separator||"conf"||ls_separator||"core-br.spec "||ls_mta_path  #250110-00001#1 marked
    RUN "cp "||ls_src_path||ls_separator||"gst"||ls_separator||"conf"||ls_separator||"lexerproperties"||ls_separator||"4gl.xml "||ls_mta_path
  -- 190703-00005 begin    
  ELSE
    #250110-00001#1 begin
    LET ls_spec_path = os.Path.join(FGL_GETENV("COM"),"mta")
    IF os.Path.exists(os.Path.join(ls_spec_path,"mod-fd.spec")) AND 
       os.Path.exists(os.Path.join(ls_spec_path,"core-br.spec")) THEN 
      DISPLAY cs_message_tag,"Low version spec files found." 
      RUN "cp "||ls_spec_path||ls_separator||"mod-fd.spec "||ls_mta_path
      RUN "cp "||ls_spec_path||ls_separator||"core-br.spec "||ls_mta_path
    ELSE 
      RUN "cp "||ls_src_path||ls_separator||"conf"||ls_separator||"mod-fd.spec "||ls_mta_path
      RUN "cp "||ls_src_path||ls_separator||"conf"||ls_separator||"core-br.spec "||ls_mta_path
    END IF
    #250110-00001#1 end
    #RUN "cp "||ls_src_path||ls_separator||"conf"||ls_separator||"mod-fd.spec "||ls_mta_path  #250110-00001#1 marked
    #RUN "cp "||ls_src_path||ls_separator||"conf"||ls_separator||"core-br.spec "||ls_mta_path  #250110-00001#1 marked
    RUN "cp "||ls_src_path||ls_separator||"conf"||ls_separator||"lexerproperties"||ls_separator||"4gl.xml "||ls_mta_path
  END IF  
  -- 190703-00005 end    

  LET ls_message = 'Copying ERP files...'
  CALL cl_progress_ing(ls_message)
  LET ls_src_path = FGL_GETENV("ERP")
  RUN "cp "||ls_src_path||ls_separator||"cfg"||ls_separator||"4tb"||ls_separator||"toolbar*.4tb "||ls_4tb_Path
  RUN "cp "||ls_src_path||ls_separator||"mdl"||ls_separator||"slice"||ls_separator||"*.template "||ls_slice_Path
  ##RUN "cp "||ls_src_path||ls_separator||"cfg"||ls_separator||"4ad"||ls_separator||ls_lang||ls_separator||ls_module_name||ls_separator||ls_file_name||".4ad "||ls_dst_path
  LET ls_command = "cp ",ls_src_path,ls_separator,"cfg",ls_separator,"4ad",ls_separator,"tiptop_",ls_lang,".4ad ",ls_mta_path,ls_separator,"tiptop.4ad"
  DISPLAY "[Copy TIPTOP 4ad file] ",ls_command 
  RUN ls_command

  LET ls_message = 'Compressing common files...'
  CALL cl_progress_ing(ls_message)
  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  #壓縮 4tb 及 mta 資料
  LET ls_zip_string = "zip -q "||ls_zip_name||" 4tb"||ls_separator||"* mta"||ls_separator||"* slice"||ls_separator||"*"
  RUN ls_zip_string  
  LET ls_message = 'Compressing module and table files...'
  CALL cl_progress_ing(ls_message)
  
  #壓縮各模組 tbl 資料
  LET ls_zip_string = "zip -q ",ls_zip_name," ",ls_mudule_zip_list
  DISPLAY "[ZIP Module]"||ls_zip_string
  RUN ls_zip_string    
  
  LET ls_return = ls_dir_pid||ls_separator

  RETURN ls_return
  
END FUNCTION

#壓縮基礎資料為XR.zip
FUNCTION sadzp050_zip_compress_to_xr_zip(p_file_name,p_module_name,p_lang)
DEFINE
  p_file_name    STRING,
  p_module_name  STRING,
  p_lang         STRING
DEFINE
  ls_zip_name        STRING,
  ls_zip_path        STRING,
  ls_zip_string      STRING,
  ls_file_name       STRING,
  ls_module_env      STRING,
  ls_module_name     STRING, 
  ls_lang            STRING,
  ls_dir_pid         STRING,
  ls_src_path        STRING,
  ls_dst_path        STRING,
  ls_random_path     STRING,
  ls_module_path     STRING,
  ls_mta_path        STRING,
  ls_4tb_Path        STRING,
  ls_mudule_zip_list STRING,
  ls_slice_Path      STRING, 
  ls_command         STRING,  
  ls_message         STRING, 
  ls_separator       STRING,
  ls_run_command     STRING,
  li_chdir           INTEGER,
  li_mkdir           INTEGER,
  ls_tmp_path        STRING
DEFINE
  ls_return  STRING
  
  LET ls_file_name   = p_file_name
  LET ls_module_env  = p_module_name.toUpperCase()
  LET ls_module_name = p_module_name.toLowerCase()
  LET ls_lang        = p_lang

  LET ls_random_path = ""
  LET ls_module_path = ""
  LET ls_mta_path    = ""
  LET ls_4tb_Path    = ""

  LET ls_separator = os.Path.separator()

  LET ls_zip_path = FGL_GETENV("TEMPDIR")
  LET ls_zip_name = ls_file_name,".zip"
  
  CALL cl_progress_bar(5)
  
  CALL sadzp050_zip_gen_random_name() RETURNING ls_random_path
  LET ls_random_path = "xrdata_",ls_random_path 

  LET ls_message = 'Clone XR files ...'
  CALL cl_progress_ing(ls_message)
  LET ls_dir_pid = ls_zip_path,ls_separator,ls_random_path
  CALL os.Path.mkdir(ls_dir_pid) RETURNING li_mkdir
  LET ls_run_command = "rm ",ls_dir_pid,ls_separator,"*" 
  RUN ls_run_command
  CALL sadzp050_zip_make_xr_module_directory(ls_dir_pid,ls_lang) RETURNING ls_mudule_zip_list

  LET ls_message = 'Making directory ...'
  CALL cl_progress_ing(ls_message)
  LET ls_mta_path = ls_dir_pid,ls_separator,"mta"  
  CALL os.Path.mkdir(ls_mta_path) RETURNING li_mkdir

  LET ls_message = 'Copying MTA files...'
  CALL cl_progress_ing(ls_message)
  LET ls_dst_path  = ls_dir_pid
  LET ls_src_path = FGL_GETENV("COM")
  
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"about.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"ver "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"languages.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||"paper_setting.xml "||ls_mta_path
  RUN "cp "||ls_src_path||ls_separator||"mta"||ls_separator||ls_lang||ls_separator||"tables.xml "||ls_mta_path

  LET ls_message = 'Compressing common files...'
  CALL cl_progress_ing(ls_message)
  CALL os.Path.chdir(ls_dir_pid) RETURNING li_chdir
  #壓縮資料
  LET ls_zip_string = "zip -q "||ls_zip_name||" mta"||ls_separator||"*"
  RUN ls_zip_string  
  LET ls_message = 'Compressing module and table files...'
  CALL cl_progress_ing(ls_message)
  
  #壓縮各模組 tbl/refd 資料
  LET ls_zip_string = "zip -q ",ls_zip_name," ",ls_mudule_zip_list
  DISPLAY "[ZIP Module]"||ls_zip_string
  RUN ls_zip_string    
  
  LET ls_return = ls_dir_pid||ls_separator

  RETURN ls_return
  
END FUNCTION

FUNCTION sadzp050_zip_check_ext_is_standard(p_ext_name)
DEFINE
  p_ext_name STRING
DEFINE
  lb_return BOOLEAN 
  
  IF p_ext_name.trim() = cs_zip_name_tmc OR
     p_ext_name.trim() = cs_zip_name_tmd OR
     p_ext_name.trim() = cs_zip_name_tmg OR
     p_ext_name.trim() = cs_zip_name_tmr OR
     p_ext_name.trim() = cs_zip_name_tms OR
     p_ext_name.trim() = cs_zip_name_tmt OR
     p_ext_name.trim() = cs_zip_name_tmp THEN
    LET lb_return = TRUE  
  ELSE
    LET lb_return = FALSE  
  END IF   

  RETURN lb_return

END FUNCTION 

FUNCTION sadzp050_zip_get_dev_list(p_type,p_file_name,p_module_name,p_Path,p_lang,p_erpalm,p_readonly,p_must_exist)
DEFINE 
  p_type        STRING,
  p_file_name   STRING,
  p_module_name STRING,
  p_Path        STRING,
  p_lang        STRING,
  p_erpalm      STRING,
  p_readonly    BOOLEAN,
  p_must_exist  BOOLEAN
DEFINE
  ls_type          STRING,
  ls_file_name     STRING,
  ls_module_name   STRING,
  ls_path          STRING,
  ls_lang          STRING,
  ls_erpalm        STRING,
  lb_readonly      BOOLEAN,
  lb_must_exist    BOOLEAN,
  ls_sql           STRING,
  ls_type_list     STRING,
  ls_full_path     STRING,
  ls_list_path     STRING,
  ls_module_path   STRING,
  ls_src_file      STRING,
  ls_dst_file      STRING,
  ls_dst2_file     STRING, #170626-00037
  ls_merge_file    STRING, #170626-00037
  lb_copy_result   BOOLEAN,
  lb_copy2_result  BOOLEAN,  #170626-00037
  lb_result        BOOLEAN,  #170626-00037
  lsb_str_buf      base.StringBuffer,
  ls_separator     STRING,
  ls_err_code      STRING,
  ls_err_msg       STRING,
  ls_must_exist    STRING,
  ls_temp_path     STRING, #2016/01/25 by ernest
  lo_zip_documents RECORD
                     documents   VARCHAR(90),
                     lang_type   VARCHAR(90),
                     design_root VARCHAR(90),
                     sub_path    VARCHAR(90),
                     must_exist  VARCHAR(90) 
                   END RECORD
DEFINE
  ls_return STRING,
  lb_return BOOLEAN  

  LET ls_type         = p_type
  LET ls_file_name    = p_file_name
  LET ls_module_name  = p_module_name.toUpperCase()
  LET ls_path         = p_Path
  LET ls_lang         = p_lang
  LET ls_erpalm       = p_erpalm
  LET lb_readonly     = p_readonly
  LET lb_must_exist   = p_must_exist

  LET ls_separator = os.Path.separator()
  LET lb_copy_result = TRUE
  LET lb_return      = TRUE
  
  LET ls_temp_path    = FGL_GETENV("TEMPDIR") #2016/01/25 by ernest
  LET ls_module_path  = FGL_GETENV(ls_module_name)
  LET ls_list_path    = ls_path

  LET lsb_str_buf = base.StringBuffer.create()
  CALL lsb_str_buf.clear()

  IF ls_type IS NULL THEN
    LET ls_type_list = "'ADZP050_DEV_PROG_LIST'"
  ELSE
    LET ls_type_list = ls_type
  END IF

  IF lb_must_exist THEN
    LET ls_must_exist = " ej.dzej009 "     #200215-00009
  ELSE
    LET ls_must_exist = " 'N' " 
  END IF 
  
  #Begin:200215-00009
  LET ls_sql = "select ej.dzej003                          Documents,  ",
               "       case ej.dzej005                                 ",
               "         when '{LangType}' then '",ls_lang,"'          ",
               "         else NULL end                     LangType,   ",
               "       ej.dzej006                          DesignRoot, ",
               "       ej.dzej007                          SubPath,    ",
               "       ",ls_must_exist,"                   MustExist   ",  
               "  from dzej_t ej                                       ",
               " where ej.dzej001 in (",ls_type_list,")                ",
               #"   AND EJ.DZEJ009 = 'Y'                                ", 
               " order by ej.dzej001,ej.dzej002                        " 
  #End:200215-00009
 
  PREPARE lpre_dev_list FROM ls_sql
  DECLARE lcur_dev_list SCROLL CURSOR FOR lpre_dev_list

  OPEN lcur_dev_list
  FOREACH lcur_dev_list INTO lo_zip_documents.*  
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    IF lo_zip_documents.design_root IS NOT NULL THEN
      LET ls_full_path = lo_zip_documents.design_root,ls_separator,lo_zip_documents.sub_path
    ELSE
      LET ls_full_path = lo_zip_documents.sub_path
    END IF

    IF lo_zip_documents.lang_type IS NOT NULL THEN
      LET ls_full_path = ls_full_path,ls_separator,lo_zip_documents.lang_type
    ELSE
      LET ls_full_path = ls_full_path
    END IF

    --IF lb_readonly AND ls_erpalm = "Y" AND (lo_zip_documents.documents = "tsd" OR lo_zip_documents.documents = "tap" OR lo_zip_documents.documents = "rsd" OR lo_zip_documents.documents = "csd") THEN
    IF lb_readonly AND (lo_zip_documents.documents = "tsd" OR lo_zip_documents.documents = "tap" OR lo_zip_documents.documents = "rsd" OR lo_zip_documents.documents = "csd") THEN
      #2016/01/25 Modify by ernest 
      #LET ls_src_file = ls_module_path,ls_separator,ls_full_path,ls_separator,ls_file_name,".",lo_zip_documents.documents,".read"
      LET ls_src_file = ls_temp_path,ls_separator,ls_file_name,".",lo_zip_documents.documents,".read"
    ELSE
      #2016/01/25 Modify by ernest
      IF (lo_zip_documents.documents = "tsd" OR lo_zip_documents.documents = "tap" OR lo_zip_documents.documents = "rsd" OR lo_zip_documents.documents = "csd") THEN  
        LET ls_src_file = ls_temp_path,ls_separator,ls_file_name,".",lo_zip_documents.documents
      ELSE
        LET ls_src_file = ls_module_path,ls_separator,ls_full_path,ls_separator,ls_file_name,".",lo_zip_documents.documents
      END IF  
    END IF   

    #170626-00037 begin
    #spec or code package add tsd2 or tap2
    { #todo:因為有可能設計器是舊的,會造成空的tap2上傳,然後內容都變成空白.暫時註解.
    #170626-00037 mark begin
    IF (lo_zip_documents.documents = "tsd" OR lo_zip_documents.documents = "tap") THEN 
      LET ls_dst2_file = ls_path,ls_separator,ls_file_name,".",lo_zip_documents.documents,"2"
      CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result #20210517
      CALL os.Path.copy(ls_src_file,ls_dst2_file) RETURNING lb_copy2_result  
      IF lb_copy2_result THEN
        CALL sadzp050_zip_gen_header_file(ls_dst2_file,lo_zip_documents.documents) RETURNING lb_result  
      END IF
    END IF
    #170626-00037 mark end
    }
    #if spec package then add 4fd.merge xml
    IF (lo_zip_documents.documents = "tsd") THEN
      LET ls_merge_file = ls_path,ls_separator,ls_file_name,cs_4fd_merge_ext
      CALL sadzp050_zip_gen_4fd_merge_file(ls_file_name,ls_merge_file) RETURNING lb_result
    END IF
    #170626-00037 end
    
    LET ls_dst_file = ls_path,ls_separator,ls_file_name,".",lo_zip_documents.documents
    CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result #20210517
    CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
    
    DISPLAY cs_message_tag,"Clone file from [",ls_src_file,"] to [",ls_dst_file,"]"
    
    IF (NOT lb_copy_result) AND (lo_zip_documents.must_exist = "Y") AND 
       (lo_zip_documents.documents <> "4ad") THEN #161116-00032
      DISPLAY cs_error_tag,"Clone file from '",ls_src_file,"' to '",ls_dst_file,"'"
      LET ls_err_code = "adz-00269"
      LET ls_err_msg  = ls_src_file,"|",ls_dst_file,"|"
      CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)

      LET lb_return = lb_copy_result
      
      EXIT FOREACH
    END IF   
    
  END FOREACH
  CLOSE lcur_dev_list

  FREE lcur_dev_list
  FREE lpre_dev_list

  RETURN lb_return

END FUNCTION

FUNCTION sadzp050_zip_copy_4rp_xrp_list(p_file_name,p_module_name,p_Path,p_lang,p_type,p_template_list,p_positive,p_version,p_cust_flag)
DEFINE 
  p_file_name     STRING,
  p_module_name   STRING,
  p_Path          STRING,
  p_lang          STRING,
  p_type          STRING, #230109-00005#1
  p_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  p_positive      BOOLEAN,
  p_version       STRING, #230109-00005#1
  p_cust_flag     STRING  #230109-00005#1
DEFINE
  ls_file_name      STRING,
  ls_module_name    STRING,
  ls_path           STRING,
  ls_lang           STRING,
  ls_type           STRING, #230109-00005#1
  lo_template_list  DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  lb_positive       BOOLEAN, 
  ls_version        STRING, #230109-00005#1
  ls_cust_flag      STRING, #230109-00005#1
  ls_sql            STRING,
  ls_type_list      STRING,
  ls_full_path      STRING,
  ls_module_path    STRING,
  ls_src_file       STRING,
  ls_dst_file       STRING,
  lb_copy_result    BOOLEAN,
  lb_result         BOOLEAN, #20210517
  li_tple_cnt       INTEGER,
  li_frp_cnt        INTEGER,
  li_tple_cnt_all   INTEGER,
  li_frp_cnt_all    INTEGER,
  ls_component_name STRING,
  ls_4rp_name       STRING,
  ls_separator      STRING,
  ls_err_code       STRING,
  ls_err_msg        STRING,
  ls_4rp_xrp        STRING, #230109-00005#1
  ls_rdd_xdd        STRING, #230109-00005#1
  ls_xmd            STRING, #230109-00005#1
  ls_xmd_path       STRING, #230109-00005#1
  li_lang_cnt       INTEGER,
  lo_lang_arr       DYNAMIC ARRAY OF T_LANGUAGE_TYPE
DEFINE
  ls_return STRING,
  lb_return BOOLEAN  

  LET ls_file_name     = p_file_name
  LET ls_module_name   = p_module_name.toUpperCase()
  LET ls_path          = p_Path
  LET ls_lang          = p_lang
  LET ls_type          = p_type  #230109-00005#1
  LET lo_template_list = p_template_list
  LET lb_positive      = p_positive  
  LET ls_version       = p_version   #230109-00005#1
  LET ls_cust_flag     = p_cust_flag #230109-00005#1 
  
  #230109-00005#1 begin
  CASE
    WHEN ls_type = "G"
      LET ls_4rp_xrp = cs_report_type_4rp
      LET ls_rdd_xdd = cs_report_tpl_type_rdd
      LET ls_xmd     = ""
    WHEN ls_type = "K"
      LET ls_4rp_xrp = cs_report_type_xrp
      LET ls_rdd_xdd = cs_report_tpl_type_xdd
      LET ls_xmd     = cs_report_tpl_type_xmd
  END CASE
  #230109-00005#1 end
  
  LET ls_separator = os.Path.separator()
  LET lb_copy_result = TRUE
  LET lb_return      = TRUE
  
  LET ls_module_path = FGL_GETENV(ls_module_name)

  CALL sadzp050_zip_get_lang_type_list() RETURNING lo_lang_arr

  LET li_tple_cnt_all = lo_template_list.getLength()
  FOR li_tple_cnt = 1 TO li_tple_cnt_all
    LET ls_component_name = lo_template_list[li_tple_cnt].tl_COMPONENT
    IF ls_component_name = ls_file_name THEN 

      #230109-00005#1 begin
      CASE
        #複製各xmd (XR Only)
        WHEN ls_type = "K"
          DISPLAY cs_message_tag,"Regenerate ",ls_file_name," XDD/XRP file."
          CALL sadzp010_1_gen_xdd_xrp(ls_file_name,ls_module_name,ls_version,lo_lang_arr,FALSE) RETURNING lb_result

          #暫時向下相容 for design_data begin
          {
          LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,"zh_TW",ls_separator,ls_rdd_xdd,ls_separator,ls_component_name,".",ls_rdd_xdd 
          LET ls_dst_file = ls_path,ls_separator,cs_client_xr_design_data,ls_separator,ls_component_name,".",ls_rdd_xdd 
          CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result 
          CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          }
          #暫時向下相容 for design_data end

          FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
            LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_rdd_xdd,ls_separator,ls_component_name,".",ls_rdd_xdd 
            LET ls_dst_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,"xdd",ls_separator,ls_component_name,".",ls_rdd_xdd 
            CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result 
            CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          END FOR
          LET lb_copy_result = TRUE -- 暫時設為 True, 之後要拿掉
          #IF NOT lb_copy_result THEN GOTO _return END IF
            
          DISPLAY cs_message_tag,"Regenerate ",ls_file_name," XMD file."
          CALL s_adzp199_02_gen_xmd(ls_file_name, ls_version, ls_module_name, ls_cust_flag) RETURNING lb_result,ls_err_msg,ls_xmd_path

          #暫時向下相容 for design_data begin
          {
          LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,"zh_TW",ls_separator,ls_rdd_xdd,ls_separator,ls_component_name,".",ls_xmd 
          LET ls_dst_file = ls_path,ls_separator,cs_client_xr_design_data,ls_separator,ls_component_name,".",ls_xmd
          CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result
          CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          }
          #暫時向下相容 for design_data end

          FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
            LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_rdd_xdd,ls_separator,ls_component_name,".",ls_xmd 
            LET ls_dst_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,"xdd",ls_separator,ls_component_name,".",ls_xmd
            CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result
            CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          END FOR
          LET lb_copy_result = TRUE -- 暫時設為 True, 之後要拿掉
          #IF NOT lb_copy_result THEN GOTO _return END IF 
        WHEN ls_type = "G"
          #複製到各語系的rdd
          FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
            #DISPLAY cs_message_tag,"Clone ",ls_component_name," RDD file to locale [",lo_lang_arr[li_lang_cnt],"]."
            #Copy RDD File
            IF lb_positive THEN 
              LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,ls_rdd_xdd,ls_separator,ls_component_name,".",ls_rdd_xdd #230109-00005#1
              LET ls_dst_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_component_name,".",ls_rdd_xdd #230109-00005#1
            ELSE
              LET ls_src_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_component_name,".",ls_rdd_xdd #230109-00005#1
              LET ls_dst_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,ls_rdd_xdd,ls_separator,ls_component_name,".",ls_rdd_xdd #230109-00005#1
            END IF   
            --DISPLAY "[rdd Source]",ls_src_file
            --DISPLAY "[rdd Target]",ls_dst_file
            CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result #20210517
            CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
            IF NOT lb_copy_result THEN GOTO _return END IF 
          END FOR 
      END CASE 
      #230109-00005#1 end
      
      #Copy 4RP/XRP File
      LET li_frp_cnt_all = lo_template_list[li_tple_cnt].FRP_LIST.getLength()
      #複製到各語系的4rp
      FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
        FOR li_frp_cnt = 1 TO li_frp_cnt_all 
          LET ls_4rp_name = lo_template_list[li_tple_cnt].FRP_LIST[li_frp_cnt].fl_NAME
          IF lb_positive THEN 
            LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".",ls_4rp_xrp #230109-00005#1
            LET ls_dst_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".",ls_4rp_xrp #230109-00005#1
          ELSE
            LET ls_src_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".",ls_4rp_xrp #230109-00005#1
            LET ls_dst_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".",ls_4rp_xrp #230109-00005#1
          END IF   
          --DISPLAY "[4rp Source]",ls_src_file
          --DISPLAY "[4rp Target]",ls_dst_file
          CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result #20210517
          CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          --IF NOT lb_copy_result THEN GOTO _return END IF -- 之後要取消
        END FOR
      END FOR 
      LET lb_copy_result = TRUE -- 暫時設為 True, 之後要拿掉
      
      #Copy jpg/png File
      LET li_frp_cnt_all = lo_template_list[li_tple_cnt].FRP_LIST.getLength()
      #複製到各語系的jpg/png
      FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
        FOR li_frp_cnt = 1 TO li_frp_cnt_all
        
          #JPG  
          LET ls_4rp_name = lo_template_list[li_tple_cnt].FRP_LIST[li_frp_cnt].fl_NAME
          IF lb_positive THEN 
            LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".jpg" #230109-00005#1
            LET ls_dst_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".jpg" #230109-00005#1
          ELSE
            LET ls_src_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".jpg" #230109-00005#1
            LET ls_dst_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".jpg" #230109-00005#1
          END IF   
          --DISPLAY "[jpg/png Source]",ls_src_file
          --DISPLAY "[jpg/png Target]",ls_dst_file
          CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result #20210517
          CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          --IF NOT lb_copy_result THEN GOTO _return END IF -- 之後要取消

          #PNG  
          IF lb_positive THEN 
            LET ls_src_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".png" #230109-00005#1
            LET ls_dst_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".png" #230109-00005#1
          ELSE
            LET ls_src_file = ls_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".png" #230109-00005#1
            LET ls_dst_file = ls_module_path,ls_separator,ls_4rp_xrp,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".png" #230109-00005#1
          END IF   
          --DISPLAY "[jpg/png Source]",ls_src_file
          --DISPLAY "[jpg/png Target]",ls_dst_file
          CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result #20210517
          CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          --IF NOT lb_copy_result THEN GOTO _return END IF -- 之後要取消
          
        END FOR
      END FOR 
      LET lb_copy_result = TRUE -- 暫時設為 True, 之後要拿掉
      
    END IF 
  END FOR 

  LABEL _return:
  
  IF (NOT lb_copy_result) THEN
    DISPLAY cs_error_tag," Copy file from '",ls_src_file,"' to '",ls_dst_file,"'"
    LET ls_err_code = "adz-00269"
    LET ls_err_msg  = ls_src_file,"|",ls_dst_file,"|"
    CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)

    LET lb_return = lb_copy_result
    
  END IF   
    
  RETURN lb_return

END FUNCTION

FUNCTION sadzp050_zip_moving_4rp_files(p_file_name,p_from_path,p_to_path,p_template_list)
DEFINE 
  p_file_name     STRING,
  p_from_path     STRING,
  p_to_path       STRING,
  p_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R
DEFINE
  ls_file_name      STRING,
  ls_from_path      STRING,
  ls_to_path        STRING,
  lo_template_list  DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  ls_src_file       STRING,
  ls_dst_file       STRING,
  lb_copy_result    BOOLEAN,
  lb_result         BOOLEAN, #20210517
  li_tple_cnt       INTEGER,
  li_frp_cnt        INTEGER,
  li_tple_cnt_all   INTEGER,
  li_frp_cnt_all    INTEGER,
  ls_component_name STRING,
  ls_4rp_name       STRING,
  ls_separator      STRING,
  ls_err_code       STRING,
  ls_err_msg        STRING,
  ls_4rp_xrp        STRING, #230109-00005#1
  li_lang_cnt       INTEGER,
  lo_lang_arr       DYNAMIC ARRAY OF T_LANGUAGE_TYPE
DEFINE
  ls_return STRING,
  lb_return BOOLEAN  

  LET ls_file_name     = p_file_name
  LET ls_from_path     = p_from_path
  LET ls_to_path       = p_to_path
  LET lo_template_list = p_template_list

  LET ls_separator = os.Path.separator()
  LET lb_copy_result = TRUE
  LET lb_return      = TRUE
  
  CALL sadzp050_zip_get_lang_type_list() RETURNING lo_lang_arr

  LET li_tple_cnt_all = lo_template_list.getLength()
  FOR li_tple_cnt = 1 TO li_tple_cnt_all
    LET ls_component_name = lo_template_list[li_tple_cnt].tl_COMPONENT
    IF ls_component_name = ls_file_name THEN 
    
      #Copy 4RP/XRP File
      LET li_frp_cnt_all = lo_template_list[li_tple_cnt].FRP_LIST.getLength()
      #複製到各語系的4rp/xrp
      FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
        FOR li_frp_cnt = 1 TO li_frp_cnt_all 
          LET ls_4rp_name = lo_template_list[li_tple_cnt].FRP_LIST[li_frp_cnt].fl_NAME

          #230109-00005#1 begin
          CASE
            WHEN lo_template_list[li_tple_cnt].tl_TYPE = "G"
              LET ls_4rp_xrp = cs_report_type_4rp
            WHEN lo_template_list[li_tple_cnt].tl_TYPE = "K"
              LET ls_4rp_xrp = cs_report_type_xrp
          OTHERWISE 
            DISPLAY cs_error_tag,"Report type '",lo_template_list[li_tple_cnt].tl_TYPE,"' not correct for '",ls_4rp_name,"'"    
          END CASE
          #230109-00005#1 end
          
          LET ls_src_file = ls_from_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".",ls_4rp_xrp
          LET ls_dst_file = ls_to_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".",ls_4rp_xrp
          
          --DISPLAY "[4rp Source]",ls_src_file
          --DISPLAY "[4rp Target]",ls_dst_file
          CALL sadzp050_zip_check_file_if_writable(ls_src_file) RETURNING lb_result #20210517
          CALL os.Path.copy(ls_src_file,ls_dst_file) RETURNING lb_copy_result
          CALL os.Path.chrwx(ls_dst_file,511) RETURNING lb_result #230109-00005#1
          --IF NOT lb_copy_result THEN GOTO _return END IF -- 之後要取消
        END FOR
      END FOR 
      LET lb_copy_result = TRUE -- 暫時設為 True, 之後要拿掉
      
    END IF 
  END FOR 

  LABEL _return:
  
  IF (NOT lb_copy_result) THEN
    DISPLAY cs_error_tag," Copy file from '",ls_src_file,"' to '",ls_dst_file,"'"
    LET ls_err_code = "adz-00269"
    LET ls_err_msg  = ls_src_file,"|",ls_dst_file,"|"
    CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)

    LET lb_return = lb_copy_result
    
  END IF   
    
  RETURN lb_return

END FUNCTION

FUNCTION sadzp050_zip_get_lang_type_list()
DEFINE
  lo_lang_arr  DYNAMIC ARRAY OF T_LANGUAGE_TYPE,
  li_count     INTEGER,
  ls_sql       STRING 
DEFINE
  lo_return DYNAMIC ARRAY OF T_LANGUAGE_TYPE

  { 
  #20230517 暫時不過濾 begin
  #230109-00005#1 begin  
  IF (gs_download_type = cs_download_type_xrp) AND 
     (gs_xp_lang.toUpperCase() <> cs_lang_type_all) THEN 
    LET ls_sql = "select gzzy001                    ", 
                 "  from gzzy_t                     ",
                 " where gzzy001 = '",gs_xp_lang,"' "
  ELSE
  #230109-00005#1 end  
    #Begin:200215-00009
    LET ls_sql = "select gzzy001    ", 
                 "  from gzzy_t     ", 
                 " order by gzzy001 "
    #End:200215-00009
  END IF #230109-00005#1 add
  #20230517 暫時不過濾 end
  } 
  
  #Begin:200215-00009
  LET ls_sql = "select gzzy001        ", 
               "  from gzzy_t         ", 
               " where gzzystus = 'Y' ",
               " order by gzzy001     "
  #End:200215-00009
               
  PREPARE lpre_get_lang_type_list FROM ls_sql
  DECLARE lcur_get_lang_type_list CURSOR FOR lpre_get_lang_type_list

  LET li_count = 1
  
  OPEN lcur_get_lang_type_list
  FOREACH lcur_get_lang_type_list INTO lo_lang_arr[li_count]  
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    LET li_count = li_count + 1

  END FOREACH
  CLOSE lcur_get_lang_type_list

  FREE lcur_get_lang_type_list
  FREE lpre_get_lang_type_list
  
  CALL lo_lang_arr.deleteElement(li_count)

  IF lo_lang_arr.getLength() = 0 THEN
    DISPLAY cs_error_tag,"Get language list failed, maybe '",gs_xp_lang,"' not found."  
  END IF
  
  LET lo_return = lo_lang_arr

  RETURN lo_return
  
END FUNCTION 

FUNCTION sadzp050_zip_make_module_directory(p_dir_pid,p_lang)
DEFINE 
  p_dir_pid STRING,
  p_lang    STRING
DEFINE
  ls_dir_pid      STRING,
  ls_lang         STRING, 
  ls_sql          STRING,
  ls_module_list  STRING,
  ls_module_path  STRING,
  lv_module_name  VARCHAR(30),
  ls_module_env   STRING,
  ls_src_path     STRING,
  lb_result       BOOLEAN,
  ls_copy_tbls    STRING,
  ls_separator    STRING
DEFINE
  ls_return STRING  

  LET ls_dir_pid = p_dir_pid
  LET ls_lang    = p_lang

  LET ls_separator = os.Path.separator()
  
  LET ls_module_list = ""
  
  #BEGIN:20160107 by elena 產生基礎資料模組資料夾改抓GZZO
  #LET ls_sql = "SELECT DZEA003 MODULE_NAME ", 
  #             "  FROM DZEA_T              ",
  #             " GROUP BY DZEA003          ",
  #             " ORDER BY DZEA003          " 
  
  #Begin:200215-00009
  LET ls_sql = "select ml.*                                      ",
               "  from (select zo.gzzo001 module_name            ",
               "          from gzzo_t zo                         ",
               "         where 1=1                               ",
               "         union all                               ",
               "        select zj.gzzj001 module_name            ",
               "          from gzzj_t zj                         ",
               "         where not exists                        ",
               "               (                                 ",
               "                 select 1 from gzzo_t zo         ",
               "                  where zo.gzzo001 = zj.gzzj001) ",
               "               ) ml                              ",
               " order by ml.module_name                         "
  #End:200215-00009

  #END:20160107 by elena
 
  PREPARE lpre_module_list FROM ls_sql
  DECLARE lcur_module_list CURSOR FOR lpre_module_list
  
  OPEN lcur_module_list
  FOREACH lcur_module_list INTO lv_module_name  
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    LET ls_module_env = lv_module_name

    #建立模組目錄
    LET ls_module_path = ls_dir_pid||ls_separator||ls_module_env.toLowerCase()
    CALL os.Path.mkdir(ls_module_path) RETURNING lb_result
    LET ls_module_path = ls_module_path||ls_separator||"tbl"
    CALL os.Path.mkdir(ls_module_path) RETURNING lb_result

    #複製模組相關Table資料到 Temp Dir
    LET ls_src_path = FGL_GETENV(ls_module_env.toUpperCase())
    LET ls_copy_tbls = "cp ",ls_src_path||ls_separator||"dzx"||ls_separator||"tbl"||ls_separator||ls_lang||ls_separator||"*.tbl "||ls_module_path
    DISPLAY cs_message_tag,"Copy tbl files : ",ls_copy_tbls 
    RUN ls_copy_tbls

    LET ls_module_list = ls_module_list,ls_module_env.toLowerCase(),ls_separator,"tbl",ls_separator,"* "
    
    LET ls_module_list = ls_module_list,ls_module_env.toLowerCase(),ls_separator,"* "
    
  END FOREACH
  
  CLOSE lcur_module_list

  FREE lcur_module_list
  FREE lpre_module_list

  LET ls_return = ls_module_list

  RETURN ls_return

END FUNCTION

FUNCTION sadzp050_zip_make_xr_module_directory(p_dir_pid,p_lang)
DEFINE 
  p_dir_pid STRING,
  p_lang    STRING
DEFINE
  ls_dir_pid      STRING,
  ls_lang         STRING, 
  ls_sql          STRING,
  ls_module_list  STRING,
  ls_module_path  STRING,
  ls_module_name  VARCHAR(30),
  ls_module_env   STRING,
  ls_src_path     STRING,
  ls_tbl_path     STRING,
  ls_refd_path    STRING,
  lb_result       BOOLEAN, 
  ls_copy_tbls    STRING,
  ls_separator    STRING,
  li_lang_cnt     INTEGER, #230109-00005#1
  ls_tbl_lang     STRING,  #230109-00005#1
  lo_lang_arr     DYNAMIC ARRAY OF T_LANGUAGE_TYPE #230109-00005#1
DEFINE
  ls_return STRING  

  LET ls_dir_pid = p_dir_pid
  LET ls_lang    = p_lang

  LET ls_separator = os.Path.separator()
  
  LET ls_module_list = ""
  
  LET ls_sql = "select ml.*                                     ",
               "  from (select zo.gzzo001 module_name           ",
               "          from gzzo_t zo                        ",
               "         where 1 = 1                            ",
               "        union all                               ",
               "        select zj.gzzj001 module_name           ",
               "          from gzzj_t zj                        ",
               "         where not exists                       ",
               "               (select 1 from gzzo_t zo         ",
               "                 where zo.gzzo001 = zj.gzzj001) ",
               "       ) ml                                     ",
               " order by ml.module_name                        "
 
  PREPARE lpre_make_xr_module_directory FROM ls_sql
  DECLARE lcur_make_xr_module_directory CURSOR FOR lpre_make_xr_module_directory
  
  OPEN lcur_make_xr_module_directory
  FOREACH lcur_make_xr_module_directory INTO ls_module_name  
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    LET ls_module_env = ls_module_name

    #建立模組目錄
    LET ls_module_path = ls_dir_pid||ls_separator||ls_module_env.toLowerCase()
    CALL os.Path.mkdir(ls_module_path) RETURNING lb_result

    LET ls_tbl_path = ls_module_path||ls_separator||"tbl"
    CALL os.Path.mkdir(ls_tbl_path) RETURNING lb_result
    
    LET ls_refd_path = ls_module_path||ls_separator||"refd"
    CALL os.Path.mkdir(ls_refd_path) RETURNING lb_result

    #複製模組相關Table資料到 Temp Dir
    LET ls_src_path = FGL_GETENV(ls_module_env.toUpperCase())
    LET ls_copy_tbls = "cp ",ls_src_path||ls_separator||"dzx"||ls_separator||"tbl"||ls_separator||ls_lang||ls_separator||"*.tbl "||ls_tbl_path
    DISPLAY "Copy tbl files : ",ls_copy_tbls 
    RUN ls_copy_tbls
    
    LET ls_module_list = ls_module_list,ls_module_env.toLowerCase(),ls_separator,"tbl",ls_separator,"* "
    
    #複製模組相關Refd資料到 Temp Dir
    LET ls_src_path = FGL_GETENV(ls_module_env.toUpperCase())
    LET ls_copy_tbls = "cp ",ls_src_path||ls_separator||"dzx"||ls_separator||"refd"||ls_separator||"*.refd "||ls_refd_path
    DISPLAY "Copy refd files : ",ls_copy_tbls 
    RUN ls_copy_tbls

    LET ls_module_list = ls_module_list,ls_module_env.toLowerCase(),ls_separator,"refd",ls_separator,"* "

    {
    #230109-00005#1 begin
    LET ls_module_path = ls_dir_pid,ls_separator,ls_module_env.toLowerCase()
    LET ls_src_path = FGL_GETENV(ls_module_env.toUpperCase())
    CALL sadzp050_zip_get_lang_type_list() RETURNING lo_lang_arr
    FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
      LET ls_tbl_lang = ls_module_path,ls_separator,"tbl",ls_separator,lo_lang_arr[li_lang_cnt]
      CALL os.Path.mkdir(ls_tbl_lang) RETURNING lb_result    
      IF lb_result THEN 
        LET ls_copy_tbls = "cp ",ls_src_path,ls_separator,"dzx",ls_separator,"tbl",ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,"*.tbl ",ls_tbl_lang
        DISPLAY cs_message_tag,"Copy locale tbl files : ",ls_copy_tbls 
        RUN ls_copy_tbls
        #彙整給 zip 用的清單
        LET ls_module_list = ls_module_list,ls_module_env.toLowerCase(),ls_separator,"tbl",ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,"* "
      ELSE
        DISPLAY cs_error_tag,"Making locale directory : ",ls_tbl_lang," failed."
      END IF
    END FOR
    #230109-00005#1 begin
    } 

    LET ls_module_list = ls_module_list,ls_module_env.toLowerCase(),ls_separator,"* "
    
  END FOREACH
  
  CLOSE lcur_make_xr_module_directory

  FREE lcur_make_xr_module_directory
  FREE lpre_make_xr_module_directory

  LET ls_return = ls_module_list

  RETURN ls_return

END FUNCTION

FUNCTION sadzp050_zip_rename_client_filename(p_path,p_file_name,p_ext_name)
DEFINE
  p_path      STRING,
  p_file_name STRING,
  p_ext_name  STRING
DEFINE
  ls_path      STRING,
  ls_file_name STRING,
  ls_ext_name  STRING,
  ls_destination_file STRING,
  ls_full_dest_name   STRING, #170111-00006
  li_loop        INTEGER, #180613-00031
  ls_nums        STRING, #180613-00031
  ls_nums_org    STRING, #180613-00031
  ls_backup_nums STRING, #180613-00031
  li_backup_nums INTEGER, #180613-00031
  ls_command   STRING,
  lb_result    BOOLEAN
DEFINE
  lb_return BOOLEAN

  LET ls_path      = p_path
  LET ls_file_name = p_file_name
  LET ls_ext_name  = p_ext_name

  #180613-00031 begin
  #下載的規格及程式檔備份數量
  CALL cl_get_para("","","A-SYS-0031") RETURNING ls_backup_nums
  LET li_backup_nums = IIF(ls_backup_nums IS NULL,3,ls_backup_nums)
  LET li_backup_nums = IIF(li_backup_nums < 3,3,li_backup_nums)
  #180613-00031 end

  #180613-00031 begin
  FOR li_loop = li_backup_nums TO 1 STEP -1
    LET ls_nums = li_loop
    LET ls_nums_org = li_loop - 1
    LET ls_nums = ls_nums.trim()

    LET ls_destination_file = ""
    LET ls_full_dest_name   = ""

    IF li_loop = 1 THEN     
      LET ls_destination_file = ls_path,ls_file_name,".",ls_ext_name
      LET ls_full_dest_name   = ls_destination_file,".bak",ls_nums
    ELSE
      LET ls_destination_file = ls_path,ls_file_name,".",ls_ext_name,".bak",ls_nums_org
      LET ls_full_dest_name   = ls_path,ls_file_name,".",ls_ext_name,".bak",ls_nums
    END IF   
    #180613-00031 end
    --LET ls_destination_file = ls_path,ls_file_name,".",ls_ext_name
    --LET ls_full_dest_name   = ls_destination_file,".bak"

    #將原檔案更名為備份
    LET ls_command = "cmd.exe /C \"copy ",ls_destination_file," ",ls_full_dest_name," /y"
    DISPLAY cs_command_tag,ls_command 
    TRY
      LET lb_result = TRUE
      CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
    CATCH
      LET lb_result = FALSE
    END TRY  
    IF lb_result THEN DISPLAY cs_message_tag,"Rename file ",ls_destination_file," to ",ls_full_dest_name," OK !" ELSE DISPLAY cs_warning_tag,"Rename file ",ls_destination_file," to ",ls_full_dest_name," unsuccess : ",ls_command END IF
    IF lb_result THEN CALL sadzp050_zip_grant_clinet_permission(ls_full_dest_name,FALSE) RETURNING lb_result END IF #170111-00006
    
  END FOR #180613-00031 add   

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION
 
#目前無使用
FUNCTION sadzp050_zip_download_program_zip(p_file_name,p_module_name,p_source_path,p_destination_path,p_zip_ext_name,p_modulefolder) #20151231 by elena
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_zip_ext_name     STRING,
  P_modulefolder     STRING  #20151231 by elena
DEFINE
  ls_file_name         STRING,
  ls_module_name       STRING,
  ls_source_path       STRING,
  ls_destination_path  STRING,
  ls_zip_ext_name      STRING,
  ls_source_file       STRING,
  ls_destination_file  STRING,
  ls_compress_ext_name STRING,
  lb_result            BOOLEAN
DEFINE
  lb_return BOOLEAN  

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name
  LET ls_source_path      = p_source_path     

  #BEGIN:20151231 by elena
  IF p_modulefolder = "Y" THEN
    LET ls_destination_path = p_destination_path,ls_module_name,"\\"
  ELSE   
    LET ls_destination_path = p_destination_path 
  END IF
  #END:20151231 by elena
  LET ls_zip_ext_name     = p_zip_ext_name
  
  LET ls_compress_ext_name = ls_zip_ext_name 

  LET ls_source_file      = ls_source_path,ls_file_name,".",ls_compress_ext_name
  LET ls_destination_file = ls_destination_path,ls_file_name,".",ls_compress_ext_name  

  #將Client端的檔案先作備份
  CALL sadzp050_zip_rename_client_filename(ls_destination_path,ls_file_name,ls_compress_ext_name) RETURNING lb_result 

  LET lb_result = TRUE
  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY "Download "||ls_compress_ext_name||" file "||ls_file_name||"."||ls_compress_ext_name||" success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_result = FALSE
    DISPLAY "Download "||ls_compress_ext_name||" file "||ls_file_name||"."||ls_compress_ext_name||" File Error ! "
  END TRY  
  
  LET lb_return = lb_result

  RETURN lb_return

END FUNCTION

#下載程式
FUNCTION sadzp050_zip_download_code_zip(p_file_name,p_module_name,p_source_path,p_destination_path,p_zip_ext_name,p_modulefolder)  #20151231 by elena
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_zip_ext_name     STRING,
  p_modulefolder     STRING   #20151231 by elena
DEFINE
  ls_file_name         STRING,
  ls_module_name       STRING,
  ls_source_path       STRING,
  ls_destination_path  STRING,
  ls_zip_ext_name      STRING,
  ls_source_file       STRING,
  ls_destination_file  STRING,
  ls_compress_ext_name STRING,
  lb_result            BOOLEAN
DEFINE
  lb_return BOOLEAN, 
  ls_command STRING 

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name
  LET ls_source_path      = p_source_path        

  #BEGIN: 20151231 by elena p_modulefolder="Y" 下載至模組資料夾
  IF p_modulefolder = "Y" THEN
    LET ls_destination_path = p_destination_path,ls_module_name.ToLowerCase(),"\\"
  ELSE
    LET ls_destination_path = p_destination_path
  END IF
  #END: 20151231 by elena
  LET ls_zip_ext_name = p_zip_ext_name

  #LET ls_compress_ext_name = cs_zip_name_tzc 
  LET ls_compress_ext_name = ls_zip_ext_name 

  LET ls_source_file      = ls_source_path,ls_file_name,".",ls_compress_ext_name
  #LET ls_destination_file = ls_destination_path,ls_file_name,".",ls_compress_ext_name #20151222 by elena
  LET ls_destination_file = ls_destination_path,ls_file_name,".",ls_compress_ext_name

  #新增資料夾  #elena
  LET ls_command = "cmd.exe /C \"mkdir ",ls_destination_path,""
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])

  #將Client端的檔案先作備份
  CALL sadzp050_zip_rename_client_filename(ls_destination_path,ls_file_name,ls_compress_ext_name) RETURNING lb_result
  
  LET lb_result = TRUE
  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY "Download code ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_result = FALSE
    DISPLAY "Download code ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" File Error ! "
  END TRY  

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

#下載G類報表樣板
FUNCTION sadzp050_zip_download_4rp_zip(p_file_name,p_module_name,p_source_path,p_destination_path,p_zip_ext_name,p_modulefolder)  #20151231 by elena add p_modulefolder
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_zip_ext_name     STRING,
  p_modulefolder     STRING  #20151231 by elena
DEFINE
  ls_file_name         STRING,
  ls_module_name       STRING,
  ls_source_path       STRING,
  ls_destination_path  STRING,
  ls_zip_ext_name      STRING,
  ls_source_file       STRING,
  ls_destination_file  STRING,
  ls_compress_ext_name STRING,
  lb_result            BOOLEAN  
DEFINE
  lb_return  BOOLEAN,
  ls_command STRING   #20160108 by elena 

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name
  LET ls_source_path      = p_source_path
  
  ##BEGIN:20151231 by elena 
  #IF p_modulefolder = "Y" THEN
  #  LET ls_destination_path = p_destination_path,ls_module_name.ToLowerCase(),"\\"
  #ELSE        
    LET ls_destination_path = p_destination_path
  #END IF
  ##END:20151231 by elena

  LET ls_zip_ext_name     = p_zip_ext_name

  #LET ls_compress_ext_name = cs_zip_name_tzc 
  LET ls_compress_ext_name = ls_zip_ext_name 

  LET ls_source_file      = ls_source_path,ls_file_name,".",ls_compress_ext_name
  LET ls_destination_file = ls_destination_path,ls_file_name,cs_download_string,".",ls_compress_ext_name  

  LET lb_result = TRUE
  {
  #4rp暫存檔不需做備份
  #將Client端的檔案先作備份
  CALL sadzp050_zip_rename_client_filename(ls_destination_path,ls_file_name,ls_compress_ext_name) RETURNING lb_result
  }

  ##20160108 by elena 新增資料夾
  #IF p_modulefolder="Y" THEN
  #  LET ls_command = "cmd.exe /C \"mkdir ",ls_destination_path,""
  #  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  #END IF

  LET lb_result = TRUE
  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY "Download code ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_result = FALSE
    DISPLAY "Download code ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" File Error ! "
  END TRY  

  LET lb_return = lb_result

  RETURN lb_return

END FUNCTION

#下載F,M,Q,S類規格
FUNCTION sadzp050_zip_download_form_zip(p_file_name,p_module_name,p_source_path,p_destination_path,p_zip_ext_name,p_modulefolder) #20151231 by elena
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_zip_ext_name     STRING,
  p_modulefolder    STRING   #20151231 by elena
DEFINE
  ls_file_name         STRING,
  ls_module_name       STRING,
  ls_source_path       STRING,
  ls_destination_path  STRING,
  ls_zip_ext_name      STRING,
  ls_source_file       STRING,
  ls_destination_file  STRING,
  ls_compress_ext_name STRING,
  lb_result            BOOLEAN
DEFINE
  lb_return  BOOLEAN,
  ls_command STRING   #20160108 by elena

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name
  LET ls_source_path      = p_source_path   

  #BEGIN:20151231 by elena 
  IF p_modulefolder = "Y" THEN
    LET ls_destination_path = p_destination_path,ls_module_name.ToLowerCase(),"\\"
  ELSE     
    LET ls_destination_path = p_destination_path
  END IF
  #END:20151231 by elena
  LET ls_zip_ext_name     = p_zip_ext_name

  #LET ls_compress_ext_name = cs_zip_name_tzc 
  LET ls_compress_ext_name = ls_zip_ext_name 

  LET ls_source_file      = ls_source_path,ls_file_name,".",ls_compress_ext_name
  LET ls_destination_file = ls_destination_path,ls_file_name,".",ls_compress_ext_name

  #20160108 by elena 新增資料夾
  IF p_modulefolder="Y" THEN
    LET ls_command = "cmd.exe /C \"mkdir ",ls_destination_path,""
    CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  END IF

  #將Client端的檔案先作備份
  CALL sadzp050_zip_rename_client_filename(ls_destination_path,ls_file_name,ls_compress_ext_name) RETURNING lb_result
  
  LET lb_result = TRUE
  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY "Download form ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_result = FALSE
    DISPLAY "Download form ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" File Error ! "
  END TRY  

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION


#改為使用rsd (sadzp050_zip_download_rsd_zip)
FUNCTION sadzp050_zip_download_csd_zip(p_file_name,p_module_name,p_source_path,p_destination_path,p_zip_ext_name,p_modulefolder) #20151231 by elena
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_zip_ext_name     STRING,
  P_modulefolder     STRING  #20151231 by elena
DEFINE
  ls_file_name         STRING,
  ls_module_name       STRING,
  ls_source_path       STRING,
  ls_destination_path  STRING,
  ls_zip_ext_name      STRING,
  ls_source_file       STRING,
  ls_destination_file  STRING,
  ls_compress_ext_name STRING,
  lb_result            BOOLEAN 
DEFINE
  lb_return  BOOLEAN,
  ls_command STRING    #20160108 by elena

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name
  LET ls_source_path      = p_source_path     
  
  #BEGIN:20151231 by elena 
  IF p_modulefolder = "Y" THEN
    LET ls_destination_path = p_destination_path,ls_module_name.ToLowerCase(),"\\"
  ELSE   
    LET ls_destination_path = p_destination_path
  END IF
  #END:20151231 by elena
  LET ls_zip_ext_name     = p_zip_ext_name

  #LET ls_compress_ext_name = cs_zip_name_tzc 
  LET ls_compress_ext_name = ls_zip_ext_name 

  LET ls_source_file      = ls_source_path,ls_file_name,".",ls_compress_ext_name
  LET ls_destination_file = ls_destination_path,ls_file_name,".",ls_compress_ext_name  

  #20160108 by elena 新增資料夾
  IF p_modulefolder="Y" THEN
    LET ls_command = "cmd.exe /C \"mkdir ",ls_destination_path,""
    CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  END IF
  
  #將Client端的檔案先作備份
  CALL sadzp050_zip_rename_client_filename(ls_destination_path,ls_file_name,ls_compress_ext_name) RETURNING lb_result
  
  LET lb_result = TRUE
  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY "Download form ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_result = FALSE
    DISPLAY "Download form ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" File Error ! "
  END TRY  

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

#下載 B,G,X,W,Z 類規格
FUNCTION sadzp050_zip_download_rsd_zip(p_file_name,p_module_name,p_source_path,p_destination_path,p_zip_ext_name,p_modulefolder) #20151231 by elena
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_zip_ext_name     STRING,
  p_modulefolder     STRING  #20151231 by elena
DEFINE
  ls_file_name         STRING,
  ls_module_name       STRING,
  ls_source_path       STRING,
  ls_destination_path  STRING,
  ls_zip_ext_name      STRING,
  ls_source_file       STRING,
  ls_destination_file  STRING,
  ls_compress_ext_name STRING,
  lb_result            BOOLEAN
DEFINE
  lb_return  BOOLEAN,  
  ls_command STRING   #20160108 by elena

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name
  LET ls_source_path      = p_source_path     
  
  #BEGIN:20151231 by elena
  IF p_modulefolder = "Y" THEN
    LET ls_destination_path = p_destination_path,ls_module_name.ToLowerCase(),"\\"
  ELSE   
    LET ls_destination_path = p_destination_path
  END IF
  #END:20151231 by elena
  LET ls_zip_ext_name     = p_zip_ext_name

  #LET ls_compress_ext_name = cs_zip_name_tzc 
  LET ls_compress_ext_name = ls_zip_ext_name 

  LET ls_source_file      = ls_source_path,ls_file_name,".",ls_compress_ext_name
  LET ls_destination_file = ls_destination_path,ls_file_name,".",ls_compress_ext_name  

  #20160108 by elena 新增資料夾
  IF p_modulefolder="Y" THEN
    LET ls_command = "cmd.exe /C \"mkdir ",ls_destination_path,""
    CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  END IF

  #將Client端的檔案先作備份
  CALL sadzp050_zip_rename_client_filename(ls_destination_path,ls_file_name,ls_compress_ext_name) RETURNING lb_result
  
  LET lb_result = TRUE
  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY "Download form ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_result = FALSE
    DISPLAY "Download form ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" File Error ! "
  END TRY  

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

#下載基礎資料
FUNCTION sadzp050_zip_download_designer_zip(p_file_name,p_module_name,p_source_path,p_destination_path,p_modulefolder) #20151231 by elena
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_modulefolder     STRING
DEFINE
  ls_file_name         STRING,
  ls_module_name       STRING,
  ls_source_path       STRING,
  ls_destination_path  STRING,
  ls_source_file       STRING,
  ls_destination_file  STRING,
  ls_compress_ext_name STRING,
  lb_result            BOOLEAN 
DEFINE
  lb_return  BOOLEAN,
  ls_command STRING    #20160108 by elena

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name
  LET ls_source_path      = p_source_path       
  
  #BEGIN:20151231 by elena
  IF p_modulefolder = "Y" THEN
    LET ls_destination_path = p_destination_path,ls_module_name.ToLowerCase(),"\\"
  ELSE 
    LET ls_destination_path = p_destination_path
  END IF
  #END:20151231

  LET ls_compress_ext_name = "zip"  

  LET ls_source_file      = ls_source_path,ls_file_name,".",ls_compress_ext_name
  LET ls_destination_file = ls_destination_path,ls_file_name,".",ls_compress_ext_name 

  #20160108 by elena 新增資料夾 
  IF p_modulefolder="Y" THEN
    LET ls_command = "cmd.exe /C \"mkdir ",ls_destination_path,""
    CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  END IF

  #將Client端的檔案先作備份
  CALL sadzp050_zip_rename_client_filename(ls_destination_path,ls_file_name,ls_compress_ext_name) RETURNING lb_result
  
  LET lb_result = TRUE
  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY "Download Designer ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_result = FALSE
    DISPLAY "Download Designer ",ls_compress_ext_name," file "||ls_file_name||"."||ls_compress_ext_name||" File Error ! "
  END TRY  

  LET lb_return = lb_result

  RETURN lb_return

END FUNCTION

#以亂數產出副檔名
FUNCTION sadzp050_zip_gen_random_name()
DEFINE
  lr_randomname RECORD
    segment1 STRING,
    segment2 STRING,
    segment3 STRING,
    segment4 STRING
  END RECORD
DEFINE 
  li_random_value    INTEGER,
  li_max_random_num  INTEGER,
  ls_final_name      STRING,
  ls_GUID            STRING,
  ls_using_format    STRING
DEFINE  
  ls_return  STRING

  {
  LET li_max_random_num = 9999
  LET ls_using_format  = "&&&&"
  
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_randomname.segment1 = li_random_value USING ls_using_format
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_randomname.segment2 = li_random_value USING ls_using_format
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_randomname.segment3 = li_random_value USING ls_using_format
  CALL util.math.rand(li_max_random_num) RETURNING li_random_value
  LET lr_randomname.segment4 = li_random_value USING ls_using_format
  
  LET ls_final_name = lr_randomname.segment1,".",
                      lr_randomname.segment2,".",
                      lr_randomname.segment3,".",
                      lr_randomname.segment4
  }
  
  CALL security.RandomGenerator.CreateUUIDString() RETURNING ls_GUID
  
  LET ls_return = ls_GUID
  
  RETURN ls_return                     
  
END FUNCTION

#161028-00001 begin
FUNCTION sadzp050_zip_get_if_standard_to_customize(p_program_name)
DEFINE
  p_program_name  STRING
DEFINE
  ls_program_name  STRING,
  ls_sql           STRING,
  ls_min_value     VARCHAR(50),
  ls_max_value     VARCHAR(50)
DEFINE  
  lb_return  BOOLEAN

  LET ls_program_name = p_program_name

  #Begin:200215-00009
  LET ls_sql = "select min(dzaf010) min_value,         ",
               "       max(dzaf010) max_value          ",
               "  from dzaf_t                          ",
               " where dzaf001 = '",ls_program_name,"' " 
  #End:200215-00009
                               
  PREPARE lpre_get_if_standard_to_customize FROM ls_sql
  DECLARE lcur_get_if_standard_to_customize CURSOR FOR lpre_get_if_standard_to_customize

  OPEN lcur_get_if_standard_to_customize
  FETCH lcur_get_if_standard_to_customize INTO ls_min_value,ls_max_value
  CLOSE lcur_get_if_standard_to_customize
  
  FREE lpre_get_if_standard_to_customize
  FREE lcur_get_if_standard_to_customize  

  LET lb_return = IIF(ls_min_value <> ls_max_value,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION
#161028-00001 end

#170111-00006 begin
FUNCTION sadzp050_zip_grant_clinet_permission(p_full_name,p_is_directory)
DEFINE
  p_full_name    STRING,
  p_is_directory BOOLEAN
DEFINE
  ls_full_name    STRING,
  lb_is_directory BOOLEAN,
  ls_command      STRING,
  lb_result       BOOLEAN,
  ls_recursive    STRING
DEFINE
  lb_return  BOOLEAN  

  LET ls_full_name = p_full_name
  LET lb_is_directory = p_is_directory

  LET ls_recursive = ""
  IF lb_is_directory THEN
    LET ls_recursive = "/T"
  END IF  

  LET lb_result = TRUE
  
  LET ls_command = "cmd.exe /C \"icacls ",ls_full_name," /grant Everyone:F ",ls_recursive,""
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Grant permission to ",ls_full_name," OK !" ELSE DISPLAY cs_warning_tag,"Grant permission to ",ls_full_name," unsuccess : ",ls_command END IF

  LET lb_return = TRUE

  RETURN lb_return
  
END FUNCTION
#170111-00006 end

#170208-00008 begin
FUNCTION sadzp050_zip_get_dzbi_if_exists(p_program_name)
DEFINE
  p_program_name  STRING
DEFINE
  ls_program_name  STRING,
  ls_sql           STRING,
  li_count         INTEGER
DEFINE  
  lb_return  BOOLEAN

  LET ls_program_name = p_program_name

  #Begin:200215-00009
  LET ls_sql = "select count(1)                           ",
               "  from dzbi_t bi                          ",
               " where bi.dzbi001 = '",ls_program_name,"' "
  #End:200215-00009
                                
  PREPARE lpre_get_dzbi_if_exists FROM ls_sql
  DECLARE lcur_get_dzbi_if_exists CURSOR FOR lpre_get_dzbi_if_exists

  OPEN lcur_get_dzbi_if_exists
  FETCH lcur_get_dzbi_if_exists INTO li_count
  CLOSE lcur_get_dzbi_if_exists
  
  FREE lpre_get_dzbi_if_exists
  FREE lcur_get_dzbi_if_exists  

  LET lb_return = IIF(li_count > 0,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION

FUNCTION sadzp050_zip_get_dzbj_if_exists(p_program_name)
DEFINE
  p_program_name  STRING
DEFINE
  ls_program_name  STRING,
  ls_sql           STRING,
  li_count         INTEGER
DEFINE  
  lb_return  BOOLEAN

  LET ls_program_name = p_program_name

  #Begin:200215-00009
  LET ls_sql = "select count(1)                           ",
               "  from dzbj_t bj                          ",
               " where bj.dzbj007 = '",ls_program_name,"' "
  #End:200215-00009
                                
  PREPARE lpre_get_dzbj_if_exists FROM ls_sql
  DECLARE lcur_get_dzbj_if_exists CURSOR FOR lpre_get_dzbj_if_exists

  OPEN lcur_get_dzbj_if_exists
  FETCH lcur_get_dzbj_if_exists INTO li_count
  CLOSE lcur_get_dzbj_if_exists
  
  FREE lpre_get_dzbj_if_exists
  FREE lcur_get_dzbj_if_exists  

  LET lb_return = IIF(li_count > 0,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION
#170208-00008 end


#170124-00011 begin
FUNCTION sadzp050_zip_delete_4rp_files(p_file_name,p_from_path,p_template_list)
DEFINE 
  p_file_name     STRING,
  p_from_path     STRING,
 #p_to_path       STRING,
  p_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R
DEFINE
  ls_file_name      STRING,
  ls_from_path      STRING,
 #ls_to_path        STRING,
  lo_template_list  DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  ls_src_file       STRING,
  ls_dst_file       STRING,
  lb_delete_result    BOOLEAN,
  li_tple_cnt       INTEGER,
  li_frp_cnt        INTEGER,
  li_tple_cnt_all   INTEGER,
  li_frp_cnt_all    INTEGER,
  ls_component_name STRING,
  ls_4rp_name       STRING,
  ls_separator      STRING,
  ls_err_code       STRING,
  ls_err_msg        STRING,
  li_lang_cnt       INTEGER,
  lo_lang_arr       DYNAMIC ARRAY OF T_LANGUAGE_TYPE
DEFINE
  ls_return STRING,
  lb_return BOOLEAN  
DEFINE ls_cmd       STRING

  LET ls_file_name     = p_file_name
  LET ls_from_path     = p_from_path
 #LET ls_to_path       = p_to_path
  LET lo_template_list = p_template_list

  LET ls_separator = os.Path.separator()
  LET lb_delete_result = TRUE
  LET lb_return      = TRUE
  
  CALL sadzp050_zip_get_lang_type_list() RETURNING lo_lang_arr

  LET li_tple_cnt_all = lo_template_list.getLength()
  FOR li_tple_cnt = 1 TO li_tple_cnt_all
    LET ls_component_name = lo_template_list[li_tple_cnt].tl_COMPONENT
    IF ls_component_name = ls_file_name THEN 
    
      #Delete 4RP File
      LET li_frp_cnt_all = lo_template_list[li_tple_cnt].FRP_LIST.getLength()
      #刪除各語系的4rp
      FOR li_lang_cnt = 1 TO lo_lang_arr.getLength()
        FOR li_frp_cnt = 1 TO li_frp_cnt_all 
          LET ls_4rp_name = lo_template_list[li_tple_cnt].FRP_LIST[li_frp_cnt].fl_NAME

         #LET ls_src_file = ls_from_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".4rp"
         #LET ls_dst_file = ls_to_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".4rp"
          LET ls_src_file = ls_from_path,ls_separator,lo_lang_arr[li_lang_cnt],ls_separator,ls_4rp_name,".*"
          
          LET ls_cmd = "rm -rf ",ls_src_file
          --DISPLAY "[4rp Source]",ls_cmd
          RUN ls_cmd
          --CALL os.Path.delete(ls_src_file) RETURNING lb_delete_result
          --IF NOT lb_delete_result THEN GOTO _return END IF -- 之後要取消
        END FOR
      END FOR 
      LET lb_delete_result = TRUE -- 暫時設為 True, 之後要拿掉
      
    END IF 
  END FOR 

  LABEL _return:
  
  IF (NOT lb_delete_result) THEN
    DISPLAY cs_error_tag," Delete file from '",ls_src_file,"'"
    LET ls_err_code = "adz-00953"
    LET ls_err_msg  = ls_src_file
    CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)

    LET lb_return = lb_delete_result
    
  END IF   
    
  RETURN lb_return

END FUNCTION
#170124-00011 end

#170208-00008 begin
FUNCTION sadzp050_zip_get_standard_module_name(p_src_module_name)
DEFINE
  p_src_module_name  STRING
DEFINE
  ls_return          STRING,
  ls_sql             STRING,
  ls_src_module_name STRING,
  ls_dst_module_name VARCHAR(20)

  LET ls_src_module_name = p_src_module_name.toUpperCase()  #180920-00010

  #Begin:200215-00009
  LET ls_sql = "select gzzj003                            ",
               "  from gzzj_t                             ",
               " where gzzj001 = '",ls_src_module_name,"' " 
  #End:200215-00009
  
  PREPARE lpre_get_standard_module_name FROM ls_sql
  DECLARE lcur_get_standard_module_name CURSOR FOR lpre_get_standard_module_name
  OPEN lcur_get_standard_module_name
  FETCH lcur_get_standard_module_name INTO ls_dst_module_name
  CLOSE lcur_get_standard_module_name
  FREE lcur_get_standard_module_name
  FREE lpre_get_standard_module_name

  LET ls_return = NVL(ls_dst_module_name,ls_src_module_name)
  
  RETURN ls_return
  
END FUNCTION

FUNCTION sadzp050_zip_get_if_source_file_exists(p_program_name,p_module_name)
DEFINE
  p_program_name  STRING,
  p_module_name   STRING
DEFINE
  ls_program_name  VARCHAR(100),
  ls_module_name   STRING,
  ls_full_path     STRING,
  ls_separator     STRING,
  ls_user_name     STRING, #180427-00055
  ls_dgenv         STRING, #170208-00008
  ls_topind        STRING, #170208-00008
  ls_src_prog_name VARCHAR(100),
  ls_orig_4gl_path STRING, #170504-00039
  lb_result        BOOLEAN, #170504-00039
  ls_std_mod_name  STRING #180801-00013#2 
DEFINE
  lb_return  BOOLEAN  

  LET ls_separator = os.Path.separator()
  LET lb_return = TRUE

  LET ls_program_name = p_program_name
  LET ls_module_name  = p_module_name

  LET ls_std_mod_name = sadzp050_zip_get_standard_module_name(ls_module_name) #180801-00013#2

  LET ls_user_name = g_account #180427-00055
  LET ls_dgenv     = FGL_GETENV("DGENV") #170208-00008
  LET ls_topind    = FGL_GETENV("TOPIND") #170208-00008

  DISPLAY cs_message_tag,"TOPIND : ",ls_topind
  DISPLAY cs_message_tag,"DGENV : ",ls_dgenv
  
  DISPLAY cs_message_tag,"Current program : ",ls_program_name
  LET ls_src_prog_name = ls_program_name  
  #行業主機
  IF (ls_topind <> "sd") AND (ls_dgenv <> "c") THEN
    CALL sadzp050_zip_get_standard_prog_name(ls_program_name) RETURNING ls_src_prog_name
  END IF
  DISPLAY cs_message_tag,"Standard program : ",ls_src_prog_name
  
  LET ls_full_path = FGL_GETENV(ls_std_mod_name.toUpperCase()),ls_separator,"4gl",ls_separator,ls_src_prog_name,cs_4gl_src_ext #180801-00013#2
  DISPLAY cs_message_tag,"Standard program 4gl path : ",ls_full_path
  DISPLAY cs_message_tag,"Check standard program 4gl if exists : ",IIF(os.Path.exists(ls_full_path),"YES","NO")

  #170504-00039 begin
  IF NOT os.Path.exists(ls_full_path) THEN
    #180427-00055 begin
    IF ((ls_DGENV = cs_dgenv_standard) AND (ls_user_name <> cs_topstd_user_name)) THEN 
      LET lb_return = FALSE
    ELSE
    #180427-00055 end
      LET ls_orig_4gl_path = FGL_GETENV(ls_std_mod_name.toUpperCase()),ls_separator,"4gl",ls_separator,ls_src_prog_name,cs_orig_4gl_ext #180801-00013#2
      IF os.Path.exists(ls_orig_4gl_path) THEN
        CALL sadzp050_zip_check_file_if_writable(ls_orig_4gl_path) RETURNING lb_result #20210517
        CALL os.Path.copy(ls_orig_4gl_path,ls_full_path) RETURNING lb_result
        DISPLAY cs_message_tag,"Standard program 4gl not found, copy from '",ls_orig_4gl_path,"' to '",ls_full_path,"' : ",IIF(lb_result,"SUCCESS","FAIL")
      END IF
    END IF #180427-00055 
  END IF
  #170504-00039 end
  
  IF NOT os.Path.exists(ls_full_path) THEN
    LET lb_return = FALSE
  END IF

  RETURN lb_return  
  
END FUNCTION
#170208-00008 end

#170307-00058 begin
FUNCTION sadzp050_zip_get_program_ind_type(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_sql       STRING,
  ls_prog_name STRING,
  ls_ind_type  VARCHAR(20)
DEFINE
  ls_return STRING

  LET ls_prog_name = p_prog_name

  #Begin:200215-00009
  LET ls_sql = "select za.gzza015 ind_type          ",
               "  from gzza_t za                    ",
               " where gzza001 = '",ls_prog_name,"' ",
               "union                               ",
               "select de.gzde009 ind_type          ",
               "  from gzde_t de                    ",
               " where gzde001 = '",ls_prog_name,"' ",
               "union                               ",
               "select gzja006 ind_type             ",
               "  from gzja_t ja                    ",
               " where gzja001 = '",ls_prog_name,"' ",
               "union                               ",
               "select dzca007 ind_type             ",
               "  from dzca_t ca                    ",
               " where dzca001 = '",ls_prog_name,"' "
  #End:200215-00009

  PREPARE lpre_get_program_ind_type FROM ls_sql
  DECLARE lcur_get_program_ind_type CURSOR FOR lpre_get_program_ind_type
  OPEN lcur_get_program_ind_type
  FETCH lcur_get_program_ind_type INTO ls_ind_type
  CLOSE lcur_get_program_ind_type
  FREE lcur_get_program_ind_type
  FREE lpre_get_program_ind_type

  LET ls_return = NVL(ls_ind_type,cs_industry_type_standard)
  
  RETURN ls_return
  
END FUNCTION

FUNCTION sadzp050_zip_get_standard_prog_name(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name      VARCHAR(100),
  ls_src_prog_name  VARCHAR(100),
  ls_spec_type      STRING #170725-00043
DEFINE
  ls_return  STRING
  
  LET ls_prog_name = p_prog_name   

  #170725-00043 begin
  LET ls_spec_type = cl_chk_spec_type(ls_prog_name)
  #170725-00043 end

  #170725-00043 begin
  IF (ls_spec_type = "B") OR (ls_spec_type = "S") THEN 
    SELECT DZAS003
      INTO ls_src_prog_name
      FROM DZAS_T
     WHERE DZAS001 = ls_prog_name
  ELSE 
  #170725-00043 end
    SELECT GZZB003
      INTO ls_src_prog_name
      FROM GZZB_T
     WHERE GZZB001 = ls_prog_name
  END IF #170725-00043  

  #170725-00043 begin
  DISPLAY cs_message_tag,"Spec type : '",ls_spec_type,"' Standard progman name : '",ls_src_prog_name,"'"
  #170725-00043 end

  LET ls_return = ls_src_prog_name

  RETURN ls_return
  
END FUNCTION
#170307-00058 end

#170626-00037 begin
FUNCTION sadzp050_zip_gen_header_file(p_file_name,p_file_type)
DEFINE
  p_file_name  STRING,
  p_file_type  STRING
DEFINE
  ls_file_name     STRING,
  ls_file_type     STRING,
  lo_channel_read  base.Channel,
  lo_str_buf       base.StringBuffer,
  lb_result        BOOLEAN,
  ls_text          STRING,
  ls_text_line     STRING,
  ls_xml_tag       STRING,
  ls_xml_full      STRING,
  li_rec_cnt       INTEGER,
  li_loop          INTEGER
DEFINE
  lb_return  BOOLEAN  
  
  LET ls_file_name  = p_file_name
  LET ls_file_type  = p_file_type
  
  LET lb_return = TRUE
  LET lb_result = TRUE

  LET lo_channel_read = base.Channel.create()
  TRY 
    CALL lo_channel_read.openFile(ls_file_name,"r")
  CATCH
    LET lb_result = FALSE
    DISPLAY cs_error_tag,"Open file ",ls_file_name," fault !!"
  END TRY  

  IF lb_result THEN
    LET li_rec_cnt = 1 
    LET lo_str_buf = base.StringBuffer.create()
    CALL lo_str_buf.clear()

    #只抓前兩行
    FOR li_loop = 1 TO 2
      LET ls_text = lo_channel_read.readLine()
      LET ls_text_line = ls_text.Trim(),"\n"

      CALL lo_str_buf.append(ls_text_line)
      LET li_rec_cnt = li_rec_cnt + 1

    END FOR

    #並將第二行的 tag 加上結尾符號
    LET ls_xml_tag = "</",ls_text_line.subString(ls_text_line.getIndexOf("<",1)+1,ls_text_line.getIndexOf(" ",1)-1),">"
    CALL lo_str_buf.append(ls_xml_tag)

    DISPLAY cs_message_tag,"Regen head file : ",ls_file_name
    #LET ls_xml_full = lo_str_buf.toString() #170626-00037 暫時只產生空檔
    LET ls_xml_full = ""
    CALL sadzp050_zip_write_file(ls_file_name,ls_xml_full) RETURNING lb_result
    
  END IF
  
  CALL lo_channel_read.close()

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

FUNCTION sadzp050_zip_write_file(p_FileName,p_LineString)
DEFINE
  p_FileName   STRING,
  p_LineString STRING
DEFINE   
  ls_file_name      STRING,
  ls_LineString     STRING,
  lo_channel_write  base.Channel,
  lb_success        BOOLEAN

  LET ls_file_name  = p_FileName
  LET ls_LineString = p_LineString

  LET lb_success = TRUE
  
  LET  lo_channel_write = base.Channel.create()
  CALL lo_channel_write.setDelimiter("")

  TRY
    CALL lo_channel_write.openFile(ls_file_name, "w" )
    CALL lo_channel_write.write(ls_LineString)
    CALL lo_channel_write.close()
    DISPLAY cs_success_tag,"XML '",ls_file_name,"' generate successed !!"
  CATCH
    LET lb_success = FALSE
    DISPLAY cs_error_tag,"XML '",ls_file_name,"' generate failed !!"
  END TRY  

  RETURN lb_success
  
END FUNCTION

FUNCTION sadzp050_zip_gen_4fd_merge_file(p_prog_name,p_xml_filename)
DEFINE
  p_prog_name    STRING,
  p_xml_filename STRING
DEFINE
  lo_4fd_merge RECORD
                 node_name     VARCHAR(50),
                 node_type     VARCHAR(50)
               END RECORD
DEFINE 
  ls_prog_name      STRING,
  ls_xml_filename   STRING,
  ls_sql            STRING,
  ls_tdt_name       STRING,
  lb_result         BOOLEAN, 
  ls_xml_contents   STRING,
  lo_xml_documents  om.DomDocument,
  lo_xml_elements   om.DomNode,
  lo_xml_domnode    om.DomNode
DEFINE
  lb_return  BOOLEAN
  
  LET ls_prog_name    = p_prog_name
  LET ls_xml_filename = p_xml_filename

  
  #Begin:200215-00009
  LET ls_sql = "select aw.dzaw002, aw.dzaw003          ",
               "  from dzaw_t aw                       ",
               " where aw.dzaw001 = '",ls_prog_name,"' ",
               " order by aw.dzaw002, aw.dzaw003       "
  #End:200215-00009
  
  PREPARE lpre_gen_4fd_merge_file FROM ls_sql
  DECLARE lcur_gen_4fd_merge_file CURSOR FOR lpre_gen_4fd_merge_file

  LET lo_xml_documents = om.DomDocument.create("spec")
  LET lo_xml_elements  = lo_xml_documents.getDocumentElement()
  CALL lo_xml_elements.setAttribute("prog",ls_prog_name)
  
  OPEN lcur_gen_4fd_merge_file
  FOREACH lcur_gen_4fd_merge_file INTO lo_4fd_merge.*
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    LET lo_xml_domnode = lo_xml_elements.createChild("field")

    CALL lo_xml_domnode.setAttribute("name",lo_4fd_merge.node_name)
    CALL lo_xml_domnode.setAttribute("type",lo_4fd_merge.node_type)

  END FOREACH
  CLOSE lcur_gen_4fd_merge_file
  
  FREE lpre_gen_4fd_merge_file
  FREE lcur_gen_4fd_merge_file

  LET ls_xml_contents = lo_xml_elements.toString()
  CALL sadzp050_zip_write_file(ls_xml_filename, ls_xml_contents) RETURNING lb_result

  LET lb_return = lb_result

  RETURN lb_return  
  
END FUNCTION

#170626-00037 end

#170725-00043 begin
FUNCTION sadzp050_zip_get_ind_std_prog_contrast(p_prog_name)
DEFINE
  p_prog_name STRING
DEFINE
  ls_prog_name VARCHAR(100),
  ls_ind_prod  VARCHAR(100),  
  ls_std_prod  VARCHAR(100),
  ls_spec_type STRING
DEFINE
  ls_ind_return STRING,  
  ls_std_return STRING

  LET ls_prog_name = p_prog_name

  TRY 
    LET ls_spec_type = cl_chk_spec_type(ls_prog_name)
    
    IF (ls_spec_type = "B") OR (ls_spec_type = "S") THEN 
      SELECT DZAS001,DZAS003
        INTO ls_ind_prod,ls_std_prod
        FROM DZAS_T
       WHERE DZAS001 = ls_prog_name
    ELSE
      SELECT GZZB001,GZZB003
        INTO ls_ind_prod,ls_std_prod
        FROM GZZB_T
       WHERE GZZB001 = ls_prog_name
    END IF   
  CATCH
    LET ls_ind_prod = ls_prog_name
    LET ls_std_prod = ls_prog_name
  END TRY 

  LET ls_ind_return = ls_ind_prod CLIPPED
  LET ls_std_return = ls_std_prod CLIPPED

  RETURN ls_ind_return,ls_std_return  

END FUNCTION
#170725-00043 end

#180418-00019 begin
FUNCTION sadzp050_zip_gen_std_program_tap_file(p_prog_name)
DEFINE
  p_prog_name STRING
DEFINE
  ls_prog_name       STRING,
  ls_ind_prog        STRING,
  ls_std_prog        STRING,
  ls_spec_type       STRING,
  ls_std_prog_name   STRING,
  ls_std_module_name STRING,
  ls_std_version     STRING,
  ls_run_cmd         STRING,
  ls_message         STRING,
  lb_result          BOOLEAN,
  lo_DZAF_T          T_DZAF_T
DEFINE
  lb_return BOOLEAN  

  LET ls_prog_name = p_prog_name  
  LET ls_spec_type = cl_chk_spec_type(ls_prog_name)
  LET lb_result = TRUE
  
  CALL sadzp050_zip_get_ind_std_prog_contrast(ls_prog_name) RETURNING ls_ind_prog,ls_std_prog
  CALL sadzp050_zip_get_current_version(ls_std_prog,ls_spec_type,cs_dgenv_standard) RETURNING lo_DZAF_T.*
  LET ls_std_prog_name   = lo_DZAF_T.DZAF001
  LET ls_std_module_name = lo_DZAF_T.DZAF006
  LET ls_std_version     = lo_DZAF_T.DZAF004
  
  DISPLAY cs_message_tag,"Generate stantard tap file."
  LET ls_run_cmd = "r.r adzp110 '",ls_std_prog_name,"' '",ls_std_module_name.toLowerCase(),"' '",ls_std_version,"' '' '' '",ls_spec_type,"' '",cs_dgenv_standard,"'"
  LET ls_message = ls_run_cmd
  DISPLAY cs_command_tag,ls_message
  
  CALL cl_cmdrun_openpipe("r.r adzp110",ls_run_cmd,FALSE) RETURNING lb_result,ls_message
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
  END IF 

  LET lb_return = lb_result

  RETURN lb_return

END FUNCTION

FUNCTION sadzp050_zip_get_current_version(p_program,p_spec_type,p_dgenv)
DEFINE
  p_program   STRING,
  p_spec_type STRING,
  p_dgenv     STRING
DEFINE 
  ls_program     STRING,
  ls_spec_type   STRING,
  ls_dgenv       STRING,
  lo_curr_DZAF_T T_DZAF_T
DEFINE
  lo_return T_DZAF_T

  LET ls_program   = p_program
  LET ls_spec_type = p_spec_type
  LET ls_dgenv     = p_dgenv

  #取得現今DZAF的資料
  LET lo_curr_DZAF_T.DZAF001 = ls_program
  LET lo_curr_DZAF_T.DZAF005 = ls_spec_type
  LET lo_curr_DZAF_T.DZAF010 = ls_dgenv
  
  CALL sadzp200_ver_get_curr_ver_info(lo_curr_DZAF_T.*) RETURNING lo_curr_DZAF_T.*

  LET lo_return.* = lo_curr_DZAF_T.*

  RETURN lo_return.*  
  
END FUNCTION 

#180418-00019 end

#180801-00013#2 begin
FUNCTION sadzp050_zip_get_4gl_from_product_center(p_download_type,p_module_name,p_prog_name,p_cloud_login_name,p_cloud_login_passwd) #180913-00035
DEFINE
  p_download_type      STRING, #190116-00076
  p_module_name        STRING,
  p_prog_name          STRING,
  p_cloud_login_name   STRING, #180913-00035
  p_cloud_login_passwd STRING  #180913-00035
DEFINE
  ls_download_type      STRING, #190116-00076
  ls_module_name        STRING,
  ls_prog_name          STRING,
  ls_cloud_login_name   STRING, #180913-00035
  ls_cloud_login_passwd STRING, #180913-00035
  ls_ext_type           STRING, #190116-00076
  lo_adzp400_result     T_ADZP400_RESULT,
  ls_pwd                STRING,
  lb_result             BOOLEAN,
  lb_chdir              BOOLEAN, 
  ls_4gl_name           STRING,
  ls_err_msg            STRING,
  ls_dl_path            STRING,
  ls_dl_name            STRING
DEFINE
  lb_return  BOOLEAN,
  ls_return  STRING  

  LET ls_download_type      = p_download_type #190116-00076
  LET ls_module_name        = p_module_name
  LET ls_prog_name          = p_prog_name
  LET ls_cloud_login_name   = p_cloud_login_name   #180913-00035
  LET ls_cloud_login_passwd = p_cloud_login_passwd #180913-00035

  LET ls_ext_type = IIF(ls_download_type==cs_download_type_spec,'4fd',IIF(p_download_type==cs_download_type_code,"4gl",NULL)) #190116-00076
  
  LET ls_pwd = os.Path.pwd()
  LET lb_return = TRUE
  LET ls_return = NULL
  LET lb_result = TRUE

  CALL sadzp050_zip_run_adzp400_get_4gl_package(ls_ext_type,ls_module_name,ls_prog_name,ls_cloud_login_name,ls_cloud_login_passwd) RETURNING lo_adzp400_result.*  #180913-00035 #190116-00076
  IF lo_adzp400_result.ar_result THEN
    CALL sadzp050_zip_untar_4gl_package(lo_adzp400_result.ar_success) RETURNING lb_result,ls_4gl_name,ls_err_msg
    DISPLAY IIF(lb_result,cs_success_tag,cs_error_tag),IIF(lb_result,ls_4gl_name,ls_err_msg)
  ELSE
    LET lb_result = lo_adzp400_result.ar_result
    DISPLAY cs_error_tag,lo_adzp400_result.ar_error
  END IF

  CALL os.Path.chdir(ls_pwd) RETURNING lb_chdir

  LET lb_return = lb_result
  LET ls_return = ls_4gl_name

  RETURN lb_return,ls_return
  
END FUNCTION

FUNCTION sadzp050_zip_run_adzp400_get_4gl_package(p_ext_type,p_module_name,p_prog_name,p_cloud_login_name,p_cloud_login_passwd) #180913-00035
DEFINE
  p_ext_type            STRING, #190116-00076 
  p_module_name         STRING,
  p_prog_name           STRING,
  p_cloud_login_name    STRING, #180913-00035
  p_cloud_login_passwd  STRING  #180913-00035
DEFINE 
  ls_ext_type           STRING, #190116-00076
  ls_module_name        STRING,
  ls_prog_name          STRING,
  ls_cloud_login_name   STRING, #180913-00035
  ls_cloud_login_passwd STRING, #180913-00035
  ls_pwd                STRING,
  lch_pipe              base.Channel,
  ls_tmp                STRING,
  ls_cmd                STRING,
  lb_result             BOOLEAN,
  lo_adzp400_result     T_ADZP400_RESULT
DEFINE
  lo_return  T_ADZP400_RESULT  

  LET ls_ext_type           = p_ext_type #190116-00076
  LET ls_module_name        = p_module_name.toUpperCase()
  LET ls_prog_name          = p_prog_name.toLowerCase()
  LET ls_cloud_login_name   = p_cloud_login_name   #180913-00035
  LET ls_cloud_login_passwd = p_cloud_login_passwd #180913-00035

  LET ls_pwd = os.Path.pwd()
  INITIALIZE lo_adzp400_result TO NULL
  LET lo_adzp400_result.ar_result = TRUE
  
  LET lch_pipe = base.Channel.create()
  LET ls_cmd = "r.r adzp400"," -PTYPE '",ls_ext_type,"' -M '",ls_module_name,"' -P '",ls_prog_name,"' -LNAME '",ls_cloud_login_name,"' -LPASSWD '",ls_cloud_login_passwd,"'" #190116-00076
  DISPLAY cs_command_tag,ls_cmd.subString(1,ls_cmd.getIndexOf("-LPASSWD",1)-1)
  CALL lch_pipe.openPipe(ls_cmd, "r")

  WHILE lch_pipe.read(ls_tmp)
    CASE
      WHEN ls_tmp.subString(1,cs_adzp400_message_tag.getLength()) = cs_adzp400_message_tag
        LET lo_adzp400_result.ar_message = ls_tmp.subString(cs_adzp400_message_tag.getLength()+1,ls_tmp.getLength()) 
      WHEN ls_tmp.subString(1,cs_adzp400_error_tag.getLength()) = cs_adzp400_error_tag 
        LET lo_adzp400_result.ar_error = ls_tmp.subString(cs_adzp400_error_tag.getLength()+1,ls_tmp.getLength()) 
      WHEN ls_tmp.subString(1,cs_error_tag.getLength()) = cs_error_tag 
        LET lo_adzp400_result.ar_error = ls_tmp.subString(cs_error_tag.getLength()+1,ls_tmp.getLength()) 
      WHEN ls_tmp.subString(1,cs_adzp400_success_tag.getLength()) = cs_adzp400_success_tag 
        LET lo_adzp400_result.ar_success = ls_tmp.subString(cs_adzp400_success_tag.getLength()+1,ls_tmp.getLength()) 
    END CASE 
  END WHILE

  LET lo_adzp400_result.ar_result = IIF(lo_adzp400_result.ar_error IS NULL,TRUE,FALSE)
  
  CALL lch_pipe.close()
  CALL os.Path.chdir(ls_pwd) RETURNING lb_result

  LET lo_return.* = lo_adzp400_result.*
  
  RETURN lo_return.*
  
END FUNCTION

FUNCTION sadzp050_zip_untar_4gl_package(p_full_path)
DEFINE
  p_full_path STRING
DEFINE 
  ls_full_path STRING,
  ls_pwd       STRING,
  lch_pipe     base.Channel,
  ls_tmp       STRING,
  ls_cmd       STRING,
  ls_dl_path   STRING,
  ls_dl_name   STRING,
  ls_message   STRING,
  lb_result    BOOLEAN
DEFINE
  lb_return     BOOLEAN,
  ls_rtn_path   STRING,
  ls_rtn_errmsg STRING  

  LET ls_full_path = p_full_path

  LET lb_return = TRUE
  LET ls_rtn_path = NULL
  LET ls_rtn_errmsg = NULL

  LET ls_pwd = os.Path.pwd()

  LET ls_dl_path = os.Path.dirName(ls_full_path)
  LET ls_dl_name = os.Path.basename(ls_full_path)
  CALL os.Path.chdir(ls_dl_path) RETURNING lb_result
  
  LET lch_pipe = base.Channel.create()

  IF os.Path.exists(ls_dl_name) AND (NOT os.Path.isDirectory(ls_dl_name)) THEN 
    -- Untar 4gl
    LET ls_cmd = "tar zxvf '",ls_dl_name,"'"
    CALL lch_pipe.openPipe(ls_cmd, "r")
    WHILE lch_pipe.read(ls_tmp)
      LET ls_message = ls_tmp.toLowerCase()
      IF ls_message.getIndexOf('error',1) > 0 THEN
        LET ls_tmp = NULL
        LET ls_rtn_errmsg = ls_tmp
        LET lb_return = FALSE
        EXIT WHILE 
      END IF
    END WHILE
  ELSE
    LET lb_return = FALSE
  END IF  
  IF lb_return THEN 
    LET ls_rtn_path = os.Path.join(ls_dl_path,ls_tmp.trim())
  END IF  
  CALL lch_pipe.close()
  
  CALL os.Path.chdir(ls_pwd) RETURNING lb_result
  
  RETURN lb_return,ls_rtn_path,ls_rtn_errmsg
  
END FUNCTION

FUNCTION sadzp050_zip_check_program_exists(p_program_name)
DEFINE
  p_program_name  STRING
DEFINE
  ls_program_name STRING,
  ls_sql          STRING,
  ls_prog_path    STRING,  #180913-00035
  lb_file_exists  BOOLEAN, #180913-00035
  li_rec_count    INTEGER
DEFINE
  lb_return  BOOLEAN

  LET ls_program_name = p_program_name.toLowerCase()

  LET li_rec_count = 0

  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                           ",
               "  from gzza_t za                          ",
               " where 1=1                                ",
               "   and za.gzza001 = '",ls_program_name,"' "
  #End:200215-00009
 
  PREPARE lpre_check_program_exists FROM ls_sql
  DECLARE lcur_check_program_exists CURSOR FOR lpre_check_program_exists
  OPEN lcur_check_program_exists
  FETCH lcur_check_program_exists INTO li_rec_count
  CLOSE lcur_check_program_exists
  FREE lcur_check_program_exists
  FREE lpre_check_program_exists

  #180913-00035 begin
  LET ls_prog_path = os.Path.join(os.Path.join(FGL_GETENV("ADZ"),"42m"),"adz_"||ls_program_name.toLowerCase()),".42m" #190529-00028
  LET lb_file_exists = FALSE
  IF os.Path.exists(ls_prog_path) AND NOT os.Path.isDirectory(ls_prog_path) THEN 
    LET lb_file_exists = TRUE
  END IF 
  #180913-00035 end
  
  LET lb_return = IIF((li_rec_count==0 OR (NOT lb_file_exists)),FALSE,TRUE)
  
  RETURN lb_return
  
END FUNCTION
#180801-00013#2 end

#180803-00013 begin
FUNCTION sadzp050_write_csv_file(p_file_name,p_text_string)
DEFINE
  p_file_name   STRING,
  p_text_string STRING
DEFINE   
  ls_file_name      STRING,
  ls_text_string    STRING,
  lo_channel_write  base.Channel,
  lb_success        BOOLEAN

  LET ls_file_name  = p_file_name
  LET ls_text_string = p_text_string

  LET lb_success = TRUE
  
  LET  lo_channel_write = base.Channel.create()
  CALL lo_channel_write.setDelimiter("")

  TRY
    CALL lo_channel_write.openFile(ls_file_name, "w")
    CALL lo_channel_write.write(ls_text_string)
    CALL lo_channel_write.close()
  CATCH
    LET lb_success = FALSE
  END TRY  

  RETURN lb_success
  
END FUNCTION

FUNCTION sadzp050_download_file(p_export_path,p_export_name,p_lang)
DEFINE
  p_export_path  STRING,
  p_export_name  STRING,
  p_lang         STRING
DEFINE
  ls_export_path         STRING,
  ls_export_name         STRING,
  ls_lang                STRING,
  lo_file_dialog         T_FILE_DIALOG, 
  lo_PUT_GET_FILE_PARA   T_PUT_GET_FILE_PARA,
  ls_client_path  STRING,
  ls_export_desc  STRING, 
  ls_export_title STRING,
  lb_result       BOOLEAN
DEFINE
  lb_return BOOLEAN,
  ls_return STRING

  LET ls_export_path = p_export_path
  LET ls_export_name = p_export_name
  LET ls_lang        = p_lang

  LET lb_result = TRUE  
  LET lb_return = FALSE
  LET ls_return = ""
  
  CALL sadzp000_msg_get_message('adz-00224',ls_lang) RETURNING ls_export_desc -- 匯出檔
  CALL sadzp000_msg_get_message('adz-00225',ls_lang) RETURNING ls_export_title -- 儲存匯出檔
  CALL sadzp050_dlg_set_dialog_parameter(ls_export_path,ls_export_desc,"*.csv",ls_export_title) RETURNING lo_file_dialog.*
  CALL sadzp050_dlg_save_dir_dialog(lo_file_dialog.*) RETURNING ls_client_path
  CALL sadzp050_set_csv_download_file_parameter(ls_export_path,ls_export_name,ls_client_path,ls_export_name) RETURNING lo_PUT_GET_FILE_PARA.*
  IF NVL(lo_PUT_GET_FILE_PARA.CLIENT_FILE_PATH,cs_null_default) <> cs_null_default THEN
    CALL sadzp050_save_csv_to_client(lo_PUT_GET_FILE_PARA.*) RETURNING lb_result
    LET ls_return = os.Path.join(ls_client_path,ls_export_name)
  ELSE
    LET lb_result = FALSE
  END IF

  LET lb_return = lb_result

  RETURN lb_return,ls_return

END FUNCTION  

FUNCTION sadzp050_dlg_set_dialog_parameter(p_param1,p_param2,p_param3,p_param4)
DEFINE
  p_param1,p_param2,p_param3,p_param4 STRING
DEFINE
  lo_open_dialog T_FILE_DIALOG
DEFINE
  lo_return T_FILE_DIALOG

  LET lo_open_dialog.PATH       = p_param1
  LET lo_open_dialog.TYPE_DESC  = p_param2
  LET lo_open_dialog.TYPE_LIST  = p_param3
  LET lo_open_dialog.CAPTION    = p_param4
  
  LET lo_return.* = lo_open_dialog.*

  RETURN lo_return.*
  
END FUNCTION 

FUNCTION sadzp050_dlg_save_dir_dialog(p_save_dialog)
DEFINE
  p_save_dialog T_FILE_DIALOG
DEFINE
  ls_rtn_name STRING   
DEFINE
  ls_return STRING   

  CALL ui.interface.frontCall("standard","opendir",[p_save_dialog.PATH,p_save_dialog.CAPTION],[ls_rtn_name])

  LET ls_return = ls_rtn_name

  RETURN ls_return
  
END FUNCTION  

FUNCTION sadzp050_set_csv_download_file_parameter(p_param1,p_param2,p_param3,p_param4)
DEFINE 
  p_param1,p_param2,p_param3,p_param4 STRING 
DEFINE
  lo_parameter T_PUT_GET_FILE_PARA
DEFINE
  lo_return  T_PUT_GET_FILE_PARA

  #Source
  LET lo_parameter.SERVER_FILE_PATH = p_param1   
  LET lo_parameter.SERVER_FILE_NAME = p_param2
  #Destination  
  LET lo_parameter.CLIENT_FILE_PATH = p_param3   
  LET lo_parameter.CLIENT_FILE_NAME = p_param4   

  LET lo_return.* = lo_parameter.*

  RETURN lo_return.*  

END FUNCTION

FUNCTION sadzp050_save_csv_to_client(mo_parameter)
DEFINE
  mo_parameter T_PUT_GET_FILE_PARA
DEFINE
  lo_parameter    T_PUT_GET_FILE_PARA,
  ls_source       STRING,
  ls_destination  STRING,
  ls_os_separator STRING
DEFINE
  lb_return BOOLEAN  

  LET lo_parameter.* = mo_parameter.*
  LET lb_return = TRUE

  #取得作業系統的分隔符號
  CALL os.Path.separator() RETURNING ls_os_separator 

  LET ls_source      = lo_parameter.SERVER_FILE_PATH,ls_os_separator,lo_parameter.SERVER_FILE_NAME
  LET ls_destination = lo_parameter.CLIENT_FILE_PATH,ls_os_separator,lo_parameter.CLIENT_FILE_NAME

  DISPLAY cs_information_tag,"Source File : ",ls_source
  DISPLAY cs_information_tag,"Destination File : ",ls_destination 

  TRY 
    CALL FGL_PUTFILE(ls_source,ls_destination)
  CATCH
    LET lb_return = FALSE 
  END TRY  

  RETURN lb_return
  
END FUNCTION

FUNCTION sadzp050_get_datetime_string()
DEFINE
  lo_today  base.StringBuffer,
  ls_today  STRING
DEFINE
  ls_return  STRING  

  LET lo_today = base.StringBuffer.create()

  &ifndef DEBUG
    LET ls_today = cl_get_current()
  &else
    LET ls_today = CURRENT YEAR TO SECOND
  &endif

  CALL lo_today.append(ls_today)
  CALL lo_today.replace("-","",0)
  CALL lo_today.replace(" ","",0)
  CALL lo_today.replace(":","",0)

  LET ls_today = lo_today.toString()

  LET ls_return = ls_today
  
  RETURN ls_return

END FUNCTION
#180803-00013 end

#20210421 begin
FUNCTION sadzp050_zip_get_server_file_md5sum(p_file_name)
DEFINE
  p_file_name  STRING
DEFINE
  ls_file_name  STRING

  LET ls_file_name = p_file_name
  
END FUNCTION

FUNCTION sadzp050_zip_get_client_file_md5sum(p_file_name)
DEFINE
  p_file_name  STRING
DEFINE
  ls_file_name  STRING,
  ls_command    STRING,
  ls_cbbackup   STRING,
  ls_text       STRING,
  lb_result     BOOLEAN
DEFINE
  ls_return  STRING  

  LET ls_file_name = p_file_name

  LET ls_text = ""

  #取得剪貼簿的內容備份
  CALL ui.Interface.frontCall("standard", "cbGet",[], [ls_cbbackup])
  #client端剪貼簿清除
  CALL ui.Interface.frontCall("standard", "cbClear", [], [lb_result]) 
  #先取得檔案的checksum值並貼到client端的剪貼簿上
  LET ls_command = 'cmd /C "',cs_client_temp_dir,cs_dos_separator,"md5sum.exe"," -u -b -e ",ls_file_name,"|clip",'"'
  DISPLAY "[WINCMD]",ls_command
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  #DISPLAY "[EXE RESULT]",IIF(lb_result,"TRUE","FALSE")
  #取得剪貼簿的內容
  CALL ui.Interface.frontCall("standard", "cbGet",[], [ls_text])
  DISPLAY "[GET RESULT]",ls_text 
  #client端剪貼簿清除
  CALL ui.Interface.frontCall("standard", "cbClear", [], [lb_result]) 
  #復原剪貼簿的備份內容
  CALL ui.Interface.frontCall("standard", "cbSet",[ls_cbbackup], [lb_result])

  LET ls_return = ls_text
  
  RETURN ls_return
  
END FUNCTION

FUNCTION sadzp050_zip_create_client_necessary()
DEFINE
  ls_command     STRING,
  ls_separator   STRING,
  ls_7zip_path   STRING,
  ls_source      STRING,
  ls_destination STRING,
  lb_success     BOOLEAN,
  lb_result      BOOLEAN 
DEFINE
  lb_return  BOOLEAN   

  LET ls_separator = os.Path.separator()

  LET lb_result = TRUE
  LET lb_success = TRUE
  
  #建立 Client 暫存目錄
  CALL sadzp050_zip_create_client_t100temp() RETURNING lb_result
  
  LET ls_7zip_path = FGL_GETENV("UTL"),ls_separator,"3rd",ls_separator,"7zip",ls_separator
  #下載 7za.exe
  CALL sadzp050_zip_get_3rd_win_programs(ls_7zip_path,"7za.exe","") RETURNING lb_result
  IF NOT lb_result THEN LET lb_success = FALSE END IF 
  #下載 md5sum.exe
  CALL sadzp050_zip_get_3rd_win_programs(ls_7zip_path,"md5sum.exe"," -u -e") RETURNING lb_result
  IF NOT lb_result THEN LET lb_success = FALSE END IF 
  
  LET lb_return = lb_success

  RETURN lb_return
  
END FUNCTION 

FUNCTION sadzp050_zip_create_client_t100temp()
DEFINE
  ls_command  STRING,
  lb_result   BOOLEAN
DEFINE
  lb_return  BOOLEAN

  LET lb_result = TRUE  
  
  #建立 Client 暫存目錄
  LET ls_command = "cmd.exe /C \"mkdir ",cs_client_temp_dir,""
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN 
    DISPLAY cs_message_tag,"Create client temp directory successed !"
    CALL sadzp050_zip_grant_clinet_permission(cs_client_temp_dir,TRUE) RETURNING lb_result
    IF lb_result THEN
      DISPLAY cs_message_tag,"Grant everyone permission to ",cs_client_temp_dir," successed."  
    ELSE
      DISPLAY cs_warning_tag,"Grant everyone permission to ",cs_client_temp_dir," failed."  
    END IF  
  ELSE 
    DISPLAY cs_warning_tag,"Create client temp directory failed, maybe exists : ",ls_command 
  END IF

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION 

FUNCTION sadzp050_zip_get_3rd_win_programs(p_3rd_path,p_3rd_prog_name,p_param)
DEFINE
  p_3rd_path      STRING,
  p_3rd_prog_name STRING,
  p_param         STRING
DEFINE
  ls_3rd_path      STRING,
  ls_3rd_prog_name STRING,
  ls_param         STRING,
  ls_command       STRING,
  ls_source        STRING,
  ls_destination   STRING,
  ls_value         STRING,
  lb_result        BOOLEAN
DEFINE
  lb_return  BOOLEAN

  LET ls_3rd_path = p_3rd_path
  LET ls_3rd_prog_name = p_3rd_prog_name
  LET ls_param  = p_param
  
  LET lb_result = TRUE

  #測試是否有xxx程式
  LET ls_command = cs_client_temp_dir,cs_dos_separator,ls_3rd_prog_name,ls_param
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])

  IF lb_result THEN 
    DISPLAY cs_message_tag,"Check ",ls_3rd_prog_name," OK !!" 
  ELSE 
    DISPLAY cs_warning_tag,"Check ",ls_3rd_prog_name," failed !!" 
  
    DISPLAY cs_message_tag,"Downloading ",ls_3rd_prog_name," ..." 
    #下載xxx.exe到 c:\t100temp
    LET ls_source      = ls_3rd_path,ls_3rd_prog_name
    LET ls_destination = cs_client_temp_dir,cs_dos_separator,ls_3rd_prog_name
    TRY
      LET lb_result = TRUE
      CALL FGL_PUTFILE(ls_source,ls_destination)
      CALL sadzp050_zip_grant_clinet_permission(ls_destination,FALSE) RETURNING lb_result
    CATCH
      LET lb_result = FALSE
    END TRY   
    IF lb_result THEN DISPLAY cs_message_tag,"Download ",ls_3rd_prog_name," OK !" ELSE DISPLAY cs_warning_tag,"Download ",ls_3rd_prog_name," failed : ",ls_command END IF
    
  END IF

  LET lb_return = lb_result

  RETURN lb_return

END FUNCTION 

#20210421 end

#20210517 begin
FUNCTION sadzp050_zip_check_file_if_writable(p_file_path)
DEFINE 
  p_file_path STRING
DEFINE 
  ls_file_path  STRING,
  lb_result     BOOLEAN
DEFINE
  lb_return     BOOLEAN

  LET ls_file_path = p_file_path

  LET lb_result = TRUE

  IF os.Path.exists(ls_file_path) THEN 
    IF NOT os.Path.writable(ls_file_path) THEN
      LET lb_result = FALSE 
      DISPLAY cs_warning_tag,"File ",ls_file_path," without write permission, maybe generate fail."
    END IF
  END IF  

  LET lb_return = lb_result

  RETURN lb_return  

END FUNCTION 
#20210517 end
