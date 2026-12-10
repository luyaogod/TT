#該程式未解開Section, 採用最新樣板產出!
#該程式非freestyle程式!
{<section id="aooi301.description" type="s" >}
#應用 a00 樣板自動產生(Version:3)
#+ Standard Version.....: SD版次:0066(2024-10-04 08:06:45), PR版次:0066(2024-11-21 16:42:30)
#+ Customerized Version.: SD版次:0000(1900-01-01 00:00:00), PR版次:0000(1900-01-01 00:00:00)
#+ Build......: 000906
#+ Filename...: aooi301
#+ Description: 應用分類碼維護作業(單檔多欄)
#+ Creator....: 02299(2013-07-15 15:59:39)
#+ Modifier...: 18499 -SD/PR- 20201
 
{</section>}
 
{<section id="aooi301.global" type="s" >}
#應用 i02 樣板自動產生(Version:73)
#add-point:填寫註解說明 name="global.memo"
#150715-00014#1   2015/07/16  By Jessy       bug修復
#151215-00002#1   2016/01/29  By dorislai    增加類型修改的控卡
#160318-00005#30  2016/03/24  By 07900       重复错误信息修改
#160816-00021#1   2016/08/16  By 07900       1.隐藏【收款冲销应用】&【请款冲销应用】
#                                            2.系统中目前有aapt430用到【请款冲销应用】把这个逻辑拿掉
#160324-00040#1   2016/08/18  By zhujing     在删除aimi002的资料之前，先判断这个分群码是否在aimi102里有资料，如果有，则不允许删除。
#160907-00016#1   2016/09/10  By catmoon     同#160324-00040#1，修改編碼也須先判断这个分群码是否在aimi102里有资料，如果有，则不允许修改編碼。
#160914-00021#1   2016/09/28  By 08734       没进单身时，有维护分群作业(aimi101)的资料不可删除,并且状态码不能为N。
#160809-00047#2   2016/10/11  By shiun       刪除前先判斷s_azzi610_check
#161013-00007#1   2016/10/14  By charles4m   解決無法刪除單身問題
#161205-00012#1   2016/12/05  By dorislai    修正按參考欄位一~參考欄位二十開窗，會當掉的情況
#161124-00048#7   2016/12/13  By 08734       星号整批调整
#160613-00014#1   2017/02/10  By xujing      呼叫CALL cl_ui_init()重新设定画面
#170512-00031#1   2017/05/12  By 08729       新增後點選異動資訊,異動資訊頁簽的oocq002_2是空的,重查後才有值
#170604-00001#1   2017/05/06  By Hans        檢核'3211'應付帳務類型 是否存在 aapi011中，存在 則不可刪除。
#                                            檢核'3111'應付帳務類型 是否存在 axri011中，存在 則不可刪除。 
#170617-00059#1   2017/06/17  By Mandy       aeci004 新增輸入完資料後,沒有再點異動資訊page則直接按打勾離開編輯,再次點異動資訊page,在此page會看不到剛才新增的那筆資料 
#171009-00013#1   2017/10/09  By 09772       对建议处理方式栏位不进行预设
#171113-00001#6   2017/11/14  By 10042       抓標籤名稱的地方(例如cl_getmsg或SELECT有串多語言)，要將g_dlang改成g_lang
#170309-00053#14  2017/11/16  By 10044       aisi100 增加"最近修改日"欄位
#170326-00002#2   2017/12/06  By 09773       增加s_azzi610_check检查，当AP账款类型/AR账款类型在azzi610中有设置时，不可删除
#171006-00010#28  2017/12/22  By 10500       将事务的关闭提到cl_err()之前
#170830-00058#23  2017/12/27  By 01534       axci400增加客制否栏位，不可输入，客户家新增一笔时自动勾选；在客户家仅能修改客制的检查项目类型，非客制的不可改
#180108-00023#1   2017/01/08  By 01534       只有axci400才需要做'axc-00924'检核
#180305-00026#1   2018/03/12  By 08992       修正呼叫s_azzi610_check前,先判斷Array的指標>0才進行s_azzi610_check的處理
#170930-00013#14  2018/03/14  By 01534       新增ACC=1144 acoi012(用途維護作業)
#180726-00054#1   2018/07/27  By 10130       新增 （报错aap-00626下再加一个检查，检查pmab055是否有用到p_oocq002使用到）
#180710-00018#1   2018/08/21  By 10500       acoi001【小数位数】栏位不可输入小数位
#180711-00039#1   2018/08/21  By 10500       aeci004带出工作站名称
#181219-00039#1   2018/12/20  By 07804       修正ACC=3211、3111，無法刪除，判斷時需加上glab003條件
#190220-00012#1   2019/03/06  By 10500       修改aimi106中的错误代码aim-0027为aim-00271
#190628-00023#1   2019/06/28  By 10983       修改删除aapi010的报错讯息.
#190328-00005#1   2019/07/01  By 01534       新增apji041
#190712-00039#1   2019/07/15  By 07804       修正當客戶使用查詢客製參考欄位(oocq024~oocq028)開窗時會閃退
#200319-00010#1   2020/03/20  By 07804       新增檢查，刪除前先查看基礎資料是否在azzi610受控管
#200406-00010#15  2020/06/03  By 13589       隐藏规格【助记码】栏位
#200604-00003#1   2020/06/15  By 13656       主键重复,重新取一遍oocql002的值  
#200925-00021#1   2020/09/25  By 00902       输入主件分群码回车后，程式闪退
#200930-00007#1   2020/10/12  By 10043       修正#190628-00023#1此張造成報錯訊息有誤
#210621-00048#1   2021/06/22  By 08734       修正修改项目编号后，多语言档资料还存在问题
#210316-00032#1   2021/09/24  By 00272       刪除時,當aooi705 員工職稱要刪除前,先判斷是否aooi130或aimi091 有用到,若有用到則提示不能刪除
#211224-00024#1   2021/12/27  By 06978       修正PGS(D)-13656調整SQL給值方式造成客製欄位無法取得欄位預設值問題
#230308-00012#34  2023/06/20  By 20201       呼叫開窗查詢作業時，將g_qryparam變數清空
#230829-00004#1   2023/08/30  By 20201       修正在新增、修改狀態下的開窗查詢
#240111-00008#1   2023/01/24  By 10983       存在aecm200时，不允许删除
#231126-00001#1   2024/02/02  By 06978       修正客製參考欄位十九、二十屬性justify取消right、gridWidth由10放寬30，程序重產未修改
#240402-00003#1   2024/04/02  By 06978       修正開窗無法回傳值問題
#240627-00028#34  2024/10/04  By 18499       axri015加一欄代扣稅否欄位，默認N，且Y僅可設置一個，不可多的否則報錯
#241023-00029#1   2024/10/24  By 05795       aapi030如果理由码在agli180有数据，做异动需要提示
#241106-00034#1   2024/11/21  By 20201       修正財務分群編碼無法刪除問題
#end add-point
#add-point:填寫註解說明(客製用) name="global.memo_customerization"

#end add-point
#(ver:46) ---start---
#add-point:填寫註解說明(行業用) name="global.memo_industry"

#end add-point
#(ver:46) --- end ---
 
IMPORT os
IMPORT util
IMPORT JAVA com.fourjs.fgl.lang.FglRecord  #(ver:47) add
#add-point:增加匯入項目 name="global.import"

#end add-point
 
SCHEMA ds
 
GLOBALS "../../cfg/top_global.inc"
GLOBALS   #(ver:36) add
   DEFINE mc_data_owner_check LIKE type_t.num5   #(ver:36) add
   #(ver:47) ---add start---
   #單身匯excel POI變數
   TYPE rec_arr_type           ARRAY [] OF com.fourjs.fgl.lang.FglRecord
   DEFINE g_export_tag         DYNAMIC ARRAY OF rec_arr_type                 #畫面欄位數
   DEFINE g_export_tabname     DYNAMIC ARRAY OF STRING                       #畫面名稱
   #(ver:47) --- add end ---
END GLOBALS   #(ver:36) add
 
#add-point:增加匯入變數檔 name="global.inc"

#end add-point
 
#單身 type 宣告
PRIVATE TYPE type_g_oocq_d RECORD
       oocqstus LIKE oocq_t.oocqstus, 
   oocq001 LIKE oocq_t.oocq001, 
   oocq002 LIKE oocq_t.oocq002, 
   oocql004 LIKE oocql_t.oocql004, 
   oocql005 LIKE oocql_t.oocql005, 
   oocq003 LIKE oocq_t.oocq003, 
   oocq004 LIKE oocq_t.oocq004, 
   oocq004_desc LIKE type_t.chr500, 
   oocq005 LIKE oocq_t.oocq005, 
   oocq005_desc LIKE type_t.chr500, 
   oocq006 LIKE oocq_t.oocq006, 
   oocq006_desc LIKE type_t.chr500, 
   oocq007 LIKE oocq_t.oocq007, 
   oocq007_desc LIKE type_t.chr500, 
   oocq008 LIKE oocq_t.oocq008, 
   oocq008_desc LIKE type_t.chr500, 
   oocq009 LIKE oocq_t.oocq009, 
   oocq010 LIKE oocq_t.oocq010, 
   oocq011 LIKE oocq_t.oocq011, 
   oocq012 LIKE oocq_t.oocq012, 
   oocq013 LIKE oocq_t.oocq013, 
   oocq014 LIKE oocq_t.oocq014, 
   oocq015 LIKE oocq_t.oocq015, 
   oocq016 LIKE oocq_t.oocq016, 
   oocq017 LIKE oocq_t.oocq017, 
   oocq018 LIKE oocq_t.oocq018, 
   oocq019 LIKE oocq_t.oocq019, 
   oocq020 LIKE oocq_t.oocq020, 
   oocq021 LIKE oocq_t.oocq021, 
   oocq022 LIKE oocq_t.oocq022, 
   oocq023 LIKE oocq_t.oocq023, 
   oocq024 LIKE oocq_t.oocq024, 
   oocq024_desc LIKE type_t.chr500, 
   oocq025 LIKE oocq_t.oocq025, 
   oocq025_desc LIKE type_t.chr500, 
   oocq026 LIKE oocq_t.oocq026, 
   oocq026_desc LIKE type_t.chr500, 
   oocq027 LIKE oocq_t.oocq027, 
   oocq027_desc LIKE type_t.chr500, 
   oocq028 LIKE oocq_t.oocq028, 
   oocq028_desc LIKE type_t.chr500, 
   oocq029 LIKE oocq_t.oocq029, 
   oocq030 LIKE oocq_t.oocq030, 
   oocq031 LIKE oocq_t.oocq031, 
   oocq032 LIKE oocq_t.oocq032, 
   oocq033 LIKE oocq_t.oocq033, 
   oocq034 LIKE oocq_t.oocq034, 
   oocq035 LIKE oocq_t.oocq035, 
   oocq036 LIKE oocq_t.oocq036, 
   oocq037 LIKE oocq_t.oocq037, 
   oocq038 LIKE oocq_t.oocq038, 
   oocq039 LIKE oocq_t.oocq039, 
   oocq040 LIKE oocq_t.oocq040, 
   oocq041 LIKE oocq_t.oocq041, 
   oocq042 LIKE oocq_t.oocq042, 
   oocq043 LIKE oocq_t.oocq043
       END RECORD
PRIVATE TYPE type_g_oocq2_d RECORD
       oocq001 LIKE oocq_t.oocq001, 
   oocq002 LIKE oocq_t.oocq002, 
   oocqmodid LIKE oocq_t.oocqmodid, 
   oocqmodid_desc LIKE ooag_t.ooag011, 
   oocqmoddt DATETIME YEAR TO SECOND, 
   oocqownid LIKE oocq_t.oocqownid, 
   oocqownid_desc LIKE ooag_t.ooag011, 
   oocqowndp LIKE oocq_t.oocqowndp, 
   oocqowndp_desc LIKE ooefl_t.ooefl003, 
   oocqcrtid LIKE oocq_t.oocqcrtid, 
   oocqcrtid_desc LIKE ooag_t.ooag011, 
   oocqcrtdp LIKE oocq_t.oocqcrtdp, 
   oocqcrtdp_desc LIKE ooefl_t.ooefl003, 
   oocqcrtdt DATETIME YEAR TO SECOND
       END RECORD
 
 
DEFINE g_detail_multi_table_t    RECORD
      oocql001 LIKE oocql_t.oocql001,
      oocql002 LIKE oocql_t.oocql002,
      oocql003 LIKE oocql_t.oocql003,
      oocql004 LIKE oocql_t.oocql004,
      oocql005 LIKE oocql_t.oocql005
      END RECORD
 
#add-point:自定義模組變數(Module Variable) (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="global.variable"
DEFINE g_arg_oocq001 LIKE oocq_t.oocq001
DEFINE g_chk1        LIKE type_t.num5     #151221-00018#2-add
DEFINE g_dgenv       LIKE type_t.chr1     #170830-00058#23 #客製標示:s-標準, c-客製 
DEFINE g_glapld      LIKE glap_t.glapld   #190328-00005#1 add
DEFINE g_glaa004     LIKE glaa_t.glaa004  #190328-00005#1 add 
DEFINE g_glap001_p   LIKE glap_t.glap001  #190328-00005#1 add
DEFINE g_chkaction   LIKE type_t.chr1     #230829-00004#1 add
#end add-point
 
#模組變數(Module Variables)
DEFINE g_oocq_d          DYNAMIC ARRAY OF type_g_oocq_d #單身變數
DEFINE g_oocq_d_t        type_g_oocq_d                  #單身備份
DEFINE g_oocq_d_o        type_g_oocq_d                  #單身備份
DEFINE g_oocq_d_mask_o   DYNAMIC ARRAY OF type_g_oocq_d #單身變數
DEFINE g_oocq_d_mask_n   DYNAMIC ARRAY OF type_g_oocq_d #單身變數
DEFINE g_oocq2_d   DYNAMIC ARRAY OF type_g_oocq2_d
DEFINE g_oocq2_d_t type_g_oocq2_d
DEFINE g_oocq2_d_o type_g_oocq2_d
DEFINE g_oocq2_d_mask_o DYNAMIC ARRAY OF type_g_oocq2_d
DEFINE g_oocq2_d_mask_n DYNAMIC ARRAY OF type_g_oocq2_d
 
      
DEFINE g_wc2                STRING
DEFINE g_sql                STRING
DEFINE g_forupd_sql         STRING                        #SELECT ... FOR UPDATE SQL
DEFINE g_before_input_done  LIKE type_t.num5
DEFINE g_cnt                LIKE type_t.num10    
DEFINE l_ac                 LIKE type_t.num10             #目前處理的ARRAY CNT 
DEFINE g_curr_diag          ui.Dialog                     #Current Dialog
DEFINE gwin_curr            ui.Window                     #Current Window
DEFINE gfrm_curr            ui.Form                       #Current Form
DEFINE g_temp_idx           LIKE type_t.num10             #單身 所在筆數(暫存用)
DEFINE g_detail_idx         LIKE type_t.num10             #單身 所在筆數(所有資料)
DEFINE g_detail_cnt         LIKE type_t.num10             #單身 總筆數(所有資料)
DEFINE g_ref_fields         DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_rtn_fields         DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE g_ref_vars           DYNAMIC ARRAY OF VARCHAR(500) #ap_ref用陣列
DEFINE gs_keys              DYNAMIC ARRAY OF VARCHAR(500) #同步資料用陣列
DEFINE gs_keys_bak          DYNAMIC ARRAY OF VARCHAR(500) #同步資料用陣列
DEFINE g_insert             LIKE type_t.chr5              #是否導到其他page
DEFINE g_error_show         LIKE type_t.num5
DEFINE g_chk                BOOLEAN
DEFINE g_aw                 STRING                        #確定當下點擊的單身
DEFINE g_log1               STRING                        #log用
DEFINE g_log2               STRING                        #log用
DEFINE g_current_page       LIKE type_t.num10             #目前所在頁數   #(ver:42)
DEFINE g_err_rec            LIKE type_t.chr1              #紀錄是否有錯誤   #161130-00056
 
#多table用wc
DEFINE g_wc_table           STRING
 
#190108-00038 ---start---
DEFINE g_simple_mode         LIKE type_t.num5              #是否切換為簡化模式(TRUE:簡化  FALSE:標準)
DEFINE g_simple_name         LIKE dzzc_t.dzzc002           #簡易畫面的名稱
DEFINE g_current_mode        LIKE type_t.chr10             #紀錄目前的畫面是什麼模式(simple:簡化  standard:標準)
DEFINE g_simple_mode_exists  LIKE type_t.chr1              #紀錄是否有簡化模式可供切換(Y/N)
DEFINE gs_first_time         LIKE type_t.chr1              ##紀錄是否為第一次進入init()段
#190108-00038 --- end ---
DEFINE g_autocomplete_param  DYNAMIC ARRAY OF LIKE type_t.chr1000   #autocomplete功能的傳入參數   #190121-00003
DEFINE g_other_wc            LIKE type_t.chr2000           #其他條件   #190121-00003
 
#add-point:自定義客戶專用模組變數(Module Variable) name="global.variable_customerization"

#end add-point
 
#add-point:傳入參數說明(global.argv) name="global.argv"

#end add-point
 
{</section>}
 
{<section id="aooi301.main" type="s" >}
#應用 a26 樣板自動產生(Version:9)
#+ 作業開始(主程式類型)
MAIN
   #add-point:main段define(客製用) name="main.define_customerization"
   
   #end add-point   
   #add-point:main段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="main.define"
   
   #end add-point   
   
   OPTIONS
   INPUT NO WRAP
   DEFER INTERRUPT
   
   #設定SQL錯誤記錄方式 (模組內定義有效)
   WHENEVER ERROR CALL cl_err_msg_log
       
   #依模組進行系統初始化設定(系統設定)
   CALL cl_ap_init("aoo","")
 
   #add-point:作業初始化 name="main.init"
   LET g_argv[1] = cl_replace_str(g_argv[1], '\"', '')
   LET g_arg_oocq001 = g_argv[1]
   CALL aooi301_arg1_chk(g_arg_oocq001)
   LET g_chk1 = TRUE #151221-00018#2-add
   #end add-point
   
   
 
   #LOCK CURSOR (identifier)
   #add-point:SQL_define name="main.define_sql"
   
   #end add-point
 
 
   #add-point:main段define_sql name="main.body.define_sql"
   
   #end add-point 
   LET g_forupd_sql = "SELECT oocqstus,oocq001,oocq002,oocq003,oocq004,oocq005,oocq006,oocq007,oocq008,oocq009,oocq010,oocq011,oocq012,oocq013,oocq014,oocq015,oocq016,oocq017,oocq018,oocq019,oocq020,oocq021,oocq022,oocq023,oocq024,oocq025,oocq026,oocq027,oocq028,oocq029,oocq030,oocq031,oocq032,oocq033, 
       oocq034,oocq035,oocq036,oocq037,oocq038,oocq039,oocq040,oocq041,oocq042,oocq043,oocq001,oocq002,oocqmodid,oocqmoddt,oocqownid,oocqowndp,oocqcrtid,oocqcrtdp,oocqcrtdt FROM oocq_t WHERE oocqent=? AND oocq001=? AND oocq002=? FOR UPDATE"
   #add-point:main段define_sql name="main.body.after_define_sql"
   
   #end add-point 
   LET g_forupd_sql = cl_sql_forupd(g_forupd_sql)
   LET g_forupd_sql = cl_sql_add_mask(g_forupd_sql)              #遮蔽特定資料
   DECLARE aooi301_bcl CURSOR FROM g_forupd_sql
    
 
 
   #190108-00038 ---start---
   
   #190108-00038 --- end ---
  
   IF g_bgjob = "Y" THEN
      #add-point:Service Call name="main.servicecall"
      
      #end add-point
   ELSE
      #畫面開啟 (identifier)
      #190108-00038 ---modify start---
      OPEN WINDOW w_aooi301 WITH FORM cl_ap_formpath('aoo',g_code)
      #190108-00038 --- modify end ---   
 
      #瀏覽頁簽資料初始化
      CALL cl_ui_init()
   
      #程式初始化
      CALL aooi301_init()   
 
      #進入選單 Menu (="N")
      CALL aooi301_ui_dialog() 
      
      #add-point:畫面關閉前 name="main.before_close"
      
      #end add-point
 
      #畫面關閉
      CLOSE WINDOW w_aooi301
      
   END IF 
   
   
   
 
   #add-point:作業離開前 name="main.exit"
   
   #end add-point
 
   #離開作業
   CALL cl_ap_exitprogram("0")
END MAIN
 
 
 
 
{</section>}
 
{<section id="aooi301.init" type="s" >}
#+ 畫面資料初始化
PRIVATE FUNCTION aooi301_init() RETURNS ()   #200213-00032
   #add-point:init段define(客製用) name="init.define_customerization"
   
   #end add-point
   #190108-00038 ---start---
   DEFINE tpl_msg            STRING   #200630-00032
   DEFINE tpl_node           om.DomNode
   DEFINE tpl_nodelist       om.NodeList
   DEFINE tpl_node_name      STRING
   DEFINE tpl_node_tagname   STRING
   DEFINE tpl_i              LIKE type_t.num5
   #190108-00038 --- end ---
   #add-point:init段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="init.define"
   DEFINE l_success         LIKE type_t.num5  #190328-00005#1 add 
   #240627-00028#34 add-s
   DEFINE l_isai008         LIKE isai_t.isai008
   DEFINE l_ooef019         LIKE ooef_t.ooef019
   #240627-00028#34 add-e
   #end add-point   
   
   #add-point:Function前置處理  name="init.pre_function"
   
   #end add-point
   
   LET gwin_curr = ui.Window.getCurrent()   #180517-00033
   LET gfrm_curr = gwin_curr.getForm()      #180517-00033
 
   
   
   LET g_error_show = 1
   LET g_err_rec = "N"   #161130-00056
   
   #190108-00038 ---start---
   CALL gfrm_curr.setElementHidden('ui_change',1)   #隱藏畫面切換action
   #190108-00038 --- end ---
 
   #add-point:畫面資料初始化 name="init.init"
   CALL aooi301_set_title_visible(g_arg_oocq001) 
   CALL aooi301_set_title_visible2(g_arg_oocq001)
   CALL aooi301_set_l_oocq001(g_arg_oocq001)  
   #add 160816-00021#1   2016/08/16  By 07900  --s--
   CALL cl_set_comp_visible('oocq016',FALSE) #240627-00028#34 add
   IF g_argv[01]='3113' THEN
      CALL cl_set_comp_visible('oocq014,oocq015',FALSE)
      #240627-00028#34 add-s
      SELECT ooef019 INTO l_ooef019
        FROM ooef_t
       WHERE ooefent = g_enterprise
         AND ooef001 = g_site
      
      #取得稅區所屬國家
      SELECT isai008 INTO l_isai008
        FROM isai_t
       WHERE isaient = g_enterprise
         AND isai001 = l_ooef019
      IF l_isai008 = 'TH' THEN
         CALL cl_set_comp_visible('oocq016',TRUE)
      END IF
      #240627-00028#34 add-e
   END IF
   #add 160816-00021#1   2016/08/16  By 07900  --e--
   CALL cl_ui_init()   #160613-00014#1 add
#170830-00058#23-S add   
   IF cl_null(g_dgenv) THEN
      LET g_dgenv = FGL_GETENV("DGENV")     #"s":標準; "c":客製
   END IF   
#170830-00058#23-E add

#190328-00005#1-S add
   IF g_argv[01]='8010' THEN
      CALL cl_set_comp_visible('oocql005',FALSE)
   END IF   
#190328-00005#1-E add
#190328-00005#1-S add   
   CALL s_ld_bookno()  RETURNING l_success,g_glapld  
   SELECT glaa004 INTO g_glaa004     
     FROM glaa_t
    WHERE glaaent = g_enterprise
      AND glaald = g_glapld   
#190328-00005#1-E add  
   LET g_chkaction = 'N'      #230829-00004#1 add  
   #end add-point
   
   #第一次進入init段時才跑default_search()，以避免後續作畫面轉換時因為重複執行init()段而導致g_wc條件值被異動
   IF cl_null(gs_first_time) OR gs_first_time <> "N" THEN   #190108-00038
      CALL aooi301_default_search()
   END IF   #190108-00038
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.ui_dialog" type="s" >}
#+ 功能選單 
PRIVATE FUNCTION aooi301_ui_dialog() RETURNS ()   #200213-00032
   #add-point:ui_dialog段define(客製用) name="ui_dialog.define_customerization"
   
   #end add-point
   DEFINE li_idx   LIKE type_t.num10
   DEFINE la_param  RECORD #串查用
             prog   STRING,
             param  DYNAMIC ARRAY OF STRING
                    END RECORD
   DEFINE ls_js     STRING
   DEFINE l_cmd_token           base.StringTokenizer   #報表作業cmdrun使用 
   DEFINE l_cmd_next            STRING                 #報表作業cmdrun使用
   DEFINE l_cmd_cnt             LIKE type_t.num5       #報表作業cmdrun使用
   DEFINE l_cmd_prog_arg        STRING                 #報表作業cmdrun使用
   DEFINE l_cmd_arg             STRING                 #報表作業cmdrun使用
   #(ver:47) ---add start---
   DEFINE l_arr_len       INTEGER
   DEFINE l_arr_cnt       INTEGER
   DEFINE lb_get_type     LIKE type_t.chr20
   #(ver:47) --- add end ---
   #add-point:ui_dialog段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="ui_dialog.define"
    
   #end add-point 
   
   #add-point:Function前置處理  name="ui_dialog.pre_function"
   
   #end add-point
   
   LET g_action_choice = " "  
#  LET gwin_curr = ui.Window.getCurrent()   #180517-00033 mark
#  LET gfrm_curr = gwin_curr.getForm()      #180517-00033 mark
 
   CALL cl_set_act_visible("accept,cancel", FALSE)
   
   LET g_detail_idx = 1
   
   #add-point:ui_dialog段before dialog  name="ui_dialog.before_dialog"
 
   #end add-point
   
   WHILE TRUE
   
      IF g_action_choice = "logistics" THEN
         #清除畫面及相關資料
         CLEAR FORM
         CALL g_oocq_d.clear()
         CALL g_oocq2_d.clear()
 
         LET g_wc2 = ' 1=2'
         LET g_action_choice = ""
         CALL aooi301_init()
      END IF
   
      #190108-00038 ---start---
      
      #190108-00038 --- end ---
 
      CALL aooi301_b_fill(g_wc2)
   
      DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
         DISPLAY ARRAY g_oocq_d TO s_detail1.* ATTRIBUTE(COUNT=g_detail_cnt) 
      
            BEFORE DISPLAY 
               #add-point:ui_dialog段before display  name="ui_dialog.body.before_display"
               
               #end add-point
               #讓各頁籤能夠同步指到特定資料
               CALL FGL_SET_ARR_CURR(g_detail_idx)
               #add-point:ui_dialog段before display2 name="ui_dialog.body.before_display2"
               
               #end add-point
               
            BEFORE ROW
               #(ver:42) ---start---
               LET g_current_page = 1
               CALL aooi301_idx_chk()
               #(ver:42) --- end ---
               LET g_detail_idx = DIALOG.getCurrentRow("s_detail1")
               LET l_ac = g_detail_idx
               LET g_temp_idx = l_ac
               DISPLAY g_detail_idx TO FORMONLY.idx
               LET g_data_owner = g_oocq2_d[g_detail_idx].oocqownid   #(ver:35)
               LET g_data_dept = g_oocq2_d[g_detail_idx].oocqowndp  #(ver:35)
               LET g_data_crtid = g_oocq2_d[g_detail_idx].oocqcrtid  #180201-00054
               LET g_data_crtdp = g_oocq2_d[g_detail_idx].oocqcrtdp  #180201-00054
               CALL cl_show_fld_cont() 
               #顯示followup圖示
               #應用 a48 樣板自動產生(Version:3)
   CALL aooi301_set_pk_array()
   #add-point:ON ACTION agendum name="show.follow_pic"
   LET g_oocq2_d[g_detail_idx].oocq002 = g_oocq_d[l_ac].oocq002 #170512-00031#1 add
   

   #END add-point
   CALL cl_user_overview_set_follow_pic()
  
 
 
 
               #add-point:display array-before row name="ui_dialog.before_row"
               
               #end add-point
         
            #自訂ACTION(detail_show,page_1)
            
               
         END DISPLAY
      
         DISPLAY ARRAY g_oocq2_d TO s_detail2.*
            ATTRIBUTES(COUNT=g_detail_cnt)  
         
            BEFORE DISPLAY 
               #add-point:ui_dialog段before display  name="ui_dialog.body2.before_display"
               
               #end add-point
               CALL FGL_SET_ARR_CURR(g_detail_idx)
               #add-point:ui_dialog段before display2 name="ui_dialog.body2.before_display2"
 
               #end add-point
         
            BEFORE ROW
               #(ver:42) ---start---
               LET g_current_page = 2
               CALL aooi301_idx_chk()
               #(ver:42) --- end ---
               LET g_detail_idx = DIALOG.getCurrentRow("s_detail2")
               LET l_ac = g_detail_idx
               LET g_temp_idx = l_ac
               DISPLAY g_detail_idx TO FORMONLY.idx
               CALL cl_show_fld_cont() 
               #顯示followup圖示
               #應用 a48 樣板自動產生(Version:3)
   CALL aooi301_set_pk_array()
   #add-point:ON ACTION agendum name="show.follow_pic"
   LET g_oocq2_d[g_detail_idx].oocq002 = g_oocq_d[l_ac].oocq002 #170512-00031#1 add
   

   #END add-point
   CALL cl_user_overview_set_follow_pic()
  
 
 
 
               #add-point:display array-before row name="ui_dialog.before_row2"
               
               #end add-point
               
            #自訂ACTION(detail_show,page_2)
            
               
         END DISPLAY
 
      
         #add-point:ui_dialog段自定義display array name="ui_dialog.more_displayarray"
         
         #end add-point
    
         BEFORE DIALOG
            CALL cl_ap_code_set_action() #171110-00013#1
            IF g_temp_idx > 0 THEN
               LET l_ac = g_temp_idx
               CALL DIALOG.setCurrentRow("s_detail1",l_ac)
               LET g_temp_idx = 1
            END IF
            LET g_curr_diag = ui.DIALOG.getCurrent()         
            CALL DIALOG.setSelectionMode("s_detail1", 1)
            CALL DIALOG.setSelectionMode("s_detail2", 1)
 
            #add-point:ui_dialog段before name="ui_dialog.b_dialog"
            
            #end add-point
            NEXT FIELD CURRENT
      
         
         #應用 a67 樣板自動產生(Version:1)
         ON ACTION delete
            LET g_action_choice="delete"
            CALL aooi301_show_ownid_msg()
            #因為不呼叫cl_auth_chk_act()，所以需另外紀錄log，
            #但紀錄log時需紀錄status，與鴻傑討論後，決議先一律紀錄成功
            CALL cl_log_act(g_action_choice,TRUE)
            CALL aooi301_delete()
            #add-point:ON ACTION delete name="menu.delete"
            
            #END add-point
            
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION insert
            LET g_action_choice="insert"
            IF cl_auth_chk_act("insert") THEN
               CALL aooi301_insert()
               #add-point:ON ACTION insert name="menu.insert"
               
               #END add-point
               
            END IF
 
 
 
 
         #應用 a67 樣板自動產生(Version:1)
         ON ACTION modify
            LET g_action_choice="modify"
            LET g_aw = ''
            CALL aooi301_show_ownid_msg()
            #因為不呼叫cl_auth_chk_act()，所以需另外紀錄log，
            #但紀錄log時需紀錄status，與鴻傑討論後，決議先一律紀錄成功
            CALL cl_log_act(g_action_choice,TRUE)
            CALL aooi301_modify()
            #add-point:ON ACTION modify name="menu.modify"
            
            #END add-point
            
 
 
 
 
         #應用 a67 樣板自動產生(Version:1)
         ON ACTION modify_detail
            LET g_action_choice="modify_detail"
            LET g_aw = g_curr_diag.getCurrentItem()
            CALL aooi301_show_ownid_msg()
            #因為不呼叫cl_auth_chk_act()，所以需另外紀錄log，
            #但紀錄log時需紀錄status，與鴻傑討論後，決議先一律紀錄成功
            CALL cl_log_act(g_action_choice,TRUE)
            CALL aooi301_modify()
            #add-point:ON ACTION modify_detail name="menu.modify_detail"
            
            #END add-point
            
 
 
 
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION query
            LET g_action_choice="query"
            IF cl_auth_chk_act("query") THEN
               CALL aooi301_query()
               #add-point:ON ACTION query name="menu.query"
               
               #END add-point
               #應用 a59 樣板自動產生(Version:3)  
               CALL g_curr_diag.setCurrentRow("s_detail1",1)
               CALL g_curr_diag.setCurrentRow("s_detail2",1)
 
 
 
 
            END IF
 
 
 
 
      
         ON ACTION exporttoexcel
            LET g_action_choice="exporttoexcel"
            IF cl_auth_chk_act("exporttoexcel") THEN
               #(ver:47) ---start---
               #因應匯出excel規則調整，需同時符合新舊做法
               LET lb_get_type = cl_get_exporttoexcel_type()
               #add-point:ON ACTION exporttoexcel name="ui_dialog.exporttoexcel_type_change"
               
               #END add-point
               DISPLAY "lb_get_type:",lb_get_type
 
               CASE
                  WHEN lb_get_type = "poi"   #使用poi樣板
                     CALL g_export_node.clear()
                     LET l_arr_len = g_oocq_d.getLength()
                     LET g_export_tag[1] = rec_arr_type.create(l_arr_len)
                     LET g_export_tabname[1] = "s_detail1"
                     FOR l_arr_cnt = 1 TO l_arr_len
                        LET g_export_tag[1][l_arr_cnt] = g_oocq_d[l_arr_cnt]
                     END FOR
 
                     LET l_arr_len = g_oocq2_d.getLength()
                     LET g_export_tag[2] = rec_arr_type.create(l_arr_len)
                     LET g_export_tabname[2] = "s_detail2"
                     FOR l_arr_cnt = 1 TO l_arr_len
                         LET g_export_tag[2][l_arr_cnt] = g_oocq2_d[l_arr_cnt]
                     END FOR
 
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_poi"
                     
                     #END add-point
                     CALL cl_export_to_excel_getpage()
                     CALL cl_export_poi()
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_after_poi"
                     
                     #END add-point
 
                  OTHERWISE   #使用原始樣板
               #(ver:47) --- end ---
                     CALL g_export_node.clear()
                     LET g_export_node[1] = base.typeInfo.create(g_oocq_d)
                     LET g_export_id[1]   = "s_detail1"
                     LET g_export_node[2] = base.typeInfo.create(g_oocq2_d)
                     LET g_export_id[2]   = "s_detail2"
 
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel"
                     
                     #END add-point
                     CALL cl_export_to_excel_getpage()
                     CALL cl_export_to_excel()
                     #add-point:ON ACTION exporttoexcel name="menu.exporttoexcel_after"   #(ver:40)
                     
                     #END add-point
               END CASE   #(ver:47) add
            END IF
       
         ON ACTION close
            LET INT_FLAG=FALSE         
            LET g_action_choice="exit"
            CANCEL DIALOG
      
         ON ACTION exit
            LET g_action_choice="exit"
            CANCEL DIALOG
            
         
 
            #180611-00048
         
         #應用 a46 樣板自動產生(Version:3)
         #新增相關文件
         ON ACTION related_document
            CALL aooi301_set_pk_array()
            IF cl_auth_chk_act("related_document") THEN
               #add-point:ON ACTION related_document name="ui_dialog.dialog.related_document"
               
               #END add-point
               CALL cl_doc()
            END IF
            
         ON ACTION agendum
            CALL aooi301_set_pk_array()
            #add-point:ON ACTION agendum name="ui_dialog.dialog.agendum"
            
            #END add-point
            CALL cl_user_overview()
            CALL cl_user_overview_set_follow_pic()
         
         ON ACTION followup
            CALL aooi301_set_pk_array()
            #add-point:ON ACTION followup name="ui_dialog.dialog.followup"
            
            #END add-point
            CALL cl_user_overview_follow('')
 
 
 
 
         #190108-00038 ---start---
         
         #190108-00038 --- end ---
         
         #主選單用ACTION
         &include "main_menu_exit_dialog.4gl"
         &include "relating_action.4gl"
         #交談指令共用ACTION
         &include "common_action.4gl"
            CONTINUE DIALOG
      END DIALOG
      
      IF g_action_choice = "exit" AND NOT cl_null(g_action_choice) THEN
         #add-point:ui_dialog段離開dialog前 name="ui_dialog.b_exit"
         
         #end add-point
         EXIT WHILE
      END IF
      
   END WHILE
 
   CALL cl_set_act_visible("accept,cancel", TRUE)
 
END FUNCTION
 
{</section>}
 
{<section id="aooi301.query" type="s" >}
#+ QBE資料查詢
PRIVATE FUNCTION aooi301_query() RETURNS ()   #200213-00032
   #add-point:query段define(客製用) name="query.define_customerization"
   
   #end add-point
   DEFINE ls_wc      LIKE type_t.chr500
   DEFINE ls_return  STRING
   DEFINE ls_result  STRING 
   DEFINE lp_str     STRING   #201109-00009
   #add-point:query段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="query.define"
   DEFINE l_return   STRING
   #end add-point 
   
   #add-point:Function前置處理  name="query.pre_function"
   LET g_chk1 = FALSE #151221-00018#2-add
   LET g_chkaction = 'N'      #230829-00004#1 add   
   #end add-point
   
   LET INT_FLAG = 0
   CLEAR FORM
   CALL g_oocq_d.clear()
   
   LET g_qryparam.state = "c"
   
   #wc備份
   LET ls_wc = g_wc2
   
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
 
      CONSTRUCT g_wc2 ON oocqstus,oocq001,oocq002,oocql004,oocql005,oocq003,oocq004,oocq005,oocq006,oocq007,oocq008,oocq009,oocq010,oocq011,oocq012,oocq013,oocq014,oocq015,oocq016,oocq017,oocq018,oocq019,oocq020,oocq021,oocq022,oocq023,oocq024,oocq024_desc,oocq025,oocq025_desc,oocq026,oocq026_desc,oocq027, 
          oocq027_desc,oocq028,oocq028_desc,oocq029,oocq030,oocq031,oocq032,oocq033,oocq034,oocq035,oocq036,oocq037,oocq038,oocq039,oocq040,oocq041,oocq042,oocq043,oocqmodid,oocqmoddt,oocqownid,oocqowndp,oocqcrtid,oocqcrtdp,oocqcrtdt 
 
         FROM s_detail1[1].oocqstus,s_detail1[1].oocq001,s_detail1[1].oocq002,s_detail1[1].oocql004,s_detail1[1].oocql005,s_detail1[1].oocq003,s_detail1[1].oocq004,s_detail1[1].oocq005,s_detail1[1].oocq006,s_detail1[1].oocq007,s_detail1[1].oocq008,s_detail1[1].oocq009,s_detail1[1].oocq010,s_detail1[1].oocq011, 
             s_detail1[1].oocq012,s_detail1[1].oocq013,s_detail1[1].oocq014,s_detail1[1].oocq015,s_detail1[1].oocq016,s_detail1[1].oocq017,s_detail1[1].oocq018,s_detail1[1].oocq019,s_detail1[1].oocq020,s_detail1[1].oocq021,s_detail1[1].oocq022,s_detail1[1].oocq023,s_detail1[1].oocq024,s_detail1[1].oocq024_desc, 
             s_detail1[1].oocq025,s_detail1[1].oocq025_desc,s_detail1[1].oocq026,s_detail1[1].oocq026_desc,s_detail1[1].oocq027,s_detail1[1].oocq027_desc,s_detail1[1].oocq028,s_detail1[1].oocq028_desc,s_detail1[1].oocq029,s_detail1[1].oocq030,s_detail1[1].oocq031,s_detail1[1].oocq032,s_detail1[1].oocq033, 
             s_detail1[1].oocq034,s_detail1[1].oocq035,s_detail1[1].oocq036,s_detail1[1].oocq037,s_detail1[1].oocq038,s_detail1[1].oocq039,s_detail1[1].oocq040,s_detail1[1].oocq041,s_detail1[1].oocq042,s_detail1[1].oocq043,s_detail2[1].oocqmodid,s_detail2[1].oocqmoddt,s_detail2[1].oocqownid,s_detail2[1].oocqowndp, 
             s_detail2[1].oocqcrtid,s_detail2[1].oocqcrtdp,s_detail2[1].oocqcrtdt 
      
         #應用 a11 樣板自動產生(Version:3)
         #共用欄位查詢處理  
         ##----<<oocqcrtdt>>----
         AFTER FIELD oocqcrtdt
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               IF NOT cl_chk_date_symbol(ls_result) THEN
                  LET ls_result = cl_add_date_extra_cond(ls_result)
               END IF
            END IF
            CALL FGL_DIALOG_SETBUFFER(ls_result)
 
         #----<<oocqmoddt>>----
         AFTER FIELD oocqmoddt
            CALL FGL_DIALOG_GETBUFFER() RETURNING ls_result
            IF NOT cl_null(ls_result) THEN
               IF NOT cl_chk_date_symbol(ls_result) THEN
                  LET ls_result = cl_add_date_extra_cond(ls_result)
               END IF
            END IF
            CALL FGL_DIALOG_SETBUFFER(ls_result)
         
         #----<<oocqcnfdt>>----
         
         #----<<oocqpstdt>>----
 
 
 
      
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqstus
            #add-point:BEFORE FIELD oocqstus name="query.b.page1.oocqstus"
            DISPLAY g_arg_oocq001 TO l_oocq001
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocqstus
            
            #add-point:AFTER FIELD oocqstus name="query.a.page1.oocqstus"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocqstus
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocqstus
            #add-point:ON ACTION controlp INFIELD oocqstus name="query.c.page1.oocqstus"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq001
            #add-point:BEFORE FIELD oocq001 name="query.b.page1.oocq001"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq001
            
            #add-point:AFTER FIELD oocq001 name="query.a.page1.oocq001"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq001
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq001
            #add-point:ON ACTION controlp INFIELD oocq001 name="query.c.page1.oocq001"
            
            #END add-point
 
 
         #Ctrlp:construct.c.page1.oocq002
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq002
            #add-point:ON ACTION controlp INFIELD oocq002 name="construct.c.page1.oocq002"
            #此段落由子樣板a08產生
            #開窗c段
            #230308-00012#34 add ---str---
            INITIALIZE g_qryparam.* TO NULL  
            LET g_qryparam.state = 'c'  
            #230308-00012#34 add ---end--- 
            LET g_qryparam.reqry = FALSE 
            LET g_qryparam.arg1 = g_arg_oocq001
            CALL q_oocq002()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO oocq002  #顯示到畫面上

            NEXT FIELD oocq002                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq002
            #add-point:BEFORE FIELD oocq002 name="query.b.page1.oocq002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq002
            
            #add-point:AFTER FIELD oocq002 name="query.a.page1.oocq002"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocql004
            #add-point:BEFORE FIELD oocql004 name="query.b.page1.oocql004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocql004
            
            #add-point:AFTER FIELD oocql004 name="query.a.page1.oocql004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocql004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocql004
            #add-point:ON ACTION controlp INFIELD oocql004 name="query.c.page1.oocql004"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocql005
            #add-point:BEFORE FIELD oocql005 name="query.b.page1.oocql005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocql005
            
            #add-point:AFTER FIELD oocql005 name="query.a.page1.oocql005"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocql005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocql005
            #add-point:ON ACTION controlp INFIELD oocql005 name="query.c.page1.oocql005"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq003
            #add-point:BEFORE FIELD oocq003 name="query.b.page1.oocq003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq003
            
            #add-point:AFTER FIELD oocq003 name="query.a.page1.oocq003"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq003
            #add-point:ON ACTION controlp INFIELD oocq003 name="query.c.page1.oocq003"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq004
            #add-point:BEFORE FIELD oocq004 name="query.b.page1.oocq004"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq004
            
            #add-point:AFTER FIELD oocq004 name="query.a.page1.oocq004"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq004
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq004
            #add-point:ON ACTION controlp INFIELD oocq004 name="query.c.page1.oocq004"
            IF g_arg_oocq001 <> '8010' THEN #190328-00005#24 add 
               #161205-00012#1-s-mod
               #CALL aooi301_open_qry('1',g_arg_oocq001,g_oocq_d[l_ac].oocq004) RETURNING l_return
               CALL aooi301_open_qry('1',g_arg_oocq001,'') RETURNING l_return
               #161205-00012#1-e-mod
            #190328-00005#24-S add 
            ELSE
               INITIALIZE g_qryparam.* TO NULL
               LET g_qryparam.state = 'c'
               LET g_qryparam.reqry = FALSE
               IF g_glap001_p <> '6' THEN 
                  LET g_qryparam.where = "glac001 = '",g_glaa004,"' AND  glac003 <>'1' AND glac006 = '1'",
                                         " AND glac002 IN (SELECT glad001 FROM glad_t ",
                                         "                  WHERE gladent=",g_enterprise," AND gladld='",g_glapld,"'",
                                         "                    AND glad035='N' AND gladstus='Y' )"
               ELSE
                  LET g_qryparam.where = "glac001 = '",g_glaa004,"' AND  glac003 <>'1' AND glac006 = '1' ",
                                         " AND glac002 IN (SELECT glad001 FROM glad_t ",
                                         "                  WHERE gladent = '",g_enterprise,"' AND gladld ='",g_glapld,"'",
                                         "                    AND gladstus = 'Y' )"
               END IF
               CALL aglt310_04()
               DISPLAY g_qryparam.return1 TO oocq004  #顯示到畫面上
               LET g_qryparam.where = ""
               NEXT FIELD oocq004                     #返回原欄位            
            END IF 
            #190328-00005#24-E add 
            
            DISPLAY l_return TO oocq004
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq005
            #add-point:BEFORE FIELD oocq005 name="query.b.page1.oocq005"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq005
            
            #add-point:AFTER FIELD oocq005 name="query.a.page1.oocq005"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq005
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq005
            #add-point:ON ACTION controlp INFIELD oocq005 name="query.c.page1.oocq005"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('2',g_arg_oocq001,g_oocq_d[l_ac].oocq005) RETURNING l_return
            CALL aooi301_open_qry('2',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq005
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq006
            #add-point:BEFORE FIELD oocq006 name="query.b.page1.oocq006"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq006
            
            #add-point:AFTER FIELD oocq006 name="query.a.page1.oocq006"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq006
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq006
            #add-point:ON ACTION controlp INFIELD oocq006 name="query.c.page1.oocq006"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('3',g_arg_oocq001,g_oocq_d[l_ac].oocq006) RETURNING l_return
            CALL aooi301_open_qry('3',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq006
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq007
            #add-point:BEFORE FIELD oocq007 name="query.b.page1.oocq007"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq007
            
            #add-point:AFTER FIELD oocq007 name="query.a.page1.oocq007"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq007
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq007
            #add-point:ON ACTION controlp INFIELD oocq007 name="query.c.page1.oocq007"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('4',g_arg_oocq001,g_oocq_d[l_ac].oocq007) RETURNING l_return
            CALL aooi301_open_qry('4',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq007
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq008
            #add-point:BEFORE FIELD oocq008 name="query.b.page1.oocq008"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq008
            
            #add-point:AFTER FIELD oocq008 name="query.a.page1.oocq008"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq008
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq008
            #add-point:ON ACTION controlp INFIELD oocq008 name="query.c.page1.oocq008"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('5',g_arg_oocq001,g_oocq_d[l_ac].oocq008) RETURNING l_return
            CALL aooi301_open_qry('5',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq008
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq009
            #add-point:BEFORE FIELD oocq009 name="query.b.page1.oocq009"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq009
            
            #add-point:AFTER FIELD oocq009 name="query.a.page1.oocq009"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq009
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq009
            #add-point:ON ACTION controlp INFIELD oocq009 name="query.c.page1.oocq009"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('6',g_arg_oocq001,g_oocq_d[l_ac].oocq009) RETURNING l_return
            CALL aooi301_open_qry('6',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq009
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq010
            #add-point:BEFORE FIELD oocq010 name="query.b.page1.oocq010"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq010
            
            #add-point:AFTER FIELD oocq010 name="query.a.page1.oocq010"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq010
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq010
            #add-point:ON ACTION controlp INFIELD oocq010 name="query.c.page1.oocq010"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('7',g_arg_oocq001,g_oocq_d[l_ac].oocq010) RETURNING l_return
            CALL aooi301_open_qry('7',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq010
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq011
            #add-point:BEFORE FIELD oocq011 name="query.b.page1.oocq011"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq011
            
            #add-point:AFTER FIELD oocq011 name="query.a.page1.oocq011"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq011
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq011
            #add-point:ON ACTION controlp INFIELD oocq011 name="query.c.page1.oocq011"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('8',g_arg_oocq001,g_oocq_d[l_ac].oocq011) RETURNING l_return
            CALL aooi301_open_qry('8',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq011
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq012
            #add-point:BEFORE FIELD oocq012 name="query.b.page1.oocq012"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq012
            
            #add-point:AFTER FIELD oocq012 name="query.a.page1.oocq012"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq012
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq012
            #add-point:ON ACTION controlp INFIELD oocq012 name="query.c.page1.oocq012"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('9',g_arg_oocq001,g_oocq_d[l_ac].oocq012) RETURNING l_return
            CALL aooi301_open_qry('9',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq012
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq013
            #add-point:BEFORE FIELD oocq013 name="query.b.page1.oocq013"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq013
            
            #add-point:AFTER FIELD oocq013 name="query.a.page1.oocq013"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq013
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq013
            #add-point:ON ACTION controlp INFIELD oocq013 name="query.c.page1.oocq013"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('10',g_arg_oocq001,g_oocq_d[l_ac].oocq013) RETURNING l_return
            CALL aooi301_open_qry('10',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq013
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq014
            #add-point:BEFORE FIELD oocq014 name="query.b.page1.oocq014"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq014
            
            #add-point:AFTER FIELD oocq014 name="query.a.page1.oocq014"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq014
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq014
            #add-point:ON ACTION controlp INFIELD oocq014 name="query.c.page1.oocq014"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('11',g_arg_oocq001,g_oocq_d[l_ac].oocq014) RETURNING l_return
            CALL aooi301_open_qry('11',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq014
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq015
            #add-point:BEFORE FIELD oocq015 name="query.b.page1.oocq015"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq015
            
            #add-point:AFTER FIELD oocq015 name="query.a.page1.oocq015"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq015
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq015
            #add-point:ON ACTION controlp INFIELD oocq015 name="query.c.page1.oocq015"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('12',g_arg_oocq001,g_oocq_d[l_ac].oocq015) RETURNING l_return
            CALL aooi301_open_qry('12',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq015
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq016
            #add-point:BEFORE FIELD oocq016 name="query.b.page1.oocq016"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq016
            
            #add-point:AFTER FIELD oocq016 name="query.a.page1.oocq016"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq016
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq016
            #add-point:ON ACTION controlp INFIELD oocq016 name="query.c.page1.oocq016"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('13',g_arg_oocq001,g_oocq_d[l_ac].oocq016) RETURNING l_return
            CALL aooi301_open_qry('13',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq016
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq017
            #add-point:BEFORE FIELD oocq017 name="query.b.page1.oocq017"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq017
            
            #add-point:AFTER FIELD oocq017 name="query.a.page1.oocq017"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq017
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq017
            #add-point:ON ACTION controlp INFIELD oocq017 name="query.c.page1.oocq017"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('14',g_arg_oocq001,g_oocq_d[l_ac].oocq017) RETURNING l_return
            CALL aooi301_open_qry('14',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq017
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq018
            #add-point:BEFORE FIELD oocq018 name="query.b.page1.oocq018"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq018
            
            #add-point:AFTER FIELD oocq018 name="query.a.page1.oocq018"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq018
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq018
            #add-point:ON ACTION controlp INFIELD oocq018 name="query.c.page1.oocq018"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('15',g_arg_oocq001,g_oocq_d[l_ac].oocq018) RETURNING l_return
            CALL aooi301_open_qry('15',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq018
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq019
            #add-point:BEFORE FIELD oocq019 name="query.b.page1.oocq019"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq019
            
            #add-point:AFTER FIELD oocq019 name="query.a.page1.oocq019"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq019
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq019
            #add-point:ON ACTION controlp INFIELD oocq019 name="query.c.page1.oocq019"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('16',g_arg_oocq001,g_oocq_d[l_ac].oocq019) RETURNING l_return
            CALL aooi301_open_qry('16',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq019
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq020
            #add-point:BEFORE FIELD oocq020 name="query.b.page1.oocq020"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq020
            
            #add-point:AFTER FIELD oocq020 name="query.a.page1.oocq020"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq020
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq020
            #add-point:ON ACTION controlp INFIELD oocq020 name="query.c.page1.oocq020"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('17',g_arg_oocq001,g_oocq_d[l_ac].oocq020) RETURNING l_return
            CALL aooi301_open_qry('17',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq020
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq021
            #add-point:BEFORE FIELD oocq021 name="query.b.page1.oocq021"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq021
            
            #add-point:AFTER FIELD oocq021 name="query.a.page1.oocq021"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq021
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq021
            #add-point:ON ACTION controlp INFIELD oocq021 name="query.c.page1.oocq021"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('18',g_arg_oocq001,g_oocq_d[l_ac].oocq021) RETURNING l_return
            CALL aooi301_open_qry('18',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq021
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq022
            #add-point:BEFORE FIELD oocq022 name="query.b.page1.oocq022"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq022
            
            #add-point:AFTER FIELD oocq022 name="query.a.page1.oocq022"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq022
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq022
            #add-point:ON ACTION controlp INFIELD oocq022 name="query.c.page1.oocq022"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('19',g_arg_oocq001,g_oocq_d[l_ac].oocq022) RETURNING l_return
            CALL aooi301_open_qry('19',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq022
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq023
            #add-point:BEFORE FIELD oocq023 name="query.b.page1.oocq023"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq023
            
            #add-point:AFTER FIELD oocq023 name="query.a.page1.oocq023"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq023
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq023
            #add-point:ON ACTION controlp INFIELD oocq023 name="query.c.page1.oocq023"
            #161205-00012#1-s-mod
            #CALL aooi301_open_qry('20',g_arg_oocq001,g_oocq_d[l_ac].oocq023) RETURNING l_return
            CALL aooi301_open_qry('20',g_arg_oocq001,'') RETURNING l_return
            #161205-00012#1-e-mod
            DISPLAY l_return TO oocq023
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq024
            #add-point:BEFORE FIELD oocq024 name="query.b.page1.oocq024"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq024
            
            #add-point:AFTER FIELD oocq024 name="query.a.page1.oocq024"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq024
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq024
            #add-point:ON ACTION controlp INFIELD oocq024 name="query.c.page1.oocq024"
           #CALL aooi301_open_qry2('1',g_arg_oocq001,g_oocq_d[l_ac].oocq024) RETURNING l_return   #190712-00039#1 mark
            CALL aooi301_open_qry2('1',g_arg_oocq001,'') RETURNING l_return   #190712-00039#1 add
            DISPLAY l_return TO oocq024
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq024_desc
            #add-point:BEFORE FIELD oocq024_desc name="query.b.page1.oocq024_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq024_desc
            
            #add-point:AFTER FIELD oocq024_desc name="query.a.page1.oocq024_desc"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq024_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq024_desc
            #add-point:ON ACTION controlp INFIELD oocq024_desc name="query.c.page1.oocq024_desc"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq025
            #add-point:BEFORE FIELD oocq025 name="query.b.page1.oocq025"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq025
            
            #add-point:AFTER FIELD oocq025 name="query.a.page1.oocq025"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq025
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq025
            #add-point:ON ACTION controlp INFIELD oocq025 name="query.c.page1.oocq025"
           #CALL aooi301_open_qry2('2',g_arg_oocq001,g_oocq_d[l_ac].oocq025) RETURNING l_return   #190712-00039#1 mark
            CALL aooi301_open_qry2('2',g_arg_oocq001,'') RETURNING l_return   #190712-00039#1 add
            DISPLAY l_return TO oocq025
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq025_desc
            #add-point:BEFORE FIELD oocq025_desc name="query.b.page1.oocq025_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq025_desc
            
            #add-point:AFTER FIELD oocq025_desc name="query.a.page1.oocq025_desc"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq025_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq025_desc
            #add-point:ON ACTION controlp INFIELD oocq025_desc name="query.c.page1.oocq025_desc"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq026
            #add-point:BEFORE FIELD oocq026 name="query.b.page1.oocq026"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq026
            
            #add-point:AFTER FIELD oocq026 name="query.a.page1.oocq026"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq026
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq026
            #add-point:ON ACTION controlp INFIELD oocq026 name="query.c.page1.oocq026"
           #CALL aooi301_open_qry2('3',g_arg_oocq001,g_oocq_d[l_ac].oocq026) RETURNING l_return   #190712-00039#1 mark
            CALL aooi301_open_qry2('3',g_arg_oocq001,'') RETURNING l_return   #190712-00039#1 add
            DISPLAY l_return TO oocq026
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq026_desc
            #add-point:BEFORE FIELD oocq026_desc name="query.b.page1.oocq026_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq026_desc
            
            #add-point:AFTER FIELD oocq026_desc name="query.a.page1.oocq026_desc"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq026_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq026_desc
            #add-point:ON ACTION controlp INFIELD oocq026_desc name="query.c.page1.oocq026_desc"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq027
            #add-point:BEFORE FIELD oocq027 name="query.b.page1.oocq027"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq027
            
            #add-point:AFTER FIELD oocq027 name="query.a.page1.oocq027"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq027
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq027
            #add-point:ON ACTION controlp INFIELD oocq027 name="query.c.page1.oocq027"
           #CALL aooi301_open_qry2('4',g_arg_oocq001,g_oocq_d[l_ac].oocq027) RETURNING l_return   #190712-00039#1 mark
            CALL aooi301_open_qry2('4',g_arg_oocq001,'') RETURNING l_return   #190712-00039#1 add
            DISPLAY l_return TO oocq027
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq027_desc
            #add-point:BEFORE FIELD oocq027_desc name="query.b.page1.oocq027_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq027_desc
            
            #add-point:AFTER FIELD oocq027_desc name="query.a.page1.oocq027_desc"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq027_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq027_desc
            #add-point:ON ACTION controlp INFIELD oocq027_desc name="query.c.page1.oocq027_desc"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq028
            #add-point:BEFORE FIELD oocq028 name="query.b.page1.oocq028"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq028
            
            #add-point:AFTER FIELD oocq028 name="query.a.page1.oocq028"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq028
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq028
            #add-point:ON ACTION controlp INFIELD oocq028 name="query.c.page1.oocq028"
           #CALL aooi301_open_qry2('5',g_arg_oocq001,g_oocq_d[l_ac].oocq028) RETURNING l_return   #190712-00039#1 mark
            CALL aooi301_open_qry2('5',g_arg_oocq001,'') RETURNING l_return   #190712-00039#1 add
            DISPLAY l_return TO oocq028
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq028_desc
            #add-point:BEFORE FIELD oocq028_desc name="query.b.page1.oocq028_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq028_desc
            
            #add-point:AFTER FIELD oocq028_desc name="query.a.page1.oocq028_desc"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq028_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq028_desc
            #add-point:ON ACTION controlp INFIELD oocq028_desc name="query.c.page1.oocq028_desc"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq029
            #add-point:BEFORE FIELD oocq029 name="query.b.page1.oocq029"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq029
            
            #add-point:AFTER FIELD oocq029 name="query.a.page1.oocq029"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq029
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq029
            #add-point:ON ACTION controlp INFIELD oocq029 name="query.c.page1.oocq029"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq030
            #add-point:BEFORE FIELD oocq030 name="query.b.page1.oocq030"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq030
            
            #add-point:AFTER FIELD oocq030 name="query.a.page1.oocq030"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq030
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq030
            #add-point:ON ACTION controlp INFIELD oocq030 name="query.c.page1.oocq030"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq031
            #add-point:BEFORE FIELD oocq031 name="query.b.page1.oocq031"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq031
            
            #add-point:AFTER FIELD oocq031 name="query.a.page1.oocq031"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq031
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq031
            #add-point:ON ACTION controlp INFIELD oocq031 name="query.c.page1.oocq031"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq032
            #add-point:BEFORE FIELD oocq032 name="query.b.page1.oocq032"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq032
            
            #add-point:AFTER FIELD oocq032 name="query.a.page1.oocq032"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq032
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq032
            #add-point:ON ACTION controlp INFIELD oocq032 name="query.c.page1.oocq032"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq033
            #add-point:BEFORE FIELD oocq033 name="query.b.page1.oocq033"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq033
            
            #add-point:AFTER FIELD oocq033 name="query.a.page1.oocq033"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:query.c.page1.oocq033
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq033
            #add-point:ON ACTION controlp INFIELD oocq033 name="query.c.page1.oocq033"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq034
            #add-point:BEFORE FIELD oocq034 name="query.b.page1.oocq034"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq034
            
            #add-point:AFTER FIELD oocq034 name="query.a.page1.oocq034"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq034
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq034
            #add-point:ON ACTION controlp INFIELD oocq034 name="query.c.page1.oocq034"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq035
            #add-point:BEFORE FIELD oocq035 name="query.b.page1.oocq035"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq035
            
            #add-point:AFTER FIELD oocq035 name="query.a.page1.oocq035"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq035
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq035
            #add-point:ON ACTION controlp INFIELD oocq035 name="query.c.page1.oocq035"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq036
            #add-point:BEFORE FIELD oocq036 name="query.b.page1.oocq036"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq036
            
            #add-point:AFTER FIELD oocq036 name="query.a.page1.oocq036"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq036
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq036
            #add-point:ON ACTION controlp INFIELD oocq036 name="query.c.page1.oocq036"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq037
            #add-point:BEFORE FIELD oocq037 name="query.b.page1.oocq037"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq037
            
            #add-point:AFTER FIELD oocq037 name="query.a.page1.oocq037"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq037
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq037
            #add-point:ON ACTION controlp INFIELD oocq037 name="query.c.page1.oocq037"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq038
            #add-point:BEFORE FIELD oocq038 name="query.b.page1.oocq038"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq038
            
            #add-point:AFTER FIELD oocq038 name="query.a.page1.oocq038"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq038
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq038
            #add-point:ON ACTION controlp INFIELD oocq038 name="query.c.page1.oocq038"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq039
            #add-point:BEFORE FIELD oocq039 name="query.b.page1.oocq039"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq039
            
            #add-point:AFTER FIELD oocq039 name="query.a.page1.oocq039"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq039
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq039
            #add-point:ON ACTION controlp INFIELD oocq039 name="query.c.page1.oocq039"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq040
            #add-point:BEFORE FIELD oocq040 name="query.b.page1.oocq040"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq040
            
            #add-point:AFTER FIELD oocq040 name="query.a.page1.oocq040"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq040
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq040
            #add-point:ON ACTION controlp INFIELD oocq040 name="query.c.page1.oocq040"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq041
            #add-point:BEFORE FIELD oocq041 name="query.b.page1.oocq041"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq041
            
            #add-point:AFTER FIELD oocq041 name="query.a.page1.oocq041"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq041
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq041
            #add-point:ON ACTION controlp INFIELD oocq041 name="query.c.page1.oocq041"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq042
            #add-point:BEFORE FIELD oocq042 name="query.b.page1.oocq042"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq042
            
            #add-point:AFTER FIELD oocq042 name="query.a.page1.oocq042"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq042
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq042
            #add-point:ON ACTION controlp INFIELD oocq042 name="query.c.page1.oocq042"
            
            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq043
            #add-point:BEFORE FIELD oocq043 name="query.b.page1.oocq043"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq043
            
            #add-point:AFTER FIELD oocq043 name="query.a.page1.oocq043"
            
            #END add-point
            
 
            
 
         #Ctrlp:query.c.page1.oocq043
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq043
            #add-point:ON ACTION controlp INFIELD oocq043 name="query.c.page1.oocq043"
            
            #END add-point
 
 
  
         
                  #Ctrlp:construct.c.page2.oocqmodid
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocqmodid
            #add-point:ON ACTION controlp INFIELD oocqmodid name="construct.c.page2.oocqmodid"
            #此段落由子樣板a08產生
            #開窗c段
            #230308-00012#34 add ---str---
            INITIALIZE g_qryparam.* TO NULL  
            LET g_qryparam.state = 'c'  
            #230308-00012#34 add ---end--- 
            LET g_qryparam.reqry = FALSE
            CALL q_ooag001()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO oocqmodid  #顯示到畫面上

            NEXT FIELD oocqmodid                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqmodid
            #add-point:BEFORE FIELD oocqmodid name="query.b.page2.oocqmodid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocqmodid
            
            #add-point:AFTER FIELD oocqmodid name="query.a.page2.oocqmodid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqmoddt
            #add-point:BEFORE FIELD oocqmoddt name="query.b.page2.oocqmoddt"
            
            #END add-point
 
 
         #Ctrlp:construct.c.page2.oocqownid
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocqownid
            #add-point:ON ACTION controlp INFIELD oocqownid name="construct.c.page2.oocqownid"
            #此段落由子樣板a08產生
            #開窗c段
            #230308-00012#34 add ---str---
            INITIALIZE g_qryparam.* TO NULL  
            LET g_qryparam.state = 'c'  
            #230308-00012#34 add ---end--- 
            LET g_qryparam.reqry = FALSE
            CALL q_ooag001()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO oocqownid  #顯示到畫面上

            NEXT FIELD oocqownid                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqownid
            #add-point:BEFORE FIELD oocqownid name="query.b.page2.oocqownid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocqownid
            
            #add-point:AFTER FIELD oocqownid name="query.a.page2.oocqownid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page2.oocqowndp
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocqowndp
            #add-point:ON ACTION controlp INFIELD oocqowndp name="construct.c.page2.oocqowndp"
            #此段落由子樣板a08產生
            #開窗c段
            #230308-00012#34 add ---str---
            INITIALIZE g_qryparam.* TO NULL  
            LET g_qryparam.state = 'c'  
            #230308-00012#34 add ---end--- 
            LET g_qryparam.reqry = FALSE
            CALL q_ooeg001_9()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO oocqowndp  #顯示到畫面上

            NEXT FIELD oocqowndp                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqowndp
            #add-point:BEFORE FIELD oocqowndp name="query.b.page2.oocqowndp"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocqowndp
            
            #add-point:AFTER FIELD oocqowndp name="query.a.page2.oocqowndp"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page2.oocqcrtid
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocqcrtid
            #add-point:ON ACTION controlp INFIELD oocqcrtid name="construct.c.page2.oocqcrtid"
            #此段落由子樣板a08產生
            #開窗c段
            #230308-00012#34 add ---str---
            INITIALIZE g_qryparam.* TO NULL  
            LET g_qryparam.state = 'c'  
            #230308-00012#34 add ---end--- 
            LET g_qryparam.reqry = FALSE
            CALL q_ooag001()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO oocqcrtid  #顯示到畫面上

            NEXT FIELD oocqcrtid                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqcrtid
            #add-point:BEFORE FIELD oocqcrtid name="query.b.page2.oocqcrtid"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocqcrtid
            
            #add-point:AFTER FIELD oocqcrtid name="query.a.page2.oocqcrtid"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #Ctrlp:construct.c.page2.oocqcrtdp
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocqcrtdp
            #add-point:ON ACTION controlp INFIELD oocqcrtdp name="construct.c.page2.oocqcrtdp"
            #此段落由子樣板a08產生
            #開窗c段
            #230308-00012#34 add ---str---
            INITIALIZE g_qryparam.* TO NULL  
            LET g_qryparam.state = 'c'  
            #230308-00012#34 add ---end--- 
            LET g_qryparam.reqry = FALSE
            CALL q_ooeg001_9()                           #呼叫開窗
            DISPLAY g_qryparam.return1 TO oocqcrtdp  #顯示到畫面上

            NEXT FIELD oocqcrtdp                     #返回原欄位


            #END add-point
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqcrtdp
            #add-point:BEFORE FIELD oocqcrtdp name="query.b.page2.oocqcrtdp"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocqcrtdp
            
            #add-point:AFTER FIELD oocqcrtdp name="query.a.page2.oocqcrtdp"
            
            #END add-point
                        #應用 a77 樣板自動產生(Version:2)
            CALL FGL_DIALOG_GETBUFFER() RETURNING lp_str
            IF NOT cl_null(lp_str) THEN
               LET lp_str = cl_ap_code_fuzzyquery(lp_str)   #模糊查詢功能
               CALL FGL_DIALOG_SETBUFFER(lp_str)
            END IF
 
 
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqcrtdt
            #add-point:BEFORE FIELD oocqcrtdt name="query.b.page2.oocqcrtdt"
            
            #END add-point
 
 
  
 
      
         BEFORE CONSTRUCT
            #add-point:cs段more_construct name="cs.before_construct"
            
            #end add-point 
      
      END CONSTRUCT
  
      #add-point:query段more_construct name="query.more_construct"
      
      #end add-point 
  
      BEFORE DIALOG 
         CALL cl_qbe_init()
         #add-point:query段before_dialog name="query.before_dialog"
         
         #end add-point 
      
      ON ACTION qbe_select
         CLEAR FORM #200326-00032#1
         CALL cl_qbe_list("c") RETURNING ls_wc
      
      ON ACTION qbe_save
         CALL cl_qbe_save()
      
      ON ACTION accept 
         CALL cl_qbe_auto_save() #180530-00049#1
         ACCEPT DIALOG
         
      ON ACTION cancel
         LET INT_FLAG = 1
      #  CANCEL DIALOG   #(ver:44) mark
         EXIT DIALOG   #(ver:44)
      
      #交談指令共用ACTION
      &include "common_action.4gl"
      CONTINUE DIALOG 
   END DIALOG
 
   #add-point:query段after_construct name="query.after_construct"
   
   #end add-point
 
   IF INT_FLAG THEN
      LET INT_FLAG = 0
      #還原
      #LET g_wc2 = ls_wc
      LET g_wc2 = " 1=2"
      RETURN
   ELSE
      LET g_error_show = 1
      LET g_detail_idx = 1
   END IF
    
   CALL aooi301_b_fill(g_wc2)
   LET g_data_owner = g_oocq2_d[g_detail_idx].oocqownid   #(ver:35)
   LET g_data_dept = g_oocq2_d[g_detail_idx].oocqowndp   #(ver:35)
   LET g_data_crtid = g_oocq2_d[g_detail_idx].oocqcrtid   #180201-00054
   LET g_data_crtdp = g_oocq2_d[g_detail_idx].oocqcrtdp   #180201-00054
 
   IF g_detail_cnt = 0 AND NOT INT_FLAG THEN
      INITIALIZE g_errparam TO NULL 
      LET g_errparam.extend = "" 
      LET g_errparam.code = -100 
      LET g_errparam.popup = TRUE 
      CALL cl_err()
   END IF
   
   LET INT_FLAG = FALSE
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.insert" type="s" >}
#+ 資料新增
PRIVATE FUNCTION aooi301_insert() RETURNS ()   #200213-00032
   #add-point:insert段define(客製用) name="insert.define_customerization"
   
   #end add-point
   #add-point:delete段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="insert.define"
   
   #end add-point                
   
   #add-point:Function前置處理  name="insert.pre_function"
   
   #end add-point
   
   #add-point:單身新增前 name="insert.b_insert"
   LET g_chkaction = 'Y'      #230829-00004#1 add      
   #end add-point
   
   LET g_insert = 'Y'
   CALL aooi301_modify()
            
   #add-point:單身新增後 name="insert.a_insert"
   
   #end add-point
 
END FUNCTION
 
{</section>}
 
{<section id="aooi301.modify" type="s" >}
#+ 資料修改
PRIVATE FUNCTION aooi301_modify() RETURNS ()   #200213-00032
   #add-point:modify段define(客製用) name="modify.define_customerization"
   
   #end add-point
   DEFINE  l_cmd                  LIKE type_t.chr1
   DEFINE  l_ac_t                 LIKE type_t.num10               #未取消的ARRAY CNT 
   DEFINE  l_n                    LIKE type_t.num10               #檢查重複用  
   DEFINE  l_cnt                  LIKE type_t.num10               #檢查重複用  
   DEFINE  l_lock_sw              LIKE type_t.chr1                #單身鎖住否  
   DEFINE  l_allow_insert         LIKE type_t.num5                #可新增否 
   DEFINE  l_allow_delete         LIKE type_t.num5                #可刪除否  
   DEFINE  l_count                LIKE type_t.num10
   DEFINE  l_i                    LIKE type_t.num10
   DEFINE  ls_return              STRING
   DEFINE  l_var_keys             DYNAMIC ARRAY OF STRING
   DEFINE  l_field_keys           DYNAMIC ARRAY OF STRING
   DEFINE  l_vars                 DYNAMIC ARRAY OF STRING
   DEFINE  l_fields               DYNAMIC ARRAY OF STRING
   DEFINE  l_var_keys_bak         DYNAMIC ARRAY OF STRING
   DEFINE  li_reproduce           LIKE type_t.num10
   DEFINE  li_reproduce_target    LIKE type_t.num10
   DEFINE  lb_reproduce           BOOLEAN
   DEFINE  l_insert               BOOLEAN
   DEFINE  ls_mdl_str             STRING   #180411-00062
   DEFINE  ls_sqladdon_t          STRING   #200828-00027
   #add-point:modify段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="modify.define"
   DEFINE  l_sql                  STRING #151215-00002#1-add
   #add--160809-00047#2 By shiun--(S)
   DEFINE  l_success             LIKE type_t.num5
   DEFINE  l_use                 LIKE type_t.num5
   #add--160809-00047#2 By shiun--(E)
   DEFINE  l_j                   LIKE type_t.num10  #170830-00058#23 add
   #end add-point 
   
   #add-point:Function前置處理  name="modify.pre_function"
   
   #end add-point
   
#  LET g_action_choice = ""   #(ver:35) mark
   
   LET g_qryparam.state = "i"
 
   LET l_allow_insert = cl_auth_detail_input("insert")
   LET l_allow_delete = cl_auth_detail_input("delete")
   
   #add-point:modify開始前 name="modify.define_sql"
   
   #end add-point
   
   LET INT_FLAG = FALSE
   LET lb_reproduce = FALSE
   LET l_insert = FALSE
 
   #關閉被遮罩相關欄位輸入, 無法確定USER是否會需要輸入此欄位
   #因此先行關閉, 若有需要可於下方add-point中自行開啟
   CALL cl_mask_set_no_entry()
 
   #add-point:modify段修改前 name="modify.before_input"
   LET g_chkaction = 'Y'      #230829-00004#1 add
   #end add-point
 
   DIALOG ATTRIBUTES(UNBUFFERED,FIELD ORDER FORM)
 
      #Page1 預設值產生於此處
      INPUT ARRAY g_oocq_d FROM s_detail1.*
          ATTRIBUTE(COUNT = g_detail_cnt,WITHOUT DEFAULTS, #MAXCOUNT = g_max_rec,
                  INSERT ROW = l_allow_insert, 
                  DELETE ROW = l_allow_delete,
                  APPEND ROW = l_allow_insert)
 
         #自訂ACTION(detail_input,page_1)
         
 
         #應用 a43 樣板自動產生(Version:4)
         ON ACTION update_item
            LET g_action_choice="update_item"
            IF cl_auth_chk_act("update_item") THEN
               
               #add-point:ON ACTION update_item name="input.detail_input.page1.update_item"
               IF NOT cl_null(g_oocq_d[l_ac].oocq002) THEN
                  CALL n_oocql(g_arg_oocq001,g_oocq_d[l_ac].oocq002)    
                  INITIALIZE g_ref_fields TO NULL
                  LET g_ref_fields[1] = g_arg_oocq001
                  LET g_ref_fields[2] = g_oocq_d[l_ac].oocq002
                  CALL ap_ref_array2(g_ref_fields," SELECT oocql004,oocql005 FROM oocql_t WHERE oocqlent = '"
                      ||g_enterprise||"' AND oocql001 = ? AND oocql002 = ? AND oocql003 = '"||g_dlang||"'","") RETURNING g_rtn_fields
                  LET g_oocq_d[l_ac].oocql004= g_rtn_fields[1]
                  LET g_oocq_d[l_ac].oocql005= g_rtn_fields[2]

                  DISPLAY BY NAME g_oocq_d[l_ac].oocql004
                  DISPLAY BY NAME g_oocq_d[l_ac].oocql005
               END IF
               #END add-point
            END IF
 
 
 
 
         
         BEFORE INPUT
            IF g_insert = 'Y' AND NOT cl_null(g_insert) THEN 
              CALL FGL_SET_ARR_CURR(g_oocq_d.getLength()+1) 
              LET g_insert = 'N' 
           END IF 
 
            CALL aooi301_b_fill(g_wc2)
            LET g_detail_cnt = g_oocq_d.getLength()
         
         BEFORE ROW
            #add-point:modify段before row name="input.body.before_row2"
 
            #end add-point  
            #(ver:42) ---start---
            LET g_current_page = 1
            CALL aooi301_idx_chk()
            #(ver:42) --- end ---
            LET l_insert = FALSE
            LET g_detail_idx = DIALOG.getCurrentRow("s_detail1")
            LET l_cmd = ''
            LET l_ac_t = l_ac 
            LET l_ac = g_detail_idx
            LET l_lock_sw = 'N'            #DEFAULT
            LET l_n = ARR_COUNT()
            DISPLAY l_ac TO FORMONLY.idx
            DISPLAY g_oocq_d.getLength() TO FORMONLY.cnt
         
            CALL s_transaction_begin()
            LET g_detail_cnt = g_oocq_d.getLength()
            
            IF g_detail_cnt >= l_ac 
               AND g_oocq_d[l_ac].oocq001 IS NOT NULL
               AND g_oocq_d[l_ac].oocq002 IS NOT NULL
 
            THEN
               LET l_cmd='u'
               LET g_oocq_d_t.* = g_oocq_d[l_ac].*  #BACKUP
               LET g_oocq_d_o.* = g_oocq_d[l_ac].*  #BACKUP
               IF NOT aooi301_lock_b("oocq_t") THEN
                  LET l_lock_sw='Y'
               ELSE
                  FETCH aooi301_bcl INTO g_oocq_d[l_ac].oocqstus,g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002,g_oocq_d[l_ac].oocq003,g_oocq_d[l_ac].oocq004,g_oocq_d[l_ac].oocq005,g_oocq_d[l_ac].oocq006,g_oocq_d[l_ac].oocq007,g_oocq_d[l_ac].oocq008,g_oocq_d[l_ac].oocq009,g_oocq_d[l_ac].oocq010,g_oocq_d[l_ac].oocq011, 
                      g_oocq_d[l_ac].oocq012,g_oocq_d[l_ac].oocq013,g_oocq_d[l_ac].oocq014,g_oocq_d[l_ac].oocq015,g_oocq_d[l_ac].oocq016,g_oocq_d[l_ac].oocq017,g_oocq_d[l_ac].oocq018,g_oocq_d[l_ac].oocq019,g_oocq_d[l_ac].oocq020,g_oocq_d[l_ac].oocq021,g_oocq_d[l_ac].oocq022,g_oocq_d[l_ac].oocq023,g_oocq_d[l_ac].oocq024, 
                      g_oocq_d[l_ac].oocq025,g_oocq_d[l_ac].oocq026,g_oocq_d[l_ac].oocq027,g_oocq_d[l_ac].oocq028,g_oocq_d[l_ac].oocq029,g_oocq_d[l_ac].oocq030,g_oocq_d[l_ac].oocq031,g_oocq_d[l_ac].oocq032,g_oocq_d[l_ac].oocq033,g_oocq_d[l_ac].oocq034,g_oocq_d[l_ac].oocq035,g_oocq_d[l_ac].oocq036,g_oocq_d[l_ac].oocq037, 
                      g_oocq_d[l_ac].oocq038,g_oocq_d[l_ac].oocq039,g_oocq_d[l_ac].oocq040,g_oocq_d[l_ac].oocq041,g_oocq_d[l_ac].oocq042,g_oocq_d[l_ac].oocq043,g_oocq2_d[l_ac].oocq001,g_oocq2_d[l_ac].oocq002,g_oocq2_d[l_ac].oocqmodid,g_oocq2_d[l_ac].oocqmoddt,g_oocq2_d[l_ac].oocqownid,g_oocq2_d[l_ac].oocqowndp, 
                      g_oocq2_d[l_ac].oocqcrtid,g_oocq2_d[l_ac].oocqcrtdp,g_oocq2_d[l_ac].oocqcrtdt
                  IF SQLCA.SQLCODE THEN
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = g_oocq_d_t.oocq001,":",SQLERRMESSAGE  
                     LET g_errparam.code = SQLCA.SQLCODE
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')   #(ver:39)   #190806-00019
                     CALL cl_err()
                     LET l_lock_sw = "Y"
                     RETURN   #190806-00019
                  END IF
                  
                  #遮罩相關處理
                  LET g_oocq_d_mask_o[l_ac].* =  g_oocq_d[l_ac].*
                  CALL aooi301_oocq_t_mask()
                  LET g_oocq_d_mask_n[l_ac].* =  g_oocq_d[l_ac].*
                  
                  CALL aooi301_detail_show()
                  CALL cl_show_fld_cont()
               END IF
            ELSE
               LET l_cmd='a'
            END IF
            CALL aooi301_set_entry_b(l_cmd)
            CALL aooi301_set_no_entry_b(l_cmd)
            #add-point:modify段before row name="input.body.before_row"
            #170830-00058#23-S add
            IF g_dgenv <> 's' AND g_oocq_d[l_ac].oocq014 = 'N' AND g_argv[01] = "1143" THEN  #180108-00023#1 add g_argv[01]
               INITIALIZE g_errparam TO NULL
               LET g_errparam.code = 'axc-00924'
               LET g_errparam.extend = g_oocq_d[l_ac].oocq002
               LET g_errparam.popup = TRUE
               CALL cl_err()                
               LET l_j = 0
               FOR l_i = l_ac TO g_oocq_d.getLength()
                  IF g_oocq_d[l_i].oocq014 = 'Y' THEN
                     LET l_j = l_i
                     EXIT FOR 
                  END IF
               END FOR 
               IF l_j <> 0 THEN
                   LET l_ac = l_j
                   CALL fgl_set_arr_curr(l_ac)
                   CONTINUE DIALOG                 
                   LET g_before_input_done = FALSE
                   CALL aooi301_set_entry_b(l_cmd)
                   CALL aooi301_set_no_entry_b(l_cmd)
                   LET g_before_input_done = TRUE
                   LET g_oocq_d_t.* = g_oocq_d[l_ac].*  #BACKUP
                   LET g_oocq_d_o.* = g_oocq_d[l_ac].*  #BACKUP
               ELSE
                   CALL s_transaction_end('N','0')
                   EXIT DIALOG
               END IF                     
            END IF 
            #170830-00058#23-E add            
            #240627-00028#34 add-s
            IF cl_null(g_oocq_d[l_ac].oocq016) THEN
               LET g_oocq_d[l_ac].oocq016 = 'N'
               UPDATE oocq_t SET oocq016 = g_oocq_d[l_ac].oocq016
                WHERE oocqent = g_enterprise
                  AND oocq001 = g_oocq_d[l_ac].oocq001 
                  AND oocq002 = g_oocq_d[l_ac].oocq002  
            END IF
            #240627-00028#34 add-e
            #end add-point  
            #其他table資料備份(確定是否更改用)
            
LET g_detail_multi_table_t.oocql001 = g_oocq_d[l_ac].oocq001
LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002
LET g_detail_multi_table_t.oocql003 = g_dlang
LET g_detail_multi_table_t.oocql004 = g_oocq_d[l_ac].oocql004
LET g_detail_multi_table_t.oocql005 = g_oocq_d[l_ac].oocql005
 
 
            #其他table進行lock
            
            INITIALIZE l_var_keys TO NULL 
            INITIALIZE l_field_keys TO NULL 
            INITIALIZE g_errparam TO NULL   #161130-00056
            LET l_field_keys[01] = 'oocqlent'
            LET l_var_keys[01] = g_enterprise
            LET l_field_keys[02] = 'oocql001'
            LET l_var_keys[02] = g_oocq_d[l_ac].oocq001
            LET l_field_keys[03] = 'oocql002'
            LET l_var_keys[03] = g_oocq_d[l_ac].oocq002
            LET l_field_keys[04] = 'oocql003'
            LET l_var_keys[04] = g_dlang
            IF NOT cl_multitable_lock(l_var_keys,l_field_keys,'oocql_t') THEN
               RETURN 
            END IF 
 
 
        
         BEFORE INSERT
            
            LET l_insert = TRUE
            IF s_transaction_chk("N",0) THEN
               CALL s_transaction_begin()
            END IF
            LET l_n = ARR_COUNT()
            LET l_cmd = 'a'
            CALL aooi301_idx_chk()   #(ver:42)
            INITIALIZE g_oocq_d_t.* TO NULL
            INITIALIZE g_oocq_d_o.* TO NULL
            INITIALIZE g_oocq_d[l_ac].* TO NULL 
            #公用欄位給值(單身)
            #應用 a14 樣板自動產生(Version:5)    
      #公用欄位新增給值  
      LET g_oocq2_d[l_ac].oocqownid = g_user
      LET g_oocq2_d[l_ac].oocqowndp = g_dept
      LET g_oocq2_d[l_ac].oocqcrtid = g_user
      LET g_oocq2_d[l_ac].oocqcrtdp = g_dept 
      LET g_oocq2_d[l_ac].oocqcrtdt = cl_get_current()
      LET g_oocq2_d[l_ac].oocqmodid = g_user
      LET g_oocq2_d[l_ac].oocqmoddt = cl_get_current()
      LET g_oocq_d[l_ac].oocqstus = ''
 
 
 
            #自定義預設值(單身2)
            
            #add-point:modify段before備份 name="input.body.before_bak"
            #albireo-20160216-add----(S)
            LET g_oocq2_d[l_ac].oocqownid_desc= s_desc_get_person_desc(g_user)
            LET g_oocq2_d[l_ac].oocqowndp_desc= s_desc_get_department_desc(g_dept)
            LET g_oocq2_d[l_ac].oocqcrtid_desc= s_desc_get_person_desc(g_user)
            LET g_oocq2_d[l_ac].oocqcrtdp_desc= s_desc_get_department_desc(g_dept)
            #albireo-20160216-add----(E)            
            #end add-point
            LET g_oocq_d_t.* = g_oocq_d[l_ac].*     #新輸入資料
            LET g_oocq_d_o.* = g_oocq_d[l_ac].*     #新輸入資料
            CALL cl_show_fld_cont()
            IF lb_reproduce THEN
               LET lb_reproduce = FALSE
               LET g_oocq_d[li_reproduce_target].* = g_oocq_d[li_reproduce].*
               LET g_oocq2_d[li_reproduce_target].* = g_oocq2_d[li_reproduce].*
 
               LET g_oocq_d[g_oocq_d.getLength()].oocq001 = NULL
               LET g_oocq_d[g_oocq_d.getLength()].oocq002 = NULL
 
            END IF
            
LET g_detail_multi_table_t.oocql001 = g_oocq_d[l_ac].oocq001
LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002
LET g_detail_multi_table_t.oocql003 = g_dlang
LET g_detail_multi_table_t.oocql004 = g_oocq_d[l_ac].oocql004
LET g_detail_multi_table_t.oocql005 = g_oocq_d[l_ac].oocql005
 
 
            CALL aooi301_set_entry_b(l_cmd)
            CALL aooi301_set_no_entry_b(l_cmd)
            #add-point:modify段before insert name="input.body.before_insert"
            LET g_oocq2_d[l_ac].oocqmodid = ''
            LET g_oocq2_d[l_ac].oocqmoddt = ''
            LET g_oocq_d[l_ac].oocqstus = "Y"
            #新增时候根据azzi650设定带出默认值
            CALL aooi301_def_oocq_t(g_arg_oocq001)
            CALL aooi301_def_oocq_t2(g_arg_oocq001)
            #對oocq001 和 oocq003 給默認值g_arg_oocq001
            LET g_oocq_d[l_ac].oocq001 = g_arg_oocq001 
            LET g_oocq_d[l_ac].oocq003 = g_arg_oocq001
            #170309-00053#14  2017/11/16  By 10044  add----s
            IF g_argv[01]='3801' THEN
               LET g_oocq_d[l_ac].oocq022 = g_oocq2_d[l_ac].oocqmoddt
            END IF
            #170309-00053#14  2017/11/16  By 10044  add----e
           #170830-00058#23-S add 
            IF g_argv[1] = "1143" THEN
               IF g_dgenv = 's' THEN 
                  #標準
                  LET g_oocq_d[l_ac].oocq014 = 'N'  
               ELSE
                  #客制
                  LET g_oocq_d[l_ac].oocq014 = 'Y'                
               END IF              
            END IF 
           #170830-00058#23-E add            
            #end add-point  
  
         AFTER INSERT
            IF INT_FLAG THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CALL cl_err()
               LET INT_FLAG = 0
               CANCEL INSERT
            END IF
               
            LET l_count = 1  
            SELECT COUNT(1) INTO l_count FROM oocq_t 
             WHERE oocqent = g_enterprise AND oocq001 = g_oocq_d[l_ac].oocq001
                                       AND oocq002 = g_oocq_d[l_ac].oocq002
 
                
            #資料未重複, 插入新增資料
            IF l_count = 0 THEN 
               #add-point:單身新增前 name="input.body.b_insert"
 
               #end add-point
            
                              INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d[g_detail_idx].oocq001
               LET gs_keys[2] = g_oocq_d[g_detail_idx].oocq002
               CALL aooi301_insert_b('oocq_t',gs_keys,"'1'")
                           
               #add-point:單身新增後 name="input.body.a_insert"
               
               #end add-point
            ELSE    
               INITIALIZE g_oocq_d[l_ac].* TO NULL
            #  CALL s_transaction_end('N','0')   #(ver:39)
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = 'INSERT' 
               LET g_errparam.code = "std-00006" 
               LET g_errparam.popup = TRUE 
               CALL s_transaction_end('N','0')   #(ver:39)
               CALL cl_err()
               CANCEL INSERT
            END IF
 
            IF SQLCA.SQLCODE THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
               LET g_errparam.code = SQLCA.SQLCODE
               LET g_errparam.popup = TRUE 
               CALL s_transaction_end('N','0')                    
               CALL cl_err()
               CANCEL INSERT
            ELSE
               #先刷新資料
               #CALL aooi301_b_fill(g_wc2)
               #資料多語言用-增/改
                        INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE l_var_keys_bak TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_oocq_d[l_ac].oocq001 = g_detail_multi_table_t.oocql001 AND
         g_oocq_d[l_ac].oocq002 = g_detail_multi_table_t.oocql002 AND
         g_oocq_d[l_ac].oocql004 = g_detail_multi_table_t.oocql004 AND
         g_oocq_d[l_ac].oocql005 = g_detail_multi_table_t.oocql005 THEN
         ELSE 
            LET l_var_keys[01] = g_enterprise
            LET l_field_keys[01] = 'oocqlent'
            LET l_var_keys_bak[01] = g_enterprise
            LET l_var_keys[02] = g_oocq_d[l_ac].oocq001
            LET l_field_keys[02] = 'oocql001'
            LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
            LET l_var_keys[03] = g_oocq_d[l_ac].oocq002
            LET l_field_keys[03] = 'oocql002'
            LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
            LET l_var_keys[04] = g_dlang
            LET l_field_keys[04] = 'oocql003'
            LET l_var_keys_bak[04] = g_detail_multi_table_t.oocql003
            LET l_vars[01] = g_oocq_d[l_ac].oocql004
            LET l_fields[01] = 'oocql004'
            LET l_vars[02] = g_oocq_d[l_ac].oocql005
            LET l_fields[02] = 'oocql005'
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'oocql_t')
            #161130-00056 ---start---
            IF NOT cl_null(g_errparam.code) THEN
               LET g_err_rec = 'Y'
            END IF
            #161130-00056 --- end ---
         END IF 
 
               #161130-00056 ---start---
         IF g_err_rec = 'Y' THEN
            CALL s_transaction_end('N','0')
            LET g_err_rec = 'N'
            CANCEL INSERT
         END IF
         #161130-00056 --- end ---   #161130-00056
               #add-point:input段-after_insert name="input.body.a_insert2"
               
               #end add-point
               CALL s_transaction_end('Y','0')
               ##ERROR 'INSERT O.K'
               LET g_detail_cnt = g_detail_cnt + 1
 
            #  LET g_wc2 = g_wc2, " OR (oocq001 = '", g_oocq_d[l_ac].oocq001, "' "   #200828-00027 mark
               LET ls_sqladdon_t= " OR (oocq001 = '", g_oocq_d[l_ac].oocq001, "' "   #200828-00027
                                  ," AND oocq002 = '", g_oocq_d[l_ac].oocq002, "' "
 
                                  ,")"
               
               #200828-00027 -S-
               #檢查後增加,以避免被重複加入g_wc2
               IF NOT g_wc2.getIndexOf(ls_sqladdon_t,1) THEN
                  LET g_wc2 = g_wc2, ls_sqladdon_t      #200917-00047 偵測若已存在則不加入
               END IF
               #200828-00027 -E-
            END IF                
              
         BEFORE DELETE                            #是否取消單身
            IF l_cmd = 'a' THEN
               LET l_cmd='d'
            ELSE
               #add-point:單身刪除ask前 name="input.body.b_delete_ask"
               IF NOT cl_null(g_oocq_d_t.oocq002) THEN #180305-00026#1 add
                  #add--160809-00047#2 By shiun--(S)
                  CALL s_azzi610_check('4',g_oocq_d_t.oocq002,g_site) RETURNING l_success,l_use
                  IF l_use THEN
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code = 'azz-01159'
                     LET g_errparam.extend = ''
                     LET g_errparam.popup = TRUE
                     CALL cl_err()
                     CANCEL DELETE 
                  END IF
                  #add--160809-00047#2 By shiun--(E)
               END IF #180305-00026#1 add   
               #170604-00001#1---s---               
               IF NOT aooi301_acc_chk(g_oocq_d_t.oocq001,g_oocq_d_t.oocq002) THEN
                  LET g_errparam.extend = "" 
                  LET g_errparam.popup  = TRUE 
                  CALL cl_err()
                  IF g_oocq_d_t.oocq001 <> '3212' THEN #241023-00029#1---add
                     CANCEL DELETE
                  END IF  #241023-00029#1---add
               END IF            
               #170604-00001#1---e---               
               #end add-point   
               
               IF NOT cl_ask_del_detail() THEN
                  CANCEL DELETE
               END IF
               IF l_lock_sw = "Y" THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = "" 
                  LET g_errparam.code = -263 
                  LET g_errparam.popup = TRUE 
                  CALL cl_err()
                  CANCEL DELETE
               END IF
 
               #171006-00020 ---start---
               #確定是否有刪除的權限
               #先確定該table有ownid
               IF cl_getField("oocq_t","oocqownid") THEN
                  LET g_data_owner = g_oocq2_d[g_detail_idx].oocqownid
                  LET g_data_dept = g_oocq2_d[g_detail_idx].oocqowndp
                  LET g_data_crtid = g_oocq2_d[g_detail_idx].oocqcrtid   #180201-00054
                  LET g_data_crtdp = g_oocq2_d[g_detail_idx].oocqcrtdp   #180201-00054
                  IF NOT cl_auth_chk_act_permission("delete") THEN
                     #有目前權限無法刪除的資料
                     CANCEL DELETE
                  END IF
               END IF
               #171006-00020 --- end ---
              
               #add-point:單身刪除前 name="input.body.b_delete"
               #170604-00001#1---s--- mark
               #160324-00040#1 add-S
               #IF NOT aooi301_acc_delete_chk(g_oocq_d_t.oocq001,g_oocq_d_t.oocq002) THEN #160907-00016#1 mark
               #IF NOT aooi301_acc_chk(g_oocq_d_t.oocq001,g_oocq_d_t.oocq002) THEN #160907-00016#1 add
               #   LET g_errparam.extend = "" 
               #   LET g_errparam.popup  = TRUE 
               #   CALL cl_err()
               #   CANCEL DELETE
               #END IF
               #160324-00040#1 add-E
               #170604-00001#1---e---
               

               #end add-point   
               
               DELETE FROM oocq_t
                WHERE oocqent = g_enterprise AND 
                      oocq001 = g_oocq_d_t.oocq001
                      AND oocq002 = g_oocq_d_t.oocq002
 
                      
               #add-point:單身刪除中 name="input.body.m_delete"
               
               #end add-point  
                      
               IF SQLCA.SQLCODE THEN
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
                  LET g_errparam.code = SQLCA.SQLCODE
                  LET g_errparam.popup = TRUE 
                  CALL s_transaction_end('N','0')
                  CALL cl_err()
                  CANCEL DELETE   
               ELSE
                  LET g_detail_cnt = g_detail_cnt-1
                  
                  INITIALIZE l_var_keys_bak TO NULL 
                  INITIALIZE l_field_keys TO NULL 
                  INITIALIZE g_errparam TO NULL    #161130-00056
                  LET l_field_keys[01] = 'oocqlent'
                  LET l_var_keys_bak[01] = g_enterprise
                  LET l_field_keys[02] = 'oocql001'
                  LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
                  LET l_field_keys[03] = 'oocql002'
                  LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
                  CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'oocql_t')
                  #161130-00056 ---start---
                  IF NOT cl_null(g_errparam.code) THEN
                     LET g_err_rec = 'Y'
                  END IF
                  #161130-00056 --- end ---
 
 
                  
                  #161130-00056 ---start---
                  IF g_err_rec = 'Y' THEN
                     CALL s_transaction_end('N','0')
                     CLOSE aooi301_bcl
                     LET g_err_rec = 'N'
                     CANCEL DELETE
                  END IF
                  #161130-00056 --- end ---
   #161130-00056
                  #add-point:單身刪除後 name="input.body.a_delete"
                  
                  #end add-point
                  #修改歷程記錄(刪除)
                  CALL aooi301_set_pk_array()
                  LET g_log1 = util.JSON.stringify(g_oocq_d[l_ac])   #(ver:38)
                  IF NOT cl_log_modified_record(g_log1,'') THEN    #(ver:38)
                     CALL s_transaction_end('N','0')
                  ELSE
                     CALL s_transaction_end('Y','0')
                  END IF
               END IF 
               CLOSE aooi301_bcl
               #add-point:單身關閉bcl name="input.body.close"
               
               #end add-point
               LET l_count = g_oocq_d.getLength()
                              INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d_t.oocq001
               LET gs_keys[2] = g_oocq_d_t.oocq002
 
               #應用 a47 樣板自動產生(Version:4)
      #刪除相關文件
      CALL aooi301_set_pk_array()
      #add-point:相關文件刪除前 name="delete.befroe.related_document_remove"
      
      #end add-point   
      CALL cl_doc_remove()  
 
 
 
 
            END IF 
              
         AFTER DELETE 
            IF l_cmd <> 'd' THEN
               #add-point:單身刪除後2 name="input.body.after_delete"
               
               #end add-point
                              CALL aooi301_delete_b('oocq_t',gs_keys,"'1'")
            END IF
            #如果是最後一筆
            IF l_ac = (g_oocq_d.getLength() + 1) THEN
               CALL FGL_SET_ARR_CURR(l_ac-1)
            END IF
            #add-point:單身刪除後3 name="input.body.after_delete3"
            
            #end add-point
 
                  #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocqstus
            #add-point:BEFORE FIELD oocqstus name="input.b.page1.oocqstus"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocqstus
            
            #add-point:AFTER FIELD oocqstus name="input.a.page1.oocqstus"
            #160914-00021#1 add(S)
#            IF g_oocq_d[l_ac].oocqstus='N' THEN    #241023-00029#1---mark
            IF g_oocq_d[l_ac].oocqstus='N' AND g_oocq_d[l_ac].oocq001 <> '3212' THEN    #241023-00029#1---add
               IF NOT aooi301_acc_chk(g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002) THEN
                  LET g_errparam.extend = g_oocq_d[l_ac].oocq002 
                  LET g_errparam.popup  = TRUE
                  #LET g_errparam.code   = 'aim-00274' #170604-00001#1 mark                     
                  CALL cl_err()
                  LET g_oocq_d[l_ac].oocqstus=g_oocq_d_t.oocqstus
                  NEXT FIELD oocqstus
               END IF
            END IF
            #160914-00021#1 add(E)
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocqstus
            #add-point:ON CHANGE oocqstus name="input.g.page1.oocqstus"
            #160914-00021#1 add(S)
#            IF g_oocq_d[l_ac].oocqstus='N' THEN  #241023-00029#1---mark
            IF g_oocq_d[l_ac].oocqstus='N' AND g_oocq_d[l_ac].oocq001 <> '3212' THEN  #241023-00029#1---add            
               IF NOT aooi301_acc_chk(g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002) THEN
                  LET g_errparam.extend = g_oocq_d[l_ac].oocq002 
                  LET g_errparam.popup  = TRUE
                  #LET g_errparam.code   = 'aim-00274' #170604-00001#1 mark                     
                  CALL cl_err()
                  
                  LET g_oocq_d[l_ac].oocqstus=g_oocq_d_t.oocqstus
               END IF
            END IF
            #160914-00021#1 add(E)
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq001
            #add-point:BEFORE FIELD oocq001 name="input.b.page1.oocq001"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq001
            
            #add-point:AFTER FIELD oocq001 name="input.a.page1.oocq001"
            #此段落由子樣板a05產生
            #欄位隱藏直接給g_arg_oocq001
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq001
            #add-point:ON CHANGE oocq001 name="input.g.page1.oocq001"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq002
            #add-point:BEFORE FIELD oocq002 name="input.b.page1.oocq002"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq002
            
            #add-point:AFTER FIELD oocq002 name="input.a.page1.oocq002"
            #此段落由子樣板a05產生
            IF NOT aooi301_oocq002_chk(l_cmd,g_arg_oocq001,g_oocq_d[l_ac].oocq002,g_oocq_d_t.oocq002) THEN
               LET g_oocq_d[l_ac].oocq002 = g_oocq_d_t.oocq002
               NEXT FIELD oocq002
            END IF 
            #160907-00016#1--add--start--
            IF g_oocq_d[l_ac].oocq002<>g_oocq_d_t.oocq002 THEN
               IF NOT aooi301_acc_chk(g_oocq_d_t.oocq001,g_oocq_d_t.oocq002) THEN
                  LET g_errparam.extend = "" 
                  LET g_errparam.popup  = TRUE 
                  CALL cl_err()
                  IF g_oocq_d_t.oocq001 <> '3212' THEN #241023-00029#1---add
                     LET g_oocq_d[l_ac].oocq002 = g_oocq_d_t.oocq002
                     NEXT FIELD oocq002
                  END IF  #241023-00029#1---add
               END IF
            END IF   
            #160907-00016#1--add--end----
            #190328-00005#1-S add
            IF g_argv[01] = '8010' THEN #apji041
               SELECT oocql004,oocql005 INTO g_oocq_d[l_ac].oocql004,g_oocq_d[l_ac].oocql005 FROM oocql_t
                WHERE oocqlent = g_enterprise
                  AND oocql001 = '8003'
                  AND oocql002 =  g_oocq_d[l_ac].oocq002
               DISPLAY g_oocq_d[l_ac].oocql004 TO oocql004   
               DISPLAY g_oocq_d[l_ac].oocql005 TO oocql005 
            END IF                
            #190328-00005#1-E add               
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq002
            #add-point:ON CHANGE oocq002 name="input.g.page1.oocq002"
            &ifndef v1   #190220-00012#1 add
            CALL g_autocomplete_param.clear()
            LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq002
            LET g_other_wc = ''
            CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq002',g_autocomplete_param,g_other_wc)
            &endif       #190220-00012#1 add
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocql004
            
            #add-point:AFTER FIELD oocql004 name="input.a.page1.oocql004"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocql004
            #add-point:BEFORE FIELD oocql004 name="input.b.page1.oocql004"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocql004
            #add-point:ON CHANGE oocql004 name="input.g.page1.oocql004"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocql005
            
            #add-point:AFTER FIELD oocql005 name="input.a.page1.oocql005"


            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocql005
            #add-point:BEFORE FIELD oocql005 name="input.b.page1.oocql005"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocql005
            #add-point:ON CHANGE oocql005 name="input.g.page1.oocql005"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq003
            #add-point:BEFORE FIELD oocq003 name="input.b.page1.oocq003"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq003
            
            #add-point:AFTER FIELD oocq003 name="input.a.page1.oocq003"
 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq003
            #add-point:ON CHANGE oocq003 name="input.g.page1.oocq003"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq004
            
            #add-point:AFTER FIELD oocq004 name="input.a.page1.oocq004"
            DISPLAY '' TO s_detail1[l_ac].oocq004_desc
            #190328-00005#24-S add   
            IF g_arg_oocq001 = '8010' THEN  #apji041
               CALL s_aglt310_lc_subject(g_glapld,g_oocq_d[l_ac].oocq004,'N')
                 RETURNING l_success
               IF l_success THEN
                  CALL aooi301_get_glacl004_desc(g_glaa004,g_oocq_d[l_ac].oocq004) RETURNING g_oocq_d[l_ac].oocq004_desc 
               ELSE 
                  LET g_oocq_d[l_ac].oocq004 = g_oocq_d_t.oocq004 
                  CALL aooi301_get_glacl004_desc(g_glaa004,g_oocq_d[l_ac].oocq004) RETURNING g_oocq_d[l_ac].oocq004_desc 
               END IF 
               LET g_oocq_d_t.oocq004 = g_oocq_d[l_ac].oocq004
            ELSE
            #190328-00005#24-E add   
               IF NOT aooi301_cklw_chk(g_arg_oocq001,'1',g_oocq_d[l_ac].oocq004) THEN
                  LET g_oocq_d[l_ac].oocq004 = g_oocq_d_t.oocq004
                  CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq004,g_arg_oocq001,'1')
                     RETURNING g_oocq_d[l_ac].oocq004_desc
                  DISPLAY BY NAME g_oocq_d[l_ac].oocq004_desc
                  NEXT FIELD oocq004
               END IF 
               CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq004,g_arg_oocq001,'1')
                  RETURNING g_oocq_d[l_ac].oocq004_desc
            END IF     #190328-00005#24 add   
            DISPLAY BY NAME g_oocq_d[l_ac].oocq004_desc
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq004
            #add-point:BEFORE FIELD oocq004 name="input.b.page1.oocq004"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq004
            #add-point:ON CHANGE oocq004 name="input.g.page1.oocq004"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq004
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq004',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq005
            
            #add-point:AFTER FIELD oocq005 name="input.a.page1.oocq005"
            DISPLAY '' TO s_detail1[l_ac].oocq005_desc
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'2',g_oocq_d[l_ac].oocq005) THEN
               LET g_oocq_d[l_ac].oocq005 = g_oocq_d_t.oocq005
               CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq005,g_arg_oocq001,'2')
                  RETURNING g_oocq_d[l_ac].oocq005_desc
               DISPLAY BY NAME g_oocq_d[l_ac].oocq005_desc
               NEXT FIELD oocq005
            END IF 
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq005,g_arg_oocq001,'2')
               RETURNING g_oocq_d[l_ac].oocq005_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq005_desc

            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq005
            #add-point:BEFORE FIELD oocq005 name="input.b.page1.oocq005"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq005
            #add-point:ON CHANGE oocq005 name="input.g.page1.oocq005"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq005
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq005',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq006
            
            #add-point:AFTER FIELD oocq006 name="input.a.page1.oocq006"
            DISPLAY '' TO s_detail1[l_ac].oocq006_desc
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'3',g_oocq_d[l_ac].oocq006) THEN
               LET g_oocq_d[l_ac].oocq006 = g_oocq_d_t.oocq006
               CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq006,g_arg_oocq001,'3')
                  RETURNING g_oocq_d[l_ac].oocq006_desc
               DISPLAY BY NAME g_oocq_d[l_ac].oocq006_desc
               NEXT FIELD oocq006
            END IF 
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq006,g_arg_oocq001,'3')
               RETURNING g_oocq_d[l_ac].oocq006_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq006_desc
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq006
            #add-point:BEFORE FIELD oocq006 name="input.b.page1.oocq006"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq006
            #add-point:ON CHANGE oocq006 name="input.g.page1.oocq006"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq006
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq006',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq007
            
            #add-point:AFTER FIELD oocq007 name="input.a.page1.oocq007"
            DISPLAY '' TO s_detail1[l_ac].oocq007_desc
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'4',g_oocq_d[l_ac].oocq007) THEN
               LET g_oocq_d[l_ac].oocq007 = g_oocq_d_t.oocq007
               CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq007,g_arg_oocq001,'4')
                  RETURNING g_oocq_d[l_ac].oocq007_desc
               DISPLAY BY NAME g_oocq_d[l_ac].oocq007_desc
               NEXT FIELD oocq007
            END IF 
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq007,g_arg_oocq001,'4')
               RETURNING g_oocq_d[l_ac].oocq007_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq007_desc

            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq007
            #add-point:BEFORE FIELD oocq007 name="input.b.page1.oocq007"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq007
            #add-point:ON CHANGE oocq007 name="input.g.page1.oocq007"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq007
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq007',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq008
            
            #add-point:AFTER FIELD oocq008 name="input.a.page1.oocq008"
            DISPLAY '' TO s_detail1[l_ac].oocq008_desc
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'5',g_oocq_d[l_ac].oocq008) THEN
               LET g_oocq_d[l_ac].oocq008 = g_oocq_d_t.oocq008
               CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq008,g_arg_oocq001,'5')
                  RETURNING g_oocq_d[l_ac].oocq008_desc
               DISPLAY BY NAME g_oocq_d[l_ac].oocq008_desc
               NEXT FIELD oocq008
            END IF 
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq008,g_arg_oocq001,'5')
               RETURNING g_oocq_d[l_ac].oocq008_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq008_desc

            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq008
            #add-point:BEFORE FIELD oocq008 name="input.b.page1.oocq008"
            
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq008
            #add-point:ON CHANGE oocq008 name="input.g.page1.oocq008"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq008
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq008',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq009
            #add-point:BEFORE FIELD oocq009 name="input.b.page1.oocq009"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq009
            
            #add-point:AFTER FIELD oocq009 name="input.a.page1.oocq009"
  
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'6',g_oocq_d[l_ac].oocq009) THEN
               LET g_oocq_d[l_ac].oocq009 = g_oocq_d_t.oocq009
 
               NEXT FIELD oocq009
            END IF
            #180710-00018#1   add-S   
            IF g_argv[01] = '1137' THEN 
               IF g_oocq_d[l_ac].oocq009 LIKE '%.%' THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = 'aco-00140'
                  LET g_errparam.extend = g_oocq_d[l_ac].oocq009 
                  LET g_errparam.popup = TRUE
                  LET g_oocq_d[l_ac].oocq009 = g_oocq_d_o.oocq009
                  CALL cl_err()
                  NEXT FIELD oocq009
               END IF
            END IF 
            LET g_oocq_d_o.oocq009 = g_oocq_d[l_ac].oocq009             
            #180710-00018#1   add-E

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq009
            #add-point:ON CHANGE oocq009 name="input.g.page1.oocq009"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq010
            #add-point:BEFORE FIELD oocq010 name="input.b.page1.oocq010"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq010
            
            #add-point:AFTER FIELD oocq010 name="input.a.page1.oocq010"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'7',g_oocq_d[l_ac].oocq010) THEN
               LET g_oocq_d[l_ac].oocq010 = g_oocq_d_t.oocq010

               NEXT FIELD oocq010
            END IF 


            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq010
            #add-point:ON CHANGE oocq010 name="input.g.page1.oocq010"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq011
            #add-point:BEFORE FIELD oocq011 name="input.b.page1.oocq011"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq011
            
            #add-point:AFTER FIELD oocq011 name="input.a.page1.oocq011"
 
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'8',g_oocq_d[l_ac].oocq011) THEN
               LET g_oocq_d[l_ac].oocq011 = g_oocq_d_t.oocq011

               NEXT FIELD oocq011
            END IF 


            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq011
            #add-point:ON CHANGE oocq011 name="input.g.page1.oocq011"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq012
            #add-point:BEFORE FIELD oocq012 name="input.b.page1.oocq012"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq012
            
            #add-point:AFTER FIELD oocq012 name="input.a.page1.oocq012"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'9',g_oocq_d[l_ac].oocq012) THEN
               LET g_oocq_d[l_ac].oocq012 = g_oocq_d_t.oocq012

               NEXT FIELD oocq012
            END IF 


            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq012
            #add-point:ON CHANGE oocq012 name="input.g.page1.oocq012"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq013
            #add-point:BEFORE FIELD oocq013 name="input.b.page1.oocq013"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq013
            
            #add-point:AFTER FIELD oocq013 name="input.a.page1.oocq013"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'10',g_oocq_d[l_ac].oocq013) THEN
               LET g_oocq_d[l_ac].oocq013 = g_oocq_d_t.oocq013

               NEXT FIELD oocq013
            END IF 

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq013
            #add-point:ON CHANGE oocq013 name="input.g.page1.oocq013"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq014
            #add-point:BEFORE FIELD oocq014 name="input.b.page1.oocq014"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq014
            
            #add-point:AFTER FIELD oocq014 name="input.a.page1.oocq014"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'11',g_oocq_d[l_ac].oocq014) THEN
               LET g_oocq_d[l_ac].oocq014 = g_oocq_d_t.oocq014
               
               NEXT FIELD oocq014
            END IF 
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq014
            #add-point:ON CHANGE oocq014 name="input.g.page1.oocq014"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq015
            #add-point:BEFORE FIELD oocq015 name="input.b.page1.oocq015"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq015
            
            #add-point:AFTER FIELD oocq015 name="input.a.page1.oocq015"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'12',g_oocq_d[l_ac].oocq015) THEN
               LET g_oocq_d[l_ac].oocq015 = g_oocq_d_t.oocq015
             
               NEXT FIELD oocq015
            END IF 
          

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq015
            #add-point:ON CHANGE oocq015 name="input.g.page1.oocq015"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq016
            #add-point:BEFORE FIELD oocq016 name="input.b.page1.oocq016"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq016
            
            #add-point:AFTER FIELD oocq016 name="input.a.page1.oocq016"
           
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'13',g_oocq_d[l_ac].oocq016) THEN
               LET g_oocq_d[l_ac].oocq016 = g_oocq_d_t.oocq016
              
               NEXT FIELD oocq016
            END IF 
         

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq016
            #add-point:ON CHANGE oocq016 name="input.g.page1.oocq016"
            #240627-00028#34 add-s
            #僅允許一筆代扣稅為Y
            IF g_oocq_d[l_ac].oocq016 = 'Y' THEN
               LET l_cnt = 0
               SELECT COUNT(1) INTO l_cnt FROM oocq_t 
                  WHERE oocqent = g_enterprise 
                    AND oocqstus = 'Y' 
                    AND oocq016 = 'Y'
                    AND oocq001 = g_oocq_d[l_ac].oocq001
                    AND oocq002 <> g_oocq_d[l_ac].oocq002
               IF l_cnt > 0 THEN
                  LET g_oocq_d[l_ac].oocq016 = 'N'
                  INITIALIZE g_errparam TO NULL 
                  LET g_errparam.code = "axr-01808"   #已經勾選了代扣稅，不可勾選多個！
                  LET g_errparam.popup = TRUE 
                  CALL cl_err()
                  NEXT FIELD CURRENT
               END IF
               DISPLAY g_oocq_d[l_ac].oocq016 TO oocq016
            END IF
            #240627-00028#34 add-e
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq017
            #add-point:BEFORE FIELD oocq017 name="input.b.page1.oocq017"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq017
            
            #add-point:AFTER FIELD oocq017 name="input.a.page1.oocq017"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'14',g_oocq_d[l_ac].oocq017) THEN
               LET g_oocq_d[l_ac].oocq017 = g_oocq_d_t.oocq017
               
               NEXT FIELD oocq017
            END IF 
          

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq017
            #add-point:ON CHANGE oocq017 name="input.g.page1.oocq017"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq018
            #add-point:BEFORE FIELD oocq018 name="input.b.page1.oocq018"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq018
            
            #add-point:AFTER FIELD oocq018 name="input.a.page1.oocq018"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'15',g_oocq_d[l_ac].oocq018) THEN
               LET g_oocq_d[l_ac].oocq018 = g_oocq_d_t.oocq018
              
               NEXT FIELD oocq018
            END IF 
            

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq018
            #add-point:ON CHANGE oocq018 name="input.g.page1.oocq018"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq019
            #add-point:BEFORE FIELD oocq019 name="input.b.page1.oocq019"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq019
            
            #add-point:AFTER FIELD oocq019 name="input.a.page1.oocq019"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'16',g_oocq_d[l_ac].oocq019) THEN
               LET g_oocq_d[l_ac].oocq019 = g_oocq_d_t.oocq019
              
               NEXT FIELD oocq019
            END IF 
            

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq019
            #add-point:ON CHANGE oocq019 name="input.g.page1.oocq019"
            #151215-00002#1-add---(S)
            #amri003(資源群組維護作業)
            IF g_arg_oocq001 = '1103' THEN
               IF g_oocq_d[l_ac].oocq019 <> g_oocq_d_t.oocq019 THEN
                  LET l_cnt = 0
                  #抓取amim200、amri201兩邊存在於當下修改的群組編號之筆數
                  LET l_sql = " SELECT SUM(cnt) FROM ",
                              " (SELECT COUNT(*) AS cnt FROM mrba_t WHERE mrbaent = '",g_enterprise,"'",
                              "    AND mrbasite = '",g_site,"' AND mrba027 = '",g_oocq_d[l_ac].oocq002,"'",
                              "  UNION ALL ",
                              " SELECT COUNT(*) AS cnt FROM mrbi_t WHERE mrbient = '",g_enterprise,"'",
                              "    AND mrbisite = '",g_site,"' AND mrbi001 = '",g_oocq_d[l_ac].oocq002,"')"
                  PREPARE aooi301_oocq019_pre FROM l_sql
                  EXECUTE aooi301_oocq019_pre INTO l_cnt
                  IF l_cnt > 0　THEN
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.replace[1] = g_oocq_d[l_ac].oocq002 #%1替換成群組編號
                     LET g_errparam.extend = ""
                     LET g_errparam.code   = "amr-00113" #群組編碼：%1，存在於其他程式中，不可進行修改！
                     LET g_errparam.popup  = TRUE 
                     LET g_oocq_d[l_ac].oocq019 = g_oocq_d_t.oocq019
                     DISPLAY BY NAME g_oocq_d[l_ac].oocq019
                     CALL cl_err()
                  ELSE
                     LET l_sql = " SELECT COUNT(*) FROM ecbb_t ",
                                 "  WHERE ecbbent='"||g_enterprise||"' AND ecbbsite='"||g_site||"'"
                     CASE g_oocq_d_t.oocq019 
                        WHEN '1' #機器 
                           LET l_sql = l_sql CLIPPED," AND ecbb037='",g_oocq_d[l_ac].oocq002,"'"
                        WHEN '2' #設備
                           LET l_sql = l_sql CLIPPED," AND ecbb038='",g_oocq_d[l_ac].oocq002,"'"
                     END CASE
                     PREPARE aooi301_oocq019_pre1 FROM l_sql
                     EXECUTE aooi301_oocq019_pre1 INTO l_cnt
                     IF l_cnt > 0 THEN
                        INITIALIZE g_errparam TO NULL
                        LET g_errparam.replace[1] = g_oocq_d[l_ac].oocq002 #%1替換成群組編號
                        LET g_errparam.extend = ""
                        LET g_errparam.code   = "amr-00114" #群組編碼：%1的類型，與料件製程資料維護作業的製程明細不符，不可進行修改！
                        LET g_errparam.popup  = TRUE 
                        LET g_oocq_d[l_ac].oocq019 = g_oocq_d_t.oocq019
                        DISPLAY BY NAME g_oocq_d[l_ac].oocq019
                        CALL cl_err()
                     END IF
                  END IF
                  
                  FREE aooi301_oocq019_pre
                  FREE aooi301_oocq019_pre1
               END IF
            END IF
            
            #151215-00002#1-add---(E)
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq020
            #add-point:BEFORE FIELD oocq020 name="input.b.page1.oocq020"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq020
            
            #add-point:AFTER FIELD oocq020 name="input.a.page1.oocq020"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'17',g_oocq_d[l_ac].oocq020) THEN
               LET g_oocq_d[l_ac].oocq020 = g_oocq_d_t.oocq020
              
               NEXT FIELD oocq020
            END IF 
           
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq020
            #add-point:ON CHANGE oocq020 name="input.g.page1.oocq020"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq021
            #add-point:BEFORE FIELD oocq021 name="input.b.page1.oocq021"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq021
            
            #add-point:AFTER FIELD oocq021 name="input.a.page1.oocq021"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'18',g_oocq_d[l_ac].oocq021) THEN
               LET g_oocq_d[l_ac].oocq021 = g_oocq_d_t.oocq021
              
               NEXT FIELD oocq021
            END IF 
          
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq021
            #add-point:ON CHANGE oocq021 name="input.g.page1.oocq021"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq022
            #add-point:BEFORE FIELD oocq022 name="input.b.page1.oocq022"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq022
            
            #add-point:AFTER FIELD oocq022 name="input.a.page1.oocq022"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'19',g_oocq_d[l_ac].oocq022) THEN
               LET g_oocq_d[l_ac].oocq022 = g_oocq_d_t.oocq022
               
               NEXT FIELD oocq022
            END IF 
          

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq022
            #add-point:ON CHANGE oocq022 name="input.g.page1.oocq022"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq023
            #add-point:BEFORE FIELD oocq023 name="input.b.page1.oocq023"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq023
            
            #add-point:AFTER FIELD oocq023 name="input.a.page1.oocq023"
            IF NOT aooi301_cklw_chk(g_arg_oocq001,'20',g_oocq_d[l_ac].oocq023) THEN
               LET g_oocq_d[l_ac].oocq023 = g_oocq_d_t.oocq023
              
               NEXT FIELD oocq023
            END IF 
           

            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq023
            #add-point:ON CHANGE oocq023 name="input.g.page1.oocq023"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq024
            
            #add-point:AFTER FIELD oocq024 name="input.a.page1.oocq024"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq024,g_arg_oocq001,'1') RETURNING g_oocq_d[l_ac].oocq024_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq024_desc
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'1',g_oocq_d[l_ac].oocq024) THEN
               LET g_oocq_d[l_ac].oocq024 = g_oocq_d_t.oocq024
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq024
            #add-point:BEFORE FIELD oocq024 name="input.b.page1.oocq024"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq024,g_arg_oocq001,'1') RETURNING g_oocq_d[l_ac].oocq024_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq024_desc
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq024
            #add-point:ON CHANGE oocq024 name="input.g.page1.oocq024"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq024
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq024',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq024_desc
            #add-point:BEFORE FIELD oocq024_desc name="input.b.page1.oocq024_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq024_desc
            
            #add-point:AFTER FIELD oocq024_desc name="input.a.page1.oocq024_desc"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq024_desc
            #add-point:ON CHANGE oocq024_desc name="input.g.page1.oocq024_desc"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq025
            
            #add-point:AFTER FIELD oocq025 name="input.a.page1.oocq025"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq025,g_arg_oocq001,'2') RETURNING g_oocq_d[l_ac].oocq025_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq025_desc
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'2',g_oocq_d[l_ac].oocq025) THEN
               LET g_oocq_d[l_ac].oocq025 = g_oocq_d_t.oocq025
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq025
            #add-point:BEFORE FIELD oocq025 name="input.b.page1.oocq025"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq025,g_arg_oocq001,'2') RETURNING g_oocq_d[l_ac].oocq025_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq025_desc
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq025
            #add-point:ON CHANGE oocq025 name="input.g.page1.oocq025"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq025
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq025',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq025_desc
            #add-point:BEFORE FIELD oocq025_desc name="input.b.page1.oocq025_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq025_desc
            
            #add-point:AFTER FIELD oocq025_desc name="input.a.page1.oocq025_desc"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq025_desc
            #add-point:ON CHANGE oocq025_desc name="input.g.page1.oocq025_desc"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq026
            
            #add-point:AFTER FIELD oocq026 name="input.a.page1.oocq026"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq026,g_arg_oocq001,'3') RETURNING g_oocq_d[l_ac].oocq026_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq026_desc
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'3',g_oocq_d[l_ac].oocq026) THEN
               LET g_oocq_d[l_ac].oocq026 = g_oocq_d_t.oocq026
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq026
            #add-point:BEFORE FIELD oocq026 name="input.b.page1.oocq026"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq026,g_arg_oocq001,'3') RETURNING g_oocq_d[l_ac].oocq026_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq026_desc
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq026
            #add-point:ON CHANGE oocq026 name="input.g.page1.oocq026"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq026
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq026',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq026_desc
            #add-point:BEFORE FIELD oocq026_desc name="input.b.page1.oocq026_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq026_desc
            
            #add-point:AFTER FIELD oocq026_desc name="input.a.page1.oocq026_desc"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq026_desc
            #add-point:ON CHANGE oocq026_desc name="input.g.page1.oocq026_desc"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq027
            
            #add-point:AFTER FIELD oocq027 name="input.a.page1.oocq027"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq027,g_arg_oocq001,'4') RETURNING g_oocq_d[l_ac].oocq027_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq027_desc
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'4',g_oocq_d[l_ac].oocq027) THEN
               LET g_oocq_d[l_ac].oocq027 = g_oocq_d_t.oocq027
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq027
            #add-point:BEFORE FIELD oocq027 name="input.b.page1.oocq027"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq027,g_arg_oocq001,'4') RETURNING g_oocq_d[l_ac].oocq027_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq027_desc
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq027
            #add-point:ON CHANGE oocq027 name="input.g.page1.oocq027"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq027
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq027',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq027_desc
            #add-point:BEFORE FIELD oocq027_desc name="input.b.page1.oocq027_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq027_desc
            
            #add-point:AFTER FIELD oocq027_desc name="input.a.page1.oocq027_desc"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq027_desc
            #add-point:ON CHANGE oocq027_desc name="input.g.page1.oocq027_desc"
            
            #END add-point 
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq028
            
            #add-point:AFTER FIELD oocq028 name="input.a.page1.oocq028"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq028,g_arg_oocq001,'5') RETURNING g_oocq_d[l_ac].oocq028_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq028_desc
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'5',g_oocq_d[l_ac].oocq028) THEN
               LET g_oocq_d[l_ac].oocq028 = g_oocq_d_t.oocq028
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq028
            #add-point:BEFORE FIELD oocq028 name="input.b.page1.oocq028"
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq028,g_arg_oocq001,'5') RETURNING g_oocq_d[l_ac].oocq028_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq028_desc
            #END add-point
 
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq028
            #add-point:ON CHANGE oocq028 name="input.g.page1.oocq028"
            &ifndef v1
               CALL g_autocomplete_param.clear()
               LET g_autocomplete_param[1] = g_oocq_d[l_ac].oocq028
               LET g_other_wc = ''
               CALL cl_ap_code_autocomplete(DIALOG,g_code,'oocq028',g_autocomplete_param,g_other_wc)
            &endif

            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq028_desc
            #add-point:BEFORE FIELD oocq028_desc name="input.b.page1.oocq028_desc"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq028_desc
            
            #add-point:AFTER FIELD oocq028_desc name="input.a.page1.oocq028_desc"
            
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq028_desc
            #add-point:ON CHANGE oocq028_desc name="input.g.page1.oocq028_desc"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq029
            #add-point:BEFORE FIELD oocq029 name="input.b.page1.oocq029"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq029
            
            #add-point:AFTER FIELD oocq029 name="input.a.page1.oocq029"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'6',g_oocq_d[l_ac].oocq029) THEN
               LET g_oocq_d[l_ac].oocq029 = g_oocq_d_t.oocq029
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq029
            #add-point:ON CHANGE oocq029 name="input.g.page1.oocq029"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq030
            #add-point:BEFORE FIELD oocq030 name="input.b.page1.oocq030"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq030
            
            #add-point:AFTER FIELD oocq030 name="input.a.page1.oocq030"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'7',g_oocq_d[l_ac].oocq030) THEN
               LET g_oocq_d[l_ac].oocq030 = g_oocq_d_t.oocq030
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq030
            #add-point:ON CHANGE oocq030 name="input.g.page1.oocq030"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq031
            #add-point:BEFORE FIELD oocq031 name="input.b.page1.oocq031"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq031
            
            #add-point:AFTER FIELD oocq031 name="input.a.page1.oocq031"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'8',g_oocq_d[l_ac].oocq031) THEN
               LET g_oocq_d[l_ac].oocq031 = g_oocq_d_t.oocq031
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq031
            #add-point:ON CHANGE oocq031 name="input.g.page1.oocq031"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq032
            #add-point:BEFORE FIELD oocq032 name="input.b.page1.oocq032"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq032
            
            #add-point:AFTER FIELD oocq032 name="input.a.page1.oocq032"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'9',g_oocq_d[l_ac].oocq032) THEN
               LET g_oocq_d[l_ac].oocq032 = g_oocq_d_t.oocq032
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq032
            #add-point:ON CHANGE oocq032 name="input.g.page1.oocq032"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq033
            #add-point:BEFORE FIELD oocq033 name="input.b.page1.oocq033"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq033
            
            #add-point:AFTER FIELD oocq033 name="input.a.page1.oocq033"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'10',g_oocq_d[l_ac].oocq033) THEN
               LET g_oocq_d[l_ac].oocq033 = g_oocq_d_t.oocq033
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq033
            #add-point:ON CHANGE oocq033 name="input.g.page1.oocq033"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq034
            #add-point:BEFORE FIELD oocq034 name="input.b.page1.oocq034"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq034
            
            #add-point:AFTER FIELD oocq034 name="input.a.page1.oocq034"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'11',g_oocq_d[l_ac].oocq034) THEN
               LET g_oocq_d[l_ac].oocq034 = g_oocq_d_t.oocq034
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq034
            #add-point:ON CHANGE oocq034 name="input.g.page1.oocq034"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq035
            #add-point:BEFORE FIELD oocq035 name="input.b.page1.oocq035"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq035
            
            #add-point:AFTER FIELD oocq035 name="input.a.page1.oocq035"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'12',g_oocq_d[l_ac].oocq035) THEN
               LET g_oocq_d[l_ac].oocq035 = g_oocq_d_t.oocq035
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq035
            #add-point:ON CHANGE oocq035 name="input.g.page1.oocq035"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq036
            #add-point:BEFORE FIELD oocq036 name="input.b.page1.oocq036"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq036
            
            #add-point:AFTER FIELD oocq036 name="input.a.page1.oocq036"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'13',g_oocq_d[l_ac].oocq036) THEN
               LET g_oocq_d[l_ac].oocq036 = g_oocq_d_t.oocq036
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq036
            #add-point:ON CHANGE oocq036 name="input.g.page1.oocq036"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq037
            #add-point:BEFORE FIELD oocq037 name="input.b.page1.oocq037"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq037
            
            #add-point:AFTER FIELD oocq037 name="input.a.page1.oocq037"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'14',g_oocq_d[l_ac].oocq037) THEN
               LET g_oocq_d[l_ac].oocq037 = g_oocq_d_t.oocq037
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq037
            #add-point:ON CHANGE oocq037 name="input.g.page1.oocq037"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq038
            #add-point:BEFORE FIELD oocq038 name="input.b.page1.oocq038"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq038
            
            #add-point:AFTER FIELD oocq038 name="input.a.page1.oocq038"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'15',g_oocq_d[l_ac].oocq038) THEN
               LET g_oocq_d[l_ac].oocq038 = g_oocq_d_t.oocq038
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq038
            #add-point:ON CHANGE oocq038 name="input.g.page1.oocq038"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq039
            #add-point:BEFORE FIELD oocq039 name="input.b.page1.oocq039"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq039
            
            #add-point:AFTER FIELD oocq039 name="input.a.page1.oocq039"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'16',g_oocq_d[l_ac].oocq039) THEN
               LET g_oocq_d[l_ac].oocq039 = g_oocq_d_t.oocq039
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq039
            #add-point:ON CHANGE oocq039 name="input.g.page1.oocq039"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq040
            #add-point:BEFORE FIELD oocq040 name="input.b.page1.oocq040"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq040
            
            #add-point:AFTER FIELD oocq040 name="input.a.page1.oocq040"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'17',g_oocq_d[l_ac].oocq040) THEN
               LET g_oocq_d[l_ac].oocq040 = g_oocq_d_t.oocq040
               NEXT FIELD CURRENT
            END IF 
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq040
            #add-point:ON CHANGE oocq040 name="input.g.page1.oocq040"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq041
            #add-point:BEFORE FIELD oocq041 name="input.b.page1.oocq041"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq041
            
            #add-point:AFTER FIELD oocq041 name="input.a.page1.oocq041"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'18',g_oocq_d[l_ac].oocq041) THEN
               LET g_oocq_d[l_ac].oocq041 = g_oocq_d_t.oocq041
               NEXT FIELD CURRENT
            END IF
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq041
            #add-point:ON CHANGE oocq041 name="input.g.page1.oocq041"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq042
            #add-point:BEFORE FIELD oocq042 name="input.b.page1.oocq042"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq042
            
            #add-point:AFTER FIELD oocq042 name="input.a.page1.oocq042"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'19',g_oocq_d[l_ac].oocq042) THEN
               LET g_oocq_d[l_ac].oocq042 = g_oocq_d_t.oocq042
               NEXT FIELD CURRENT
            END IF
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq042
            #add-point:ON CHANGE oocq042 name="input.g.page1.oocq042"
            
            #END add-point 
 
 
         #應用 a01 樣板自動產生(Version:2)
         BEFORE FIELD oocq043
            #add-point:BEFORE FIELD oocq043 name="input.b.page1.oocq043"
            
            #END add-point
 
 
         #應用 a02 樣板自動產生(Version:4)
         AFTER FIELD oocq043
            
            #add-point:AFTER FIELD oocq043 name="input.a.page1.oocq043"
            IF NOT aooi301_cklw_chk2(g_arg_oocq001,'20',g_oocq_d[l_ac].oocq043) THEN
               LET g_oocq_d[l_ac].oocq043 = g_oocq_d_t.oocq043
               NEXT FIELD CURRENT
            END IF
            #END add-point
            
 
            
 
         #應用 a04 樣板自動產生(Version:3)
         ON CHANGE oocq043
            #add-point:ON CHANGE oocq043 name="input.g.page1.oocq043"
            
            #END add-point 
 
 
 
                  #Ctrlp:input.c.page1.oocqstus
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocqstus
            #add-point:ON ACTION controlp INFIELD oocqstus name="input.c.page1.oocqstus"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq001
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq001
            #add-point:ON ACTION controlp INFIELD oocq001 name="input.c.page1.oocq001"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq002
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq002
            #add-point:ON ACTION controlp INFIELD oocq002 name="input.c.page1.oocq002"
            #190328-00005#24-S add
            IF g_arg_oocq001 = '8010' THEN #apji041 
               #存在於apji040(8003)
               #開窗c段
               INITIALIZE g_qryparam.* TO NULL   #230308-00012#34 add
               LET g_qryparam.reqry = FALSE 
               LET g_qryparam.state = "i"
               LET g_qryparam.arg1 = '8003'  #apji040
               CALL q_oocq002()                           #呼叫開窗
               LET g_oocq_d[l_ac].oocq002 = g_qryparam.return1                  
               DISPLAY g_qryparam.return1 TO oocq002  #顯示到畫面上  
               SELECT oocql004,oocql005 INTO g_oocq_d[l_ac].oocql004,g_oocq_d[l_ac].oocql005 FROM oocql_t
                WHERE oocqlent = g_enterprise
                  AND oocql001 = '8003'
                  AND oocql002 =  g_oocq_d[l_ac].oocq002
               DISPLAY g_oocq_d[l_ac].oocql004 TO oocql004   
               DISPLAY g_oocq_d[l_ac].oocql005 TO oocql005                  
               NEXT FIELD oocq002                     #返回原欄位            
            END IF 
            #190328-00005#24-E add
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocql004
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocql004
            #add-point:ON ACTION controlp INFIELD oocql004 name="input.c.page1.oocql004"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocql005
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocql005
            #add-point:ON ACTION controlp INFIELD oocql005 name="input.c.page1.oocql005"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq003
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq003
            #add-point:ON ACTION controlp INFIELD oocq003 name="input.c.page1.oocq003"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq004
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq004
            #add-point:ON ACTION controlp INFIELD oocq004 name="input.c.page1.oocq004"
            IF g_arg_oocq001 <> '8010' THEN #190328-00005#24 add               
               CALL aooi301_open_qry('1',g_arg_oocq001,g_oocq_d[l_ac].oocq004) 
                  RETURNING g_oocq_d[l_ac].oocq004
               DISPLAY BY NAME g_oocq_d[l_ac].oocq004 
               CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq004,g_arg_oocq001,'1')            
                  RETURNING g_oocq_d[l_ac].oocq004_desc
            #190328-00005#24-S add         
            ELSE 
               #開窗i段
               INITIALIZE g_qryparam.* TO NULL
               LET g_qryparam.state = 'i'
               LET g_qryparam.reqry = FALSE
            
               LET g_qryparam.default1 = g_oocq_d[l_ac].oocq004             #給予default值
            
               #給予arg
               IF g_glap001_p <>'6' THEN 
                  LET g_qryparam.where = "glac001 = '",g_glaa004,"' AND  glac003 <>'1' AND glac006 = '1'",
                  
                                         " AND glac002 IN (SELECT glad001 FROM glad_t ",
                                         "                  WHERE gladent=",g_enterprise," AND gladld='",g_glapld,"'",
                                         "                    AND glad035='N' AND gladstus='Y' )"
               ELSE
                  LET g_qryparam.where = "glac001 = '",g_glaa004,"' AND  glac003 <>'1' AND glac006 = '1'",
                                         " AND glac002 IN (SELECT glad001 FROM glad_t ",
                                         "                  WHERE gladent=",g_enterprise," AND gladld='",g_glapld,"'",
                                         "                    AND gladstus='Y' )"
               END IF
                  
               CALL aglt310_04()                                #呼叫開窗
               
               LET g_oocq_d[l_ac].oocq004 = g_qryparam.return1              #將開窗取得的值回傳到變數
               DISPLAY g_oocq_d[l_ac].oocq004 TO oocq004                    #顯示到畫面上
               SELECT glacl004 INTO g_oocq_d[l_ac].oocq004_desc FROM glacl_t 
                WHERE glaclent = g_enterprise
                  AND glacl001 = g_glaa004
                  AND glacl002 = g_oocq_d[l_ac].oocq004
                  AND glacl003 = g_lang  
               DISPLAY g_oocq_d[l_ac].oocq004_desc TO oocq004_desc               
               LET g_qryparam.where = ""
               NEXT FIELD oocq004                          #返回原欄位                           
            END IF
            #190328-00005#24-E add                
            DISPLAY BY NAME g_oocq_d[l_ac].oocq004_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq005
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq005
            #add-point:ON ACTION controlp INFIELD oocq005 name="input.c.page1.oocq005"
            CALL aooi301_open_qry('2',g_arg_oocq001,g_oocq_d[l_ac].oocq005) 
               RETURNING g_oocq_d[l_ac].oocq005
            DISPLAY BY NAME g_oocq_d[l_ac].oocq005
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq005,g_arg_oocq001,'2')
               RETURNING g_oocq_d[l_ac].oocq005_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq005_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq006
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq006
            #add-point:ON ACTION controlp INFIELD oocq006 name="input.c.page1.oocq006"
            CALL aooi301_open_qry('3',g_arg_oocq001,g_oocq_d[l_ac].oocq006) 
               RETURNING g_oocq_d[l_ac].oocq006
            DISPLAY BY NAME g_oocq_d[l_ac].oocq006
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq006,g_arg_oocq001,'3')
               RETURNING g_oocq_d[l_ac].oocq006_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq006_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq007
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq007
            #add-point:ON ACTION controlp INFIELD oocq007 name="input.c.page1.oocq007"
            CALL aooi301_open_qry('4',g_arg_oocq001,g_oocq_d[l_ac].oocq007) 
               RETURNING g_oocq_d[l_ac].oocq007
            DISPLAY BY NAME g_oocq_d[l_ac].oocq007
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq007,g_arg_oocq001,'4')
               RETURNING g_oocq_d[l_ac].oocq007_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq007_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq008
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq008
            #add-point:ON ACTION controlp INFIELD oocq008 name="input.c.page1.oocq008"
            CALL aooi301_open_qry('5',g_arg_oocq001,g_oocq_d[l_ac].oocq008) 
               RETURNING g_oocq_d[l_ac].oocq008
            DISPLAY BY NAME g_oocq_d[l_ac].oocq008
            CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq008,g_arg_oocq001,'5')
               RETURNING g_oocq_d[l_ac].oocq008_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq008_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq009
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq009
            #add-point:ON ACTION controlp INFIELD oocq009 name="input.c.page1.oocq009"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq010
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq010
            #add-point:ON ACTION controlp INFIELD oocq010 name="input.c.page1.oocq010"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq011
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq011
            #add-point:ON ACTION controlp INFIELD oocq011 name="input.c.page1.oocq011"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq012
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq012
            #add-point:ON ACTION controlp INFIELD oocq012 name="input.c.page1.oocq012"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq013
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq013
            #add-point:ON ACTION controlp INFIELD oocq013 name="input.c.page1.oocq013"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq014
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq014
            #add-point:ON ACTION controlp INFIELD oocq014 name="input.c.page1.oocq014"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq015
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq015
            #add-point:ON ACTION controlp INFIELD oocq015 name="input.c.page1.oocq015"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq016
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq016
            #add-point:ON ACTION controlp INFIELD oocq016 name="input.c.page1.oocq016"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq017
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq017
            #add-point:ON ACTION controlp INFIELD oocq017 name="input.c.page1.oocq017"
          
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq018
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq018
            #add-point:ON ACTION controlp INFIELD oocq018 name="input.c.page1.oocq018"
          
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq019
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq019
            #add-point:ON ACTION controlp INFIELD oocq019 name="input.c.page1.oocq019"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq020
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq020
            #add-point:ON ACTION controlp INFIELD oocq020 name="input.c.page1.oocq020"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq021
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq021
            #add-point:ON ACTION controlp INFIELD oocq021 name="input.c.page1.oocq021"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq022
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq022
            #add-point:ON ACTION controlp INFIELD oocq022 name="input.c.page1.oocq022"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq023
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq023
            #add-point:ON ACTION controlp INFIELD oocq023 name="input.c.page1.oocq023"
           
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq024
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq024
            #add-point:ON ACTION controlp INFIELD oocq024 name="input.c.page1.oocq024"
            CALL aooi301_open_qry2('1',g_arg_oocq001,g_oocq_d[l_ac].oocq024) 
               RETURNING g_oocq_d[l_ac].oocq024
            DISPLAY BY NAME g_oocq_d[l_ac].oocq024 
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq024,g_arg_oocq001,'1')
               RETURNING g_oocq_d[l_ac].oocq024_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq024_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq024_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq024_desc
            #add-point:ON ACTION controlp INFIELD oocq024_desc name="input.c.page1.oocq024_desc"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq025
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq025
            #add-point:ON ACTION controlp INFIELD oocq025 name="input.c.page1.oocq025"
            CALL aooi301_open_qry2('2',g_arg_oocq001,g_oocq_d[l_ac].oocq025) 
               RETURNING g_oocq_d[l_ac].oocq025
            DISPLAY BY NAME g_oocq_d[l_ac].oocq025 
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq025,g_arg_oocq001,'2')
               RETURNING g_oocq_d[l_ac].oocq025_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq025_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq025_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq025_desc
            #add-point:ON ACTION controlp INFIELD oocq025_desc name="input.c.page1.oocq025_desc"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq026
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq026
            #add-point:ON ACTION controlp INFIELD oocq026 name="input.c.page1.oocq026"
            CALL aooi301_open_qry2('3',g_arg_oocq001,g_oocq_d[l_ac].oocq026) 
               RETURNING g_oocq_d[l_ac].oocq026
            DISPLAY BY NAME g_oocq_d[l_ac].oocq026 
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq026,g_arg_oocq001,'3')
               RETURNING g_oocq_d[l_ac].oocq026_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq026_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq026_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq026_desc
            #add-point:ON ACTION controlp INFIELD oocq026_desc name="input.c.page1.oocq026_desc"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq027
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq027
            #add-point:ON ACTION controlp INFIELD oocq027 name="input.c.page1.oocq027"
            CALL aooi301_open_qry2('4',g_arg_oocq001,g_oocq_d[l_ac].oocq027) 
               RETURNING g_oocq_d[l_ac].oocq027
            DISPLAY BY NAME g_oocq_d[l_ac].oocq027 
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq027,g_arg_oocq001,'4')
               RETURNING g_oocq_d[l_ac].oocq027_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq027_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq027_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq027_desc
            #add-point:ON ACTION controlp INFIELD oocq027_desc name="input.c.page1.oocq027_desc"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq028
         #應用 a03 樣板自動產生(Version:3)
         ON ACTION controlp INFIELD oocq028
            #add-point:ON ACTION controlp INFIELD oocq028 name="input.c.page1.oocq028"
            CALL aooi301_open_qry2('5',g_arg_oocq001,g_oocq_d[l_ac].oocq028) 
               RETURNING g_oocq_d[l_ac].oocq028
            DISPLAY BY NAME g_oocq_d[l_ac].oocq028
            CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq028,g_arg_oocq001,'5')
               RETURNING g_oocq_d[l_ac].oocq028_desc
            DISPLAY BY NAME g_oocq_d[l_ac].oocq028_desc
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq028_desc
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq028_desc
            #add-point:ON ACTION controlp INFIELD oocq028_desc name="input.c.page1.oocq028_desc"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq029
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq029
            #add-point:ON ACTION controlp INFIELD oocq029 name="input.c.page1.oocq029"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq030
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq030
            #add-point:ON ACTION controlp INFIELD oocq030 name="input.c.page1.oocq030"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq031
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq031
            #add-point:ON ACTION controlp INFIELD oocq031 name="input.c.page1.oocq031"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq032
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq032
            #add-point:ON ACTION controlp INFIELD oocq032 name="input.c.page1.oocq032"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq033
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq033
            #add-point:ON ACTION controlp INFIELD oocq033 name="input.c.page1.oocq033"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq034
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq034
            #add-point:ON ACTION controlp INFIELD oocq034 name="input.c.page1.oocq034"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq035
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq035
            #add-point:ON ACTION controlp INFIELD oocq035 name="input.c.page1.oocq035"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq036
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq036
            #add-point:ON ACTION controlp INFIELD oocq036 name="input.c.page1.oocq036"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq037
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq037
            #add-point:ON ACTION controlp INFIELD oocq037 name="input.c.page1.oocq037"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq038
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq038
            #add-point:ON ACTION controlp INFIELD oocq038 name="input.c.page1.oocq038"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq039
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq039
            #add-point:ON ACTION controlp INFIELD oocq039 name="input.c.page1.oocq039"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq040
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq040
            #add-point:ON ACTION controlp INFIELD oocq040 name="input.c.page1.oocq040"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq041
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq041
            #add-point:ON ACTION controlp INFIELD oocq041 name="input.c.page1.oocq041"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq042
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq042
            #add-point:ON ACTION controlp INFIELD oocq042 name="input.c.page1.oocq042"
            
            #END add-point
 
 
         #Ctrlp:input.c.page1.oocq043
         #應用 a03 樣板自動產生(Version:3)
#此ctrlp無內容         ON ACTION controlp INFIELD oocq043
            #add-point:ON ACTION controlp INFIELD oocq043 name="input.c.page1.oocq043"
            
            #END add-point
 
 
 
 
         ON ROW CHANGE
            IF INT_FLAG THEN
               CLOSE aooi301_bcl
            #  CALL s_transaction_end('N','0')   #(ver:39)
               LET INT_FLAG = 0
               LET g_oocq_d[l_ac].* = g_oocq_d_t.*
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CALL s_transaction_end('N','0')   #(ver:39)
               CALL cl_err()
               #add-point:單身取消時 name="input.body.cancel"
               
               #end add-point
               EXIT DIALOG 
            END IF
              
            IF l_lock_sw = 'Y' THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = g_oocq_d[l_ac].oocq001 
               LET g_errparam.code = -263 
               LET g_errparam.popup = TRUE 
               CALL cl_err()
               LET g_oocq_d[l_ac].* = g_oocq_d_t.*
               EXIT DIALOG   #210416-00007
            ELSE
               #寫入修改者/修改日期資訊(單身)
               LET g_oocq2_d[l_ac].oocqmodid = g_user 
LET g_oocq2_d[l_ac].oocqmoddt = cl_get_current()
LET g_oocq2_d[l_ac].oocqmodid_desc = cl_get_username(g_oocq2_d[l_ac].oocqmodid)
            
               #add-point:單身修改前 name="input.body.b_update"
               #170309-00053#14  2017/11/16  By 10044  add----s
               IF g_argv[01]='3801' THEN
                  LET g_oocq_d[l_ac].oocq022 = g_oocq2_d[l_ac].oocqmoddt
               END IF
               #170309-00053#14  2017/11/16  By 10044  add----e 
               #end add-point
               
               #將遮罩欄位還原
               CALL aooi301_oocq_t_mask_restore('restore_mask_o')
 
               UPDATE oocq_t SET (oocqstus,oocq001,oocq002,oocq003,oocq004,oocq005,oocq006,oocq007,oocq008,oocq009,oocq010,oocq011,oocq012,oocq013,oocq014,oocq015,oocq016,oocq017,oocq018,oocq019,oocq020,oocq021,oocq022,oocq023,oocq024,oocq025,oocq026,oocq027,oocq028,oocq029,oocq030,oocq031,oocq032,oocq033, 
                   oocq034,oocq035,oocq036,oocq037,oocq038,oocq039,oocq040,oocq041,oocq042,oocq043,oocqmodid,oocqmoddt,oocqownid,oocqowndp,oocqcrtid,oocqcrtdp,oocqcrtdt) = (g_oocq_d[l_ac].oocqstus,g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002,g_oocq_d[l_ac].oocq003,g_oocq_d[l_ac].oocq004,g_oocq_d[l_ac].oocq005, 
                   g_oocq_d[l_ac].oocq006,g_oocq_d[l_ac].oocq007,g_oocq_d[l_ac].oocq008,g_oocq_d[l_ac].oocq009,g_oocq_d[l_ac].oocq010,g_oocq_d[l_ac].oocq011,g_oocq_d[l_ac].oocq012,g_oocq_d[l_ac].oocq013,g_oocq_d[l_ac].oocq014,g_oocq_d[l_ac].oocq015,g_oocq_d[l_ac].oocq016,g_oocq_d[l_ac].oocq017,g_oocq_d[l_ac].oocq018, 
                   g_oocq_d[l_ac].oocq019,g_oocq_d[l_ac].oocq020,g_oocq_d[l_ac].oocq021,g_oocq_d[l_ac].oocq022,g_oocq_d[l_ac].oocq023,g_oocq_d[l_ac].oocq024,g_oocq_d[l_ac].oocq025,g_oocq_d[l_ac].oocq026,g_oocq_d[l_ac].oocq027,g_oocq_d[l_ac].oocq028,g_oocq_d[l_ac].oocq029,g_oocq_d[l_ac].oocq030,g_oocq_d[l_ac].oocq031, 
                   g_oocq_d[l_ac].oocq032,g_oocq_d[l_ac].oocq033,g_oocq_d[l_ac].oocq034,g_oocq_d[l_ac].oocq035,g_oocq_d[l_ac].oocq036,g_oocq_d[l_ac].oocq037,g_oocq_d[l_ac].oocq038,g_oocq_d[l_ac].oocq039,g_oocq_d[l_ac].oocq040,g_oocq_d[l_ac].oocq041,g_oocq_d[l_ac].oocq042,g_oocq_d[l_ac].oocq043,g_oocq2_d[l_ac].oocqmodid, 
                   g_oocq2_d[l_ac].oocqmoddt,g_oocq2_d[l_ac].oocqownid,g_oocq2_d[l_ac].oocqowndp,g_oocq2_d[l_ac].oocqcrtid,g_oocq2_d[l_ac].oocqcrtdp,g_oocq2_d[l_ac].oocqcrtdt)
                WHERE oocqent = g_enterprise AND
                  oocq001 = g_oocq_d_t.oocq001 #項次   
                  AND oocq002 = g_oocq_d_t.oocq002  
 
                  
               #add-point:單身修改中 name="input.body.m_update"
               LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002      #200604-00003#1 add
               #end add-point
                  
               CASE
                  WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
                  #  CALL s_transaction_end('N','0')   #(ver:39)
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "oocq_t" 
                     LET g_errparam.code = "std-00009" 
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')   #(ver:39)
                     CALL cl_err()
                     EXIT DIALOG   #210416-00007
                  WHEN SQLCA.SQLCODE #其他錯誤
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
                     LET g_errparam.code = SQLCA.SQLCODE
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')
                     CALL cl_err()
                     EXIT DIALOG   #210416-00007
                  OTHERWISE
                                    INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d[g_detail_idx].oocq001
               LET gs_keys_bak[1] = g_oocq_d_t.oocq001
               LET gs_keys[2] = g_oocq_d[g_detail_idx].oocq002
               LET gs_keys_bak[2] = g_oocq_d_t.oocq002
               CALL aooi301_update_b('oocq_t',gs_keys,gs_keys_bak,"'1'")
                     #資料多語言用-增/改
                              INITIALIZE l_var_keys TO NULL 
         INITIALIZE l_field_keys TO NULL 
         INITIALIZE l_vars TO NULL 
         INITIALIZE l_fields TO NULL 
         INITIALIZE l_var_keys_bak TO NULL 
         INITIALIZE g_errparam TO NULL    #161130-00056
         IF g_oocq_d[l_ac].oocq001 = g_detail_multi_table_t.oocql001 AND
         g_oocq_d[l_ac].oocq002 = g_detail_multi_table_t.oocql002 AND
         g_oocq_d[l_ac].oocql004 = g_detail_multi_table_t.oocql004 AND
         g_oocq_d[l_ac].oocql005 = g_detail_multi_table_t.oocql005 THEN
         ELSE 
            LET l_var_keys[01] = g_enterprise
            LET l_field_keys[01] = 'oocqlent'
            LET l_var_keys_bak[01] = g_enterprise
            LET l_var_keys[02] = g_oocq_d[l_ac].oocq001
            LET l_field_keys[02] = 'oocql001'
            LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
            LET l_var_keys[03] = g_oocq_d[l_ac].oocq002
            LET l_field_keys[03] = 'oocql002'
            LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
            LET l_var_keys[04] = g_dlang
            LET l_field_keys[04] = 'oocql003'
            LET l_var_keys_bak[04] = g_detail_multi_table_t.oocql003
            LET l_vars[01] = g_oocq_d[l_ac].oocql004
            LET l_fields[01] = 'oocql004'
            LET l_vars[02] = g_oocq_d[l_ac].oocql005
            LET l_fields[02] = 'oocql005'
            CALL cl_multitable(l_var_keys,l_field_keys,l_vars,l_fields,l_var_keys_bak,'oocql_t')
            #161130-00056 ---start---
            IF NOT cl_null(g_errparam.code) THEN
               LET g_err_rec = 'Y'
            END IF
            #161130-00056 --- end ---
         END IF 
 
                     #161130-00056 ---start---
         IF g_err_rec = 'Y' THEN
            CALL s_transaction_end('N','0')
            LET g_err_rec = 'N'
         END IF
         #161130-00056 --- end ---   #161130-00056
                     #修改歷程記錄(修改)
                     LET g_log1 = util.JSON.stringify(g_oocq_d_t)
                     LET g_log2 = util.JSON.stringify(g_oocq_d[l_ac])
                     IF NOT cl_log_modified_record(g_log1,g_log2) THEN
                        CALL s_transaction_end('N','0')
                        EXIT DIALOG   #210416-00007
                     END IF
               END CASE
 
               #210416-00007 樣板新增add-point ---start---
               #add-point:單身修改後，遮罩還原前 name="input.body.a_update_b_mask"
               #210621-00048#1 add(s)
               IF g_oocq_d[l_ac].oocq002 <> g_oocq_d_t.oocq002 THEN
                  DELETE FROM oocql_t
                   WHERE oocqlent = g_enterprise 
                     AND oocql001 = g_oocq_d_t.oocq001
                     AND oocql002 = g_oocq_d_t.oocq002
                     
                  IF SQLCA.SQLCODE THEN
                     INITIALIZE g_errparam TO NULL 
                     LET g_errparam.extend = "oocql_t:",SQLERRMESSAGE 
                     LET g_errparam.code = SQLCA.SQLCODE
                     LET g_errparam.popup = TRUE 
                     CALL s_transaction_end('N','0')
                     CALL cl_err()
                     EXIT DIALOG
                  END IF   
               END IF
               #210621-00048#1 add(e)
               #end add-point
               #210416-00007 樣板新增add-point --- end ---
               
               #將遮罩欄位進行遮蔽
               CALL aooi301_oocq_t_mask_restore('restore_mask_n')
               
               #add-point:單身修改後 name="input.body.a_update"
               
               #end add-point
 
            END IF
            
         AFTER ROW
            CALL aooi301_unlock_b("oocq_t")
            IF INT_FLAG THEN
            #  CALL s_transaction_end('N','0')   #(ver:39)
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = '' 
               LET g_errparam.code = 9001 
               LET g_errparam.popup = FALSE 
               CALL s_transaction_end('N','0')   #(ver:39)
               CALL cl_err()
               LET INT_FLAG = 0
               IF l_cmd = 'u' THEN
                  LET g_oocq_d[l_ac].* = g_oocq_d_t.*
               END IF
               #add-point:單身after row name="input.body.a_close"
               
               #end add-point
               EXIT DIALOG   #(ver:44)
            ELSE
               CALL s_transaction_end('Y','0')
            END IF
            #其他table進行unlock
            CALL cl_multitable_unlock()
             #add-point:單身after row name="input.body.a_row"
            
            #end add-point
            
         AFTER INPUT
            #add-point:單身input後 name="input.body.a_input"
            
            #end add-point
            #錯誤訊息統整顯示
            #CALL cl_err_collect_show()
            #CALL cl_showmsg()
            
         ON ACTION controlo   
            IF l_insert THEN
               #170920-00028 ---modify start---
               #新增判斷是否有上一筆資料可供複製
               IF l_ac_t <= 0 OR l_ac_t IS NULL THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.extend = ""
                  LET g_errparam.code   = "adz-01032"
                  LET g_errparam.popup  = TRUE
                  CALL cl_err()
               ELSE
                  LET li_reproduce = l_ac_t
                  LET li_reproduce_target = l_ac
                  LET g_oocq_d[li_reproduce_target].* = g_oocq_d[li_reproduce].*
               LET g_oocq2_d[li_reproduce_target].* = g_oocq2_d[li_reproduce].*
 
                  LET g_oocq_d[li_reproduce_target].oocq001 = NULL
                  LET g_oocq_d[li_reproduce_target].oocq002 = NULL
 
               END IF
               #170920-00028 --- modify end ---
            ELSE
               CALL FGL_SET_ARR_CURR(g_oocq_d.getLength()+1)
               LET lb_reproduce = TRUE
               LET li_reproduce = l_ac
               LET li_reproduce_target = g_oocq_d.getLength()+1
            END IF
            #(ver:43) ---start---
            #add-point:單身複製後 name="input.body.controlo"
            
            #end add-point
            #(ver:43) --- end ---
            
      END INPUT
      
 
      
      DISPLAY ARRAY g_oocq2_d TO s_detail2.*
         ATTRIBUTES(COUNT=g_detail_cnt)  
      
         BEFORE DISPLAY 
            CALL aooi301_b_fill(g_wc2)
            CALL FGL_SET_ARR_CURR(g_detail_idx)
      
         BEFORE ROW
            #(ver:42) ---start---
            LET g_current_page = 2
            CALL aooi301_idx_chk()
            #(ver:42) --- end ---
            LET g_detail_idx = DIALOG.getCurrentRow("s_detail2")
            LET l_ac = g_detail_idx
            LET g_temp_idx = l_ac
            DISPLAY g_detail_idx TO FORMONLY.idx
            CALL cl_show_fld_cont() 
            
         #add-point:page2自定義行為 name="input.body2.action"
         
         #end add-point
            
      END DISPLAY
 
      
      #add-point:before_more_input name="input.more_input"
      
      #end add-point
      
      BEFORE DIALOG
         #CALL cl_err_collect_init()      
         IF g_temp_idx > 0 THEN
            LET l_ac = g_temp_idx
            CALL DIALOG.setCurrentRow("s_detail1",l_ac)
            LET g_temp_idx = 1
         END IF
         #LET g_curr_diag = ui.DIALOG.getCurrent()
         #add-point:before_dialog name="input.before_dialog"
         
         #end add-point
         CASE g_aw
            WHEN "s_detail1"
               NEXT FIELD oocqstus #170906-00011#1
 
         END CASE
   
      ON ACTION accept
         ACCEPT DIALOG
      
      ON ACTION cancel
         LET INT_FLAG = TRUE 
         #(ver:45) ---start---
         #add-point:modify段cancel name="query.cancel"
         
         #end add-point
         #(ver:45) --- end ---
      #  CANCEL DIALOG   #(ver:44) mark
         EXIT DIALOG   #(ver:44)
 
      ON ACTION controlr
         CALL cl_show_req_fields()
 
      ON ACTION controlf
         CALL cl_set_focus_form(ui.Interface.getRootNode()) 
              RETURNING g_fld_name,g_frm_name 
         CALL cl_fldhelp(g_frm_name,g_fld_name,g_lang) 
           
      #交談指令共用ACTION
      &include "common_action.4gl"
         CONTINUE DIALOG
   
   END DIALOG 
    
   #新增後取消
   IF l_cmd = 'a' THEN
      #當取消或無輸入資料按確定時刪除對應資料
      IF INT_FLAG OR cl_null(g_oocq_d[g_detail_idx].oocq001) THEN
         CALL g_oocq_d.deleteElement(g_detail_idx)
         CALL g_oocq2_d.deleteElement(g_detail_idx)
 
         CALL aooi301_idx_chk()   #(ver:42)
      END IF
   END IF
   
   #修改後取消
   IF l_cmd = 'u' AND INT_FLAG THEN
      LET g_oocq_d[g_detail_idx].* = g_oocq_d_t.*
   END IF
   
   #add-point:modify段修改後 name="modify.after_input"
   CALL aooi301_b_fill(g_wc2) #170617-00059#1 add
   #end add-point
 
   CLOSE aooi301_bcl
   CALL s_transaction_end('Y','0')
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.delete" type="s" >}
#+ 資料刪除
PRIVATE FUNCTION aooi301_delete() RETURNS ()   #200213-00032
   #add-point:delete段define(客製用) name="delete.define_customerization"
   
   #end add-point
   DEFINE li_idx          LIKE type_t.num10
   DEFINE li_ac_t         LIKE type_t.num10
   DEFINE li_detail_tmp   LIKE type_t.num10
   DEFINE l_var_keys      DYNAMIC ARRAY OF STRING
   DEFINE l_var_keys_bak  DYNAMIC ARRAY OF STRING
   DEFINE l_field_keys    DYNAMIC ARRAY OF STRING
   DEFINE l_vars          DYNAMIC ARRAY OF STRING
   DEFINE l_fields        DYNAMIC ARRAY OF STRING
   #add-point:delete段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="delete.define"
   #add--160809-00047#2 By shiun--(S)
   DEFINE l_success               LIKE type_t.num5
   DEFINE l_use                   LIKE type_t.num5
   #add--160809-00047#2 By shiun--(E)
   #end add-point 
   
   #add-point:Function前置處理  name="delete.body.before_delete"
   
   #end add-point
   
   LET g_curr_diag = ui.DIALOG.getCurrent() #(ver:45)
 
   CALL s_transaction_begin()
   
   LET li_ac_t = l_ac
   
   LET li_detail_tmp = g_detail_idx
    
   #lock所有所選資料
   FOR li_idx = 1 TO g_oocq_d.getLength()
      LET g_detail_idx = li_idx
      #已選擇的資料
      IF g_curr_diag.isRowSelected(g_curr_diag.getCurrentItem(), li_idx) THEN 
         #確定是否有被鎖定
         IF NOT aooi301_lock_b("oocq_t") THEN
            #已被他人鎖定
            CALL s_transaction_end('N','0')
            RETURN
         END IF
 
         #(ver:35) ---add start---
         #確定是否有刪除的權限
         #先確定該table有ownid
      #  IF cl_getField("oocq_t","oocqownid") THEN   #171006-00020 mark
         IF cl_getField("oocq_t","oocqownid") THEN   #171006-00020 modify
            LET g_data_owner = g_oocq2_d[g_detail_idx].oocqownid
            LET g_data_dept = g_oocq2_d[g_detail_idx].oocqowndp
            LET g_data_crtid = g_oocq2_d[g_detail_idx].oocqcrtid   #180201-00054
            LET g_data_crtdp = g_oocq2_d[g_detail_idx].oocqcrtdp   #180201-00054
            IF NOT cl_auth_chk_act_permission("delete") THEN
               #有目前權限無法刪除的資料
               CALL s_transaction_end('N','0')
               RETURN
            END IF
         END IF
         #(ver:35) --- add end ---
      END IF
   END FOR
   
   #add-point:單身刪除詢問前 name="delete.body.b_delete_ask"
   IF li_detail_tmp > 0 THEN #180305-00026#1 add
      #add--160809-00047#2 By shiun--(S)
      CALL s_azzi610_check('4',g_oocq_d[li_detail_tmp].oocq002,g_site) RETURNING l_success,l_use
      IF l_use THEN
         INITIALIZE g_errparam TO NULL
          LET g_errparam.code = 'azz-01159'
          LET g_errparam.extend = ''
          LET g_errparam.popup = TRUE
          CALL s_transaction_end('N','0')         #171006-00010#28   add
          CALL cl_err()
          #CALL s_transaction_end('N','0')        #171006-00010#28   mask
          RETURN
      END IF
      #add--160809-00047#2 By shiun--(E)
      #170604-00001#1 ---s---
      IF NOT aooi301_acc_chk(g_oocq_d[li_detail_tmp].oocq001,g_oocq_d[li_detail_tmp].oocq002) THEN 
         IF g_oocq_d[li_detail_tmp].oocq001 <> '3212' THEN #241023-00029#1---add
            LET g_errparam.extend = g_oocq_d[li_detail_tmp].oocq002 
            LET g_errparam.popup  = TRUE 
            CALL s_transaction_end('N','0')         #171006-00010#28   add
            CALL cl_err()
            #CALL s_transaction_end('N','0')        #171006-00010#28   mask
            
            RETURN
         END IF  #241023-00029#1---add
      END IF
      #170604-00001#1---e---
   END IF #180305-00026#1 add      
   #end add-point  
   
   #詢問是否確定刪除所選資料
   IF NOT cl_ask_del_detail() THEN
      CALL s_transaction_end('N','0')
      RETURN
   END IF
   
   FOR li_idx = 1 TO g_oocq_d.getLength()
      IF g_oocq_d[li_idx].oocq001 IS NOT NULL
         AND g_oocq_d[li_idx].oocq002 IS NOT NULL
 
         AND g_curr_diag.isRowSelected(g_curr_diag.getCurrentItem(), li_idx) THEN 
         
         #add-point:單身刪除前 name="delete.body.b_delete"
         #170604-00001#1---s--- mark
         #160914-00021#1 add(S)
         # IF NOT aooi301_acc_chk(g_oocq_d[li_idx].oocq001,g_oocq_d[li_idx].oocq002) THEN 
         #    LET g_errparam.extend = g_oocq_d[li_idx].oocq002 
         #    LET g_errparam.popup  = TRUE 
         #    CALL cl_err()
         #    CALL s_transaction_end('N','0')
         #    RETURN
         # END IF
         #160914-00021#1 add(E)
         #170604-00001#1---e---         
                
         #end add-point   
         
         DELETE FROM oocq_t
          WHERE oocqent = g_enterprise AND 
                oocq001 = g_oocq_d[li_idx].oocq001
                AND oocq002 = g_oocq_d[li_idx].oocq002
 
         #add-point:單身刪除中 name="delete.body.m_delete"
        
        
         #end add-point  
                
         IF SQLCA.SQLCODE THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE
            LET g_errparam.popup = TRUE 
            CALL s_transaction_end('N','0')
            CALL cl_err()
            RETURN
         ELSE 
            #(ver:41) ---start---
            #修改歷程記錄(刪除)
            LET g_log1 = util.JSON.stringify(g_oocq_d[li_idx])
            IF NOT cl_log_modified_record(g_log1,'') THEN
               CALL s_transaction_end('N','0')
               RETURN
            END IF
            #(ver:41) --- end ---
 
            LET g_detail_cnt = g_detail_cnt-1
            LET l_ac = li_idx
            
LET g_detail_multi_table_t.oocql001 = g_oocq_d[l_ac].oocq001
LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002
LET g_detail_multi_table_t.oocql003 = g_dlang
LET g_detail_multi_table_t.oocql004 = g_oocq_d[l_ac].oocql004
LET g_detail_multi_table_t.oocql005 = g_oocq_d[l_ac].oocql005
 
 
            
LET g_detail_multi_table_t.oocql001 = g_oocq_d[l_ac].oocq001
LET g_detail_multi_table_t.oocql002 = g_oocq_d[l_ac].oocq002
LET g_detail_multi_table_t.oocql003 = g_dlang
LET g_detail_multi_table_t.oocql004 = g_oocq_d[l_ac].oocql004
LET g_detail_multi_table_t.oocql005 = g_oocq_d[l_ac].oocql005
 
 
 
            
                  INITIALIZE l_var_keys_bak TO NULL 
                  INITIALIZE l_field_keys TO NULL 
                  INITIALIZE g_errparam TO NULL    #161130-00056
                  LET l_field_keys[01] = 'oocqlent'
                  LET l_var_keys_bak[01] = g_enterprise
                  LET l_field_keys[02] = 'oocql001'
                  LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
                  LET l_field_keys[03] = 'oocql002'
                  LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
                  CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'oocql_t')
                  #161130-00056 ---start---
                  IF NOT cl_null(g_errparam.code) THEN
                     LET g_err_rec = 'Y'
                  END IF
                  #161130-00056 --- end ---
 
 
            
                  #161130-00056 ---start---
                  IF g_err_rec = 'Y' THEN
                     CALL s_transaction_end('N','0')
                     CLOSE aooi301_bcl
                     LET g_err_rec = 'N'
                     RETURN
                  END IF
                  #161130-00056 --- end ---
   #161130-00056
            
                  INITIALIZE l_var_keys_bak TO NULL 
                  INITIALIZE l_field_keys TO NULL 
                  INITIALIZE g_errparam TO NULL    #161130-00056
                  LET l_field_keys[01] = 'oocqlent'
                  LET l_var_keys_bak[01] = g_enterprise
                  LET l_field_keys[02] = 'oocql001'
                  LET l_var_keys_bak[02] = g_detail_multi_table_t.oocql001
                  LET l_field_keys[03] = 'oocql002'
                  LET l_var_keys_bak[03] = g_detail_multi_table_t.oocql002
                  CALL cl_multitable_delete(l_field_keys,l_var_keys_bak,'oocql_t')
                  #161130-00056 ---start---
                  IF NOT cl_null(g_errparam.code) THEN
                     LET g_err_rec = 'Y'
                  END IF
                  #161130-00056 --- end ---
 
 
            
                  #161130-00056 ---start---
                  IF g_err_rec = 'Y' THEN
                     CALL s_transaction_end('N','0')
                     CLOSE aooi301_bcl
                     LET g_err_rec = 'N'
                     RETURN
                  END IF
                  #161130-00056 --- end ---
   #161130-00056
 
            #add-point:單身同步刪除前(同層table) name="delete.body.a_delete"
            
            #end add-point
            LET g_detail_idx = li_idx
                           INITIALIZE gs_keys TO NULL 
               LET gs_keys[1] = g_oocq_d_t.oocq001
               LET gs_keys[2] = g_oocq_d_t.oocq002
 
            #add-point:單身同步刪除中(同層table) name="delete.body.a_delete2"
            
            #end add-point
                           CALL aooi301_delete_b('oocq_t',gs_keys,"'1'")
            #add-point:單身同步刪除後(同層table) name="delete.body.a_delete3"
            
            #end add-point
            #刪除相關文件
            #應用 a47 樣板自動產生(Version:4)
      #刪除相關文件
      CALL aooi301_set_pk_array()
      #add-point:相關文件刪除前 name="delete.befroe.related_document_remove.func"
      
      #end add-point   
      CALL cl_doc_remove()  
 
 
 
 
            
         END IF 
      END IF 
    
   END FOR
   CALL s_transaction_end('Y','0')
   
   LET g_detail_idx = li_detail_tmp
            
   #add-point:單身刪除後 name="delete.after"
   
   #end add-point  
   
   LET l_ac = li_ac_t
   
   #刷新資料
   CALL aooi301_b_fill(g_wc2)
            
END FUNCTION
 
{</section>}
 
{<section id="aooi301.b_fill" type="s" >}
#+ 單身陣列填充
PRIVATE FUNCTION aooi301_b_fill(p_wc2) RETURNS ()   #200213-00032             #BODY FILL UP
   #add-point:b_fill段define(客製用) name="b_fill.define_customerization"
   
   #end add-point
   DEFINE p_wc2            STRING
   DEFINE ls_owndept_list  STRING  #(ver:35) add
   DEFINE ls_ownuser_list  STRING  #(ver:35) add
   #add-point:b_fill段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="b_fill.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="b_fill.pre_function"
   DEFINE l_gzaa005  LIKE gzaa_t.gzaa005 #151221-00018#2-add
   #end add-point
   
   IF cl_null(p_wc2) THEN
      LET p_wc2 = " 1=1"
   END IF
   
   #add-point:b_fill段sql之前 name="b_fill.sql_before"
   IF cl_null(p_wc2) THEN 
      LET p_wc2 = "oocq001 = '",g_arg_oocq001,"'"
   ELSE
     LET p_wc2 = "(",p_wc2,") AND oocq001 = '",g_arg_oocq001,"'"
   END IF 
   #151221-00018#2-add----(S)
   IF g_chk1 THEN
      LET l_gzaa005 = ''
      SELECT gzaa005 INTO l_gzaa005
        FROM gzaa_t
       WHERE gzaa001 = g_arg_oocq001
      IF cl_null(l_gzaa005) OR l_gzaa005 = 'N' THEN
         RETURN
      END IF
   END IF
   #151221-00018#2-add----(E)
   #end add-point
 
   LET g_sql = "SELECT  DISTINCT t0.oocqstus,t0.oocq001,t0.oocq002,t0.oocq003,t0.oocq004,t0.oocq005,t0.oocq006,t0.oocq007,t0.oocq008,t0.oocq009,t0.oocq010,t0.oocq011,t0.oocq012,t0.oocq013,t0.oocq014,t0.oocq015,t0.oocq016,t0.oocq017,t0.oocq018,t0.oocq019,t0.oocq020,t0.oocq021,t0.oocq022,t0.oocq023,t0.oocq024, 
       t0.oocq025,t0.oocq026,t0.oocq027,t0.oocq028,t0.oocq029,t0.oocq030,t0.oocq031,t0.oocq032,t0.oocq033,t0.oocq034,t0.oocq035,t0.oocq036,t0.oocq037,t0.oocq038,t0.oocq039,t0.oocq040,t0.oocq041,t0.oocq042,t0.oocq043,t0.oocq001,t0.oocq002,t0.oocqmodid,t0.oocqmoddt,t0.oocqownid,t0.oocqowndp,t0.oocqcrtid, 
       t0.oocqcrtdp,t0.oocqcrtdt ,t1.ooag011 ,t2.ooag011 ,t3.ooefl003 ,t4.ooag011 ,t5.ooefl003 FROM oocq_t t0",
               " LEFT JOIN oocql_t ON oocqlent = "||g_enterprise||" AND oocq001 = oocql001 AND oocq002 = oocql002 AND oocql003 = '",g_dlang,"'",
                              " LEFT JOIN ooag_t t1 ON t1.ooagent="||g_enterprise||" AND t1.ooag001=t0.oocqmodid  ",
               " LEFT JOIN ooag_t t2 ON t2.ooagent="||g_enterprise||" AND t2.ooag001=t0.oocqownid  ",
               " LEFT JOIN ooefl_t t3 ON t3.ooeflent="||g_enterprise||" AND t3.ooefl001=t0.oocqowndp AND t3.ooefl002='"||g_dlang||"' ",
               " LEFT JOIN ooag_t t4 ON t4.ooagent="||g_enterprise||" AND t4.ooag001=t0.oocqcrtid  ",
               " LEFT JOIN ooefl_t t5 ON t5.ooeflent="||g_enterprise||" AND t5.ooefl001=t0.oocqcrtdp AND t5.ooefl002='"||g_dlang||"' ",
 
               " WHERE t0.oocqent= ?  AND  1=1 AND (", p_wc2, ") "
 
   #(ver:35) ---add start---
      #應用 a68 樣板自動產生(Version:3)
   #若是修改，須視權限加上條件
#  IF g_action_choice = "modify" OR g_action_choice = "modify_detail" THEN   #(ver:2) mark
   IF g_action_choice = "modify" OR g_action_choice = "modify_detail"
      #170515-00054 新增g_action_choice = 'insert'，
      #為了怕使用者先按了新增卻直接去修改其他筆資料，因此將insert時也加入權限控管
      OR g_action_choice = 'insert'
   THEN
      LET ls_owndept_list = NULL
      LET ls_ownuser_list = NULL
 
      #若有設定部門權限
      CALL cl_get_owndept_list("oocq_t","modify") RETURNING ls_owndept_list
      IF NOT cl_null(ls_owndept_list) THEN
      #  LET g_sql = g_sql, " AND oocqowndp IN (",ls_owndept_list,")"   #180201-00054 mark
         LET g_sql = g_sql, " AND (oocqowndp IN (",ls_owndept_list,")",  #180201-00054 modify
                                 " OR (oocqcrtid = '",g_user,"' AND oocqcrtdp = '",g_dept,"'))"   #180201-00054 modify
      END IF
 
      #若有設定個人權限
      CALL cl_get_ownuser_list("oocq_t","modify") RETURNING ls_ownuser_list
      IF NOT cl_null(ls_ownuser_list) THEN
      #  LET g_sql = g_sql," AND oocqownid IN (",ls_ownuser_list,")"   ##180201-00054 mark
         LET g_sql = g_sql," AND (oocqownid IN (",ls_ownuser_list,") OR oocqcrtid = '",g_user,"')"   #180201-00054 modify
      END IF
   END IF
 
 
 
   #(ver:35) --- add end ---
 
   #add-point:b_fill段sql wc name="b_fill.sql_wc"
   
   #end add-point
   LET g_sql = g_sql, cl_sql_add_filter("oocq_t"),
                      " ORDER BY t0.oocq001,t0.oocq002"
   
   #add-point:b_fill段sql之後 name="b_fill.sql_after"
   
   #end add-point
   
   #LET g_sql = cl_sql_add_tabid(g_sql,"oocq_t")            #WC重組
   LET g_sql = cl_sql_add_mask(g_sql)              #遮蔽特定資料
   PREPARE aooi301_pb FROM g_sql
   DECLARE b_fill_curs CURSOR FOR aooi301_pb
   
   #OPEN b_fill_curs USING g_enterprise #181211-00007#1
 
   CALL g_oocq_d.clear()
   CALL g_oocq2_d.clear()   
 
 
   LET g_cnt = l_ac
   LET l_ac = 1   
#  ERROR "Searching!"    #(ver:38) mark
  
   #FOREACH b_fill_curs INTO g_oocq_d[l_ac].oocqstus,g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002,g_oocq_d[l_ac].oocq003,g_oocq_d[l_ac].oocq004,g_oocq_d[l_ac].oocq005,g_oocq_d[l_ac].oocq006,g_oocq_d[l_ac].oocq007,g_oocq_d[l_ac].oocq008,g_oocq_d[l_ac].oocq009,g_oocq_d[l_ac].oocq010,g_oocq_d[l_ac].oocq011,g_oocq_d[l_ac].oocq012,g_oocq_d[l_ac].oocq013,g_oocq_d[l_ac].oocq014,g_oocq_d[l_ac].oocq015,g_oocq_d[l_ac].oocq016,g_oocq_d[l_ac].oocq017,g_oocq_d[l_ac].oocq018,g_oocq_d[l_ac].oocq019,g_oocq_d[l_ac].oocq020,g_oocq_d[l_ac].oocq021,g_oocq_d[l_ac].oocq022,g_oocq_d[l_ac].oocq023,g_oocq_d[l_ac].oocq024,g_oocq_d[l_ac].oocq025,g_oocq_d[l_ac].oocq026,g_oocq_d[l_ac].oocq027,g_oocq_d[l_ac].oocq028,g_oocq_d[l_ac].oocq029,g_oocq_d[l_ac].oocq030,g_oocq_d[l_ac].oocq031,g_oocq_d[l_ac].oocq032,g_oocq_d[l_ac].oocq033,g_oocq_d[l_ac].oocq034,g_oocq_d[l_ac].oocq035,g_oocq_d[l_ac].oocq036,g_oocq_d[l_ac].oocq037,g_oocq_d[l_ac].oocq038,g_oocq_d[l_ac].oocq039,g_oocq_d[l_ac].oocq040,g_oocq_d[l_ac].oocq041,g_oocq_d[l_ac].oocq042,g_oocq_d[l_ac].oocq043,g_oocq2_d[l_ac].oocq001,g_oocq2_d[l_ac].oocq002,g_oocq2_d[l_ac].oocqmodid,g_oocq2_d[l_ac].oocqmoddt,g_oocq2_d[l_ac].oocqownid,g_oocq2_d[l_ac].oocqowndp,g_oocq2_d[l_ac].oocqcrtid,g_oocq2_d[l_ac].oocqcrtdp,g_oocq2_d[l_ac].oocqcrtdt,g_oocq2_d[l_ac].oocqmodid_desc,g_oocq2_d[l_ac].oocqownid_desc,g_oocq2_d[l_ac].oocqowndp_desc,g_oocq2_d[l_ac].oocqcrtid_desc,g_oocq2_d[l_ac].oocqcrtdp_desc #181211-00007#1
   FOREACH b_fill_curs USING g_enterprise  INTO g_oocq_d[l_ac].oocqstus,g_oocq_d[l_ac].oocq001,g_oocq_d[l_ac].oocq002,g_oocq_d[l_ac].oocq003,g_oocq_d[l_ac].oocq004,g_oocq_d[l_ac].oocq005,g_oocq_d[l_ac].oocq006,g_oocq_d[l_ac].oocq007,g_oocq_d[l_ac].oocq008,g_oocq_d[l_ac].oocq009,g_oocq_d[l_ac].oocq010, 
       g_oocq_d[l_ac].oocq011,g_oocq_d[l_ac].oocq012,g_oocq_d[l_ac].oocq013,g_oocq_d[l_ac].oocq014,g_oocq_d[l_ac].oocq015,g_oocq_d[l_ac].oocq016,g_oocq_d[l_ac].oocq017,g_oocq_d[l_ac].oocq018,g_oocq_d[l_ac].oocq019,g_oocq_d[l_ac].oocq020,g_oocq_d[l_ac].oocq021,g_oocq_d[l_ac].oocq022,g_oocq_d[l_ac].oocq023, 
       g_oocq_d[l_ac].oocq024,g_oocq_d[l_ac].oocq025,g_oocq_d[l_ac].oocq026,g_oocq_d[l_ac].oocq027,g_oocq_d[l_ac].oocq028,g_oocq_d[l_ac].oocq029,g_oocq_d[l_ac].oocq030,g_oocq_d[l_ac].oocq031,g_oocq_d[l_ac].oocq032,g_oocq_d[l_ac].oocq033,g_oocq_d[l_ac].oocq034,g_oocq_d[l_ac].oocq035,g_oocq_d[l_ac].oocq036, 
       g_oocq_d[l_ac].oocq037,g_oocq_d[l_ac].oocq038,g_oocq_d[l_ac].oocq039,g_oocq_d[l_ac].oocq040,g_oocq_d[l_ac].oocq041,g_oocq_d[l_ac].oocq042,g_oocq_d[l_ac].oocq043,g_oocq2_d[l_ac].oocq001,g_oocq2_d[l_ac].oocq002,g_oocq2_d[l_ac].oocqmodid,g_oocq2_d[l_ac].oocqmoddt,g_oocq2_d[l_ac].oocqownid,g_oocq2_d[l_ac].oocqowndp, 
       g_oocq2_d[l_ac].oocqcrtid,g_oocq2_d[l_ac].oocqcrtdp,g_oocq2_d[l_ac].oocqcrtdt,g_oocq2_d[l_ac].oocqmodid_desc,g_oocq2_d[l_ac].oocqownid_desc,g_oocq2_d[l_ac].oocqowndp_desc,g_oocq2_d[l_ac].oocqcrtid_desc,g_oocq2_d[l_ac].oocqcrtdp_desc #181211-00007#1
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "FOREACH b_fill_curs:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE
         LET g_errparam.popup = TRUE 
         CALL cl_err()
         EXIT FOREACH
      END IF
  
      #add-point:b_fill段資料填充 name="b_fill.fill"
 
      #end add-point
      
      CALL aooi301_detail_show()      
 
      IF l_ac > g_max_rec THEN
         #若是因為切換畫面的話，不用再次顯示超過最大顯示筆數的訊息
         IF cl_null(g_action_choice) OR g_action_choice <> "ui_change" THEN   #190108-00038
            IF g_error_show = 1 THEN
               INITIALIZE g_errparam TO NULL 
               LET g_errparam.extend = l_ac
               LET g_errparam.code = 9035 
               LET g_errparam.popup = TRUE 
               CALL cl_err()
            END IF
         END IF   #190108-00038
         EXIT FOREACH
      END IF
 
      LET l_ac = l_ac + 1
      
   END FOREACH
 
   LET g_error_show = 0
   
 
   
   CALL g_oocq_d.deleteElement(g_oocq_d.getLength())   
   CALL g_oocq2_d.deleteElement(g_oocq2_d.getLength())
 
   
   #將key欄位填到每個page
   FOR l_ac = 1 TO g_oocq_d.getLength()
      LET g_oocq2_d[l_ac].oocq001 = g_oocq_d[l_ac].oocq001 
      LET g_oocq2_d[l_ac].oocq002 = g_oocq_d[l_ac].oocq002 
 
      #add-point:b_fill段key值相關欄位 name="b_fill.keys.fill"
      
      #end add-point
   END FOR
   
   IF g_cnt > g_oocq_d.getLength() THEN
      LET l_ac = g_oocq_d.getLength()
   ELSE
      LET l_ac = g_cnt
   END IF
   LET g_cnt = l_ac
 
   #遮罩相關處理
   FOR l_ac = 1 TO g_oocq_d.getLength()
      LET g_oocq_d_mask_o[l_ac].* =  g_oocq_d[l_ac].*
      CALL aooi301_oocq_t_mask()
      LET g_oocq_d_mask_n[l_ac].* =  g_oocq_d[l_ac].*
   END FOR
   
   LET g_oocq2_d_mask_o.* =  g_oocq2_d.*
   FOR l_ac = 1 TO g_oocq2_d.getLength()
      LET g_oocq2_d_mask_o[l_ac].* =  g_oocq2_d[l_ac].*
      CALL aooi301_oocq_t_mask()
      LET g_oocq2_d_mask_n[l_ac].* =  g_oocq2_d[l_ac].*
   END FOR
 
   
   LET l_ac = g_cnt
 
   #add-point:b_fill段資料填充(其他單身) name="b_fill.others.fill"
   CALL aooi301_set_l_oocq001(g_arg_oocq001)
   #end add-point
   
#  ERROR ""    #(ver:48) mark
 
   LET g_detail_cnt = g_oocq_d.getLength()
   DISPLAY g_detail_idx TO FORMONLY.idx
   DISPLAY g_detail_cnt TO FORMONLY.cnt
   
   CLOSE b_fill_curs
   FREE aooi301_pb
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.detail_show" type="s" >}
#+ 顯示相關資料
PRIVATE FUNCTION aooi301_detail_show() RETURNS ()   #200213-00032
   #add-point:detail_show段define(客製用) name="detail_show.define_customerization"
   
   #end add-point
   #add-point:show段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="detail_show.define"
   
   #end add-point
   
   #add-point:Function前置處理  name="detail_show.before"
   
   #end add-point
   
   
   
   #帶出公用欄位reference值page1
   
    
   #帶出公用欄位reference值page2
   #應用 a12 樣板自動產生(Version:4)
 
 
 
 
   
   #讀入ref值
   #add-point:show段單身reference name="detail_show.reference"
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = g_arg_oocq001
   LET g_ref_fields[2] = g_oocq_d[l_ac].oocq002
   CALL ap_ref_array2(g_ref_fields," SELECT oocql004,oocql005 FROM oocql_t WHERE oocqlent = '"||g_enterprise||"' AND oocql001 = ? AND oocql002 = ? AND oocql003 = '"||g_dlang||"'","") RETURNING g_rtn_fields
   LET g_oocq_d[l_ac].oocql004 = g_rtn_fields[1]
   LET g_oocq_d[l_ac].oocql005 = g_rtn_fields[2]
   DISPLAY BY NAME g_oocq_d[l_ac].oocql004,g_oocq_d[l_ac].oocql005
   
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq004,g_arg_oocq001,'1') RETURNING g_oocq_d[l_ac].oocq004_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq005,g_arg_oocq001,'2') RETURNING g_oocq_d[l_ac].oocq005_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq006,g_arg_oocq001,'3') RETURNING g_oocq_d[l_ac].oocq006_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq007,g_arg_oocq001,'4') RETURNING g_oocq_d[l_ac].oocq007_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq008,g_arg_oocq001,'5') RETURNING g_oocq_d[l_ac].oocq008_desc
   #190328-00005#24-S add
   IF g_arg_oocq001 = '8010' THEN 
      LET g_oocq_d[l_ac].oocq004_desc = ''
      CALL aooi301_get_glacl004_desc(g_glaa004,g_oocq_d[l_ac].oocq004) RETURNING g_oocq_d[l_ac].oocq004_desc
   END IF 
   #190328-00005#24-E add
   DISPLAY g_oocq_d[l_ac].oocq004_desc TO oocq004_desc
   DISPLAY g_oocq_d[l_ac].oocq005_desc TO oocq005_desc
   DISPLAY g_oocq_d[l_ac].oocq006_desc TO oocq006_desc
   DISPLAY g_oocq_d[l_ac].oocq007_desc TO oocq007_desc
   DISPLAY g_oocq_d[l_ac].oocq008_desc TO oocq008_desc
   
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq024,g_arg_oocq001,'1') RETURNING g_oocq_d[l_ac].oocq024_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq025,g_arg_oocq001,'2') RETURNING g_oocq_d[l_ac].oocq025_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq026,g_arg_oocq001,'3') RETURNING g_oocq_d[l_ac].oocq026_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq027,g_arg_oocq001,'4') RETURNING g_oocq_d[l_ac].oocq027_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq028,g_arg_oocq001,'5') RETURNING g_oocq_d[l_ac].oocq028_desc

   DISPLAY g_oocq_d[l_ac].oocq024_desc TO oocq024_desc
   DISPLAY g_oocq_d[l_ac].oocq025_desc TO oocq025_desc
   DISPLAY g_oocq_d[l_ac].oocq026_desc TO oocq026_desc
   DISPLAY g_oocq_d[l_ac].oocq027_desc TO oocq027_desc
   DISPLAY g_oocq_d[l_ac].oocq028_desc TO oocq028_desc
   #end add-point
   
   #add-point:show段單身reference name="detail_show.body2.reference"
            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_oocq2_d[l_ac].oocqmodid
            CALL ap_ref_array2(g_ref_fields,"SELECT ooag011 FROM ooag_t WHERE ooagent='"||g_enterprise||"' AND ooag001=? ","") RETURNING g_rtn_fields
            LET g_oocq2_d[l_ac].oocqmodid_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_oocq2_d[l_ac].oocqmodid_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_oocq2_d[l_ac].oocqownid
            CALL ap_ref_array2(g_ref_fields,"SELECT ooag011 FROM ooag_t WHERE ooagent='"||g_enterprise||"' AND ooag001=? ","") RETURNING g_rtn_fields
            LET g_oocq2_d[l_ac].oocqownid_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_oocq2_d[l_ac].oocqownid_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_oocq2_d[l_ac].oocqowndp
            CALL ap_ref_array2(g_ref_fields,"SELECT ooefl003 FROM ooefl_t WHERE ooeflent='"||g_enterprise||"' AND ooefl001=? AND ooefl002='"||g_dlang||"'","") RETURNING g_rtn_fields
            LET g_oocq2_d[l_ac].oocqowndp_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_oocq2_d[l_ac].oocqowndp_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_oocq2_d[l_ac].oocqcrtid
            CALL ap_ref_array2(g_ref_fields,"SELECT ooag011 FROM ooag_t WHERE ooagent='"||g_enterprise||"' AND ooag001=? ","") RETURNING g_rtn_fields
            LET g_oocq2_d[l_ac].oocqcrtid_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_oocq2_d[l_ac].oocqcrtid_desc

            INITIALIZE g_ref_fields TO NULL
            LET g_ref_fields[1] = g_oocq2_d[l_ac].oocqcrtdp
            CALL ap_ref_array2(g_ref_fields,"SELECT ooefl003 FROM ooefl_t WHERE ooeflent='"||g_enterprise||"' AND ooefl001=? AND ooefl002='"||g_dlang||"'","") RETURNING g_rtn_fields
            LET g_oocq2_d[l_ac].oocqcrtdp_desc = g_rtn_fields[1]
            DISPLAY BY NAME g_oocq2_d[l_ac].oocqcrtdp_desc

   #end add-point
 
   #add-point:detail_show段之後 name="detail_show.after"
   
   #end add-point
 
END FUNCTION
 
{</section>}
 
{<section id="aooi301.set_entry_b" type="s" >}
#+ 單身欄位開啟設定
PRIVATE FUNCTION aooi301_set_entry_b(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_entry_b段define(客製用) name="set_entry_b.define_customerization"
   
   #end add-point
   DEFINE p_cmd   LIKE type_t.chr1         
   #add-point:set_entry_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_entry_b.define"
   
   #end add-point
 
   IF p_cmd = "a" THEN
      CALL cl_set_comp_entry("",TRUE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,TRUE)
      END IF
      #add-point:set_entry_b段欄位控制 name="set_entry_b.field_control"
      
      #end add-point 
   END IF
   
   #add-point:set_entry_b段control name="set_entry_b.set_entry_b"
   #170830-00058#23-S
   IF g_argv[01]='1143' THEN      
      CALL cl_set_comp_entry("oocqstus,oocq002,oocql004,oocql005,oocq014",TRUE)
   END IF   
   #170830-00058#23-E
     
   #190328-00005#1-S add
   IF g_argv[01]='8010' THEN      
      CALL cl_set_comp_entry("oocql004,oocql005",TRUE)
   END IF    
   #190328-00005#1-E add   
   #end add-point                                                                   
                                                                                
END FUNCTION                                                                 
 
{</section>}
 
{<section id="aooi301.set_no_entry_b" type="s" >}
#+ 單身欄位關閉設定
PRIVATE FUNCTION aooi301_set_no_entry_b(p_cmd) RETURNS ()   #200213-00032
   #add-point:set_no_entry_b段define(客製用) name="set_no_entry_b.define_customerization"
   
   #end add-point   
   DEFINE p_cmd   LIKE type_t.chr1           
   #add-point:set_no_entry_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_no_entry_b.define"
   
   #end add-point
   
   IF p_cmd = 'u' AND g_chkey = 'N' THEN
      CALL cl_set_comp_entry("",FALSE)
      #根據azzi850使用者身分開關特定欄位
      IF NOT cl_null(g_no_entry) THEN
         CALL cl_set_comp_entry(g_no_entry,FALSE)
      END IF
      #add-point:set_no_entry_b段欄位控制 name="set_no_entry_b.field_control"
      #170830-00058#23-S add
      
      #170830-00058#23-E add 
      #end add-point 
   END IF
   
   #add-point:set_no_entry_b段control name="set_no_entry_b.set_no_entry_b"
   #170309-00053#14  2017/11/16  By 10044  add----s
   IF g_argv[01]='3801' THEN
      CALL cl_set_comp_entry("oocq022",FALSE)
   END IF
   #170309-00053#14  2017/11/16  By 10044  add----e
   
   #170830-00058#23-S
   IF g_argv[01]='1143' THEN      
      IF g_dgenv = 's' THEN  #標準
      ELSE
         CALL cl_set_comp_entry("oocq014",FALSE) 
         IF g_oocq_d[l_ac].oocq014 = 'N' THEN
            CALL cl_set_comp_entry("oocqstus,oocq002,oocql004,oocql005",FALSE)
         END IF    
      END IF
   END IF   
   #170830-00058#23-E
   #190328-00005#1-S add
   IF g_argv[01]='8010' THEN      
      CALL cl_set_comp_entry("oocql004,oocql005",FALSE)
   END IF    
   #190328-00005#1-E add    
   #end add-point       
                                                                                
END FUNCTION
 
{</section>}
 
{<section id="aooi301.default_search" type="s" >}
#+ 外部參數搜尋
PRIVATE FUNCTION aooi301_default_search() RETURNS ()   #200213-00032
   #add-point:default_search段define(客製用) name="default_search.define_customerization"
   
   #end add-point
   DEFINE li_idx  LIKE type_t.num10
   DEFINE li_cnt  LIKE type_t.num10
   DEFINE ls_wc   STRING
   #add-point:default_search段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="default_search.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="default_search.before"
   
   #end add-point  
   
   IF NOT cl_null(g_argv[01]) THEN
      LET ls_wc = ls_wc, " oocq001 = '", g_argv[01], "' AND "
   END IF
   
   IF NOT cl_null(g_argv[02]) THEN
      LET ls_wc = ls_wc, " oocq002 = '", g_argv[02], "' AND "
   END IF
 
   
   #add-point:default_search段after sql name="default_search.after_sql"
   
   #end add-point  
   
   #200330-00044 ---start---
   IF NOT cl_null(g_default_wc) THEN
      LET g_wc2 = g_default_wc
   ELSE
   #200330-00044 --- end ---
      IF NOT cl_null(ls_wc) THEN
         LET ls_wc = ls_wc.subString(1,ls_wc.getLength()-5)
         LET g_wc2 = ls_wc
      ELSE
         LET g_wc2 = " 1=1"
         #預設查詢條件
         LET g_wc2 = cl_qbe_get_default_qryplan()
         IF cl_null(g_wc2) THEN
            LET g_wc2 = " 1=1"
         END IF
      END IF
   END IF  #200330-00044
 
   #add-point:default_search段結束前 name="default_search.after"
   
   #end add-point  
   
   #181128-00048 ---start---
   #若有外部串查條件,則以該條件為主
   IF NOT cl_null(g_default_wc) THEN
      LET g_wc2 = g_default_wc
   END IF
   #181128-00048 --- end ---
 
END FUNCTION
 
{</section>}
 
{<section id="aooi301.delete_b" type="s" >}
#+ 刪除單身後其他table連動
PRIVATE FUNCTION aooi301_delete_b(ps_table,ps_keys_bak,ps_page) RETURNS ()   #200213-00032
   #add-point:delete_b段define(客製用) name="delete_b.define_customerization"
   
   #end add-point
   DEFINE ps_table    STRING
   DEFINE ps_page     STRING
   DEFINE ps_keys_bak DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group    STRING
   DEFINE li_idx      LIKE type_t.num10
   #add-point:delete_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="delete_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="delete_b.pre_function"
   
   #end add-point
   
   #判斷是否是同一群組的table
   LET ls_group = "oocq_t,"
   IF ls_group.getIndexOf(ps_table,1) > 0 THEN
      IF ps_table <> 'oocq_t' THEN
         #add-point:delete_b段刪除前 name="delete_b.b_delete"
         #160914-00021#1 add(S)
        IF NOT aooi301_acc_chk(ps_keys_bak[1],ps_keys_bak[2]) THEN 
           IF ps_keys_bak[1] <> '3212' THEN #241023-00029#1---add
              LET g_errparam.extend = ps_keys_bak[2] 
              LET g_errparam.popup  = TRUE 
              CALL s_transaction_end('N','0')         #171006-00010#28   add
              CALL cl_err()
              #CALL s_transaction_end('N','0')        #171006-00010#28   mask
              RETURN
           END IF  #241023-00029#1---add
        END IF
        #160914-00021#1 add(E)
        
         #end add-point     
         
         DELETE FROM oocq_t
          WHERE oocqent = g_enterprise AND
            oocq001 = ps_keys_bak[1] AND oocq002 = ps_keys_bak[2]
         
         #add-point:delete_b段刪除中 name="delete_b.m_delete"
         
         
         #end add-point  
            
         IF SQLCA.SQLCODE THEN
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = ":",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE
            LET g_errparam.popup = FALSE 
            CALL cl_err()
         END IF
      END IF
      
      LET li_idx = g_detail_idx
      IF ps_page <> "'1'" THEN 
         CALL g_oocq_d.deleteElement(li_idx) 
      END IF 
      IF ps_page <> "'2'" THEN 
         CALL g_oocq2_d.deleteElement(li_idx) 
      END IF 
 
      
      #add-point:delete_b段刪除後 name="delete_b.a_delete"
      
      #end add-point
      
      RETURN
   END IF
   
 
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.insert_b" type="s" >}
#+ 新增單身後其他table連動
PRIVATE FUNCTION aooi301_insert_b(ps_table,ps_keys,ps_page) RETURNS ()   #200213-00032
   #add-point:insert_b段define(客製用) name="insert_b.define_customerization"
   
   #end add-point
   DEFINE ps_table    STRING
   DEFINE ps_page     STRING
   DEFINE ps_keys     DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group    STRING
   DEFINE lp_js       STRING   #190412-00022
   #add-point:insert_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="insert_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="insert_b.pre_function"
   
   #end add-point
   
   #判斷是否是同一群組的table
   LET ls_group = "oocq_t,"
   #IF ls_group.getIndexOf(ps_table,1) > 0 THEN
      
      #add-point:insert_b段新增前 name="insert_b.b_insert"
      
      #end add-point    
 
      #190412-00022 ---start---
      #資料所有者與資料所有部門改為呼叫FUNCTION取得
      LET lp_js = util.JSON.stringify(g_oocq_d[l_ac])
      CALL cl_auth_belong_data(lp_js,"oocq_t") RETURNING g_oocq2_d[l_ac].oocqownid,g_oocq2_d[l_ac].oocqowndp
      #190412-00022 --- end ---
 
      INSERT INTO oocq_t
                  (oocqent,
                   oocq001,oocq002
                   ,oocqstus,oocq003,oocq004,oocq005,oocq006,oocq007,oocq008,oocq009,oocq010,oocq011,oocq012,oocq013,oocq014,oocq015,oocq016,oocq017,oocq018,oocq019,oocq020,oocq021,oocq022,oocq023,oocq024,oocq025,oocq026,oocq027,oocq028,oocq029,oocq030,oocq031,oocq032,oocq033,oocq034,oocq035,oocq036,oocq037,oocq038,oocq039,oocq040,oocq041,oocq042,oocq043,oocqmodid,oocqmoddt,oocqownid,oocqowndp,oocqcrtid,oocqcrtdp,oocqcrtdt) 
            VALUES(g_enterprise,
                   ps_keys[1],ps_keys[2]
                   ,g_oocq_d[l_ac].oocqstus,g_oocq_d[l_ac].oocq003,g_oocq_d[l_ac].oocq004,g_oocq_d[l_ac].oocq005,g_oocq_d[l_ac].oocq006,g_oocq_d[l_ac].oocq007,g_oocq_d[l_ac].oocq008,g_oocq_d[l_ac].oocq009,g_oocq_d[l_ac].oocq010,g_oocq_d[l_ac].oocq011,g_oocq_d[l_ac].oocq012,g_oocq_d[l_ac].oocq013,g_oocq_d[l_ac].oocq014, 
                       g_oocq_d[l_ac].oocq015,g_oocq_d[l_ac].oocq016,g_oocq_d[l_ac].oocq017,g_oocq_d[l_ac].oocq018,g_oocq_d[l_ac].oocq019,g_oocq_d[l_ac].oocq020,g_oocq_d[l_ac].oocq021,g_oocq_d[l_ac].oocq022,g_oocq_d[l_ac].oocq023,g_oocq_d[l_ac].oocq024,g_oocq_d[l_ac].oocq025,g_oocq_d[l_ac].oocq026,g_oocq_d[l_ac].oocq027, 
                       g_oocq_d[l_ac].oocq028,g_oocq_d[l_ac].oocq029,g_oocq_d[l_ac].oocq030,g_oocq_d[l_ac].oocq031,g_oocq_d[l_ac].oocq032,g_oocq_d[l_ac].oocq033,g_oocq_d[l_ac].oocq034,g_oocq_d[l_ac].oocq035,g_oocq_d[l_ac].oocq036,g_oocq_d[l_ac].oocq037,g_oocq_d[l_ac].oocq038,g_oocq_d[l_ac].oocq039,g_oocq_d[l_ac].oocq040, 
                       g_oocq_d[l_ac].oocq041,g_oocq_d[l_ac].oocq042,g_oocq_d[l_ac].oocq043,g_oocq2_d[l_ac].oocqmodid,g_oocq2_d[l_ac].oocqmoddt,g_oocq2_d[l_ac].oocqownid,g_oocq2_d[l_ac].oocqowndp,g_oocq2_d[l_ac].oocqcrtid,g_oocq2_d[l_ac].oocqcrtdp,g_oocq2_d[l_ac].oocqcrtdt)
      #add-point:insert_b段新增中 name="insert_b.m_insert"
      
      #end add-point    
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE
         LET g_errparam.popup = FALSE 
         CALL cl_err()
      END IF
      #add-point:insert_b段新增後 name="insert_b.a_insert"
      
      #end add-point    
   #END IF
   
 
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.update_b" type="s" >}
#+ 修改單身後其他table連動
PRIVATE FUNCTION aooi301_update_b(ps_table,ps_keys,ps_keys_bak,ps_page) RETURNS ()   #200213-00032
   #add-point:update_b段define(客製用) name="update_b.define_customerization"
   
   #end add-point
   DEFINE ps_page          STRING
   DEFINE ps_table         STRING
   DEFINE ps_keys          DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ps_keys_bak      DYNAMIC ARRAY OF VARCHAR(500)
   DEFINE ls_group         STRING
   DEFINE li_idx           LIKE type_t.num10
   DEFINE lb_chk           BOOLEAN
   DEFINE l_new_key        DYNAMIC ARRAY OF STRING
   DEFINE l_old_key        DYNAMIC ARRAY OF STRING
   DEFINE l_field_key      DYNAMIC ARRAY OF STRING
   #add-point:update_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="update_b.define"
   
   #end add-point     
   
   #add-point:Function前置處理  name="update_b.pre_function"
   
   #end add-point
   
   #比對新舊值, 判斷key是否有改變
   LET lb_chk = TRUE
   FOR li_idx = 1 TO ps_keys.getLength()
      IF ps_keys[li_idx] <> ps_keys_bak[li_idx] THEN
         LET lb_chk = FALSE
         EXIT FOR
      END IF
   END FOR
   
   #若key無變動, 不需要做處理
   IF lb_chk THEN
      RETURN
   END IF
    
   #若key有變動, 則連動其他table的資料   
   #判斷是否是同一群組的table
   LET ls_group = "oocq_t,"
   IF ls_group.getIndexOf(ps_table,1) > 0 AND ps_table <> "oocq_t" THEN
      #add-point:update_b段修改前 name="update_b.b_update"
      
      #end add-point     
      UPDATE oocq_t 
         SET (oocq001,oocq002
              ,oocqstus,oocq003,oocq004,oocq005,oocq006,oocq007,oocq008,oocq009,oocq010,oocq011,oocq012,oocq013,oocq014,oocq015,oocq016,oocq017,oocq018,oocq019,oocq020,oocq021,oocq022,oocq023,oocq024,oocq025,oocq026,oocq027,oocq028,oocq029,oocq030,oocq031,oocq032,oocq033,oocq034,oocq035,oocq036,oocq037,oocq038,oocq039,oocq040,oocq041,oocq042,oocq043,oocqmodid,oocqmoddt,oocqownid,oocqowndp,oocqcrtid,oocqcrtdp,oocqcrtdt) 
              = 
             (ps_keys[1],ps_keys[2]
              ,g_oocq_d[l_ac].oocqstus,g_oocq_d[l_ac].oocq003,g_oocq_d[l_ac].oocq004,g_oocq_d[l_ac].oocq005,g_oocq_d[l_ac].oocq006,g_oocq_d[l_ac].oocq007,g_oocq_d[l_ac].oocq008,g_oocq_d[l_ac].oocq009,g_oocq_d[l_ac].oocq010,g_oocq_d[l_ac].oocq011,g_oocq_d[l_ac].oocq012,g_oocq_d[l_ac].oocq013,g_oocq_d[l_ac].oocq014, 
                  g_oocq_d[l_ac].oocq015,g_oocq_d[l_ac].oocq016,g_oocq_d[l_ac].oocq017,g_oocq_d[l_ac].oocq018,g_oocq_d[l_ac].oocq019,g_oocq_d[l_ac].oocq020,g_oocq_d[l_ac].oocq021,g_oocq_d[l_ac].oocq022,g_oocq_d[l_ac].oocq023,g_oocq_d[l_ac].oocq024,g_oocq_d[l_ac].oocq025,g_oocq_d[l_ac].oocq026,g_oocq_d[l_ac].oocq027, 
                  g_oocq_d[l_ac].oocq028,g_oocq_d[l_ac].oocq029,g_oocq_d[l_ac].oocq030,g_oocq_d[l_ac].oocq031,g_oocq_d[l_ac].oocq032,g_oocq_d[l_ac].oocq033,g_oocq_d[l_ac].oocq034,g_oocq_d[l_ac].oocq035,g_oocq_d[l_ac].oocq036,g_oocq_d[l_ac].oocq037,g_oocq_d[l_ac].oocq038,g_oocq_d[l_ac].oocq039,g_oocq_d[l_ac].oocq040, 
                  g_oocq_d[l_ac].oocq041,g_oocq_d[l_ac].oocq042,g_oocq_d[l_ac].oocq043,g_oocq2_d[l_ac].oocqmodid,g_oocq2_d[l_ac].oocqmoddt,g_oocq2_d[l_ac].oocqownid,g_oocq2_d[l_ac].oocqowndp,g_oocq2_d[l_ac].oocqcrtid,g_oocq2_d[l_ac].oocqcrtdp,g_oocq2_d[l_ac].oocqcrtdt) 
         WHERE oocqent = g_enterprise AND oocq001 = ps_keys_bak[1] AND oocq002 = ps_keys_bak[2]
      #add-point:update_b段修改中 name="update_b.m_update"
      
      #end add-point 
      CASE
         WHEN SQLCA.sqlerrd[3] = 0  #更新不到的處理
         #  CALL s_transaction_end('N','0')   #(ver:39)
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "oocq_t" 
            LET g_errparam.code = "std-00009" 
            LET g_errparam.popup = TRUE 
            CALL s_transaction_end('N','0')   #(ver:39)
            CALL cl_err()
         WHEN SQLCA.SQLCODE #其他錯誤
            INITIALIZE g_errparam TO NULL 
            LET g_errparam.extend = "oocq_t:",SQLERRMESSAGE 
            LET g_errparam.code = SQLCA.SQLCODE
            LET g_errparam.popup = TRUE 
            CALL s_transaction_end('N','0')
            CALL cl_err()
         OTHERWISE
            
      END CASE
      #add-point:update_b段修改後 name="update_b.a_update"
      
      #end add-point 
      RETURN
   END IF
   
 
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.lock_b" type="s" >}
#+ 連動lock其他單身table資料
PRIVATE FUNCTION aooi301_lock_b(ps_table) RETURNS (INT)   #200213-00032
   #add-point:lock_b段define(客製用) name="lock_b.define_customerization"
   
   #end add-point
   DEFINE ps_table STRING
   DEFINE ls_group STRING
   #add-point:lock_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="lock_b.define"
   
   #end add-point   
   
   #add-point:Function前置處理  name="lock_b.pre_function"
   
   #end add-point
   
   #先刷新資料
   #CALL aooi301_b_fill(g_wc2)
   
   #鎖定整組table
   #LET ls_group = ""
   #僅鎖定自身table
   LET ls_group = "oocq_t"
   
   IF ls_group.getIndexOf(ps_table,1) THEN
   
      OPEN aooi301_bcl USING g_enterprise,
                                       g_oocq_d[g_detail_idx].oocq001,g_oocq_d[g_detail_idx].oocq002
      IF SQLCA.SQLCODE THEN
         INITIALIZE g_errparam TO NULL 
         LET g_errparam.extend = "aooi301_bcl:",SQLERRMESSAGE 
         LET g_errparam.code = SQLCA.SQLCODE
         LET g_errparam.popup = TRUE 
         CALL cl_err()
         RETURN FALSE
      END IF
   
   END IF
                                    
 
   
   RETURN TRUE
 
END FUNCTION
 
{</section>}
 
{<section id="aooi301.unlock_b" type="s" >}
#+ 連動unlock其他單身table資料
PRIVATE FUNCTION aooi301_unlock_b(ps_table) RETURNS ()   #200213-00032
   #add-point:unlock_b段define(客製用) name="unlock_b.define_customerization"
   
   #end add-point
   DEFINE ps_table STRING
   DEFINE ls_group STRING
   #add-point:unlock_b段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="unlock_b.define"
   
   #end add-point  
   
   #add-point:Function前置處理  name="unlock_b.pre_function"
   
   #end add-point
   
   LET ls_group = ""
   
   #IF ls_group.getIndexOf(ps_table,1) THEN
      CLOSE aooi301_bcl
   #END IF
   
 
   
   #add-point:unlock_b段結束前 name="unlock_b.after"
   
   #end add-point 
 
END FUNCTION
 
{</section>}
 
{<section id="aooi301.modify_detail_chk" type="s" >}
#+ 單身輸入判定(因應modify_detail)
PRIVATE FUNCTION aooi301_modify_detail_chk(ps_record) RETURNS (STRING)   #200213-00032
   #add-point:modify_detail_chk段define(客製用) name="modify_detail_chk.define_customerization"
   
   #end add-point
   DEFINE ps_record STRING
   DEFINE ls_return STRING
   #add-point:modify_detail_chk段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="modify_detail_chk.define"
   
   #end add-point
   
   #add-point:modify_detail_chk段開始前 name="modify_detail_chk.before"
   
   #end add-point
   
   #根據sr名稱確定該page第一個欄位的名稱
   CASE ps_record
      WHEN "s_detail1" 
         LET ls_return = "oocqstus"
      WHEN "s_detail2"
         LET ls_return = "oocq001_2"
 
      #add-point:modify_detail_chk段自訂page控制 name="modify_detail_chk.page_control"
      
      #end add-point
   END CASE
    
   #add-point:modify_detail_chk段結束前 name="modify_detail_chk.after"
   
   #end add-point
   
   RETURN ls_return
   
END FUNCTION
 
{</section>}
 
{<section id="aooi301.show_ownid_msg" type="s" >}
#+ 判斷是否顯示只能修改自己權限資料的訊息
#(ver:35) ---add start---
PRIVATE FUNCTION aooi301_show_ownid_msg() RETURNS ()   #200213-00032
   #add-point:show_ownid_msg段define(客製用) name="show_ownid_msg.define_customerization"
   
   #end add-point
   #add-point:show_ownid_msg段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="show_ownid_msg.define"
   
   #end add-point
  
 
   IF g_action_choice = 'modify' OR g_action_choice = 'modify_detail' THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.extend = ''
      LET g_errparam.code   = 'lib-00419'
      LET g_errparam.popup  = FALSE
      CALL cl_err()
   END IF
 
END FUNCTION
#(ver:35) --- add end ---
 
{</section>}
 
{<section id="aooi301.idx_chk" type="s" >}
#(ver:42) ---add start---
#+ 顯示正確的單身資料筆數
PRIVATE FUNCTION aooi301_idx_chk() RETURNS ()   #200213-00032
   #add-point:idx_chk段define(客製用) name="idx_chk.define_customerization"
   
   #end add-point
   #add-point:idx_chk段define (請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="idx_chk"
   
   #end add-point
 
   #add-point:Function前置處理  name="idx_chk.pre_function"
   
   #end add-point
 
   LET g_curr_diag = ui.DIALOG.getCurrent() #(ver:42)
 
   IF g_current_page = 1 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail1")
      IF g_detail_idx > g_oocq_d.getLength() THEN
         LET g_detail_idx = g_oocq_d.getLength()
      END IF
      IF g_detail_idx = 0 AND g_oocq_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      DISPLAY g_detail_idx TO FORMONLY.idx
      DISPLAY g_oocq_d.getLength() TO FORMONLY.cnt
   END IF
 
   IF g_current_page = 2 THEN
      LET g_detail_idx = g_curr_diag.getCurrentRow("s_detail2")
      IF g_detail_idx > g_oocq2_d.getLength() THEN
         LET g_detail_idx = g_oocq2_d.getLength()
      END IF
      IF g_detail_idx = 0 AND g_oocq2_d.getLength() <> 0 THEN
         LET g_detail_idx = 1
      END IF
      DISPLAY g_detail_idx TO FORMONLY.idx
      DISPLAY g_oocq2_d.getLength() TO FORMONLY.cnt
   END IF
 
 
   #add-point:idx_chk段other name="idx_chk.other"
   
   #end add-point
 
END FUNCTION
#(ver:42) --- add end ---
 
{</section>}
 
{<section id="aooi301.mask_functions" type="s" >}
&include "erp/aoo/aooi301_mask.4gl"
 
{</section>}
 
{<section id="aooi301.set_pk_array" type="s" >}
   #應用 a51 樣板自動產生(Version:11)
#+ 給予pk_array內容
PRIVATE FUNCTION aooi301_set_pk_array() RETURNS ()   #200213-00032
   #add-point:set_pk_array段define name="set_pk_array.define_customerization"
   
   #end add-point
   #add-point:set_pk_array段define(請盡量不要在客製環境修改此段落內容, 否則將後續patch的調整需人工處理) name="set_pk_array.define"
   
   #end add-point
   
   #add-point:Function前置處理 name="set_pk_array.before"
   
   #end add-point  
 
 
   #181105-00036 ---modify start---  
   #210120-00006 ---modify start---
   CALL g_pk_array.clear()
 
   #應檢查單頭是否有資料
   #若是單檔多欄型態，則應檢查陣列長度
   #若l_ac<=0代表沒有資料
   IF l_ac <= 0 THEN
      RETURN
   END IF
   #210120-00006 --- modify end ---
   #181105-00036 --- modify end ---
   
   LET g_pk_array[1].values = g_oocq_d[l_ac].oocq001
   LET g_pk_array[1].column = 'oocq001'
   LET g_pk_array[2].values = g_oocq_d[l_ac].oocq002
   LET g_pk_array[2].column = 'oocq002'
   
   #add-point:set_pk_array段之後 name="set_pk_array.after"
   
   #end add-point  
   
END FUNCTION
 
 
 
 
{</section>}
 
{<section id="aooi301.state_change" type="s" >}
   
 
{</section>}
 
{<section id="aooi301.other_dialog" readonly="Y" type="s" >}
 
 
{</section>}
 
{<section id="aooi301.other_function" readonly="Y" type="s" >}
# 參考欄位一~參考欄位二十開窗設定
PRIVATE FUNCTION aooi301_open_qry(p_gzad002,p_gzad001,p_oocq_def)
DEFINE p_gzad002 LIKE gzad_t.gzad002
   DEFINE p_gzad001 LIKE gzad_t.gzad001
   DEFINE p_oocq_def LIKE oocq_t.oocq004
   DEFINE r_return  STRING
   DEFINE l_gzad005 LIKE gzad_t.gzad005 
   DEFINE l_gzad006 LIKE gzad_t.gzad006
   DEFINE l_gzad007 LIKE gzad_t.gzad007
   
   LET r_return = p_oocq_def 
   IF cl_null(p_gzad001) THEN LET p_gzad001 = g_arg_oocq001 END IF
   SELECT gzad005,gzad006,gzad007 INTO l_gzad005,l_gzad006,l_gzad007 FROM gzad_t 
    WHERE gzad001 = p_gzad001 AND gzad002 = p_gzad002
   IF cl_null(l_gzad005) OR cl_null(l_gzad007) THEN
      
   ELSE 
      INITIALIZE g_qryparam.* TO NULL   #230308-00012#34 add
      IF l_gzad005 = 1 THEN
         #240402-00003#1 add---start---
         IF g_chkaction = 'Y' THEN
            LET g_qryparam.state = 'i'
         ELSE
            LET g_qryparam.state = 'c'
         END IF
         #240402-00003#1 add---end---
         LET g_qryparam.reqry = FALSE
         LET g_qryparam.default1 = p_oocq_def #給予default值
         LET g_qryparam.arg1 = l_gzad006#給予arg 
        
         CALL q_gzcb001()                                 #呼叫開窗
         LET r_return = g_qryparam.return1  #將開窗取得的值回傳到變數
      END IF 
      IF l_gzad005 = 2 THEN  
         #230829-00004#1 add---str---   
         IF g_chkaction = 'Y' THEN
            LET g_qryparam.state = 'i'
         ELSE
            LET g_qryparam.state = 'c'
         END IF
         #230829-00004#1 add---end---
         LET g_qryparam.reqry = FALSE
         LET g_qryparam.default1 = p_oocq_def #給予default值
        #給予arg
         #CALL q_total(l_gzad007)           #呼叫開窗
         CALL q_azzi650(l_gzad007)
         LET r_return = g_qryparam.return1  #將開窗取得的值回傳到變數
      END IF 
      IF l_gzad005 = 4 THEN
         #240402-00003#1 add---start---
         IF g_chkaction = 'Y' THEN
            LET g_qryparam.state = 'i'
         ELSE
            LET g_qryparam.state = 'c'
         END IF
         #240402-00003#1 add---end---
         LET g_qryparam.reqry = FALSE
         LET g_qryparam.default1 = p_oocq_def #給予default值
        #給予arg 
         LET g_qryparam.arg1 = l_gzad006
         CALL q_oocq002()         #呼叫開窗
         LET r_return = g_qryparam.return1  #將開窗取得的值回傳到變數
         RETURN r_return
      END IF
   END IF 
   RETURN r_return
END FUNCTION
# 單頭欄位的顯示
PRIVATE FUNCTION aooi301_set_l_oocq001(p_arg1)
DEFINE p_arg1 LIKE oocq_t.oocq001
   DEFINE l_oocq001_desc LIKE gzaal_t.gzaal003
   DISPLAY p_arg1 TO l_oocq001
   
   INITIALIZE g_ref_fields TO NULL
   LET g_ref_fields[1] = p_arg1
   CALL ap_ref_array2(g_ref_fields,"SELECT gzaal003 FROM gzaal_t WHERE gzaal001=? AND gzaal002='"||g_lang||"'","") RETURNING g_rtn_fields
   LET l_oocq001_desc = g_rtn_fields[1]
   DISPLAY l_oocq001_desc TO l_oocq001_desc
END FUNCTION
# #參考欄位一~參考欄位二十的title，是否顯示設定
# #根據azzi650裏面的設置來設定
PRIVATE FUNCTION aooi301_set_title_visible(p_arg1)
DEFINE p_arg1 LIKE gzac_t.gzac001
   DEFINE l_sql     STRING
   #DEFINE l_gzac    RECORD LIKE gzac_t.*  #161124-00048#7  2016/12/13 By 08734 mark
   #161124-00048#7  2016/12/13 By 08734 add(S)
   DEFINE l_gzac RECORD  #應用分類參考欄位畫面設定檔
       gzac001 LIKE gzac_t.gzac001, #应用分类
       gzac002 LIKE gzac_t.gzac002, #语言别
       gzac003 LIKE gzac_t.gzac003, #参考字段一
       gzac004 LIKE gzac_t.gzac004, #参考字段二
       gzac005 LIKE gzac_t.gzac005, #参考字段三
       gzac006 LIKE gzac_t.gzac006, #参考字段四
       gzac007 LIKE gzac_t.gzac007, #参考字段五
       gzac008 LIKE gzac_t.gzac008, #参考字段六
       gzac009 LIKE gzac_t.gzac009, #参考字段七
       gzac010 LIKE gzac_t.gzac010, #参考字段八
       gzac011 LIKE gzac_t.gzac011, #参考字段九
       gzac012 LIKE gzac_t.gzac012, #参考字段十
       gzac013 LIKE gzac_t.gzac013, #参考字段十一
       gzac014 LIKE gzac_t.gzac014, #参考字段十二
       gzac015 LIKE gzac_t.gzac015, #参考字段十三
       gzac016 LIKE gzac_t.gzac016, #参考字段十四
       gzac017 LIKE gzac_t.gzac017, #参考字段十五
       gzac018 LIKE gzac_t.gzac018, #参考字段十六
       gzac019 LIKE gzac_t.gzac019, #参考字段十七
       gzac020 LIKE gzac_t.gzac020, #参考字段十八
       gzac021 LIKE gzac_t.gzac021, #参考字段十九
       gzac022 LIKE gzac_t.gzac022, #参考字段二十
       gzac023 LIKE gzac_t.gzac023, #应用分类码
       gzac024 LIKE gzac_t.gzac024 #上层应用分类码
END RECORD
#161124-00048#7  2016/12/13 By 08734 add(E)
   DEFINE l_str_field LIKE type_t.chr7
   DEFINE l_str_field_bef LIKE type_t.chr3
   DEFINE l_gzad   RECORD
                   gzad001 LIKE gzad_t.gzad001,
                   gzad002 LIKE gzad_t.gzad002,
                   gzad003 LIKE gzad_t.gzad003,
                   gzad004 LIKE gzad_t.gzad004,
                   gzad006 LIKE gzad_t.gzad006,
                   gzad005 LIKE gzad_t.gzad005
                   
                   END RECORD
  #抓取傳入的p_arg1對應當前語言別的gzac的資料（資料唯一）
   #SELECT * INTO l_gzac.* FROM gzac_t  #161124-00048#7  2016/12/13 By 08734 mark
   SELECT gzac001,gzac002,gzac003,gzac004,gzac005,gzac006,gzac007,gzac008,gzac009,gzac010,gzac011,gzac012,gzac013,gzac014,gzac015,gzac016,gzac017,gzac018,gzac019,gzac020,gzac021,gzac022,gzac023,gzac024 
      INTO l_gzac.* FROM gzac_t  #161124-00048#7  2016/12/13 By 08734 add
   #WHERE gzac001 = p_arg1 AND gzac002 = g_dlang  #171113-00001#6 mark
    WHERE gzac001 = p_arg1 AND gzac002 = g_lang   #171113-00001#6 add
  #對標題賦值
   CALL cl_set_comp_att_text('oocq004',l_gzac.gzac003)
   CALL cl_set_comp_att_text('oocq005',l_gzac.gzac004)
   CALL cl_set_comp_att_text('oocq006',l_gzac.gzac005)
   CALL cl_set_comp_att_text('oocq007',l_gzac.gzac006)
   CALL cl_set_comp_att_text('oocq008',l_gzac.gzac007)
   CALL cl_set_comp_att_text('oocq009',l_gzac.gzac008)
   CALL cl_set_comp_att_text('oocq010',l_gzac.gzac009)
   CALL cl_set_comp_att_text('oocq011',l_gzac.gzac010)
   CALL cl_set_comp_att_text('oocq012',l_gzac.gzac011)
   CALL cl_set_comp_att_text('oocq013',l_gzac.gzac012)
   CALL cl_set_comp_att_text('oocq014',l_gzac.gzac013)
   CALL cl_set_comp_att_text('oocq015',l_gzac.gzac014)
   CALL cl_set_comp_att_text('oocq016',l_gzac.gzac015)
   CALL cl_set_comp_att_text('oocq017',l_gzac.gzac016)
   CALL cl_set_comp_att_text('oocq018',l_gzac.gzac017)
   CALL cl_set_comp_att_text('oocq019',l_gzac.gzac018)
   CALL cl_set_comp_att_text('oocq020',l_gzac.gzac019)
   CALL cl_set_comp_att_text('oocq021',l_gzac.gzac020)
   CALL cl_set_comp_att_text('oocq022',l_gzac.gzac021)
   CALL cl_set_comp_att_text('oocq023',l_gzac.gzac022)
   CALL cl_set_comp_att_text('oocq002',l_gzac.gzac023)
   CALL cl_set_comp_att_text('oocq002_2',l_gzac.gzac023)
   #查看顯示否和是否為必要欄位
   LET l_sql = " SELECT gzad001,gzad002,gzad003,gzad004,gzad006,gzad005 ",
               "   FROM gzad_t ",
               "  WHERE gzad001 = '",p_arg1,"'"
   PREPARE aooi301_title_pre FROM l_sql
   DECLARE aooi301_title_cur CURSOR FOR aooi301_title_pre
  #抓取gzad_t的資料，然後根據資料來設定欄位是否可見 
   FOREACH aooi301_title_cur INTO l_gzad.*
     #對應到oocq中的欄位編號= 參考欄位編號+3
     #格式化顯示oocq000
      LET l_gzad.gzad002 = l_gzad.gzad002+3
      LET l_str_field_bef = l_gzad.gzad002 USING '&&&'
      LET l_str_field = 'oocq' CLIPPED,l_str_field_bef CLIPPED
     #根據gzad003來判斷欄位是否顯示
      IF l_gzad.gzad003 = 'Y' THEN
        #顯示
         CALL cl_set_comp_visible(l_str_field,TRUE)
         CALL cl_set_comp_visible(l_str_field||"_desc",TRUE)
        #根據gzad004來判斷欄位是否required
         IF l_gzad.gzad004 = 'Y' THEN
            CALL cl_set_comp_required(l_str_field,FALSE)
         ELSE
            CALL cl_set_comp_required(l_str_field,TRUE)
         END IF
         IF l_gzad.gzad002 >= 19 AND l_gzad.gzad002 <= 21 THEN
            CALL cl_set_combo_scc(l_str_field,l_gzad.gzad006)
         END IF 
         IF l_gzad.gzad005= '3' THEN
            CALL cl_set_comp_visible(l_str_field||"_desc",FALSE)
         END IF 
      ELSE
        #不顯示
         CALL cl_set_comp_visible(l_str_field,FALSE)
         CALL cl_set_comp_visible(l_str_field||"_desc",FALSE)
      END IF
   END FOREACH
END FUNCTION
# 新增时候对参考栏位一~参考栏位二十给默认值
PRIVATE FUNCTION aooi301_def_oocq_t(p_gzad001)
DEFINE p_gzad001 LIKE gzad_t.gzad001 
   DEFINE l_gzad002 LIKE gzad_t.gzad002
   DEFINE l_sql     STRING 
   DEFINE i         LIKE type_t.num5      #211224-00024#1 add
   #定義sql
   LET l_sql = " SELECT gzad014 FROM gzad_t ",
               #" WHERE gzad001 = '",p_gzad001,"' AND gzad002 = ? "    #PGS(D)-13656 mark
               #"  WHERE gzad001 = ",p_gzad001," AND gzad002 = ",l_gzad002  #PGS(D)-13656 add   #211224-00024#1 mark
               "  WHERE gzad001 = ",p_gzad001," AND gzad002 = ? "      #211224-00024#1 add
   PREPARE aooi300_gzad014_pre FROM l_sql
   #依次將1-20傳入獲取值
   #211224-00024#1 add---start---
   LET l_gzad002 = 0
   FOR i = 1 TO 20
      LET l_gzad002 = i
      CASE i
         WHEN 1
         WHEN 2
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq005
         WHEN 3
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq006
         WHEN 4
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq007
         WHEN 5
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq008
         WHEN 6
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq009
         WHEN 7
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq010
         WHEN 8
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq011
         WHEN 9
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq012
         WHEN 10
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq013
         WHEN 11
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq014
         WHEN 12
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq015
         WHEN 13
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq016
         WHEN 14
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq017
         WHEN 15
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq018
         WHEN 16
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq019
         WHEN 17
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq020
         WHEN 18
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq021
         WHEN 19
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq022
         WHEN 20
            EXECUTE aooi300_gzad014_pre USING l_gzad002 INTO g_oocq_d[l_ac].oocq023
      END CASE
   END FOR
   #211224-00024#1 add---end---
   #211224-00024#1 mark---start---
   ##EXECUTE aooi300_gzad014_pre USING '1' INTO g_oocq_d[l_ac].oocq004      #171009-00013#1 mark by 09772 2017/10/09
   #EXECUTE aooi300_gzad014_pre USING '2' INTO g_oocq_d[l_ac].oocq005
   #EXECUTE aooi300_gzad014_pre USING '3' INTO g_oocq_d[l_ac].oocq006
   #EXECUTE aooi300_gzad014_pre USING '4' INTO g_oocq_d[l_ac].oocq007
   #EXECUTE aooi300_gzad014_pre USING '5' INTO g_oocq_d[l_ac].oocq008
   #EXECUTE aooi300_gzad014_pre USING '6' INTO g_oocq_d[l_ac].oocq009
   #EXECUTE aooi300_gzad014_pre USING '7' INTO g_oocq_d[l_ac].oocq010
   #EXECUTE aooi300_gzad014_pre USING '8' INTO g_oocq_d[l_ac].oocq011
   #EXECUTE aooi300_gzad014_pre USING '9' INTO g_oocq_d[l_ac].oocq012
   #EXECUTE aooi300_gzad014_pre USING '10' INTO g_oocq_d[l_ac].oocq013
   #EXECUTE aooi300_gzad014_pre USING '11' INTO g_oocq_d[l_ac].oocq014
   #EXECUTE aooi300_gzad014_pre USING '12' INTO g_oocq_d[l_ac].oocq015
   #EXECUTE aooi300_gzad014_pre USING '13' INTO g_oocq_d[l_ac].oocq016
   #EXECUTE aooi300_gzad014_pre USING '14' INTO g_oocq_d[l_ac].oocq017
   #EXECUTE aooi300_gzad014_pre USING '15' INTO g_oocq_d[l_ac].oocq018
   #EXECUTE aooi300_gzad014_pre USING '16' INTO g_oocq_d[l_ac].oocq019
   #EXECUTE aooi300_gzad014_pre USING '17' INTO g_oocq_d[l_ac].oocq020
   #EXECUTE aooi300_gzad014_pre USING '18' INTO g_oocq_d[l_ac].oocq021
   #EXECUTE aooi300_gzad014_pre USING '19' INTO g_oocq_d[l_ac].oocq022
   #EXECUTE aooi300_gzad014_pre USING '20' INTO g_oocq_d[l_ac].oocq023 
   #211224-00024#1 mark---end---
   #將說明欄位值帶出
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq004,p_gzad001,'1') RETURNING g_oocq_d[l_ac].oocq004_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq005,p_gzad001,'2') RETURNING g_oocq_d[l_ac].oocq005_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq006,p_gzad001,'3') RETURNING g_oocq_d[l_ac].oocq006_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq007,p_gzad001,'4') RETURNING g_oocq_d[l_ac].oocq007_desc
   CALL aooi301_cklw_ref(g_oocq_d[l_ac].oocq008,p_gzad001,'5') RETURNING g_oocq_d[l_ac].oocq008_desc


   DISPLAY g_oocq_d[l_ac].oocq004_desc TO oocq004_desc
   DISPLAY g_oocq_d[l_ac].oocq005_desc TO oocq005_desc
   DISPLAY g_oocq_d[l_ac].oocq006_desc TO oocq006_desc
   DISPLAY g_oocq_d[l_ac].oocq007_desc TO oocq007_desc
   DISPLAY g_oocq_d[l_ac].oocq008_desc TO oocq008_desc


END FUNCTION
#+
PRIVATE FUNCTION aooi301_make_sql(p_gzad015,p_gzad016,p_gzad017,p_field_str)
   DEFINE p_gzad015 LIKE gzad_t.gzad015
   DEFINE p_gzad016 LIKE gzad_t.gzad016
   DEFINE p_gzad017 LIKE gzad_t.gzad017
   DEFINE p_field_str LIKE oocq_t.oocq004
   DEFINE l_dzeb002 LIKE dzeb_t.dzeb002
   DEFINE l_dzeb006 LIKE dzeb_t.dzeb006
   DEFINE l_sql     STRING
   DEFINE r_sql     STRING
    
   LET r_sql = " SELECT ",p_gzad016," FROM ",p_gzad015,
               "  WHERE ",p_gzad017," = ? "
   LET l_sql = "SELECT dzeb002,dzeb006 FROM dzeb_t ",
               " WHERE dzeb001 = '",p_gzad015,"'",
               "   AND dzeb004 = 'Y' AND dzeb003 !='",p_gzad017,"'"
   PREPARE aooi301_make_sql_pre FROM l_sql
   DECLARE aooi301_make_sql_cs CURSOR FOR aooi301_make_sql_pre
   FOREACH aooi301_make_sql_cs INTO l_dzeb002,l_dzeb006
      IF l_dzeb006 = 'N802' THEN
         LET r_sql = r_sql CLIPPED," AND ",l_dzeb002 ," ='",g_enterprise,"' "
         
      END IF 
      IF l_dzeb006 = 'C800' THEN
         LET r_sql = r_sql CLIPPED," AND ",l_dzeb002 ," ='",g_dlang,"' "
         
      END IF
   END FOREACH   
   RETURN r_sql 
   
   
END FUNCTION
# oocq002 應用分類碼檢查重複性
#
PRIVATE FUNCTION aooi301_oocq002_chk(p_cmd,p_oocq001,p_oocq002,p_oocq002_t)
DEFINE p_cmd LIKE type_t.chr1
   DEFINE p_oocq001 LIKE oocq_t.oocq001
   DEFINE p_oocq002 LIKE oocq_t.oocq002
   DEFINE p_oocq002_t LIKE oocq_t.oocq002
   DEFINE r_success LIKE type_t.num5
   LET r_success = TRUE
   IF NOT cl_null(p_oocq001) AND NOT cl_null(p_oocq002) THEN 
      IF p_cmd = 'a' OR ( p_cmd = 'u' AND ( p_cmd = 'u' AND p_oocq002 != p_oocq002_t )) THEN 
         IF NOT ap_chk_notDup(p_oocq002,"SELECT COUNT(*) FROM oocq_t WHERE "||"oocqent = '" 
      #||g_enterprise|| "' AND "||"oocq001 = '"||g_arg_oocq001||"' AND "|| "oocq002 = '"||p_oocq002     ||"'",'std-00004',0) THEN  #PGS(D)-13656 mark
	    ||g_enterprise|| "' AND "||"oocq001 = '"||p_oocq001||"' AND "|| "oocq002 = '"||p_oocq002 ||"'",'std-00004',0) THEN  #PGS(D)-13656 add
            LET r_success =  FALSE
         END IF
      END IF
   END IF
   RETURN r_success
END FUNCTION
# 參考欄位的ref
# 傳入應用分類和參考欄位的編號
# 如果參考欄位編號控制為根據SCC，那就返回對應的reference
PRIVATE FUNCTION aooi301_cklw_ref(p_oocq_cklw,p_gzad001,p_gzad002)
DEFINE p_oocq_cklw LIKE oocq_t.oocq004
   DEFINE p_gzad001   LIKE gzad_t.gzad001
   DEFINE p_gzad002   LIKE gzad_t.gzad002
   DEFINE r_gzcal003  LIKE gzcal_t.gzcal003
   DEFINE l_gzad005   LIKE gzad_t.gzad005 
   DEFINE l_gzad006   LIKE gzad_t.gzad006
   DEFINE l_sql       STRING
   DEFINE l_gzad015   LIKE gzad_t.gzad015
   DEFINE l_gzad016   LIKE gzad_t.gzad016
   DEFINE l_gzad017   LIKE gzad_t.gzad017
   LET l_gzad005 = ''
   LET l_gzad006 = ''
   LET r_gzcal003 = ' '
   SELECT gzad005,gzad006 INTO l_gzad005,l_gzad006 FROM gzad_t 
    WHERE gzad001 = p_gzad001 AND gzad002 = p_gzad002
   IF l_gzad005 = '1' THEN 
      INITIALIZE g_ref_fields TO NULL
      LET g_ref_fields[1] = l_gzad006
      LET g_ref_fields[2] = p_oocq_cklw 
      CALL ap_ref_array2(g_ref_fields,"SELECT gzcbl004 FROM gzcbl_t WHERE gzcbl001=? AND gzcbl002 = ? AND gzcbl003='"||g_lang||"'","") RETURNING g_rtn_fields
      LET r_gzcal003 = g_rtn_fields[1]
   END IF 
   IF l_gzad005 = '4' THEN
      INITIALIZE g_ref_fields TO NULL
      LET g_ref_fields[1] = l_gzad006
      LET g_ref_fields[2] = p_oocq_cklw
      CALL ap_ref_array2(g_ref_fields,"SELECT oocql004 FROM oocql_t WHERE oocqlent = '"
          ||g_enterprise||"' AND oocql001=? AND oocql002 = ? AND oocql003='"||g_lang||"'","") RETURNING g_rtn_fields
      LET r_gzcal003 = g_rtn_fields[1]
      RETURN r_gzcal003
   END IF
   IF l_gzad005 = '2' THEN
      #180711-00039#1   add-S
      IF p_gzad001 = '221' THEN
         INITIALIZE g_ref_fields TO NULL
         LET g_ref_fields[1] = p_oocq_cklw
         CALL ap_ref_array2(g_ref_fields,"SELECT ecaal003 FROM ecaal_t WHERE ecaalent = '"||g_enterprise||"' AND ecaalsite = '"||g_site||"' AND ecaal001=? AND ecaal002='"||g_lang||"'","") RETURNING g_rtn_fields
         LET r_gzcal003 = g_rtn_fields[1]
      ELSE
      #180711-00039#1   add-E
         INITIALIZE g_ref_fields TO NULL
         LET g_ref_fields[1] = p_oocq_cklw
         LET l_gzad015 = ''
         LET l_gzad016 = ''
         LET l_gzad017 = ''
         SELECT gzad015,gzad016,gzad017 INTO l_gzad015,l_gzad016,l_gzad017 FROM gzad_t
          WHERE gzad001 = p_gzad001 AND gzad002 = p_gzad002
         CALL aooi301_make_sql(l_gzad015,l_gzad016,l_gzad017,p_oocq_cklw) RETURNING l_sql
         CALL ap_ref_array2(g_ref_fields,l_sql,"") RETURNING g_rtn_fields
         LET r_gzcal003 = g_rtn_fields[1]
      END IF                             #180711-00039#1 add
      RETURN r_gzcal003
   END IF
   RETURN r_gzcal003
END FUNCTION
# #1.本作業執行一定要有傳入參數：應用分類，
# #  如果第一個傳入參數值為空值時，則顯示錯誤訊息並結束程式。
# #  沒有傳入應用分類，報錯提示：未傳入應用分類，本作業不能運行
# #2.接收到第一個傳入參數後，需檢查該值是否存在[T:應用分類檔]且為有效資料，
# #　若是則抓取該應用分類的所有應用分類碼資料出來顯示；
# #  若否則須顯示錯誤訊息並結束程式。
# #  不存在，報錯提示：傳入的應用分類碼不存在于　應用分類檔(ACC)　中！
# #  無效，報錯提示：傳入的應用分類碼無效
PRIVATE FUNCTION aooi301_arg1_chk(p_arg1)
DEFINE p_arg1 LIKE oocq_t.oocq001
   DEFINE l_count LIKE type_t.num5   #判斷是否存在于gzaa_t中
   DEFINE l_gzaastus LIKE gzaa_t.gzaastus  #判斷存在于gzaa_t中的資料是否有效
   #判斷是否有傳入應用分類
   IF cl_null(p_arg1) THEN
      #沒有傳入應用分類，報錯提示：未傳入應用分類，本作業不能運行
      #關閉畫面及作業
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'aoo-00084'
      LET g_errparam.extend = p_arg1
      LET g_errparam.popup = TRUE
      CALL cl_err()

      CLOSE WINDOW w_aooi301
      CALL cl_ap_exitprogram("0")
   ELSE
      #傳入了應用分類
      #對l_count給初值0，l_gzaastus給初值‘’
      LET l_count = 0
      LET l_gzaastus = ''
      #判斷是否存在
      SELECT COUNT(*) INTO l_count FROM gzaa_t WHERE gzaa001 = p_arg1
      #判斷是否有效
      SELECT gzaastus INTO l_gzaastus FROM gzaa_t WHERE gzaa001 = p_arg1
      #分類報錯
      IF l_gzaastus = 'Y' THEN
         #不報錯，作業可以正常運行
      ELSE
         #無效的情況根據是否存在分類報錯
         IF l_count = 0 THEN
            #不存在，報錯提示：傳入的應用分類碼不存在于　應用分類檔(ACC)　中！
            INITIALIZE g_errparam TO NULL
            LET g_errparam.code = 'aoo-00086'
            LET g_errparam.extend = p_arg1
            LET g_errparam.popup = TRUE
            CALL cl_err()

         ELSE
            #無效，報錯提示：傳入的應用分類碼無效
            INITIALIZE g_errparam TO NULL
            LET g_errparam.code = 'aoo-00087'
            LET g_errparam.extend = p_arg1
            LET g_errparam.popup = TRUE
            CALL cl_err()

         END IF
         #關閉窗體，關閉作業
         CLOSE WINDOW w_aooi301
         CALL cl_ap_exitprogram("0")
      END IF
   END IF
END FUNCTION
# 參考欄位一到二十的chk
PRIVATE FUNCTION aooi301_cklw_chk(p_gzaa001,p_gzad002,p_field)
DEFINE p_gzaa001 LIKE gzaa_t.gzaa001
   DEFINE p_gzad002 LIKE gzad_t.gzad002
   DEFINE p_field LIKE type_t.chr50
   DEFINE l_min_type    LIKE type_t.chr1
   DEFINE l_max_type    LIKE type_t.chr1
   DEFINE l_gzad005 LIKE gzad_t.gzad005
   DEFINE l_gzad006 LIKE gzad_t.gzad006
   DEFINE l_gzad008 LIKE gzad_t.gzad008
   DEFINE l_gzad009 LIKE gzad_t.gzad009
   DEFINE l_gzad010 LIKE gzad_t.gzad010
   DEFINE l_gzad011 LIKE gzad_t.gzad011
   DEFINE l_gzad012 LIKE gzad_t.gzad012
   DEFINE l_gzad013 LIKE gzad_t.gzad013
   DEFINE r_success LIKE type_t.num5
   LET r_success = TRUE
  #空值判斷
   IF cl_null(p_gzaa001) OR cl_null(p_gzad002) OR cl_null(p_field) THEN
      
   ELSE
      SELECT gzad005,gzad006,gzad008,gzad009,gzad010,gzad011,gzad012,gzad013
        INTO l_gzad005,l_gzad006,l_gzad008,l_gzad009,l_gzad010,
             l_gzad011,l_gzad012,l_gzad013 
        FROM gzad_t
       WHERE gzad001 = p_gzaa001 AND gzad002 = p_gzad002
     #1.系統分類碼
      IF l_gzad005 = '1' THEN
         IF cl_null(l_gzad006) OR cl_null(l_gzad008) THEN

         ELSE
        #資料檢查
            INITIALIZE g_chkparam.* TO NULL

           #設定g_chkparam.*的參數
            LET g_chkparam.arg1 = l_gzad006
            LET g_chkparam.arg2 = p_field
            #呼叫檢查存在並帶值的library
            IF cl_chk_exist(l_gzad008) THEN
               #檢查成功時後續處理

            ELSE
               #檢查失敗時後續處理
               LET r_success = FALSE
            END IF
         END IF
      END IF 
     #2.建檔開窗
      IF l_gzad005 = '2' THEN 
         IF cl_null(l_gzad008) THEN

         ELSE
            #資料檢查
            INITIALIZE g_chkparam.* TO NULL

            #設定g_chkparam.*的參數
            LET g_chkparam.arg1 = p_field
            #呼叫檢查存在並帶值的library
            IF cl_chk_exist(l_gzad008) THEN
               #檢查成功時後續處理
 
            ELSE
               #檢查失敗時後續處理
               LET r_success = FALSE
            END IF
         END IF 
      END IF 
     #3.自行輸入
      IF l_gzad005 = '3' THEN 
         IF l_gzad009 = '2' THEN            
            #檢查是否錄入的為數值
            CALL s_num_isnum(p_field) RETURNING r_success
            IF r_success = FALSE THEN
               INITIALIZE g_errparam TO NULL
               LET g_errparam.code = 'aoo-00266'
               LET g_errparam.extend = ''
               LET g_errparam.popup = TRUE
               CALL cl_err()

            END IF           
            IF (NOT cl_null(l_gzad010) AND NOT cl_null(l_gzad011) ) 
               OR ( NOT cl_null(l_gzad012) AND NOT cl_null(l_gzad013) )THEN 
               LET l_min_type = 0
               IF l_gzad010 = '>=' THEN LET l_min_type = 1 END IF 
               LET l_max_type = 0
               IF l_gzad012 = '<=' THEN LET l_max_type = 1 END IF 
               IF NOT cl_ap_chk_Range(p_field,l_gzad011,l_min_type,l_gzad013,l_max_type,'-3420',1) THEN
                  LET r_success = FALSE
               END IF 
            END IF
         END IF 
      END IF 
      IF l_gzad005 = '4' THEN
         IF cl_null(l_gzad006) OR cl_null(l_gzad008) THEN
            RETURN TRUE
         ELSE
            #資料檢查
            INITIALIZE g_chkparam.* TO NULL

            #設定g_chkparam.*的參數
            LET g_chkparam.arg1 = l_gzad006
            LET g_chkparam.arg2 = p_field
            #呼叫檢查存在並帶值的library
            IF cl_chk_exist_and_ref_val("v_oocq002") THEN
               #檢查成功時後續處理
               IF g_chkparam.return1 = 'N' THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = 'sub-01302'  #aoo-00100  #160318-00005#30 by 07900 --mod
                  LET g_errparam.extend = ''
                  #160318-00005#31  By 07900 --add-str
                  LET g_errparam.replace[1] ='azzi650'
                  LET g_errparam.replace[2] = cl_get_progname("azzi650",g_lang,"2")
                  LET g_errparam.exeprog ='azzi650'
                  #160318-00005#31  By 07900 --add-end
                  LET g_errparam.popup = TRUE
                  CALL cl_err()

                  LET r_success = FALSE
               END IF
            ELSE
               #檢查失敗時後續處理
               LET r_success = FALSE
            END IF
         END IF

      END IF
   END IF 
   
   RETURN r_success
END FUNCTION

PRIVATE FUNCTION aooi301_open_qry2(p_gzaj002,p_gzaj001,p_oocq_def)
DEFINE p_gzaj002 LIKE gzaj_t.gzaj002
DEFINE p_gzaj001 LIKE gzaj_t.gzaj001
DEFINE p_oocq_def LIKE oocq_t.oocq004
DEFINE r_return  STRING
DEFINE l_gzaj005 LIKE gzaj_t.gzaj005 
DEFINE l_gzaj006 LIKE gzaj_t.gzaj006
DEFINE l_gzaj007 LIKE gzaj_t.gzaj007
   
   LET r_return = p_oocq_def 
   IF cl_null(p_gzaj001) THEN LET p_gzaj001 = g_arg_oocq001 END IF
   SELECT gzaj005,gzaj006,gzaj007 INTO l_gzaj005,l_gzaj006,l_gzaj007 FROM gzaj_t 
    WHERE gzaj001 = p_gzaj001 AND gzaj002 = p_gzaj002
   IF cl_null(l_gzaj005) OR cl_null(l_gzaj007) THEN
      
   ELSE 
      INITIALIZE g_qryparam.* TO NULL   #230308-00012#34 add
      IF l_gzaj005 = 1 THEN
         LET g_qryparam.reqry = FALSE
         LET g_qryparam.default1 = p_oocq_def #給予default值
         LET g_qryparam.arg1 = l_gzaj006#給予arg 
        
         CALL q_gzcb001()                                 #呼叫開窗
         LET r_return = g_qryparam.return1  #將開窗取得的值回傳到變數
      END IF 
      IF l_gzaj005 = 2 THEN
         #230829-00004#1 add---str---   
         IF g_chkaction = 'Y' THEN
            LET g_qryparam.state = 'i'
         ELSE
            LET g_qryparam.state = 'c'
         END IF
         #230829-00004#1 add---end---
         LET g_qryparam.reqry = FALSE
         LET g_qryparam.default1 = p_oocq_def #給予default值
        #給予arg
         #CALL q_total(l_gzaj007)           #呼叫開窗
         CALL q_azzi650(l_gzaj007)
         LET r_return = g_qryparam.return1  #將開窗取得的值回傳到變數
      END IF 
      IF l_gzaj005 = 4 THEN
         LET g_qryparam.reqry = FALSE
         LET g_qryparam.default1 = p_oocq_def #給予default值
        #給予arg 
         LET g_qryparam.arg1 = l_gzaj006
         CALL q_oocq002()         #呼叫開窗
         LET r_return = g_qryparam.return1  #將開窗取得的值回傳到變數
         RETURN r_return
      END IF
   END IF 
   RETURN r_return
END FUNCTION

PRIVATE FUNCTION aooi301_set_title_visible2(p_arg1)
DEFINE p_arg1 LIKE gzai_t.gzai001
DEFINE l_sql     STRING
#DEFINE l_gzai    RECORD LIKE gzai_t.*  #161124-00048#7  2016/12/13 By 08734 mark
#161124-00048#7  2016/12/13 By 08734 add(S)
DEFINE l_gzai RECORD  #應用分類客製參考欄位畫面設定檔
       gzai001 LIKE gzai_t.gzai001, #应用分类
       gzai002 LIKE gzai_t.gzai002, #语言别
       gzai003 LIKE gzai_t.gzai003, #客制参考字段一
       gzai004 LIKE gzai_t.gzai004, #客制参考字段二
       gzai005 LIKE gzai_t.gzai005, #客制参考字段三
       gzai006 LIKE gzai_t.gzai006, #客制参考字段四
       gzai007 LIKE gzai_t.gzai007, #客制参考字段五
       gzai008 LIKE gzai_t.gzai008, #客制参考字段六
       gzai009 LIKE gzai_t.gzai009, #客制参考字段七
       gzai010 LIKE gzai_t.gzai010, #客制参考字段八
       gzai011 LIKE gzai_t.gzai011, #客制参考字段九
       gzai012 LIKE gzai_t.gzai012, #客制参考字段十
       gzai013 LIKE gzai_t.gzai013, #客制参考字段十一
       gzai014 LIKE gzai_t.gzai014, #客制参考字段十二
       gzai015 LIKE gzai_t.gzai015, #客制参考字段十三
       gzai016 LIKE gzai_t.gzai016, #客制参考字段十四
       gzai017 LIKE gzai_t.gzai017, #客制参考字段十五
       gzai018 LIKE gzai_t.gzai018, #客制参考字段十六
       gzai019 LIKE gzai_t.gzai019, #客制参考字段十七
       gzai020 LIKE gzai_t.gzai020, #客制参考字段十八
       gzai021 LIKE gzai_t.gzai021, #客制参考字段十九
       gzai022 LIKE gzai_t.gzai022 #客制参考字段二十
END RECORD
#161124-00048#7  2016/12/13 By 08734 add(E)
DEFINE l_str_field LIKE type_t.chr7
DEFINE l_str_field_bef LIKE type_t.chr3
DEFINE l_gzaj   RECORD
         gzaj001 LIKE gzaj_t.gzaj001,
         gzaj002 LIKE gzaj_t.gzaj002,
         gzaj003 LIKE gzaj_t.gzaj003,
         gzaj004 LIKE gzaj_t.gzaj004,
         gzaj006 LIKE gzaj_t.gzaj006,
         gzaj005 LIKE gzaj_t.gzaj005
         
         END RECORD
  #抓取傳入的p_arg1對應當前語言別的gzai的資料（資料唯一）
   #SELECT * INTO l_gzai.* FROM gzai_t  #161124-00048#7  2016/12/13 By 08734 mark
   SELECT gzai001,gzai002,gzai003,gzai004,gzai005,gzai006,gzai007,gzai008,gzai009,gzai010,gzai011,gzai012,gzai013,gzai014,gzai015,gzai016,gzai017,gzai018,gzai019,gzai020,gzai021,gzai022 
      INTO l_gzai.* FROM gzai_t  #161124-00048#7  2016/12/13 By 08734 add
   #WHERE gzai001 = p_arg1 AND gzai002 = g_dlang  #171113-00001#6 mark
    WHERE gzai001 = p_arg1 AND gzai002 = g_lang   #171113-00001#6 add
  #對標題賦值
   CALL cl_set_comp_att_text('oocq024',l_gzai.gzai003)
   CALL cl_set_comp_att_text('oocq025',l_gzai.gzai004)
   CALL cl_set_comp_att_text('oocq026',l_gzai.gzai005)
   CALL cl_set_comp_att_text('oocq027',l_gzai.gzai006)
   CALL cl_set_comp_att_text('oocq028',l_gzai.gzai007)
   CALL cl_set_comp_att_text('oocq029',l_gzai.gzai008)
   CALL cl_set_comp_att_text('oocq030',l_gzai.gzai009)
   CALL cl_set_comp_att_text('oocq031',l_gzai.gzai010)
   CALL cl_set_comp_att_text('oocq032',l_gzai.gzai011)
   CALL cl_set_comp_att_text('oocq033',l_gzai.gzai012)
   CALL cl_set_comp_att_text('oocq034',l_gzai.gzai013)
   CALL cl_set_comp_att_text('oocq035',l_gzai.gzai014)
   CALL cl_set_comp_att_text('oocq036',l_gzai.gzai015)
   CALL cl_set_comp_att_text('oocq037',l_gzai.gzai016)
   CALL cl_set_comp_att_text('oocq038',l_gzai.gzai017)
   CALL cl_set_comp_att_text('oocq039',l_gzai.gzai018)
   CALL cl_set_comp_att_text('oocq040',l_gzai.gzai019)
   CALL cl_set_comp_att_text('oocq041',l_gzai.gzai020)
   CALL cl_set_comp_att_text('oocq042',l_gzai.gzai021)
   CALL cl_set_comp_att_text('oocq043',l_gzai.gzai022)

   #查看顯示否和是否為必要欄位
   LET l_sql = " SELECT gzaj001,gzaj002,gzaj003,gzaj004,gzaj006,gzaj005 ",
               "   FROM gzaj_t ",
               "  WHERE gzaj001 = '",p_arg1,"'"
   PREPARE aooi301_title_pre2 FROM l_sql
   DECLARE aooi301_title_cur2 CURSOR FOR aooi301_title_pre2
  #抓取gzaj_t的資料，然後根據資料來設定欄位是否可見 
   FOREACH aooi301_title_cur2 INTO l_gzaj.*
     #對應到oocq中的欄位編號= 參考欄位編號+3
     #格式化顯示oocq000
      LET l_gzaj.gzaj002 = l_gzaj.gzaj002+23
      LET l_str_field_bef = l_gzaj.gzaj002 USING '&&&'
      LET l_str_field = 'oocq' CLIPPED,l_str_field_bef CLIPPED
     #根據gzaj003來判斷欄位是否顯示
      IF l_gzaj.gzaj003 = 'Y' THEN
        #顯示
         CALL cl_set_comp_visible(l_str_field,TRUE)
         CALL cl_set_comp_visible(l_str_field||"_desc",TRUE)
        #根據gzaj004來判斷欄位是否required
         IF l_gzaj.gzaj004 = 'Y' THEN
            CALL cl_set_comp_required(l_str_field,FALSE)
         ELSE
            CALL cl_set_comp_required(l_str_field,TRUE)
         END IF
         IF l_gzaj.gzaj002 >= 39 AND l_gzaj.gzaj002 <= 41 THEN         
            CALL cl_set_combo_scc(l_str_field,l_gzaj.gzaj006)
         END IF 
         IF l_gzaj.gzaj005= '3' THEN
            CALL cl_set_comp_visible(l_str_field||"_desc",FALSE)
         END IF 
      ELSE
        #不顯示
         CALL cl_set_comp_visible(l_str_field,FALSE)
         CALL cl_set_comp_visible(l_str_field||"_desc",FALSE)
      END IF
   END FOREACH
END FUNCTION

PRIVATE FUNCTION aooi301_def_oocq_t2(p_gzaj001)
DEFINE p_gzaj001 LIKE gzaj_t.gzaj001
DEFINE l_gzaj002 LIKE gzaj_t.gzaj002
DEFINE l_sql     STRING 
DEFINE i         LIKE type_t.num5       #211224-00024#1

   #定義sql
   LET l_sql = " SELECT gzaj014 FROM gzaj_t ",
#              "  WHERE gzaj001 = '",p_gzaj001,"' AND gzaj002 = ? ",         #200925-00021#1 mark
#               "  WHERE gzaj001 = '",p_gzaj001,"' AND gzaj002 = ? "          #PGS(D)-13656 mark
               #"  WHERE gzaj001 = ",p_gzaj001," AND gzaj002 = ",l_gzaj002    #PGS(D)-13656 add    #211224-00024#1 mark
               "  WHERE gzaj001 = ",p_gzaj001," AND gzaj002 = ? "            #211224-00024#1 add
   PREPARE aooi300_gzaj014_pre FROM l_sql
   
   #211224-00024#1 add---start---
   LET l_gzaj002 = 0
   FOR i = 1 TO 20
       LET l_gzaj002 = i
       CASE i
            WHEN 1
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq024
            WHEN 2
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq025
            WHEN 3
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq026
            WHEN 4
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq027
            WHEN 5
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq028
            WHEN 6
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq029
            WHEN 7
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq030
            WHEN 8
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq031
            WHEN 9
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq032
            WHEN 10
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq033
            WHEN 11
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq034
            WHEN 12
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq035
            WHEN 13
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq036
            WHEN 14
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq037
            WHEN 15
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq038
            WHEN 16
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq039
            WHEN 17
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq040
            WHEN 18
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq041
            WHEN 19
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq042
            WHEN 20
               EXECUTE aooi300_gzaj014_pre USING l_gzaj002 INTO g_oocq_d[l_ac].oocq043
       END CASE
   END FOR
   #211224-00024#1 add---end---
   #依次將1-20傳入獲取值
   #211224-00024#1 mark---start---
   #EXECUTE aooi300_gzaj014_pre USING '1' INTO g_oocq_d[l_ac].oocq024
   #EXECUTE aooi300_gzaj014_pre USING '2' INTO g_oocq_d[l_ac].oocq025
   #EXECUTE aooi300_gzaj014_pre USING '3' INTO g_oocq_d[l_ac].oocq026
   #EXECUTE aooi300_gzaj014_pre USING '4' INTO g_oocq_d[l_ac].oocq027
   #EXECUTE aooi300_gzaj014_pre USING '5' INTO g_oocq_d[l_ac].oocq028
   #EXECUTE aooi300_gzaj014_pre USING '6' INTO g_oocq_d[l_ac].oocq029
   #EXECUTE aooi300_gzaj014_pre USING '7' INTO g_oocq_d[l_ac].oocq030
   #EXECUTE aooi300_gzaj014_pre USING '8' INTO g_oocq_d[l_ac].oocq031
   #EXECUTE aooi300_gzaj014_pre USING '9' INTO g_oocq_d[l_ac].oocq032
   #EXECUTE aooi300_gzaj014_pre USING '10' INTO g_oocq_d[l_ac].oocq033
   #EXECUTE aooi300_gzaj014_pre USING '11' INTO g_oocq_d[l_ac].oocq034
   #EXECUTE aooi300_gzaj014_pre USING '12' INTO g_oocq_d[l_ac].oocq035
   #EXECUTE aooi300_gzaj014_pre USING '13' INTO g_oocq_d[l_ac].oocq036
   #EXECUTE aooi300_gzaj014_pre USING '14' INTO g_oocq_d[l_ac].oocq037
   #EXECUTE aooi300_gzaj014_pre USING '15' INTO g_oocq_d[l_ac].oocq038
   #EXECUTE aooi300_gzaj014_pre USING '16' INTO g_oocq_d[l_ac].oocq039
   #EXECUTE aooi300_gzaj014_pre USING '17' INTO g_oocq_d[l_ac].oocq040
   #EXECUTE aooi300_gzaj014_pre USING '18' INTO g_oocq_d[l_ac].oocq041
   #EXECUTE aooi300_gzaj014_pre USING '19' INTO g_oocq_d[l_ac].oocq042
   #EXECUTE aooi300_gzaj014_pre USING '20' INTO g_oocq_d[l_ac].oocq043 
   #211224-00024#1 mark---end---
   #將說明欄位值帶出
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq024,p_gzaj001,'1') RETURNING g_oocq_d[l_ac].oocq024_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq025,p_gzaj001,'2') RETURNING g_oocq_d[l_ac].oocq025_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq026,p_gzaj001,'3') RETURNING g_oocq_d[l_ac].oocq026_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq027,p_gzaj001,'4') RETURNING g_oocq_d[l_ac].oocq027_desc
   CALL aooi301_cklw_ref2(g_oocq_d[l_ac].oocq028,p_gzaj001,'5') RETURNING g_oocq_d[l_ac].oocq028_desc


   DISPLAY BY NAME g_oocq_d[l_ac].oocq024_desc
   DISPLAY BY NAME g_oocq_d[l_ac].oocq025_desc
   DISPLAY BY NAME g_oocq_d[l_ac].oocq026_desc
   DISPLAY BY NAME g_oocq_d[l_ac].oocq027_desc
   DISPLAY BY NAME g_oocq_d[l_ac].oocq028_desc
END FUNCTION

PRIVATE FUNCTION aooi301_make_sql2(p_gzaj015,p_gzaj016,p_gzaj017,p_field_str)
DEFINE p_gzaj015 LIKE gzaj_t.gzaj015
DEFINE p_gzaj016 LIKE gzaj_t.gzaj016
DEFINE p_gzaj017 LIKE gzaj_t.gzaj017
DEFINE p_field_str LIKE oocq_t.oocq004
DEFINE l_dzeb002 LIKE dzeb_t.dzeb002
DEFINE l_dzeb006 LIKE dzeb_t.dzeb006
DEFINE l_sql     STRING
DEFINE r_sql     STRING
    
   LET r_sql = " SELECT ",p_gzaj016," FROM ",p_gzaj015,
               "  WHERE ",p_gzaj017," = ? "
   LET l_sql = "SELECT dzeb002,dzeb006 FROM dzeb_t ",
               " WHERE dzeb001 = '",p_gzaj015,"'",
               "   AND dzeb004 = 'Y' AND dzeb003 !='",p_gzaj017,"'"
   PREPARE aooi301_make_sql_pre2 FROM l_sql
   DECLARE aooi301_make_sql_cs2 CURSOR FOR aooi301_make_sql_pre2
   FOREACH aooi301_make_sql_cs2 INTO l_dzeb002,l_dzeb006
      IF l_dzeb006 = 'N802' THEN
         LET r_sql = r_sql CLIPPED," AND ",l_dzeb002 ," ='",g_enterprise,"' "
         
      END IF 
      IF l_dzeb006 = 'C800' THEN
         LET r_sql = r_sql CLIPPED," AND ",l_dzeb002 ," ='",g_dlang,"' "
         
      END IF
   END FOREACH   
   RETURN r_sql 
END FUNCTION

PRIVATE FUNCTION aooi301_cklw_ref2(p_oocq_cklw,p_gzaj001,p_gzaj002)
DEFINE p_oocq_cklw LIKE oocq_t.oocq004
   DEFINE p_gzaj001   LIKE gzaj_t.gzaj001
   DEFINE p_gzaj002   LIKE gzaj_t.gzaj002
   DEFINE r_gzcal003  LIKE gzcal_t.gzcal003
   DEFINE l_gzaj005   LIKE gzaj_t.gzaj005 
   DEFINE l_gzaj006   LIKE gzaj_t.gzaj006
   DEFINE l_sql       STRING
   DEFINE l_gzaj015   LIKE gzaj_t.gzaj015
   DEFINE l_gzaj016   LIKE gzaj_t.gzaj016
   DEFINE l_gzaj017   LIKE gzaj_t.gzaj017
   LET l_gzaj005 = ''
   LET l_gzaj006 = ''
   LET r_gzcal003 = ' '
   SELECT gzaj005,gzaj006 INTO l_gzaj005,l_gzaj006 FROM gzaj_t 
    WHERE gzaj001 = p_gzaj001 AND gzaj002 = p_gzaj002
   IF l_gzaj005 = '1' THEN 
      INITIALIZE g_ref_fields TO NULL
      LET g_ref_fields[1] = l_gzaj006
      LET g_ref_fields[2] = p_oocq_cklw 
      CALL ap_ref_array2(g_ref_fields,"SELECT gzcbl004 FROM gzcbl_t WHERE gzcbl001=? AND gzcbl002 = ? AND gzcbl003='"||g_lang||"'","") RETURNING g_rtn_fields
      LET r_gzcal003 = g_rtn_fields[1]
   END IF 
   IF l_gzaj005 = '4' THEN
      INITIALIZE g_ref_fields TO NULL
      LET g_ref_fields[1] = l_gzaj006
      LET g_ref_fields[2] = p_oocq_cklw
      CALL ap_ref_array2(g_ref_fields,"SELECT oocql004 FROM oocql_t WHERE oocqlent = '"
          ||g_enterprise||"' AND oocql001=? AND oocql002 = ? AND oocql003='"||g_lang||"'","") RETURNING g_rtn_fields
      LET r_gzcal003 = g_rtn_fields[1]
      RETURN r_gzcal003
   END IF
   IF l_gzaj005 = '2' THEN
      INITIALIZE g_ref_fields TO NULL
      LET g_ref_fields[1] = p_oocq_cklw
      LET l_gzaj015 = ''
      LET l_gzaj016 = ''
      LET l_gzaj017 = ''
      SELECT gzaj015,gzaj016,gzaj017 INTO l_gzaj015,l_gzaj016,l_gzaj017 FROM gzaj_t
       WHERE gzaj001 = p_gzaj001 AND gzaj002 = p_gzaj002
      CALL aooi301_make_sql2(l_gzaj015,l_gzaj016,l_gzaj017,p_oocq_cklw) RETURNING l_sql
      CALL ap_ref_array2(g_ref_fields,l_sql,"") RETURNING g_rtn_fields
      LET r_gzcal003 = g_rtn_fields[1]
      RETURN r_gzcal003
   END IF
   RETURN r_gzcal003
END FUNCTION

PRIVATE FUNCTION aooi301_cklw_chk2(p_gzaa001,p_gzaj002,p_field)
DEFINE p_gzaa001 LIKE gzaa_t.gzaa001
DEFINE p_gzaj002 LIKE gzaj_t.gzaj002
DEFINE p_field LIKE type_t.chr50
DEFINE l_min_type    LIKE type_t.chr1
DEFINE l_max_type    LIKE type_t.chr1
DEFINE l_gzaj005 LIKE gzaj_t.gzaj005
DEFINE l_gzaj006 LIKE gzaj_t.gzaj006
DEFINE l_gzaj008 LIKE gzaj_t.gzaj008
DEFINE l_gzaj009 LIKE gzaj_t.gzaj009
DEFINE l_gzaj010 LIKE gzaj_t.gzaj010
DEFINE l_gzaj011 LIKE gzaj_t.gzaj011
DEFINE l_gzaj012 LIKE gzaj_t.gzaj012
DEFINE l_gzaj013 LIKE gzaj_t.gzaj013
DEFINE r_success LIKE type_t.num5
LET r_success = TRUE
  #空值判斷
   IF cl_null(p_gzaa001) OR cl_null(p_gzaj002) OR cl_null(p_field) THEN
      
   ELSE
      SELECT gzaj005,gzaj006,gzaj008,gzaj009,gzaj010,gzaj011,gzaj012,gzaj013
        INTO l_gzaj005,l_gzaj006,l_gzaj008,l_gzaj009,l_gzaj010,
             l_gzaj011,l_gzaj012,l_gzaj013 
        FROM gzaj_t
       WHERE gzaj001 = p_gzaa001 AND gzaj002 = p_gzaj002
     #1.系統分類碼
      IF l_gzaj005 = '1' THEN
         IF cl_null(l_gzaj006) OR cl_null(l_gzaj008) THEN

         ELSE
        #資料檢查
            INITIALIZE g_chkparam.* TO NULL

           #設定g_chkparam.*的參數
            LET g_chkparam.arg1 = l_gzaj006
            LET g_chkparam.arg2 = p_field
            #呼叫檢查存在並帶值的library
            IF cl_chk_exist(l_gzaj008) THEN
               #檢查成功時後續處理

            ELSE
               #檢查失敗時後續處理
               LET r_success = FALSE
            END IF
         END IF
      END IF 
     #2.建檔開窗
      IF l_gzaj005 = '2' THEN 
         IF cl_null(l_gzaj008) THEN

         ELSE
            #資料檢查
            INITIALIZE g_chkparam.* TO NULL

            #設定g_chkparam.*的參數
            LET g_chkparam.arg1 = p_field
            #呼叫檢查存在並帶值的library
            IF cl_chk_exist(l_gzaj008) THEN
               #檢查成功時後續處理
 
            ELSE
               #檢查失敗時後續處理
               LET r_success = FALSE
            END IF
         END IF 
      END IF 
     #3.自行輸入
      IF l_gzaj005 = '3' THEN 
         IF l_gzaj009 = '2' THEN            
            #檢查是否錄入的為數值
            CALL s_num_isnum(p_field) RETURNING r_success
            IF r_success = FALSE THEN
               INITIALIZE g_errparam TO NULL
               LET g_errparam.code = 'aoo-00266'
               LET g_errparam.extend = ''
               LET g_errparam.popup = TRUE
               CALL cl_err()

            END IF           
            IF (NOT cl_null(l_gzaj010) AND NOT cl_null(l_gzaj011) ) 
               OR ( NOT cl_null(l_gzaj012) AND NOT cl_null(l_gzaj013) )THEN 
               LET l_min_type = 0
               IF l_gzaj010 = '>=' THEN LET l_min_type = 1 END IF 
               LET l_max_type = 0
               IF l_gzaj012 = '<=' THEN LET l_max_type = 1 END IF 
               IF NOT cl_ap_chk_Range(p_field,l_gzaj011,l_min_type,l_gzaj013,l_max_type,'-3420',1) THEN
                  LET r_success = FALSE
               END IF 
            END IF
         END IF 
      END IF 
      IF l_gzaj005 = '4' THEN
         IF cl_null(l_gzaj006) OR cl_null(l_gzaj008) THEN
            RETURN TRUE
         ELSE
            #資料檢查
            INITIALIZE g_chkparam.* TO NULL

            #設定g_chkparam.*的參數
            LET g_chkparam.arg1 = l_gzaj006
            LET g_chkparam.arg2 = p_field
            #呼叫檢查存在並帶值的library
            IF cl_chk_exist_and_ref_val("v_oocq002") THEN
               #檢查成功時後續處理
               IF g_chkparam.return1 = 'N' THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = 'sub-01302'  #aoo-00100  #160318-00005#30 by 07900 --mod
                  LET g_errparam.extend = ''
                  #160318-00005#31  By 07900 --add-str
                  LET g_errparam.replace[1] ='azzi650'
                  LET g_errparam.replace[2] = cl_get_progname("azzi650",g_lang,"2")
                  LET g_errparam.exeprog ='azzi650'
                  #160318-00005#31  By 07900 --add-end
                  LET g_errparam.popup = TRUE
                  CALL cl_err()

                  LET r_success = FALSE
               END IF
            ELSE
               #檢查失敗時後續處理
               LET r_success = FALSE
            END IF
         END IF

      END IF
   END IF 
   
   RETURN r_success
END FUNCTION

################################################################################
# Descriptions...: 删除分类码前检核是否已存在于后续维护作业
# Memo...........: #160324-00040#1
# Usage..........: CALL aooi301_acc_chk(p_arg,p_oocq002)
#                  RETURNING r_success
# Date & Author..: 2016-08-18 By zhujing
# Modify.........: #160907-00016#1 修改函式，讓修改與刪除可共用
################################################################################
PRIVATE FUNCTION aooi301_acc_chk(p_arg,p_oocq002)
DEFINE p_arg      LIKE oocq_t.oocq001
DEFINE p_oocq002  LIKE oocq_t.oocq002
DEFINE r_success  LIKE type_t.num5   
DEFINE l_cnt      LIKE type_t.num10
DEFINE l_use      LIKE type_t.num5  #170326-00002#2 2017/12/06 By 09773 add
#200319-00010#1-(S) add
DEFINE l_sql,l_sql_cnt   STRING
DEFINE l_pjbb001  LIKE pjbb_t.pjbb001
DEFINE l_pjbb002  LIKE pjbb_t.pjbb002
#200319-00010#1-(E) add
DEFINE l_errcode  LIKE gzze_t.gzze001 #200930-00007#1 add
   
   LET r_success = TRUE
   LET l_cnt = 0
   #料件相关acc码的删除检核
   #aimi101 ACC 200 imcb011
   CASE p_arg
   
   #190328-00005#1-S add
      WHEN '8010'   #費用類型科目對應維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM oocq_t 
          WHERE oocqent = g_enterprise
            AND oocq001 = '8003'
            AND oocq002 = p_oocq002 
         LET g_errparam.code   = 'apj-00162'
         IF l_cnt > 0 THEN  
           INITIALIZE g_errparam TO NULL
           LET g_errparam.extend = ''
           LET g_errparam.code   = 'apj-00162' 
           LET g_errparam.popup  = TRUE
           CALL cl_err()
         END IF             
   #190328-00005#1-E add   
   
      WHEN '200'   #料件主分群碼維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM imcb_t
          WHERE imcbent = g_enterprise
            AND imcb011 = p_oocq002
         LET g_errparam.code   = 'aim-00266'
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aim-00266' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e 
   #aimi102 ACC 201 imcc051
      WHEN '201'   #料件庫存分群碼維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM imcc_t
          WHERE imccent = g_enterprise
            AND imcc051 = p_oocq002
         LET g_errparam.code   = 'aim-00267'
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aim-00267' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e 
   #aimi103 ACC 202 imcd111
      WHEN '202'   #料件銷售分群碼維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM imcd_t
          WHERE imcdent = g_enterprise
            AND imcd111 = p_oocq002
         LET g_errparam.code   = 'aim-00268'
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aim-00268' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e 
   #aimi104 ACC 203 imce141
      WHEN '203'   #料件採購分群碼維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM imce_t
          WHERE imceent = g_enterprise
            AND imce141 = p_oocq002
         LET g_errparam.code   = 'aim-00269'
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aim-00269' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e 
   #aimi105 ACC 204 imcf011
      WHEN '204'   #料件生管分群碼維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM imcf_t
          WHERE imcfent = g_enterprise
            AND imcf011 = p_oocq002
         LET g_errparam.code   = 'aim-00270'
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aim-00270' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e 
   #aimi106 ACC 205 imcg111
      WHEN '205'   #料件品管分群碼維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM imcg_t
          WHERE imcgent = g_enterprise
            AND imcg111 = p_oocq002
         LET g_errparam.code   = 'aim-00271'
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aim-00271'   #190220-00012#1 mod aim-0027 -> aim-00271
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e 
   #aimi107 ACC 206 imch011
      WHEN '206'   #料件財務分群碼維護作業
         SELECT NVL(COUNT(1),0) INTO l_cnt
           FROM imch_t
          WHERE imchent = g_enterprise
           #AND imch011 = p_oocq002   #241106-00034#1 mark
            AND imch016 = p_oocq002   #241106-00034#1 add
         LET g_errparam.code   = 'aim-00272'
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aim-00272' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e
     #OTHERWISE        #161013-00007#1 mark
        #LET l_cnt = 1 #161013-00007#1 mark
        #170604-00001#1---s---
   WHEN '3211'     #aapi011 acc 3211 glab002   
      
      LET l_errcode = NULL #200930-00007#1 add
      SELECT NVL(COUNT(1),0) INTO l_cnt 
        FROM glab_t
       WHERE glabent = g_enterprise
         AND glab002 =  p_oocq002
         AND glab003 LIKE '8504%'   #181219-00039#1  add
       #LET g_errparam.code   = 'aap-00626' #200930-00007#1 mark
       LET l_errcode = 'aap-00626' #200930-00007#1 add
       
       #180726-00054#1 add-s
       IF l_cnt = 0 THEN
          SELECT NVL(COUNT(1),0) INTO l_cnt 
           FROM pmab_t
          WHERE pmabent = g_enterprise
            AND pmab055 =  p_oocq002
            AND pmabstus = 'Y'
          LET l_errcode = 'apm-01309' #200930-00007#1 add
       END IF     
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
#         LET g_errparam.code   = 'aap-00626'      #190628-00023#1---mark
         #LET g_errparam.code   = 'apm-01309'       #190628-00023#1---add #200930-00007#1 mark
         LET g_errparam.code   = l_errcode         #200930-00007#1 add          
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF         
       #180726-00054#1 add -e
      #170326-00002#2  2017/12/06 By 09773 add(S)
      #檢查基礎資料是否在azzi610設定的欄位內已有使用
      CALL s_azzi610_check('8',p_oocq002,'')
           RETURNING r_success,l_use
      IF l_use THEN
         LET l_cnt = 1
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = p_oocq002
         LET g_errparam.code   = "aim-00248"
         LET g_errparam.replace[1] = s_desc_gzcbl004_desc('189','8')
         LET g_errparam.popup  = TRUE
         CALL cl_err()
      END IF
      #170326-00002#2  2017/12/06 By 09773 add(E)
      
   WHEN '3111'     #aaxi011 acc 3111 glab002   
      SELECT NVL(COUNT(1),0) INTO l_cnt 
        FROM glab_t
       WHERE glabent = g_enterprise
         AND glab002 =  p_oocq002
         AND glab003 LIKE '8304%'   #181219-00039#1  add
         
       LET g_errparam.code   = 'aap-00627'         
        #170604-00001#1---e---
       #180726-00054#1 add-s  
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aap-00627' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
       #180726-00054#1 add-e 
       #170326-00002#2  2017/12/06 By 09773 add(S)
      #檢查基礎資料是否在azzi610設定的欄位內已有使用
      CALL s_azzi610_check('9',p_oocq002,'')
           RETURNING r_success,l_use
      IF l_use THEN
         LET l_cnt = 1
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = p_oocq002
         LET g_errparam.code   = "aim-00248"
         LET g_errparam.replace[1] = s_desc_gzcbl004_desc('189','9')
         LET g_errparam.popup  = TRUE
         CALL cl_err()
      END IF
      #170326-00002#2  2017/12/06 By 09773 add(E)
   
    #241023-00029#1---add---str
   WHEN '3212'      
      SELECT NVL(COUNT(1),0) INTO l_cnt 
        FROM glab_t
       WHERE glabent = g_enterprise
         AND glab002 =  '3212' 
         AND glab003 =  p_oocq002  
         
       LET g_errparam.code   = 'aap-01404'         
     
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aap-01404' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF 
      
    
   #241023-00029#1---add---end

   #200319-00010#1-(S) add
   WHEN '8001'     #WBS类型设置作业   
      LET l_sql = "SELECT pjbb001,pjbb002 ",
                  "  FROM pjbb_t ",
                  " WHERE pjbbent = ",g_enterprise, " AND pjbb004 = '",p_oocq002,"' ",
                  " ORDER BY pjbb001,pjbb002 "
                  
      PREPARE aooi301_wbs_pre FROM l_sql
      DECLARE aooi301_wbs_cur CURSOR FOR aooi301_wbs_pre
      
      LET l_sql_cnt = "SELECT COUNT(1) FROM (",l_sql,") tsed"
      PREPARE aooi301_wbs_p_cnt FROM l_sql_cnt
      DECLARE aooi301_wbs_c_cnt CURSOR FOR aooi301_wbs_p_cnt
      EXECUTE aooi301_wbs_c_cnt INTO l_cnt
      
      IF cl_null(l_cnt) THEN LET l_cnt = 0 END IF
      
      IF l_cnt > 0 THEN
         #透過WBS類型，取得專案主檔中本階WBS
         FOREACH aooi301_wbs_cur INTO l_pjbb001,l_pjbb002            
            #檢查基礎資料是否在azzi610設定的欄位內已有使用
            CALL s_azzi610_check('16',l_pjbb002,'')  RETURNING r_success,l_use
            IF l_use THEN
               LET l_cnt = 1
               INITIALIZE g_errparam TO NULL
               LET g_errparam.extend = p_oocq002
               LET g_errparam.code   = "aim-00248"
               LET g_errparam.replace[1] = s_desc_gzcbl004_desc('189','16')
               LET g_errparam.popup  = TRUE
               CALL cl_err()
            END IF
         END FOREACH
      END IF
      
   #200319-00010#1-(E) add
   
   #210316-00032#1---add---str---
   WHEN '5' #aooi705:員工職稱維護作業
          #=>aooi130(職稱ooag005)
          LET l_cnt = 0
          SELECT NVL(COUNT(1),0) INTO l_cnt
            FROM ooag_t
           WHERE ooagent = g_enterprise
             AND ooag005 = p_oocq002

         IF l_cnt = 0 THEN
             #=>aimi091(角色imed005)
             LET l_cnt = 0
             SELECT NVL(COUNT(1),0) INTO l_cnt
               FROM imed_t
              WHERE imedent = g_enterprise
                AND imed005 = p_oocq002
         END IF 
         IF l_cnt > 0 THEN          
             INITIALIZE g_errparam TO NULL
             LET g_errparam.extend = ''
             LET g_errparam.code   = 'aoo-00800' #%1此職稱編號已在aooi130(職稱)或aimi091(角色)中有使用，不可刪除！
             LET g_errparam.popup  = TRUE
             LET g_errparam.replace[1] = p_oocq002 
             CALL cl_err()
         END IF
   #210316-00032#1---add---end---
   #240111-00008#1---add---s
    WHEN '221' #aeci004
      SELECT NVL(COUNT(1),0) INTO l_cnt 
        FROM ecbb_t
       WHERE ecbbent = g_enterprise
         AND ecbb004 =  p_oocq002
         
       IF l_cnt > 0 THEN  
         INITIALIZE g_errparam TO NULL
         LET g_errparam.extend = ''
         LET g_errparam.code   = 'aec-00076' 
         LET g_errparam.popup  = TRUE
         CALL cl_err()
       END IF    
   #240111-00008#1---add---e
   END CASE
    
   IF l_cnt > 0 THEN
      LET r_success = FALSE
   END IF
   
   RETURN r_success
END FUNCTION

################################################################################
# Descriptions...: 帶出科目說明
# Memo...........:
# Usage..........: CALL aooi301_get_glacl004_desc(p_glac001,p_glac002)
#                  RETURNING l_success
# Input parameter: 传入参数变量1   传入参数变量说明1
#                : 传入参数变量2   传入参数变量说明2
# Return code....: 回传参数变量1   回传参数变量说明1
#                : 回传参数变量2   回传参数变量说明2
# Date & Author..: 2019/07/09 By lixh
# Modify.........:
################################################################################
PRIVATE FUNCTION aooi301_get_glacl004_desc(p_glac001,p_glac002)
DEFINE p_glac001          LIKE glac_t.glac001
DEFINE p_glac002          LIKE glac_t.glac002
DEFINE l_oocq004_desc     LIKE glacl_t.glacl004

   LET l_oocq004_desc = ''
   SELECT glacl004 INTO l_oocq004_desc FROM glacl_t 
    WHERE glaclent = g_enterprise
      AND glacl001 = p_glac001
      AND glacl002 = p_glac002
      AND glacl003 = g_lang  
      
   RETURN l_oocq004_desc   
END FUNCTION

 
{</section>}
 
