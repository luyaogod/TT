{
# Modify         : 2015/11/09 by Hiko : 1.改善下載效能, 增加dzay005(程式是否需要重產)來記錄程式是否需要重產.
#                                       2.r.c3第四參數增加第3種功能給下載程式使用:不重產,只組合,不編譯. 除了有重產需要, 否則下載預設都是只做組合.
#                                       3.不呼叫備份段.
#                                       4.簽出要新建dzay_t.
#                : 2015/11/30 by elena: 1.查詢條件可組合查詢.
#                : 2015/12/04 by Hiko : 1.沒有設計資料不能下載要增加r.a的dzfq_5的判斷.
#                                       2.簽出過程失敗都需要rollback.
#                                       3.移除更新碼呼叫:sadzp200_intf_update_process_code
#                : 2015/12/17 by Hiko : 1.只要呼叫sadzp063_1的FUNCTION就不需要失敗彈窗.
#                                       2.調整簽出失敗呼叫sadzp063_1的參數.
#                                       3.標準轉客製簽出過程失敗都不應該繼續跑第二次.
#                : 2015/12/21 by elena: 1.新增顯示所有簽出程式checkbox.
#                : 2015/12/22 by Hiko : 1.只要呼叫sadzp063_1_del_design_data的地方,回傳的訊息都改,以免吃掉正常的錯誤訊息.
#                                       2.調整簽出時的檢查順序.
#                                       3.調整錯誤時的處理,包含錯誤訊息的呈現.
#                : 2015/12/25 by Hiko : 1.改在_moveing_fault統一呼叫sadzp063_1_del_design_data.
#                : 2015/12/31 by elena: 1.新增下載至模組資料夾checkbox.
#                : 20160111   by elena: 1.下載4RP至模組資料夾.
#                : 20160121   by elena: 1.將備份段註解掉.
#                                       2.標準轉客製增加背景執行r.l程式段落
#                : 20160128  by ernest: 1.M,S,Q 類的程式控管,當規格及程式的版次都為空值時,則將Full check out 設為Disable 
#                : 20160223   by elena: 1.複製來源類型為MSFQ檢核規格是否有資料，非F類型檢核程式是否有資料
#                : 20160304   by elena: 1.enable取消註解按鈕，當點選取消註解時，依程式建構版次提示使用adzp063方法
#                : 20160308   by elena: 1.簽出後查詢資料條件增加ls_chk_spec_type
#                                       2.一般程式下載(mutli_download)判斷是否是行業別程式，行業別程式才重抓版次
#                : 20160323  by  elena: 1.新增判斷標準環境不可簽出行業別程式、行業環境不可簽出標準程式
#                : 20160330  by ernest: 1.簽出到dzlm的程式或規格還需過濾判斷在dzlu_t上是否存在
#                : 20160412  by ernest: 1.修正 ms_user_name 抓取 g_acount
# 160420-00014   : 20160420  by ernest: 1.修正topstd不能正常簽出的問題
# 160504-00002   : 20160505  by ernest: 1.針對釋出的修改
#                                       2.AZZ不能簽出 
#                                       3.抓取 TOPIND 秀     
#                : 20160520  by hiko  : 1.修正簽出行業別程式錯誤問題
# 160803-00006   : 20160803  by ernest: 1.修正判斷dzlu008為空值時的問題
# 161004-00011   : 20161004  by ernest: 1.windowStyle改成 withoutToolBarCanSizable
#                                       2.畫面百分比改位置
#                                       3.客戶端簽入時提示 :此項操作僅釋放出修改權限, 並非結案, 請問是否繼續 ?
#                                       4.畫面的"版本"都改為"版次"
# 161027-00001   : 20161027  by ernest: 1.畫面增加[可merge]或是[可同步]的flag.
#                                       2.merge與同步按鈕在簽出狀態按下的時候, 要提示需要簽入才可以, 我們會自動簽入後繼續進行merge/同步, 請問是否繼續?
#                                       3.簽入的時候提示 : '溫馨提醒 : 簽入前請記得要上傳, 您確定要簽入%1嗎?'
#                                       4.簽入的時候進行 r.c, r.f 確認程式的正確性
# 161028-00001   : 20161028  by ernest: 1.在客製環境增加'下載標準規格'/'下載標準程式'功能, 下載畫面的功能越來越多
#                                       2.topstd簽出時, 進行嚴重警告
#                                       3.多加一個只顯示標準轉客製程式
# 161116-00032   : 20161116  by ernest: 1.4ad複製失敗不出現錯誤
# 170111-00006   : 20170111  by ernest: 1.下載時同時賦予壓縮包 everyone 的權限
#                                       2.標準轉客製要特別判斷此程式是否解開section再加上提示訊息 (azzi920.adz-00951)
# 170208-00008   : 20170123  by ernest: 1.差異比對下載(azzi920.adz-00952,adz-00954),(azzi902.adzp050)
# 170124-00031   : 20170124  by ernest: 1.啟動效能改善
#                                       2.搜尋按下 Enter 即執行
#                                       3.topstd簽出要依據類型控卡, 例如主程式不能沒有規格與程式的版次(azzi920.adz-00955,azzi920.adz-00956)
# 170306-00008   : 20170306  by ernest: 1. 修改 adzp050針對 無差異訊息 的判斷做修正
# 170307-00058   : 20170307  by ernest: 1.客製merge(dzap_t)/行業同步(dzaq_t) : 原本有控制這兩個按鈕會在幾個條件下才會出現, 我們將這些條件抽離兩個出來 : "規格或程式是否簽出"與" dzap010="Y"/dzaq010="Y" 這兩個條件, 改在按下去客製merge/行業同步的時候才提醒 :
#                                         1-1. dzap010="Y"/dzaq010="Y"且規格或程式沒有簽出, 則提示類似 : 此程式曾經以Patch編號 xxx 的標準程式為基礎進行過客製合併, 若您確定要重新進行客製合併, 則請先執行adzp063第5選項:還原客製合併後, 再重新執行此功能, 謝謝.
#                                         1-2. dzap010="Y"/dzaq010="Y"且規格或程式有簽出, 則提示類似 : 此程式曾經以Patch編號 xxx 的標準程式為基礎進行過客製合併, 並且此程式目前是簽出狀態 (列出規格或程式的簽出紀錄), 若您確定要重新進行客製合併, 則請先執行adzp063第六選項:退回前一版之後, 繼續執行第5選項:還原客製合併, 然後再重新執行此功能, 謝謝.
#                                         1-3. dzap010="N"/dzaq010="N"且規格或程式沒有簽出, 則直接執行客製merge/行業同步.
#                                         1-4. dzap010="N"/dzaq010="N"且規格或程式有簽出, 則提示類似 : 此程式目前是簽出狀態 (列出規格或程式的簽出紀錄), 若您確定要重新進行客製合併, 則請先執行adzp063第六選項:退回前一版之後, 再重新執行此功能, 謝謝.
#                                         1-5. dzap010 is null/dzaq010 is null : 提示類似 : 此程式沒有任何的Patch紀錄, 所以無法進行客製merge/行業同步, 謝謝.
#                                       2.差異比對下載 : 按下去之後, 若發現dzbk_t沒有任何資料(此表沒有PK, 最多就是一筆資料), 則提示如下訊息 :
#                                                      系統偵測到您還沒有設定本次Patch的所有Patch編號, 按下[確定]後, 系統會自動開啟adzi051來讓您設定, 謝謝.
#                                       3. azzi920.adz-00976,adz-00977,adz-00978,adz-00979
#                                                  adz-00980,adz-00981,adz-00982,adz-00983
#                                                  adz-00984,adz-00985
#                                       4.差異比對下載 : 按下去之後, 若發現dzbk_t沒有任何資料(此表沒有PK, 最多就是一筆資料), 則提示如下訊息 :
#                                                      系統偵測到您還沒有設定本次Patch的所有Patch編號, 按下[確定]後, 系統會自動開啟adzi051來讓您設定
#                                       5.topstd簽出時馬上提醒 : 您是topstd, 請問是否要協助您進行設計資料的備份? 是:開啟adzp999, 否:繼續做原本的簽出動作
#                                       6.差異比對追單工具_支持行業追單
#                                       7. 簽出的檢查 : 若DGENV有錯誤, 則不可以簽出. 因為我們整個流程都沒有控管CUST, 所以若是CUST有錯誤, 則警告即可, 可以簽出.
#                                                         topstd : 鼎新與客戶 : CUST ="DIGIWIN", DGENV="s" ==> 這是鐵則
#                                                       非topstd : 鼎新 : CUST ="DIGIWIN", DGENV="s" 
#                                                                  客戶 : CUST ="客戶名稱", DGENV="c" : 包含這三個帳號也是如此 : tiptop,topman,topapp
# 170410-00061   : 20170410  by ernest: 1. 修改 adzp050 當下載模式為 4RP 時, 簽入不做任何判斷
# 170504-00039   : 20170504  by ernest  1."adz-00984" 改為 "adz-01194" 
#                                       2.下載成功不需要彈窗提示, 僅在status bar呈現即可. 但失敗還是要彈窗.
#                                       3.關鍵字查詢輸入完某一個作業編號後按Enter就查出來
#                                       4.效能改善
#                                       5.規格跟程式要同時簽出 #todo:20170518 by Hiko:暫時維持第0版才可以同時簽出規格與程式
#                                       6.在下載規格某一筆程式編號按右鍵可以預覽畫面
#                                       7.簽出程式時，adzp050 輸入需求單號後自動依需求單號上負責的程式帶出供簽出
#                            by Hiko  : 8.調整查詢相關畫面位置與多語言, 並將模組與類型下拉選單的說明移除, 僅保留值, 這樣畫面才會比較小.
#                                       9.在下載規格某一筆程式編號按右鍵可以預覽畫面
#                                       10.移除CALL sadzp060_4_ins_dzaq_t(lo_DZAF_T.*,lo_DZLU_T[li_dzlu_t].DZLU003,lo_DZLU_T[li_dzlu_t].DZLU006), 因為行業同步的門票是在Patch與匯入的時候就已經給了, 所以簽出行業程式不應該重新給這些資料, 會出亂子
#                                       11.找不到 .4gl.src 時, 從原始 4gl 上複製
#                : 20170317  by ernest: 1.暫時將 btn_view_sync 設為 non visible
# 170517-00046   : 20170517  by Hiko  : 1.客戶端用topstd簽出行業標準程式, 一律視為一般標準程式的開發, 不需要有"引用"功能.
#                                       2.建構類型下拉選項要區分SPEC與CODE.
# 170626-00037   : 20170626  by ernest: 1.只要是在行業環境下都可以去按(enabled), 然後開啟adzp640
#                                       2.將[行業同步]的按鈕說明改成[開啟行業同步工具], 
# 170725-00043   : 20170725  by ernest: 1.行業平台下載S/B類行業程式，tzx檔內的xxx.4gl.src及xxx.tap.src要抓對應的標準程式(參考dzas_t) 
#                                       2.行業平台下載S/B類行業程式，std_prog仍是=prog，與M類強制引用(參考gzzb_t)不同，也不需要產生tmc檔 
#                                       3.dzx檔的xxx.tap.src改成呼叫adzp110重產後抓新的
# 170411-00044   : 20170711  by ernest: 1.客戶端透過adzp050簽入後要執行解析,呼叫adzp056 (20170816 取消呼叫)
#                                       2.只有在客戶端或user name = topstd 才執行
# 170720-00034   : 20170720  by ernest: 1.下載的時候紀錄host name.
#                                       2.上傳檢查權限之後,先判斷上傳host name是否同上次的上傳紀錄:
#                                         Y:繼續上傳, 同時記錄上傳的host name.
#                                         N:判斷是否同下載紀錄:
#                                           Y:繼續上傳, 同時記錄上傳的host name.
#                                           N:提示訊息:系統偵測到...... 若現在上傳, 有可能會造成上一位修改者的程式被覆蓋..請問您是否要繼續上傳?
#                                       3.簽出時, 要將相關紀錄完全清空.
# 170802-00027   : 20170720  by ernest: 1.adzp050引用部份的資料加上 dzas_t
#                                       2.dzas_t只撈取 dzas002=S,F,Q類型的資料(20170814加入B類)
#                                       以下為aws模組不可客制程式代碼部份
#                                       3.將這些清單新增一項分類在系統分類碼(azzi600)中(分類碼編號268), adzp050 啟用時就可抓取資料過濾較不影響效能,
#                                         有新的程式就可以新增在其中, 進行過單及 Patch 後即時生效.        
#                                       4.DGENV= c 下須判斷在 dzaf_t 中是否有客制資訊, 若有, 則可以讓一般帳號簽出, 否則就只有 topstd 可以簽出,
#                                         DGENV= s 時不做此項過濾.
# 170905-00019   : 20170905  by ernest: 1.行業有一個需求, 就是在客戶環境(DGENV=c)簽出標準程式的時候, 請判斷 azzi051是否有設定行業程式插入的程式碼 : gzoj_t.gzoj001 = 標準程式編號 : 
#                                         若有,則提示:系統偵測到sub程式編號 在 azzi051 有設定行業程式插入的程式碼, 請確認您要修改的是標準sub或是行業sub. 請問您是否要繼續簽出?
# 170915-00007   : 20170915  by 02632 : 增加controlg
# 171121-00036   : 20171121  by 02160 : 1.新增FR功能控卡
#                                       2.設計器：簽出、下載程式段，若讀取「啟動FineReport功能(A-SYS-0070)」=Y才可以做簽出與下載，其餘不可執行此功能。
#                                         提示訊息(adz-01280)：無安裝FineReport,請勿執行或下載相關程式，需啟動FineReport功能請至「系統參數設定(azzs010)」設置。
# 171129-00026   : 20171129  by 02160 : 1.新增批次簽出入及下載功能按鈕以執行 adzp550
#                                       2.簽入規格執行 r.f 的時候, 程式代碼後面要多 tiptop
# 180117-00009   : 20180117  by 02160 : 1. 顯示 ALM資訊 的時候要多顯示使用者名稱, 電腦名稱及 IP
# 180306-00007   : 20180306  by 02160 : 1.修正 adzp050,adzp550 抓取dzlm_t的資料的時候要過濾 dzlm014=$ERPVER
# 180327-00002   : 20180327  by 02160 : 1.異動的時機點寫入記錄表，並提供查詢功能
# 180424-00038   : 20180424  by 02160 : 1.下載畫面增加過濾條件 :
#                                         a.僅顯現free style的程式清單.
#                                         b.僅顯現解開section的程式清單.
# 180418-00019   : 20180418   by 02160  : 1.修改 adzp050 及 adzp550 , 規則如下 :
#                                           [差異比對下載]產生tap.src的規則 : 在標準dzx/tap目錄下
#                                           a.若不存在標準tap.src, 則判斷是否存在標準tap : 若存在, 則將標準tap複製成tap.src, 若不存在, 則重新產生標準tap於$TEMPDIR目錄下, 更名成tap.src後, 移動到標準dzx/tap目錄下.
#                                           b.若存在標準tap.src就直接取得.
# 180427-00055   : 20180504   by 02160  : 1.支援產中也可以下載差異比對(adz-01360)
#                                         2.4RP 簽出時備份上一個版次的壓縮檔
# 180524-00003   : 20180524   by 02160  : 1.產生 tap.src 前先重產標準 tap
# 180530-00008   : 20180530   by 02160  : 1.增加一個功能  : 以新單簽出, 這是為了簡化小型管開單的功能.
#                                           (1) 此功能只在"客製環境"才出現, 產中看不見. 
#                                           (2) 當有啟動ALM, 則按下此功能會彈出adzp057, 一定要輸入註解才能簽出.
# 180604-00040   : 20180607   by 02160  : 1.在adzp050簽入功能呼叫adzp058
# 180613-00031   : 20180613   by 02160  : 1.下載的規格及程式檔備份份數增加 --> 參考 azzs010 的備份個數.
#                                         2.只要符合標準轉客制條件, 在勾選時, 就在MESSAGE列呈現紅色字(adz-01388) : aapp400的簽出會額外執行標準轉客製流程,花費時間比較長,請耐心等候.
#                                         3.Title移除TOPIND=sd資訊, 改呈現TOPALM=Y/N資訊.
#                                         4.不管TOPALM的情況, 只要是已經簽出, 就都要可以看得見, 並且都可以直接簽入.
#                                         5.標準轉客製失敗時, 要提醒使用者透過adzp063進行還原標準(adz-01390).
# 180704-00026   : 20180704   by 02160  : 1.恢復 過濾類型 的下拉選單顯示說明
# 180801-00013#2 : 20180801   by 02160  : 1.新增"產中4gl差異筆對"
# 180803-00013   : 20180803   by 02160  : 1.提供匯出清單功能功能.
#                                         2.free style剔除B類.
# 180913-00035   : 20180913   by 02160  : 1.呼叫 adzp400 時多傳入服務雲的登入帳密
#                                         2.已失效程式不可以簽出下載 
# 181129-00005   : 20181129   by 02160  : 1.新增 adzp460-列出关键表格空间及OS空间使用率
#                                         2.修改 adzp050在啟動時呼叫該程式, 若未達警告比率(90%)則不會自動顯示
# 181129-00034   : 20181129   by 02160  : 1.aws模組不可客制程式代碼部份(scc_code=268), 改為可以下載, 但不可以簽出客制
# 190115-00047   : 20190115   by 02160  : 1.修改 adzp050 加入在分類碼SCC="336"中有註記的程式無論在產中或是客戶端都不能看到,過單時一併過該 scc 碼
# 190116-00010   : 20190116   by 02160  : 1.在產中簽出主程式(M)子程式(S)開窗(Q)規格時判斷是否要簽出程式的訊息(adz-01557)
#                                         2.下載結束時區分是下載程式結束或是下載規格結束(adz-01555,adz-01556)
#                                         3.下載畫面目前是看不出來下載規格或程式, 麻煩請移除[DownloadType],只顯示[SPEC]或[CODE]即可, 這樣的改法影響最小
# 190116-00076   : 20190116   by 02160  : 1.adzp050呼叫服務雲新增progType參數(adzp050、adzp400)
#                                         2.adzp550新增 $TOPCHKOUT=N時，不可執行整批簽出入
# 190212-00037#1 : 20190227   by 02160  : 1.設計器簽出樣板要增加提示訊息，訊息(adz-01571)內容如下：憑證報表相關表頭表尾的調整請至「報表元件表頭表尾設定作業(azzi330)」中維護。
# 190325-00039   : 20190325   by 02160  : 1.新增[插入行業函式]功能 : 標準SUB在行業環境無法簽出,也不須簽出.
#                                         2.只在鼎新行業標準環境才可以看到此功能.
#                                         3.所在行業環境有設定 azzi052 的標準SUB才提供此下載功能,否則提示訊息 : 
#                                           (adz-01579)溫馨提示：請於azzi052設定標準SUB程式編號後再重新下載,謝謝.
#                                         4.下載程式副檔名tzf
# 190520-00006   : 20190520   by 02160  : 1. 在標準轉客制當下簽出規格時不可以同時簽出程式(做完要通知姵瑜更新聯碩)
#                                         2. 優化規格下載提示功能 : (若芸)adzp050 簽出規格時會顯示這個問我要不要一併簽出程式, 但卻要選兩次
# 190529-00028   : 20190530   by 02160  : 1.當設計器簽出程式及規格時，r.r adzp178 判斷是否為報表工具
# 190613-00006   : 20190613   by 02160  : 1.修改 adzp050 及 adzp550 當有存在於 dzbx_t 的程式則不顯示在畫面上, 但若該程式已經有客制, 則依然顯示
# 190618-00014   : 20190618   by 02160  : 1.下載畫面簽出規格時，查詢dzzc_t確認是否簽出規格是否存在簡易畫面，存在則提示"(adz-01593)程式存在簡易畫面設定，如有異動請同步調整簡易畫面規格"
#                                         2.mta加入about.xml，可記錄設計器所需相關資訊
# 190624-00011   : 20190620   by 02160  : 1.修正無法簽出行業別 SUB 的問題                           
# 200306-00006     20200306   by 02160    1.行業共性模組開發:
                                            簽出畫面控卡簽出，確認目前的登入者是否存在於表1內：
                                            N：表示產中同仁，規則照舊。
                                            Y：表示交付同仁，確認所要簽出的程式模組是否存在於表2內：
                                               Y：表示此程式可以讓交付同仁簽出開發。
                                               N：確認所要簽出的程式是否存在於表3內：
                                                  Y：表示此程式可以讓交付同仁簽出開發。
                                                  N：表示此程式不可以讓交付同仁簽出開發。
# 200215-00009   : 20200219   by 10553  : MSSQL Server相容性調整
# 200413-00022   : 20200413   by 02160  : 修正呼叫 adzp050_check_if_deliver_user_could_checkout 時, DGENV 必須為 s 且 user 不為 topstd 才進行呼叫
# PGS-02160      : 20200330   by 02160  : PostgreSQL 相容性調整
# 200928-xxxxx   : 20200928   by 02160  : 行業主機管控簽出模組
                                          1.行業主機只可以簽出 : ACR,ADB,ADE,AMH,AMM,APC,APR,ART,ASA,AST
                                          2.標準環境不可以簽出 : ASA
  201207-xxxxx   : 20201207   by 02160  : 行業主機 SUB 類的子程式要可以簽出名稱有 *_ux* 的程式                                            
# xxxxxx-yyyyy   : 20210421   by 02160  : 加入C/S檔案 md5sum 的判斷 
# xxxxxx-yyyyy   : 20210517   by 02160  : 檢核欲壓縮的檔案是否可寫入, 若不可寫入, 就有可能在上傳時就已經失敗
# 230109-00005#1 : 20230110   by 02160  : 新增支援 XR 報表
# 231002-00004#1 : 20230926   by 02160  : 1.gzze_t add adz-01785,adz-01786
#                                         2.gzze_t modify adz-01195,adz-00363
#                                         3.簽出規格的時候,在原本的簽出詢問訊息下方增加提醒         
# 240429-00011   : 20240321   by 02632  : 1.下載畫面精簡呈現.Key=SIMPLE
#                                         2.增加程式資訊.Key=PROG_INFO
#                                         3.簽出規格的時候,增加SQL被覆寫的提示.Key=OVERWRITE #20240709註解掉;20241021重新提醒.
#                                         #4.20240709還原訊息:調整訊息adz-00363:增加%4,%5,並調整[訊息類型]為'資訊'.
#                                         #5.20240409維持原本無版次的控制:[簽出規格同時簽出程式]的卡控:客製環境M/S規格不卡控.Key=FULL_CHKOUT
#                                         6.20240509改成過濾M/S. #只有M/S/F/Q才有規格.Key=SPEC_MSFQ
#                                         7.20240627:SIMPLE:程式清單直接過濾i/t/m類程式.同時過濾解開Section與Freestyle程式.Key=ITM
#                                         8.20241023不過濾清單:20240627:SIMPLE:僅顯示 非FreeStyle 或 非 解開Section 的程式清單.Key=NORMAL
# 241203-00006#1   20241203   by 02160  : 1.加入登入者語系的 tag 在標頭
#                                         2.在產中環境抑制 topstd 不能簽出任何程式(adz-01862)
# 241227-00001#1   20241227   by 02160  : 1.adzp050已經轉客制的規格在簽出時將原來的錯誤訊息改為新的 : adz-00420 --> adz-01864
# 250213-00008#1   20250213   by 02431  : adzp050卡控不允許輸入含單引號資料,修正下载程式界面输入含单引号例如s_asft335'，回車就会闪退或者报错
}
#執行程式語法
#1.程式:r.r adzp050 dir 'c:\\tt\\' CODE
#2.規格:r.r adzp050 dir 'c:\\tt\\' SPEC
#3.4RP :r.r adzp050 dir 'c:\\tt\\' 4RP
#4.更新基礎資料:r.r adzp050 TT DIR 'c:\\tt\\'
#5.4RP :r.r adzp050 dir 'c:\\tt\\' XR


&include "../4gl/sadzp000_mcr.inc"

IMPORT OS
IMPORT XML
IMPORT security
IMPORT util  #180327-00002

SCHEMA ds

GLOBALS "../../cfg/top_global.inc"

GLOBALS
  DEFINE g_patch_mode LIKE TYPE_T.CHR1 
  DEFINE gb_diff_download      BOOLEAN #170208-00008  
  DEFINE gb_pc_diff_download   BOOLEAN #180801-00013#2
  DEFINE gs_cloud_login_name   STRING #180913-00035
  DEFINE gs_cloud_login_passwd STRING #180913-00035
  DEFINE gs_download_type      STRING #190116-00076
  DEFINE gs_xp_lang            STRING #230109-00005#1 
END GLOBALS

&include "../4gl/sadzp000_cnst.inc" 
&include "../4gl/sadzp200_cnst.inc" 
&include "../4gl/sadzp050_cnst.inc"  

CONSTANT cs_top_module_name     STRING = "TOP"
CONSTANT cs_download_str        STRING = "Download finished"
CONSTANT cs_default_client_path STRING = "c:\\tt\\"
CONSTANT cs_adzp050_env_file    STRING = "adzp050_env.xml"
CONSTANT cs_focus_on_program    STRING = "PROGRAM" #161027-00001
CONSTANT cs_focus_on_demand     STRING = "DEMAND"  #161027-00001
CONSTANT cs_client_msg_na       STRING = "N/A"     #180117-00009
CONSTANT cs_indsd_ux            STRING = "ux"      #200928-xxxxx

#180530-00008 begin
CONSTANT 
  cs_tag_accept STRING = "[ACCEPT]", 
  cs_tag_cancel STRING = "[CANCEL]",
  cs_tag_req_no STRING = "[REQ_NO]",
  cs_tag_seq_no STRING = "[SEQ_NO]", 
  cs_topman_user_name STRING = "topman",
  cs_topapp_user_name STRING = "topapp"
#180530-00008 end

&include "../4gl/sadzp000_type.inc" 
&include "../4gl/sadzp050_type.inc"  
&include "../4gl/sadzp060_type.inc"  
#170720-00034 begin
&include "../4gl/adzp080_type.inc"
#170720-00034 end
&include "../4gl/sadzp200_type.inc" 
#180327-00002 begin
&include "../4gl/adzp058_type.inc"
#180327-00002 end

PRIVATE TYPE T_PARAMETER RECORD
               p_PARAM1   STRING, 
               p_PARAM2   STRING, 
               p_PARAM3   STRING, 
               p_PARAM4   STRING,
               p_PARAM5   STRING, #180913-00035
               p_PARAM6   STRING, #180913-00035
               p_PARAM7   STRING  #SIMPLE:執行範例:r.r adzp050 DIR 'C:\T100_Workspace\18-3\\' SPEC '' '' '' Y
             END RECORD

PRIVATE TYPE T_PROGRAM_TYPE RECORD
               temp_ver   VARCHAR(10), 
               temp_type  VARCHAR(10),
               temp_name  VARCHAR(50)
             END RECORD

PRIVATE TYPE T_PROG_LIST RECORD
               row_num          INTEGER, 
               new_record       VARCHAR(02),  --COL01 
               prog_selected    VARCHAR(02),
               auto_start       VARCHAR(02),
               industry_type    VARCHAR(10),   
               module_name      VARCHAR(50),  --COL05
               cust_module_name VARCHAR(50),  --COL05
               spec_type        VARCHAR(02),  
               prog_name        VARCHAR(1024),
               prog_desc        VARCHAR(4000),
               include_ui       VARCHAR(02),
               version          INTEGER,  --COL10
               sd_ver           INTEGER,
               sd_read_write    VARCHAR(02),
               pg_ver           INTEGER,
               pg_read_write    VARCHAR(02),
               progress         INTEGER,      --COL15
               identity         VARCHAR(10),
               origin_prog      VARCHAR(50),
               origin_module    VARCHAR(50),  --COL20
               origin_spec_type VARCHAR(50),  --COL20
               origin_sd_ver    INTEGER,
               origin_pg_ver    INTEGER,
               origin_identity  VARCHAR(10),   
               merge_code       VARCHAR(02),
               sync_code        VARCHAR(02) #161027-00001
             END RECORD

PRIVATE TYPE T_PROG_LIST_COLOR RECORD
               row_num         STRING,
               new_record      STRING,
               prog_selected   STRING,
               auto_start      STRING,
               industry_type   STRING,
               module_name     STRING,
               cust_module_name STRING,  --COL05
               spec_type       STRING,
               prog_name       STRING,
               prog_desc       STRING,
               include_ui      STRING,
               version         STRING,
               sd_ver          STRING,
               sd_read_write   STRING,
               pg_ver          STRING,
               pg_read_write   STRING,
               progress        STRING,
               identity        STRING,
               origin_prog     STRING, 
               origin_module   STRING,
               origin_spec_type STRING,  --COL20
               origin_sd_ver   STRING, 
               origin_pg_ver   STRING, 
               origin_identity STRING,
               merge_code      STRING
             END RECORD

PRIVATE TYPE T_ALM_LIST RECORD
               row_num       INTEGER, 
               new_record    VARCHAR(02), 
               prog_selected VARCHAR(02),
               auto_start    VARCHAR(02),
               industry_type VARCHAR(10),   
               module_name   VARCHAR(50),
               spec_type     VARCHAR(02),  
               prog_name     VARCHAR(1024),
               prog_desc     VARCHAR(4000),
               include_ui    VARCHAR(02),
               version       INTEGER,
               sd_ver        INTEGER,
               sd_read_write VARCHAR(02),
               pg_ver        INTEGER,
               pg_read_write VARCHAR(02),
               progress      INTEGER,
               identity      VARCHAR(10),
               origin_prog   VARCHAR(50),
               origin_module VARCHAR(50),
               origin_spec_type VARCHAR(02),  
               origin_sd_ver    INTEGER,
               origin_pg_ver    INTEGER,
               origin_identity  VARCHAR(2), -- 使用標示(S/C)
               DZLM012	        VARCHAR(20),  -- 需求單號
               DZLM013	        VARCHAR(10),  -- 產品代號
               DZLM014	        VARCHAR(10),  -- 產品版本
               DZLM015	        INTEGER,      -- 作業項次
               DZLM018          VARCHAR(40),  -- SD GUID
               DZLM019          VARCHAR(40),  -- PR GUID
               DZLM020          VARCHAR(1),   -- SD 已下載
               DZLM021          VARCHAR(1),   -- PR 已下載
               merge_code       VARCHAR(02), #161027-00001
               sync_code        VARCHAR(02)  #161027-00001
             END RECORD

PRIVATE TYPE T_ALM_LIST_COLOR RECORD
               row_num       STRING,
               new_record    STRING,
               prog_selected STRING,
               auto_start    STRING,
               industry_type STRING,
               module_name   STRING,
               spec_type     STRING,
               prog_name     STRING,
               prog_desc     STRING,
               include_ui    STRING,
               version       STRING,
               sd_ver        STRING,
               sd_read_write STRING,
               pg_ver        STRING,
               pg_read_write STRING,
               progress      STRING,
               identity      STRING,
               origin_prog   STRING, 
               origin_module STRING,
               origin_spec_type STRING,  
               origin_sd_ver STRING, 
               origin_pg_ver STRING,
               origin_identity  STRING,
               DZLM012	     STRING,
               DZLM013	     STRING,
               DZLM014	     STRING,
               DZLM015	     STRING,
               DZLM018       STRING,
               DZLM019       STRING,
               DZLM020       STRING,
               DZLM021       STRING
             END RECORD             

PRIVATE TYPE T_BACKUP_DESIGN_DATA_INTF RECORD
               BDDI_S_spec_type     STRING,
               BDDI_S_file_name     STRING,
               BDDI_S_module_name   STRING,
               BDDI_S_identity      STRING,
               BDDI_S_module_path   STRING,
               BDDI_S_lang          STRING,
               BDDI_S_download_type STRING,
               BDDI_S_erpalm        STRING,
               BDDI_B_readonly      BOOLEAN,
               BDDI_B_run_alm       BOOLEAN,
               BDDI_S_version       STRING,
               BDDI_S_dgenv         STRING,
               BDDI_O_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R
             END RECORD 

PRIVATE TYPE T_BACKUP_DESIGN_DATA_RET RECORD
               BDDR_B_result        BOOLEAN,
               BDDR_S_src_path      STRING,
               BDDR_S_file_name     STRING,
               BDDR_S_download_type STRING
             END RECORD    

#161027-00001 begin 
PRIVATE TYPE T_MERGE_SYNC_PARA RECORD 
               msp_prog_name    VARCHAR(1024),
               msp_prog_desc    VARCHAR(2048),
               msp_module_name  VARCHAR(50),
               msp_spec_type    VARCHAR(02),  
               msp_dgenv        VARCHAR(10),
               msp_version      INTEGER,     -- 161028-00001
               msp_sd_ver       INTEGER,     -- 161028-00001
               msp_pr_ver       INTEGER,     -- 161028-00001
               msp_identity     VARCHAR(10), -- 161028-00001
               msp_merge_code   VARCHAR(01), -- 170307-00058 
               msp_sync_code    VARCHAR(01)  -- 170307-00058
             END RECORD 
#161027-00001 end 

#180117-00009 begin
PRIVATE TYPE T_DOWNLOAD_CLIENT_INFO RECORD 
               dci_computer_name   VARCHAR(1024),
               dci_user_name       VARCHAR(1024),
               dci_IP              VARCHAR(100),
               dci_rdp_client_name VARCHAR(1024),
               dci_mod_date_time   VARCHAR(60)
             END RECORD 
#180117-00009 end

#180803-00013 begin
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

DEFINE m_prog_list DYNAMIC ARRAY OF T_PROG_LIST   

DEFINE m_demand_list DYNAMIC ARRAY OF T_ALM_LIST   
DEFINE m_demand_list_color DYNAMIC ARRAY OF T_ALM_LIST_COLOR
   
DEFINE ms_client_path STRING #Client Path

DEFINE mi_spend_time DATETIME HOUR TO FRACTION(5)

DEFINE ms_lang            STRING
DEFINE ms_user            STRING
DEFINE ms_user_name       STRING
DEFINE ms_erpalm          STRING
DEFINE ms_topind          STRING  #160504-00002
DEFINE ms_indsd           STRING  #200928-xxxxx
DEFINE ms_DGENV           STRING 
DEFINE ms_CUST            STRING  #170307-00058 
DEFINE mb_is_cust         BOOLEAN #170307-00058 
DEFINE mb_debug           BOOLEAN
DEFINE mb_customize       BOOLEAN 
DEFINE ms_debug_message   STRING
DEFINE mb_download_all    BOOLEAN
DEFINE ms_download_type   STRING
DEFINE ms_simple_view     STRING #SIMPLE
DEFINE mb_show_simple_chk BOOLEAN #SIMPLE:為了向下相容,判斷是否要顯示'精簡畫面'的選項.
DEFINE ms_running_process STRING
DEFINE ms_view_mergeable  STRING 
DEFINE ms_view_checkout   STRING  #20151221 by elena
DEFINE ms_modulefolder    STRING  #20151231 by elena
DEFINE ms_env_dir         STRING  #xxxxxx-xxxxx 
DEFINE ms_cursor_focus_on STRING  #161027-00001
DEFINE ms_view_std_to_cust STRING #161028-00001

DEFINE ms_unlock_session  STRING #180424-00038
DEFINE ms_turn_freestyle  STRING #180424-00038

DEFINE ms_dzaf_t_o_view STRING
DEFINE ms_dzaf_t_s_view STRING
DEFINE ms_dzaf_t_c_view STRING
DEFINE ms_gzzj_t_view   STRING
DEFINE ms_exclude_module STRING
DEFINE ms_program_list  STRING #170504-00039

DEFINE ms_search STRING 
DEFINE ms_erpver STRING  #180306-00007

DEFINE mo_template_list   DYNAMIC ARRAY OF T_TEMPLATE_LIST_R
DEFINE mb_result          BOOLEAN
DEFINE ms_enable_checkout STRING

DEFINE mb_enable_checkout_lib BOOLEAN 
DEFINE mb_enable_checkout_fr  BOOLEAN #171121-00036  
DEFINE mb_new_check_out BOOLEAN #180530-00008
DEFINE ms_prog_backup_nums STRING #180613-00031
DEFINE mb_adzp400_exists  BOOLEAN #180801-00013#2 
DEFINE mb_cloud_account_exists  BOOLEAN #180913-00035

DEFINE mb_adzp460_exist BOOLEAN #181129-00005

DEFINE mo_PARAMETER        T_PARAMETER
DEFINE mb_initial_run      BOOLEAN #170124-00031
DEFINE mb_std_sub_ins_ind  BOOLEAN #190325-00039
DEFINE mb_prod_center      BOOLEAN #241203-00006#1 

MAIN
  CALL adzp050_initialize()
  CALL adzp050_initial_form()
  CALL adzp050_start()
  CALL adzp050_finalize(FALSE) #241203-00006
END MAIN

FUNCTION adzp050_initialize()
DEFINE
  ls_separator           STRING,
  ls_enable_checkout_lib STRING,
  ls_enable_checkout_fr  STRING, #171121-00036
  lb_result              BOOLEAN, #161027-00001
  ls_result              STRING,
  ls_prog_name           STRING #180801-00013#2

  OPTIONS INPUT WRAP

  LET mo_PARAMETER.p_PARAM1 = NVL(ARG_VAL(2),"DIR") #DIR
  LET mo_PARAMETER.p_PARAM2 = NVL(ARG_VAL(3),cs_default_client_path) #Client Path
  LET mo_PARAMETER.p_PARAM3 = ARG_VAL(4) #SPEC or CODE
  LET mo_PARAMETER.p_PARAM4 = ARG_VAL(5) #SPEC or CODE
  LET mo_PARAMETER.p_PARAM5 = ARG_VAL(6) #Cloud login name   #180913-00035
  LET mo_PARAMETER.p_PARAM6 = ARG_VAL(7) #Cloud login passwd #180913-00035
  LET mo_PARAMETER.p_PARAM7 = ARG_VAL(8) #SIMPLE

  LET ls_separator = os.Path.separator()
  LET mb_cloud_account_exists = FALSE #180913-00035
  
  #決定下載時的路徑
  CASE
    WHEN (mo_PARAMETER.p_PARAM1.toUpperCase() = "DIR")
      LET ms_client_path   = mo_PARAMETER.p_PARAM2
      LET ms_download_type = NVL(mo_PARAMETER.p_PARAM3,cs_download_type_spec)
      IF ms_download_type = cs_download_type_xrp THEN #230109-00005#1
        LET ms_search = mo_PARAMETER.p_PARAM4 #230109-00005#1
      ELSE
        LET gs_cloud_login_name   = mo_PARAMETER.p_PARAM4 #Cloud login name   #180913-00035
        LET gs_cloud_login_passwd = mo_PARAMETER.p_PARAM5 #Cloud login passwd #180913-00035
      END IF  
      LET ms_simple_view = mo_PARAMETER.p_PARAM6 #SIMPLE
    WHEN (mo_PARAMETER.p_PARAM2.toUpperCase() = "DIR")
      LET ms_client_path   = mo_PARAMETER.p_PARAM3
      LET ms_download_type = NVL(mo_PARAMETER.p_PARAM4,cs_download_type_spec)
      IF ms_download_type = cs_download_type_xrp THEN #230109-00005#1
        LET ms_search = mo_PARAMETER.p_PARAM5 #230109-00005#1
      ELSE
        LET gs_cloud_login_name   = mo_PARAMETER.p_PARAM5 #Cloud login name   #180913-00035
        LET gs_cloud_login_passwd = mo_PARAMETER.p_PARAM6 #Cloud login passwd #180913-00035
      END IF  
      LET ms_simple_view = mo_PARAMETER.p_PARAM7 #SIMPLE
    OTHERWISE
      LET ms_client_path   = cs_default_client_path 
  END CASE  
  LET gs_download_type = ms_download_type #190116-00076
  
  #SIMPLE -s : 不是規格的話,一率是標準畫面.
  IF ms_download_type<>cs_download_type_spec THEN
    LET ms_simple_view = "N"
  END IF

  #SIMPLE -d
  LET mb_show_simple_chk = IIF(NVL(ms_simple_view,"N") == 'Y',TRUE,FALSE) #SIMPLE

  #180913-00035 begin
  IF gs_cloud_login_name.trim() IS NOT NULL THEN
    LET mb_cloud_account_exists = TRUE 
  END IF
  #180913-00035 end

  #依模組進行系統初始化設定(系統設定)
  CALL cl_tool_init()

  LET ms_lang = NVL(g_lang,cs_default_lang)
  LET gs_xp_lang = NVL(NVL(mo_PARAMETER.p_PARAM6,mo_PARAMETER.p_PARAM5),ms_lang)  #230109-00005#1 for XP自選語系
  
  LET ms_user      = g_account --g_user 
  LET ms_user_name = g_account --FGL_GETENV("USER") -- 20160412 
  LET ms_erpver    = NVL(NVL(FGL_GETENV("ERPVER_ALM"),FGL_GETENV("ERPVER")),"1.0") #180306-00007 #PGS-02160

  #241203-00006#1 begin
  LET mb_prod_center = adzp050_check_if_prod_center() 
  IF mb_prod_center AND (ms_user = cs_topstd_user_name) THEN 
    CALL sadzp000_msg_show_error("adz-01862", "adz-01862", "|", 1)
    CALL adzp050_finalize(TRUE) 
  END IF
  #241203-00006#1 end
  
  #系統是否允許LIB相關資源被簽出
  CALL cl_get_para("","","A-SYS-0040") RETURNING ls_enable_checkout_lib
  LET mb_enable_checkout_lib = IIF(NVL(ls_enable_checkout_lib,"N") == 'Y',TRUE,FALSE)

  #171121-00036 begin
  #系統是否允許FineReport被簽出
  CALL cl_get_para("","","A-SYS-0070") RETURNING ls_enable_checkout_fr
  LET mb_enable_checkout_fr = IIF(NVL(ls_enable_checkout_fr,"N") == 'Y',TRUE,FALSE)
  #171121-00036 end

  #180613-00031 begin
  #下載的規格及程式檔備份數量
  CALL cl_get_para("","","A-SYS-0031") RETURNING ms_prog_backup_nums
  #180613-00031 end

  #設定不被看見的模組
  LET ms_exclude_module = "'ADZ'"
  
  #抓系統參數
  CALL FGL_GETENV("TOPCHKOUT") RETURNING ms_enable_checkout
  CALL FGL_GETENV("TOPALM")    RETURNING ms_erpalm
  CALL FGL_GETENV("TOPIND")    RETURNING ms_topind #160504-00002
  CALL FGL_GETENV("INDSD")     RETURNING ms_indsd  #200928-xxxxx

  LET ms_topind= NVL(NVL(ms_indsd,ms_topind),cs_industry_type_standard) #200928-xxxxx

  LET ms_DGENV = FGL_GETENV("DGENV") 
  LET ms_CUST  = FGL_GETENV("CUST") #170307-00058
  
  LET mb_customize = IIF(ms_DGENV==cs_dgenv_customize,TRUE,FALSE)

  #xxxxxx-xxxxx begin
  #CALL adzp050_gen_environment_path() RETURNING ms_env_dir
  #CALL adzp050_set_environment_xml_file(ms_env_dir,ms_client_path) RETURNING lb_result  
  #CALL adzp050_get_environment_xml_file(ms_env_dir,ms_client_path) RETURNING lb_result  
  #xxxxxx-xxxxx end

  IF (mo_PARAMETER.p_PARAM1.toUpperCase() <> "TT" AND 
      mo_PARAMETER.p_PARAM1.toUpperCase() <> "T100" AND 
      mo_PARAMETER.p_PARAM1.toUpperCase() <> "XR") THEN #230109-00005#1 
      
    #180801-00013#2 begin
    LET ls_prog_name = "adzp400"
    CALL sadzp050_zip_check_program_exists(ls_prog_name) RETURNING mb_adzp400_exists
    #180801-00013#2 end  

    #181129-00005
    LET ls_prog_name = "adzp460"
    CALL sadzp050_zip_check_program_exists(ls_prog_name) RETURNING mb_adzp460_exist
    IF mb_adzp460_exist THEN 
      CALL adzp050_check_working_space_valid()
    END IF
    #181129-00005
    
  END IF #230109-00005#1 

  #CALL sadzp050_zip_create_client_necessary() RETURNING lb_result #20210421
  #CALL sadzp050_zip_get_client_file_md5sum("c:\\t100temp\\md5sum.exe") RETURNING ls_result #20210421 test 
END FUNCTION

FUNCTION adzp050_initial_form()
DEFINE
  ls_separator STRING,
  ls_erp_path  STRING #20170510  
#Being:20150414 by Hiko
DEFINE lw_window   ui.Window,
       lf_form     ui.Form,
       ls_cfg_path STRING,
       ls_4st_path STRING,
       ls_img_path STRING,
       ls_combobox ui.Combobox,
       ls_combobox_text STRING
#End:20150414 by Hiko
#170504-00039 begin
DEFINE lo_window   ui.Window,
       lo_form     ui.Form
#170504-00039 end
  
  LET ls_separator = os.Path.separator()
  
  IF (mo_PARAMETER.p_PARAM1.toUpperCase() <> "TT" AND 
      mo_PARAMETER.p_PARAM1.toUpperCase() <> "T100" AND 
      mo_PARAMETER.p_PARAM1.toUpperCase() <> "XR") THEN #230109-00005#1
  
    CLOSE WINDOW SCREEN
    
    OPEN WINDOW w_adzp050 WITH FORM cl_ap_formpath("ADZ","adzp050")
    CURRENT WINDOW IS w_adzp050
 
    #Begin:20150414 by Hiko
    #瀏覽頁簽資料初始化
    #CALL cl_ui_init()

    CALL adzp050_set_window_title(ms_download_type) #這裡不能呼叫cl_ui_wintitle(1),要不然判斷不出來是哪種類型的下載

    CALL cl_load_4ad_interface(NULL)
    
    LET lw_window = ui.Window.getCurrent()
    LET ls_img_path = os.Path.join(os.Path.join(FGL_GETENV("RES"), "img"), "ui")
    CALL lw_window.setImage(os.Path.join(os.Path.join(ls_img_path, "logo"), "dsc_logo.ico"))
    
    LET ls_cfg_path = os.Path.join(FGL_GETENV("ERP"), "cfg")
    LET ls_4st_path = os.Path.join(os.Path.join(os.Path.join(ls_cfg_path, "4st"), g_lang), "designer.4st")
    CALL ui.Interface.loadStyles(ls_4st_path)
    #End:20150414 by Hiko

    CALL ui.Dialog.setDefaultUnbuffered(TRUE)

    IF mo_PARAMETER.p_PARAM1.toUpperCase() = "DEBUG" THEN
      CALL adzp050_set_debug_mode(TRUE)
    ELSE  
      CALL adzp050_set_debug_mode(FALSE)
    END IF

    #170504-00039 begin    
    TRY 
      LET lo_window = ui.Window.getCurrent()
      LET lo_form = lo_window.getForm()
      CALL FGL_GETENV(cs_erp_path) RETURNING ls_erp_path
      #CALL ui.Interface.loadStyles(ls_erp_path||ls_separator||"cfg"||ls_separator||"4st"||ls_separator||"adzp050")
      #CALL ui.Interface.loadActionDefaults(ls_erp_path||ls_separator||"adz"||ls_separator||"4ad"||ls_separator||ms_lang||ls_separator||"adzp050")
      CALL lo_form.loadActionDefaults(ls_erp_path||ls_separator||"adz"||ls_separator||"4ad"||ls_separator||ms_lang||ls_separator||"adzp050")
    CATCH 
    END TRY  
    #170504-00039 end    
    
    CALL adzp050_set_customize_visible(mb_customize) #161027-00001
    CALL adzp050_set_alm_element_visible(NULL)
    CALL adzp050_refill_combobox(mb_customize,ms_lang)
    CALL adzp050_set_virtual_view()
  END IF
  
END FUNCTION 


FUNCTION adzp050_start()
DEFINE
  lo_win           ui.Window,
  ls_module        STRING,
  ls_exec_type     STRING,
  ls_module_name   STRING,
  ls_client_path   STRING,
  ls_temp_path     STRING,
  lo_prog_list     DYNAMIC ARRAY OF T_PROG_LIST,
  lo_demand_list   DYNAMIC ARRAY OF T_ALM_LIST,
  lo_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  lo_check_out_owner_list DYNAMIC ARRAY OF T_CHECK_OUT_OWNER_LIST,
  ls_current_item  STRING, 
  ls_top_env       STRING,
  li_arr_curr      INTEGER,
  ls_chk_spec_type STRING,
  ls_get_last_ver  STRING,
  ls_enable_alm    STRING,
  ls_enable_customize STRING,
  lb_download_all     BOOLEAN,
  li_index            INTEGER,
  ls_download_type    STRING,
  ls_sql              STRING,
  ls_separator        STRING,
  lb_selected         BOOLEAN,
  lb_joined           BOOLEAN, #190520-00006  
  ls_err_code         STRING,
  ls_err_msg          STRING, 
  lb_result           BOOLEAN,
  ls_result           STRING, #160504-00002
  ls_res_code         STRING, #160504-00002
  ls_prog_name        STRING,
  ls_spec_type        STRING,
  ls_dgenv            STRING,
  ls_message          STRING,
  lbl_messages        STRING, #190212-00037#1 
  ls_command          STRING,
  lb_return           STRING,
  ls_retmsg           STRING,  
  lb_full_check_out   BOOLEAN,
  lb_hide_full_check_out  BOOLEAN,    
  lb_hide_check_out       BOOLEAN,
  lo_DZAF_T               T_DZAF_T,
  lb_if_check_out         BOOLEAN,
  lb_if_std_check_out     BOOLEAN,
  li_check_in_cnt         INTEGER,
  li_check_out_cnt        INTEGER,
  li_uncheck_out_cnt      INTEGER,
  li_check_out_owner_list INTEGER,
  lo_curr_window          ui.Window,
  lo_curr_form            ui.Form,
  ls_check_out_owner_list STRING,  
  lo_program_info         T_PROGRAM_INFO,
  ls_combobox             ui.Combobox,
  ls_combobox_text        STRING,
  lo_USER_INFO            T_USER_INFO, #160504-00002
  lo_release_DZLM_T       T_DZLM_T, #160504-00002
  lb_topstd_check_out     BOOLEAN,  #160420-00014 by ernest
  li_cnt                  INTEGER,  #20160304 by elena
  li_release_cnt          INTEGER,  #160504-00002
  li_release_index        INTEGER,  #160504-00002
  ls_role                 STRING,   #160504-00002
  ls_industry_type        STRING,   #161027-00001
  ls_identity             STRING,   #161028-00001 
  lb_success              BOOLEAN,  #161028-00001 
  ls_merge_patch_no       STRING, #170307-00058
  ls_sync_request_no      STRING, #170307-00058
  ls_request_head         STRING, #170504-00039
  ls_request_tail         STRING, #170504-00039
  ls_preview_log          STRING, #170504-00039
  ls_guid                 STRING, #170504-00039
  lb_dzlu_result          BOOLEAN, #170504-00039
  li_step                 INTEGER, #170504-00039 
  ls_client_info          STRING, #180117-00009  
  ls_sd_ver               STRING, #180117-00009  
  ls_pr_ver               STRING, #180117-00009  
  ls_msg_code             STRING, #190116-00010
  lb_template             BOOLEAN, #230109-00005#1
  ls_opencc_ver           STRING, #230109-00005#1
  ls_free_desc            STRING, #231002-00004#1
  ls_sec_desc             STRING, #231002-00004#1
  lo_DZLU_T               DYNAMIC ARRAY OF T_DZLU_T, #170504-00039 
  lo_check_out_owner      T_CHECK_OUT_OWNER_LIST, #160504-00002
  lo_mark_info            T_MARK_INFORMATION,  #160504-00002
  lo_MERGE_SYNC_PARA      T_MERGE_SYNC_PARA, #161027-00001 
  lb_hide_batch_check_out BOOLEAN, #SIMPLE
  ls_prog_info            STRING,  #PROG_INFO
  ls_overwritten          STRING,  #OVERWRITE
  #lb_spec_code_has_ver    BOOLEAN, #FULL_CHKOUT : 20240409 mark
  #li_m                    SMALLINT #FULL_CHKOUT : 20240409 mark
  ls_replace              STRING  #250213-00008#1

  LET ls_temp_path = FGL_GETENV("TEMPDIR")
  LET ls_separator = os.Path.separator()

  LET ls_client_path = ms_client_path
  LET ls_get_last_ver = "Y"
  LET lb_full_check_out = FALSE
  LET mb_new_check_out = FALSE #180530-00008
  LET gb_diff_download = FALSE #170208-00008
  LET gb_pc_diff_download = FALSE #180801-00013#2

  LET lo_curr_window = ui.Window.getCurrent()
  LET lo_curr_form   = lo_curr_window.getForm()

  CASE 
    WHEN ((mo_PARAMETER.p_PARAM1.toUpperCase() = "TT") OR (mo_PARAMETER.p_PARAM1.toUpperCase() = "T100")) 
      CALL adzp050_download_designer_pack(mo_PARAMETER.p_PARAM1.toUpperCase(),ls_module_name,ls_temp_path||ls_separator,ls_client_path) RETURNING lb_result
      IF NOT lb_result THEN
        LET ls_err_code = "adz-00124"
        LET ls_err_msg  = "|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
        DISPLAY "[Failed]",ui.Interface.getName()
      ELSE  
        DISPLAY "[Complete]",ui.Interface.getName()
      END IF

    #230109-00005#1 begin  
    WHEN (mo_PARAMETER.p_PARAM1.toUpperCase() = "XR") 
      CALL adzp050_download_xr_pack(mo_PARAMETER.p_PARAM1.toUpperCase(),ls_module_name,ls_temp_path||ls_separator,ls_client_path) RETURNING lb_result
      IF NOT lb_result THEN
        LET ls_err_code = "adz-00124"
        LET ls_err_msg  = "|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
        DISPLAY "[Failed]",ui.Interface.getName()
      ELSE  
        DISPLAY "[Complete]",ui.Interface.getName()
      END IF
    #230109-00005#1 end  
      
    WHEN (mo_PARAMETER.p_PARAM1.toUpperCase() = "DEBUG") OR (mo_PARAMETER.p_PARAM1.toUpperCase() = "DIR")
      DIALOG ATTRIBUTES(UNBUFFERED)

        INPUT ARRAY lo_demand_list FROM sr_demand_list.* ATTRIBUTE(WITHOUT DEFAULTS)
          BEFORE ROW
            MESSAGE ""
            LET mb_new_check_out = FALSE #180530-00008
            LET li_arr_curr = ARR_CURR()
            IF (ms_user_name = cs_topstd_user_name) THEN
              CALL lo_curr_form.setElementHidden("btn_recall",TRUE)
            ELSE   
              #CALL lo_curr_form.setElementHidden("btn_recall",FALSE)
              #CALL lo_curr_form.setElementHidden("btn_recall",IIF(mb_debug,FALSE,TRUE)) #2015.01.16 改為全面隱藏   #20160304 mark by elena
              CALL lo_curr_form.setElementHidden("btn_recall",FALSE)   #20160304 by elena
            END IF 

            #161027-00001 begin
            #已經客制過且都沒有簽出才能作Merge or Sync
            LET lo_program_info.pi_DESC   = lo_demand_list[li_arr_curr].prog_desc
            LET lo_program_info.pi_TYPE   = lo_demand_list[li_arr_curr].spec_type
            #標準程式是否已簽出
            LET lo_program_info.pi_NAME   = lo_demand_list[li_arr_curr].origin_prog
            LET lo_program_info.pi_MODULE = lo_demand_list[li_arr_curr].origin_module
            CALL sadzp200_alm_check_item_if_exist(lo_program_info.*,cs_user_role_all) RETURNING lb_if_std_check_out
            
            #行業別判斷是否可Sync
            IF (lo_demand_list[li_arr_curr].spec_type = "M") AND
               ((ms_user_name <> cs_topstd_user_name) AND (NOT mb_customize)) AND
               --(NOT adzp050_check_dzaq_if_synced(lo_demand_list[li_arr_curr].prog_name)) AND -- 170307-00058
               --(NOT lb_if_std_check_out) AND -- 170307-00058 
               (ms_topind <> cs_industry_type_standard) AND
               (lo_demand_list[li_arr_curr].identity = cs_dgenv_standard) THEN  
              CALL lo_curr_form.setElementHidden("btn_sync",FALSE)
              CALL lo_curr_form.setElementHidden("btn_view_sync",TRUE)  #to_do FALSE
            ELSE            
              CALL lo_curr_form.setElementHidden("btn_sync",TRUE)
              CALL lo_curr_form.setElementHidden("btn_view_sync",TRUE)
            END IF
            
            #標準判斷可否 Merge
            IF (lo_demand_list[li_arr_curr].spec_type <> "G") AND
               (lo_demand_list[li_arr_curr].spec_type <> "K") AND --230109-00005#1
               (lo_demand_list[li_arr_curr].spec_type <> "X") AND
               --(lo_demand_list[li_arr_curr].merge_code = "N") AND --170307-00058 
               ((ms_user_name <> cs_topstd_user_name) AND mb_customize) AND 
               (lo_demand_list[li_arr_curr].identity = cs_dgenv_customize) THEN
              CALL lo_curr_form.setElementHidden("btn_merge",FALSE)
            ELSE
              CALL lo_curr_form.setElementHidden("btn_merge",TRUE)
            END IF 
            #161027-00001 end
            -- 161028-00001 begin
            #IF (ms_user_name <> cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_customize) AND
            IF ((ms_user_name = cs_topstd_user_name) OR (ms_DGENV = cs_dgenv_customize)) AND
               sadzp050_zip_get_if_standard_to_customize(lo_demand_list[li_arr_curr].prog_name) THEN
              CALL lo_curr_form.setElementHidden("btn_download_standard",FALSE)
            ELSE  
              CALL lo_curr_form.setElementHidden("btn_download_standard",TRUE)
            END IF
            -- 161028-00001 end
            #170208-00008 begin
            IF (((ms_topind <> cs_industry_type_standard) OR (ms_DGENV = cs_dgenv_customize) OR (ms_user_name = cs_topstd_user_name) OR ((ms_DGENV = cs_dgenv_standard) AND (ms_user_name <> cs_topstd_user_name))) AND (ms_download_type = cs_download_type_code)) THEN #180427-00055 add
            #IF (((ms_topind <> cs_industry_type_standard) OR (ms_DGENV = cs_dgenv_customize) OR (ms_user_name = cs_topstd_user_name)) AND (ms_download_type = cs_download_type_code)) THEN #180427-00055 mark
              CALL lo_curr_form.setElementHidden("btn_diff_download",FALSE)
            ELSE 
              CALL lo_curr_form.setElementHidden("btn_diff_download",TRUE)
            END IF          
            #170208-00008 end

            #180801-00013#2 begin
            IF ((ms_user_name = cs_topstd_user_name) OR (ms_user_name = cs_topman_user_name) OR (ms_user_name = cs_topapp_user_name)) AND 
               mb_adzp400_exists AND 
               mb_cloud_account_exists AND 
               ((ms_download_type = cs_download_type_code) OR (ms_download_type = cs_download_type_spec)) THEN  #180913-00035 #190116-00076  
              CALL lo_curr_form.setElementHidden("btn_pc_diff_download",FALSE)
            ELSE  
              CALL lo_curr_form.setElementHidden("btn_pc_diff_download",TRUE)
            END IF  
            #180801-00013#2 end
            
            #170307-00058 begin
            IF lo_demand_list[li_arr_curr].prog_name IS NULL THEN
              CALL lo_curr_form.setElementHidden("vbox_toolbar",TRUE)
            ELSE  
              CALL lo_curr_form.setElementHidden("vbox_toolbar",FALSE)
            END IF       
            #170307-00058 end

            #PROG_INFO -s
            CALL adzp050_show_prog_info(lo_demand_list[li_arr_curr].prog_name, lo_demand_list[li_arr_curr].pg_ver, lo_demand_list[li_arr_curr].identity) RETURNING ls_prog_info
            #PROG_INFO -e

          BEFORE INPUT
            LET ms_cursor_focus_on = cs_focus_on_demand #161027-00001
            CALL DIALOG.setActionHidden("insert",TRUE)
            CALL DIALOG.setActionHidden("append",TRUE)
            CALL DIALOG.setActionHidden("delete",TRUE)
            LET lo_demand_list.* = m_demand_list.*
            LET li_arr_curr = ARR_CURR()
            #依照選擇的清單
            CALL lo_curr_form.setElementHidden("btn_merge",TRUE)
            CALL lo_curr_form.setElementHidden("btn_check_out",TRUE)
            CALL lo_curr_form.setElementHidden("btn_full_check_out",TRUE)
            #CALL lo_curr_form.setElementHidden("btn_recall",IIF(mb_debug,FALSE,TRUE)) #2015.01.16 改為全面隱藏  #20160304 mark by elena 
            CALL lo_curr_form.setElementHidden("btn_recall",FALSE)   #20160304 by elena
            CALL lo_curr_form.setElementHidden("btn_sync",TRUE)
            CALL lo_curr_form.setElementHidden("btn_view_sync",TRUE)
            IF (ms_erpalm = "N") OR ((ms_DGENV = cs_dgenv_customize) AND (ms_erpalm = "Y")) THEN 
              CALL lo_curr_form.setElementHidden("btn_check_in",FALSE)
            END IF 
            -- 160504-00002 begin
            IF (ms_erpalm = "Y") AND (ms_user_name <> cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard) THEN
              CALL lo_curr_form.setElementHidden("btn_release",FALSE)
            END IF
            -- 160504-00002 end
            -- 170504-00039 begin
            IF (ms_erpalm = "Y") AND (ms_user_name <> cs_topstd_user_name) THEN
              CALL lo_curr_form.setElementHidden("img_request",FALSE)
              CALL lo_curr_form.setElementHidden("lbl_request",FALSE)
              CALL lo_curr_form.setFieldHidden("ed_request_head",FALSE)
              CALL lo_curr_form.setFieldHidden("ed_request_tail",FALSE)
              CALL lo_curr_form.setElementHidden("btn_request",FALSE)
            END IF
            -- 170504-00039 end
            -- 171129-00026 begin
            -- 230109-00005#1 begin
            CASE
              WHEN (ms_download_type = cs_download_type_4rp) OR (ms_enable_checkout = "N")
                CALL lo_curr_form.setElementHidden("btn_batch_check_out",TRUE)
              WHEN (ms_download_type = cs_download_type_xrp) OR (ms_enable_checkout = "N")
                CALL lo_curr_form.setElementHidden("btn_batch_check_out",TRUE)
            OTHERWISE          
              CALL lo_curr_form.setElementHidden("btn_batch_check_out",FALSE) #190116-00076
            END CASE
            -- 230109-00005#1 end
             
            --IF ((ms_download_type = cs_download_type_4rp) OR (ms_enable_checkout = "N")) THEN #190116-00076 
            --  CALL lo_curr_form.setElementHidden("btn_batch_check_out",TRUE)
            --ELSE #190116-00076 
            --  CALL lo_curr_form.setElementHidden("btn_batch_check_out",FALSE) #190116-00076
            --END IF
            -- 171129-00026 end          
            #180530-00008 begin
            CALL lo_curr_form.setElementHidden("btn_new_check_out",TRUE)
            #180530-00008 end

            #SIMPLE -s
            IF ms_download_type=cs_download_type_spec THEN
              CALL lo_curr_form.setElementHidden("formonly.chk_simple_view", FALSE)
              CALL adzp050_set_simple_visible(lo_curr_form, mb_show_simple_chk)
            ELSE
              CALL lo_curr_form.setElementHidden("formonly.chk_simple_view", TRUE) #不是規格就隱藏.
            END IF

            IF NOT mb_show_simple_chk THEN
              CALL lo_curr_form.setElementHidden("formonly.chk_simple_view", TRUE) #向下相容:沒有參數就一率不顯示.
            END IF
            #SIMPLE -e

          {  
          ON ACTION btn_alm_view_data
            LET li_arr_curr = ARR_CURR()
            LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].module_name
            LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].prog_name
            LET lo_program_info.pi_DESC   = lo_prog_list[li_arr_curr].prog_desc

            CALL lo_template_list.clear()
            LET lb_result = TRUE
            CALL sadzp050_tple_run(lo_program_info.*,lo_template_list) RETURNING lb_result, lo_template_list
          }
          
          #勾選時, 只能勾選ALM或一般程式其中一項, 且有多個版本時, 也只能勾選其中一個版本
          ON CHANGE lbl_alm_ckb_select
            LET li_arr_curr = ARR_CURR()

            FOR li_index = 1 TO lo_demand_list.getLength()
              IF (li_index <> li_arr_curr) OR (lo_demand_list[li_arr_curr].prog_name IS NULL) THEN
                LET lo_demand_list[li_index].prog_selected = "N"
              END IF 
            END FOR
            
            #啟動樣板選單
            LET li_arr_curr = ARR_CURR()
            #20230110 begin 
            LET lb_template = FALSE 
            CASE 
              WHEN (lo_demand_list[li_arr_curr].spec_type = "G") AND (ms_download_type = cs_download_type_4rp)
                LET lb_template = TRUE  
              WHEN (lo_demand_list[li_arr_curr].spec_type = "K") AND (ms_download_type = cs_download_type_xrp)  
                LET lb_template = TRUE  
            END CASE
            #20230110 end 
            
            IF lb_template THEN #20230110 
              LET mb_result = FALSE
              LET lo_program_info.pi_MODULE = lo_demand_list[li_arr_curr].module_name
              LET lo_program_info.pi_NAME   = lo_demand_list[li_arr_curr].prog_name
              LET lo_program_info.pi_DESC   = lo_demand_list[li_arr_curr].prog_desc
              LET ls_identity               = lo_demand_list[li_arr_curr].identity -- 161028-00001
              
              IF lo_demand_list[li_arr_curr].prog_selected = "Y" THEN
                CALL mo_template_list.clear() --20230526 
                CALL sadzp050_tple_get_template_records(ms_lang,lo_program_info.*,mo_template_list) RETURNING mb_result, mo_template_list -- 161028-00001 
              ELSE
                CALL sadzp050_tple_remove_template_records(lo_program_info.*,mo_template_list) RETURNING mb_result, mo_template_list
              END IF   
              
            END IF 
            
        END INPUT
        
        INPUT ARRAY lo_prog_list FROM sr_ProgList.* ATTRIBUTE(WITHOUT DEFAULTS)
          BEFORE ROW
            MESSAGE ""
            LET lb_hide_check_out = FALSE #181129-00034 
            LET lb_hide_full_check_out = FALSE #181129-00034 
            LET mb_new_check_out = FALSE #180530-00008
            LET li_arr_curr = ARR_CURR()
            #判斷是否可以 Check Out
            IF ((ms_user_name = cs_topstd_user_name) AND (lo_prog_list[li_arr_curr].version IS NULL)) OR
               (ms_enable_checkout = "N") OR 
               (lo_prog_list[li_arr_curr].module_name = "LIB" AND NOT mb_enable_checkout_lib AND ms_user_name <> cs_topstd_user_name) THEN
              CALL lo_curr_form.setElementHidden("btn_check_out",TRUE)
              CALL lo_curr_form.setElementHidden("btn_full_check_out",TRUE)
            ELSE   
              #20160128 begin
              IF (
                   (lo_prog_list[li_arr_curr].spec_type = "M") OR
                   (lo_prog_list[li_arr_curr].spec_type = "Q") OR
                   (lo_prog_list[li_arr_curr].spec_type = "S")
                 ) AND (ms_download_type = cs_download_type_spec) THEN        
                        
                IF (lo_prog_list[li_arr_curr].sd_ver IS NULL) AND (lo_prog_list[li_arr_curr].pg_ver IS NULL) THEN
                  LET lb_hide_full_check_out = FALSE 
                ELSE  
                  LET lb_hide_full_check_out = TRUE 
                END IF
              ELSE   
                LET lb_hide_full_check_out = TRUE 
              END IF 
              #20160128 end
            
              #Q類特別判斷, 若版次為空值時, 就只能按同時簽出程式
              IF (lo_prog_list[li_arr_curr].spec_type = "Q") THEN 
                IF (lo_prog_list[li_arr_curr].version IS NULL) THEN 
                  IF (ms_download_type = cs_download_type_spec) THEN
                    LET lb_hide_check_out = TRUE
                    #LET lb_hide_full_check_out = FALSE #20160128
                  ELSE  
                    LET lb_hide_check_out = TRUE
                    #LET lb_hide_full_check_out = TRUE #20160128
                  END IF
                ELSE  
                  LET lb_hide_check_out = FALSE
                  #LET lb_hide_full_check_out = IIF(ms_download_type == cs_download_type_spec AND (lo_prog_list[li_arr_curr].spec_type <> "F"),FALSE,TRUE) #20160128
                END IF  
              ELSE
                LET lb_hide_check_out = FALSE
                #LET lb_hide_full_check_out = IIF(ms_download_type == cs_download_type_spec AND (lo_prog_list[li_arr_curr].spec_type <> "F"),FALSE,TRUE) #20160128
              END IF

              #181129-00034 begin
              IF (lo_prog_list[li_arr_curr].module_name = 'AWS') AND (ms_DGENV = cs_dgenv_customize) THEN
                CALL adzp050_check_if_avoid_edit_aws_prog(lo_prog_list[li_arr_curr].prog_name) RETURNING lb_result
                IF lb_result THEN
                  LET lb_hide_check_out = TRUE
                  LET lb_hide_full_check_out = TRUE
                END IF
              END IF
              #181129-00034 end

              #190325-00039 begin
              IF (ms_download_type = cs_download_type_code) AND 
                 (lo_prog_list[li_arr_curr].module_name = "SUB") AND 
                 (ms_DGENV = cs_dgenv_standard) AND
                 (ms_topind <> cs_industry_type_standard) AND
                 (lo_prog_list[li_arr_curr].industry_type = cs_industry_type_standard) THEN -- SUB as S -- 190624-00011
                LET lb_hide_check_out = TRUE
                LET lb_hide_full_check_out = TRUE
              END IF
              #190325-00039 end          

              #201207-xxxxx begin
              IF (ms_DGENV = cs_dgenv_standard) and (ms_user_name <> cs_topstd_user_name) AND (ms_topind = cs_indsd_ux) AND
                 (lo_prog_list[li_arr_curr].module_name = "SUB") AND 
                 adzp050_get_if_ux_program(lo_prog_list[li_arr_curr].prog_name) THEN
                LET lb_hide_check_out = FALSE
              END IF
              #201207-xxxxx end            

              ##FULL_CHKOUT -s : 20240409 mark            
              #IF (ms_DGENV = cs_dgenv_customize) THEN #客製環境
              #  IF (ms_enable_checkout = "Y") THEN #允許簽出
              #    IF (ms_user_name <> cs_topstd_user_name) THEN #非topstd
              #       IF (ms_download_type = cs_download_type_spec) THEN #簽出規格
              #         IF (lo_prog_list[li_arr_curr].spec_type = "M") OR   #主程式
              #            (lo_prog_list[li_arr_curr].spec_type = "S") THEN #子程式
              #           LET lb_hide_full_check_out = FALSE #顯示[簽出規格同時簽出程式]之功能.
              #         END IF 
              #       END IF 
              #    END IF 
              #  END IF 
              #END IF 
              ##FULL_CHKOUT -e              

              CALL lo_curr_form.setElementHidden("btn_check_out",lb_hide_check_out)
              CALL lo_curr_form.setElementHidden("btn_full_check_out",lb_hide_full_check_out)
              
            END IF

            #已經客制過且都沒有簽出才能作Merge or Sync
            LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].prog_name
            LET lo_program_info.pi_DESC   = lo_prog_list[li_arr_curr].prog_desc
            LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].module_name
            LET lo_program_info.pi_TYPE   = lo_prog_list[li_arr_curr].spec_type
            #程式本體是否已簽出(含行業程式)
            CALL sadzp200_alm_check_item_if_exist(lo_program_info.*,cs_user_role_all) RETURNING lb_if_check_out
            #標準程式是否已簽出
            LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].origin_prog
            LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].origin_module
            CALL sadzp200_alm_check_item_if_exist(lo_program_info.*,cs_user_role_all) RETURNING lb_if_std_check_out
            
            #行業別判斷是否可Sync
            IF (lo_prog_list[li_arr_curr].spec_type = "M") AND
               --(lo_prog_list[li_arr_curr].sync_code = "N") AND #161027-00001 --170307-00058 
               ((ms_user_name <> cs_topstd_user_name) AND (NOT mb_customize)) AND
               -- (NOT lb_if_check_out) AND --170307-00058
               #(NOT adzp050_check_dzaq_if_synced(lo_prog_list[li_arr_curr].prog_name)) AND #161027-00001 mark
               (ms_topind <> cs_industry_type_standard) AND #161027-00001
               -- (NOT lb_if_std_check_out) AND --170307-00058 
               (lo_prog_list[li_arr_curr].identity = cs_dgenv_standard)THEN  
              CALL lo_curr_form.setElementHidden("btn_sync",FALSE) 
              CALL lo_curr_form.setElementHidden("btn_view_sync",TRUE) #to_do FALSE
            ELSE            
              CALL lo_curr_form.setElementHidden("btn_sync",TRUE)
              CALL lo_curr_form.setElementHidden("btn_view_sync",TRUE)
            END IF
            
            #標準判斷可否 Merge
            IF (lo_prog_list[li_arr_curr].spec_type <> "G") AND
               (lo_prog_list[li_arr_curr].spec_type <> "K") AND --230109-00005#1
               (lo_prog_list[li_arr_curr].spec_type <> "X") AND
               --(lo_prog_list[li_arr_curr].merge_code = "N") AND -- 170307-00058 
               --(NOT lb_if_check_out) AND -- 170307-00058  
               ((ms_user_name <> cs_topstd_user_name) AND mb_customize) AND 
               (lo_prog_list[li_arr_curr].identity = cs_dgenv_customize) THEN
              CALL lo_curr_form.setElementHidden("btn_merge",FALSE)
            ELSE
              CALL lo_curr_form.setElementHidden("btn_merge",TRUE)
            END IF
            
            -- 161028-00001 begin
            #IF (ms_user_name <> cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_customize) AND
            IF ((ms_user_name = cs_topstd_user_name) OR (ms_DGENV = cs_dgenv_customize)) AND
               sadzp050_zip_get_if_standard_to_customize(lo_prog_list[li_arr_curr].prog_name) THEN
              CALL lo_curr_form.setElementHidden("btn_download_standard",FALSE)
            ELSE  
              CALL lo_curr_form.setElementHidden("btn_download_standard",TRUE)
            END IF
            -- 161028-00001 end          
            #170208-00008 begin
            IF (((ms_topind <> cs_industry_type_standard) OR (ms_DGENV = cs_dgenv_customize) OR (ms_user_name = cs_topstd_user_name) OR ((ms_DGENV = cs_dgenv_standard) AND (ms_user_name <> cs_topstd_user_name))) AND (ms_download_type = cs_download_type_code)) THEN #180427-00055 add
            #IF (((ms_topind <> cs_industry_type_standard) OR (ms_DGENV = cs_dgenv_customize) OR (ms_user_name = cs_topstd_user_name)) AND (ms_download_type = cs_download_type_code)) THEN #180427-00055 mark
              CALL lo_curr_form.setElementHidden("btn_diff_download",FALSE)
            ELSE 
              CALL lo_curr_form.setElementHidden("btn_diff_download",TRUE)
            END IF          
            #170208-00008 end        

            #180801-00013#2 begin
            IF ((ms_user_name = cs_topstd_user_name) OR (ms_user_name = cs_topman_user_name) OR (ms_user_name = cs_topapp_user_name)) AND 
               mb_adzp400_exists AND 
               mb_cloud_account_exists AND 
               ((ms_download_type = cs_download_type_code) OR (ms_download_type = cs_download_type_spec)) THEN  #180913-00035  #190116-00076
              CALL lo_curr_form.setElementHidden("btn_pc_diff_download",FALSE)
            ELSE  
              CALL lo_curr_form.setElementHidden("btn_pc_diff_download",TRUE)
            END IF  
            #180801-00013#2 end

            #170307-00058 begin
            IF lo_prog_list[li_arr_curr].prog_name IS NULL THEN
              CALL lo_curr_form.setElementHidden("vbox_toolbar",TRUE)
            ELSE  
              CALL lo_curr_form.setElementHidden("vbox_toolbar",FALSE)
            END IF       
            #170307-00058 end

            #PROG_INFO -s
            CALL adzp050_show_prog_info(lo_prog_list[li_arr_curr].prog_name, lo_prog_list[li_arr_curr].pg_ver, lo_prog_list[li_arr_curr].identity) RETURNING ls_prog_info
            #PROG_INFO -e

          BEFORE INPUT
            LET ms_cursor_focus_on = cs_focus_on_program #161027-00001
            LET li_arr_curr = ARR_CURR()
            CALL DIALOG.setActionHidden("insert",TRUE)
            CALL DIALOG.setActionHidden("append",TRUE)
            CALL DIALOG.setActionHidden("delete",TRUE)
            LET lo_prog_list.* = m_prog_list.*
            #依照選擇的清單
            CALL lo_curr_form.setElementHidden("btn_merge",TRUE)
            CALL lo_curr_form.setElementHidden("btn_check_out",FALSE)
            CALL lo_curr_form.setElementHidden("btn_full_check_out",FALSE)
            CALL lo_curr_form.setElementHidden("btn_recall",TRUE)   
            CALL lo_curr_form.setElementHidden("btn_sync",TRUE)
            CALL lo_curr_form.setElementHidden("btn_view_sync",TRUE)
            IF (ms_erpalm = "N") OR ((ms_DGENV = cs_dgenv_customize) AND (ms_erpalm = "Y")) THEN 
              CALL lo_curr_form.setElementHidden("btn_check_in",TRUE)
            END IF   
            -- 160504-00002 begin
            CALL lo_curr_form.setElementHidden("btn_release",TRUE)
            -- 160504-00002 end
            #180530-00008 begin
            IF (ms_DGENV = cs_dgenv_customize) AND 
               (ms_erpalm = "Y") AND 
               (ms_download_type <> cs_download_type_xrp) THEN #230109-00005 
              CALL lo_curr_form.setElementHidden("btn_new_check_out",FALSE)
            ELSE  
              CALL lo_curr_form.setElementHidden("btn_new_check_out",TRUE)
            END IF
            #180530-00008 end

          {  
          ON ACTION btn_view_data
            LET li_arr_curr = ARR_CURR()
            LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].module_name
            LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].prog_name
            LET lo_program_info.pi_DESC   = lo_prog_list[li_arr_curr].prog_desc

            CALL lo_template_list.clear()
            LET lb_result = TRUE
            CALL sadzp050_tple_run(lo_program_info.*,lo_template_list) RETURNING lb_result, lo_template_list
          }
          
          #勾選時, 只能勾選ALM或一般程式其中一項, 且有多個版本時, 也只能勾選其中一個版本
          ON CHANGE lbl_ckb_Select
            LET li_arr_curr = ARR_CURR()
            FOR li_index = 1 TO lo_prog_list.getLength()
              IF (li_index <> li_arr_curr) THEN
                LET lo_prog_list[li_index].prog_selected = "N"
              END IF 
            END FOR

            #180613-00031 begin
            IF (NVL(lo_prog_list[li_arr_curr].identity,cs_null_default) = cs_dgenv_standard) AND (lo_prog_list[li_arr_curr].prog_selected = "Y") AND mb_customize THEN
              LET ls_err_code = "adz-01388"
              LET ls_err_msg  = lo_prog_list[li_arr_curr].prog_name,"|"
              CALL sadzp000_msg_show_message_bar(ls_err_code,ls_err_msg,ms_lang)
            END IF
            #180613-00031 end
            
            {
            FOR li_index = 1 TO lo_demand_list.getLength()
              IF lo_demand_list[li_index].prog_name = lo_prog_list[li_arr_curr].prog_name THEN
                LET lo_demand_list[li_index].prog_selected = "N"
              END IF 
            END FOR
            FOR li_index = 1 TO lo_prog_list.getLength()
              IF (li_index <> li_arr_curr) AND (lo_prog_list[li_index].prog_name = lo_prog_list[li_arr_curr].prog_name) THEN
                LET lo_prog_list[li_index].prog_selected = "N"
              END IF 
            END FOR
            }

            #啟動樣板選單
            LET li_arr_curr = ARR_CURR()
            IF (lo_prog_list[li_arr_curr].spec_type = "G" AND (ms_download_type = cs_download_type_4rp OR ms_download_type = cs_download_type_code OR ms_download_type = "ALL"))
               OR 
               (lo_prog_list[li_arr_curr].spec_type = "K" AND (ms_download_type = cs_download_type_xrp OR ms_download_type = cs_download_type_code OR ms_download_type = "ALL")) THEN #230109-00005#1
               
              LET mb_result = FALSE
              LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].module_name
              LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].prog_name
              LET lo_program_info.pi_DESC   = lo_prog_list[li_arr_curr].prog_desc
              LET ls_identity               = lo_prog_list[li_arr_curr].identity -- 161028-00001

              #CALL mo_template_list.clear()
              IF lo_prog_list[li_arr_curr].prog_selected = "Y" THEN
                CALL mo_template_list.clear() -- 20230526 
                CALL sadzp050_tple_get_template_records(ms_lang,lo_program_info.*,mo_template_list) RETURNING mb_result, mo_template_list -- 161028-00001
              ELSE
                CALL sadzp050_tple_remove_template_records(lo_program_info.*,mo_template_list) RETURNING mb_result, mo_template_list
              END IF   
              
            END IF 
            
        END INPUT


        INPUT ls_module FROM cb_DownloadModule ATTRIBUTE(WITHOUT DEFAULTS)
       
          ON CHANGE cb_DownloadModule
            LET ls_download_type = ms_download_type
            #Begin:20151221 by elena
            IF ms_view_checkout == "Y" THEN
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search) #20151130 by elena
            END IF
            #End:20151221
            CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
            #CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql 
            CALL adzp050_fill_all_list(ls_sql)

        END INPUT

        INPUT ls_chk_spec_type FROM cb_spec_type ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE cb_spec_type
            LET ls_download_type = ms_download_type
            #Begin:20151221 by elena
            IF ms_view_checkout == "Y" THEN
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search) #20151130 by elena 
            END IF
            #End:20151221
            CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
            #CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
        END INPUT

        #SIMPLE -s
        INPUT ms_simple_view FROM chk_simple_view ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE chk_simple_view
            LET mb_show_simple_chk = IIF(NVL(ms_simple_view,"N") == 'Y',TRUE,FALSE) #ITM
            CALL adzp050_set_simple_visible(lo_curr_form, mb_show_simple_chk)
            CALL adzp050_refill_combobox(mb_customize,ms_lang) #下拉選單也要跟著換.
            #NORMAL -s
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql 
            CALL adzp050_fill_all_list(ls_sql)
            #NORMAL -e
        END INPUT
        #SIMPLE -e

        INPUT ms_search FROM ed_Search ATTRIBUTE(WITHOUT DEFAULTS)
          #170124-00031 begin
          #ON CHANGE ed_search
            #IF ms_search.trim() IS NOT NULL THEN GOTO _act_search_data END IF
          #170124-00031 end
          AFTER FIELD ed_Search
            #250213-00008#1 Begin
            IF ms_search.getIndexOf("'",1) > 0 THEN
               LET ls_msg_code = "adz-01867" 
               LET ls_replace = ms_search,"|"
               CALL sadzp000_msg_show_error(ls_msg_code, ls_msg_code, ls_replace, 1)
               CONTINUE DIALOG 
            END IF
            #250213-00008#1 End

            IF ms_search.trim() IS NOT NULL THEN
              GOTO _act_search_data
            END IF
        END INPUT

        #170504-00039 begin
        INPUT ls_request_head,ls_request_tail FROM ed_request_head,ed_request_tail ATTRIBUTE(WITHOUT DEFAULTS)
        END INPUT
        #170504-00039 end
        
        INPUT ms_view_mergeable FROM chk_view_mergeable ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE chk_view_mergeable
            #CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
        END INPUT

        #BEGIN:20151221 by elena 
        INPUT ms_view_checkout FROM chk_view_checkout ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE chk_view_checkout
          IF ms_view_checkout =="Y" THEN
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
          ELSE
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search)       
          END IF 
        END INPUT

        #END:20151221 by elena
       
        #BEGIN:20151231 by elena
        INPUT ms_modulefolder FROM chk_modulefolder ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE chk_modulefolder
            
        END INPUT
        #END:20151231 by elena     

        #161028-00001 begin
        INPUT ms_view_std_to_cust,ms_turn_freestyle,ms_unlock_session FROM chk_view_std_to_cust,chk_turn_freestyle,chk_unlock_session ATTRIBUTE(WITHOUT DEFAULTS) #180424-00038
          #180424-00038 begin
          ON CHANGE chk_turn_freestyle
            GOTO _RELOAD_LIST
          ON CHANGE chk_unlock_session
            GOTO _RELOAD_LIST
          #180424-00038 end
          ON CHANGE chk_view_std_to_cust
            LABEL _RELOAD_LIST:
            IF ms_view_checkout == "Y" THEN
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ms_download_type,"")
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ms_download_type,ms_search)
            END IF
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
        END INPUT
        #161028-00001 end
   
        INPUT lb_download_all FROM lbl_download_all ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE lbl_download_all
            LET mb_download_all = lb_download_all
            LET ls_download_type = ms_download_type
            #Begin:20151221 by elena
            IF ms_view_checkout == "Y" THEN
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search) #20151130 by elena
            END IF
            #End:20151221 by elena
            CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
            #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
        END INPUT

        #在Debug mode 才有用
        INPUT ls_get_last_ver FROM lbl_get_last_version ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE lbl_get_last_version
            LET ls_download_type = ms_download_type
            #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,NVL(ms_search,ls_module),ls_chk_spec_type,ls_download_type)  #20151130 by elena
            #Begin:20151221 by elena
            IF ms_view_checkout == "Y" THEN
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search)
            END IF
            #End:20151221 by elena
            CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
            #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
        END INPUT

        #在Debug mode 才有用
        INPUT ls_enable_alm FROM chk_enable_alm ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE chk_enable_alm
            LET ms_erpalm = ls_enable_alm
            CALL adzp050_set_alm_element_visible(DIALOG)
            CALL DIALOG.setCurrentRow("sr_demand_list", 1)
            #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ms_search,"",ls_download_type) #20151130 by elena
            #Begin:20151221 by elena
            IF ms_view_checkout == "Y" THEN
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,"",ls_download_type,ms_search)
            END IF
            #End:20151221 by elena
            CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
            #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
        END INPUT
        
        #在Debug mode 才有用
        INPUT ls_enable_customize FROM chk_enable_customize ATTRIBUTE(WITHOUT DEFAULTS)
          ON CHANGE chk_enable_customize
            LET mb_customize = IIF(ls_enable_customize=="Y",TRUE,FALSE)
            LET ms_DGENV = IIF(mb_customize,cs_dgenv_customize,cs_dgenv_standard)
            CALL adzp050_refill_combobox(mb_customize,ms_lang)
            #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ms_search,"",ls_download_type) #20151130 by elena
            #Begin:20151221 by elena
            IF ms_view_checkout == "Y" THEN
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,"",ls_download_type,ms_search)
            END IF
            #End:20151221 by elena
            CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
            #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
        END INPUT

        BEFORE DIALOG
          LET lo_win = ui.Window.getCurrent()
          LET ls_top_env = FGL_GETENV(cs_top_module_name)
          LET ls_download_type = ms_download_type
          
          LET ls_combobox = ui.ComboBox.forName("formonly.cb_downloadmodule")  #20151130 by elena
          LET ls_combobox_text = ls_combobox.getItemName(1)     
   
          #20151223 by elena  checkbox給定預設值
          LET ms_view_checkout = "N"
          LET ms_view_mergeable = "N"
          LET ls_enable_alm = "N"
          LET ls_enable_customize = "N"
          LET ms_modulefolder = "N"
          LET ms_view_std_to_cust = "N" #161028-00001
          LET ms_turn_freestyle = "N" #180424-00038
          LET ms_unlock_session = "N" #180424-00038  

          CALL lo_win.setImage("logo/dsc_logo.ico")
          #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_combobox_text,"",ls_download_type,ms_search)
          CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,ms_search)  #20151130 by elena
          CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
          #CALL adzp050_get_all_list_sql(ms_erpalm,"","",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql
          LET mb_initial_run = TRUE  #170124-00031
          CALL adzp050_get_all_list_sql(ms_erpalm,IIF(ms_search IS NOT NULL,NULL,ls_combobox_text),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
          CALL adzp050_fill_all_list(ls_sql)
          LET mb_initial_run = FALSE #170124-00031
          LET lo_prog_list.* = m_prog_list.*
          LET lo_demand_list.* = m_demand_list.*
          CALL adzp050_set_alm_element_visible(DIALOG)

          #當為4RP時, 類型固定在 G 類, 當為XRP時, 類型固定在 K 類 
          #230109-00005#1 begin
          CASE
            WHEN ms_download_type = cs_download_type_4rp
              LET ls_chk_spec_type = "G"
            WHEN ms_download_type = cs_download_type_xrp
              LET ls_chk_spec_type = "K"
          END CASE
          #230109-00005#1 end
          
          IF (ms_download_type = cs_download_type_4rp) OR 
             (ms_download_type = cs_download_type_xrp) THEN #230109-00005#1
            CALL DIALOG.setFieldActive("cb_spec_type",FALSE)
            CALL lo_curr_form.setElementHidden("btn_view_template",FALSE)
            
            IF (ms_download_type = cs_download_type_4rp) THEN 
              CALL lo_curr_form.setElementHidden("grd_message",FALSE) -- 190212-00037#1
              CALL sadzp000_msg_get_message("adz-01571",ms_lang) RETURNING ls_message -- 190212-00037#1
            ELSE
              CALL lo_curr_form.setElementHidden("grd_message",TRUE) #230109-00005#1
              IF ((ms_lang = "zh_TW") OR (ms_lang = "zh_CN")) THEN 
                CALL cl_trans_chk_opencc_ver() RETURNING ls_opencc_ver #STRING
                DISPLAY "OpenCC Ver : ",NVL(ls_opencc_ver,"N/A")
                IF ls_opencc_ver.trim() IS NULL THEN
                  CALL lo_curr_form.setElementHidden("grd_message",FALSE) #230109-00005#1
                  #表示沒有安裝opencc, 就要顯示提示訊息為: adz-01757 ....
                  CALL sadzp000_msg_get_message("adz-01757",ms_lang) RETURNING ls_message #230109-00005#1
                END IF
              END IF              
            END IF
            DISPLAY ls_message TO formonly.lbl_messages --190212-00037#1
          ELSE  
            CALL lo_curr_form.setElementHidden("btn_view_template",TRUE)
            CALL lo_curr_form.setElementHidden("grd_message",TRUE) -- 190212-00037#1
          END IF 

          #190325-00039 begin
          IF (ms_download_type = cs_download_type_code) AND 
             (ms_DGENV = cs_dgenv_standard) AND
             (ms_topind <> cs_industry_type_standard) THEN
            CALL lo_curr_form.setElementHidden("btn_std_sub_ins_ind",FALSE)
          ELSE 
            CALL lo_curr_form.setElementHidden("btn_std_sub_ins_ind",TRUE)
          END IF
          #190325-00039 end                  

        #190325-00039 begin  
        ON ACTION btn_std_sub_ins_ind
          IF lo_prog_list[li_arr_curr].module_name <> "SUB" THEN 
            LET ls_err_code = "adz-01580"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          ELSE 
            LET ls_current_item = DIALOG.getCurrentItem()
            CASE 
              WHEN ls_current_item = "sr_demand_list.lbl_alm_ckb_select" 
                LET li_arr_curr = ARR_CURR()
                LET ls_prog_name = lo_demand_list[li_arr_curr].prog_name
              WHEN ls_current_item = "sr_proglist.lbl_ckb_select"
                LET li_arr_curr = ARR_CURR()
                LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name
            END CASE
            
            IF NOT adzp050_check_if_sub_ins_ind_prog(ls_prog_name,ms_topind) THEN
              LET ls_err_code = "adz-01579"
              LET ls_err_msg  = "|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              CONTINUE DIALOG
            END IF
          END IF  
          LET mb_std_sub_ins_ind = TRUE
          GOTO _btn_Download
        #190325-00039 end
        
        #180801-00013#2 begin  
        ON ACTION btn_pc_diff_download
          LET gb_pc_diff_download = TRUE
          GOTO _btn_diff_download
        #180801-00013#2 end  
        
        #170208-00008 begin  
        ON ACTION btn_diff_download
          LABEL _btn_diff_download:
          -- 170307-00058 begin
          IF mb_customize THEN        
            CALL adzp050_check_patch_no_if_set() RETURNING lb_result
            IF NOT lb_result THEN
              LET ls_err_code = "adz-01194"  #170504-00039 "adz-00984" -> "adz-01194" 
              LET ls_err_msg  = "|"
              #CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE) #170504-00039 mark
              #170504-00039 begin
              CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
              IF ls_result = cs_response_yes THEN
                CALL ui.Interface.refresh()
                LET ls_command = "r.r adzi051"
                CALL cl_cmdrun_openpipe("r.r",ls_command,FALSE) RETURNING lb_return,ls_retmsg
              END IF        
              #170504-00039 end
              #CONTINUE DIALOG #170504-00039 mark 
            END IF
          END IF
          -- 170307-00058 end
          LET gb_diff_download = TRUE
          GOTO _btn_Download
        #170208-00008 end  
        
        ON ACTION btn_Download
          LABEL _btn_Download:  #170208-00008
          LET lb_selected = FALSE
          FOR li_index = 1 TO lo_prog_list.getLength()
            IF lo_prog_list[li_index].prog_selected = "Y" THEN
              LET lb_selected = TRUE
            END IF 
          END FOR
          FOR li_index = 1 TO lo_demand_list.getLength()
            IF lo_demand_list[li_index].prog_selected = "Y" THEN
              LET lb_selected = TRUE
            END IF 
          END FOR
          IF NOT lb_selected THEN
            LET ls_err_code = "adz-00343"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          END IF 
          #171121-00036 begin
          IF (lo_prog_list[li_arr_curr].spec_type = "X") THEN
            LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name
            IF adzp050_get_if_fine_report(ls_prog_name) AND NOT mb_enable_checkout_fr THEN 
              LET ls_err_code = "adz-01280"
              LET ls_err_msg  = "|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              LET lo_prog_list[li_arr_curr].prog_selected = "N"
              CONTINUE DIALOG
            END IF  
          END IF
          #171121-00036 end
          
          LET ls_download_type = ms_download_type
          CALL lo_curr_form.setElementHidden("formonly.pgb_main",FALSE) #161004-00011
          CALL adzp050_multi_alm_download(DIALOG,ls_module_name,ls_download_type)
          CALL adzp050_multi_download(DIALOG,ls_module_name,ls_download_type)
          -- CALL cl_ask_confirm3('adz-00163',"") -- 170504-00039 mark
          LET ls_msg_code = IIF(ls_download_type==cs_download_type_code,"adz-01555",IIF(ls_download_type==cs_download_type_spec,"adz-01556","adz-00163")) #190116-00010
          CALL sadzp000_msg_get_message(ls_msg_code,ms_lang) RETURNING ls_message --170504-00039 #190116-00010
          MESSAGE ls_message ATTRIBUTE(BLUE) --170504-00039
          CALL lo_curr_form.setElementHidden("formonly.pgb_main",TRUE) #161004-00011
          LET gb_diff_download = FALSE #170208-00008
          LET gb_pc_diff_download = FALSE #180801-00013#2
          LET mb_std_sub_ins_ind = FALSE #190325-00039
          CALL adzp050_show_debug_info()

        ON ACTION act_search_data
          LABEL _act_search_data:
          LET ls_download_type = ms_download_type
            #250213-00008#1 Begin
            IF ms_search.getIndexOf("'",1) > 0 THEN
               LET ls_msg_code = "adz-01867"
               LET ls_replace = ms_search,"|"
               CALL sadzp000_msg_show_error(ls_msg_code, ls_msg_code, ls_replace, 1)
               CONTINUE DIALOG
            END IF
            #250213-00008#1 End

          #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,NVL(ms_search,ls_module),"",ls_download_type)  #20151130 by elena 
          #Begin:20151221 by elena
          IF ms_view_checkout == "Y" THEN
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
          ELSE
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search) 
          END IF
          #End:20151221 by elena
          CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
          #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
          CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
          CALL adzp050_fill_all_list(ls_sql)

        #170504-00039 begin  
        ON ACTION btn_request
          LET lo_USER_INFO.ui_NUMBER = ms_user
          LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
          LET lo_USER_INFO.ui_LANG   = ms_lang
          LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ms_download_type)
          
          #取得DZLU資料
          CALL sadzp200_ckout_run(lo_USER_INFO.ui_ROLE,lo_USER_INFO.ui_NUMBER,lo_USER_INFO.ui_LANG,li_step,FALSE) RETURNING lb_dzlu_result,li_step,lo_DZLU_T
          LET ls_request_head = lo_DZLU_T[1].DZLU003 
          LET ls_request_head = ls_request_head.trim() 
          LET ls_request_tail = lo_DZLU_T[1].DZLU006 
          LET ls_request_tail = ls_request_tail.trim()
          LET ms_search       = lo_DZLU_T[1].DZLU009   

          IF ms_search.trim() IS NOT NULL THEN 
            GOTO _act_search_data
          END IF
          
        #170504-00039 end  

        #171129-00026 begin
        ON ACTION btn_batch_check_out
          LET ls_command = "r.r adzp550 -dir '",ms_client_path,"' -dltype ",ms_download_type
          CALL cl_cmdrun_openpipe("r.r",ls_command,FALSE) RETURNING lb_return,ls_retmsg        
        #171129-00026 end
        
        ON ACTION btn_full_check_out
          LET lb_full_check_out = TRUE
          GOTO _btn_check_out

        #180530-00008 begin        
        ON ACTION btn_new_check_out
          LET mb_new_check_out = TRUE
          GOTO _btn_check_out
        #180530-00008 end        
        
        ON ACTION btn_check_out
          LABEL _btn_check_out:
          
          #170307-00058 begin
          #配合第 7 點, 簽出的檢查
          IF ms_user_name = cs_topstd_user_name  THEN 
            IF (ms_CUST <> "DIGIWIN") OR (ms_DGENV <> "s") THEN 
              LET ls_err_code = "adz-00988"
              LET ls_err_msg  = ms_user_name,"|",ms_CUST,"|",ms_DGENV,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              CONTINUE DIALOG
            END IF
          ELSE
            IF (ms_DGENV = "s" AND ms_cust <> "DIGIWIN") OR 
               (ms_DGENV = "c" AND ms_cust  = "DIGIWIN") THEN
              LET ls_err_code = "adz-00989"
              LET ls_err_msg  = ms_user_name,"|",ms_CUST,"|",ms_DGENV,"|"
              CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
              IF ls_result = cs_response_no THEN
                CONTINUE DIALOG
              END IF
            END IF   
          END IF  
          #170307-00058 end
          
          LET lb_selected = FALSE
          LET li_check_out_cnt = 0
          LET li_arr_curr = ARR_CURR()
          FOR li_index = 1 TO lo_prog_list.getLength()
            IF lo_prog_list[li_index].prog_selected = "Y" THEN
              LET lb_selected = TRUE
              LET li_check_out_cnt = li_check_out_cnt + 1
            END IF 
          END FOR
          
          #未勾選任何項目提示
          IF NOT lb_selected THEN
            LET ls_err_code = "adz-00286"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          END IF 
          #同時僅能簽出一隻程式
          IF li_check_out_cnt >= 2 THEN
            LET ls_err_code = "adz-00357"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          END IF

          #161028-00001 begin
          IF (ms_user_name = cs_topstd_user_name) THEN
            CASE 
              WHEN ms_download_type = cs_download_type_spec
                #topstd 帳號是為了改標準Bug,Patch 會覆蓋掉. 
                LET ls_err_code = "adz-00931"
              WHEN ms_download_type = cs_download_type_code
                #topstd 帳號是為了改標準Bug,Patch 會覆蓋掉.
                LET ls_err_code = "adz-00932"
            END CASE  
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, 1)
          END IF
          #161028-00001 end

          IF ms_user_name <> cs_topstd_user_name THEN  #170208-00008 add
            #Begin:20160323 by elena 
            #判斷是否為行業區域
            IF NOT sadzp060_ind_check_area() THEN
               #標準區域：不可簽出行業程式
               IF ms_dgenv = 's' THEN 
                  #IF sadzp060_ind_check_industry_prog(lo_prog_list[li_arr_curr].prog_name) THEN
                  IF lo_prog_list[li_arr_curr].industry_type<>cs_industry_type_standard THEN #20160520 by Hiko
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code = "adz-00810"   #標準環境不可簽岀行業程式.
                     LET g_errparam.extend = ""
                     LET g_errparam.popup = TRUE
                     LET g_errparam.replace[1] = lo_prog_list[li_arr_curr].prog_name
                     CALL cl_err()
                     LET lo_prog_list[li_arr_curr].prog_selected = "N"
                     CONTINUE DIALOG
                  END IF
               END IF
            ELSE
               #行業區域：不可簽出標準程式
               #IF NOT sadzp060_ind_check_industry_prog(lo_prog_list[li_arr_curr].prog_name) THEN
               IF lo_prog_list[li_arr_curr].industry_type=cs_industry_type_standard THEN #20160520 by Hiko
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code = "adz-00814"  #行業環境不可簽出標準程式
                  LET g_errparam.extend = ""
                  LET g_errparam.popup = TRUE
                  LET g_errparam.replace[1] = lo_prog_list[li_arr_curr].prog_name
                  CALL cl_err()
                  LET lo_prog_list[li_arr_curr].prog_selected = "N"
                  CONTINUE DIALOG
               END IF
            END IF
            #End:20160323 by elena
          END IF #170208-00008 add 

          #begin 160420-00014 by ernest 
          #topstd簽出客製程式
          IF (ms_user_name = cs_topstd_user_name) AND (lo_prog_list[li_arr_curr].identity = cs_dgenv_customize) THEN
             
            LET lb_topstd_check_out = TRUE
            
            CASE 
              WHEN ls_download_type = cs_download_type_spec
                IF (lo_prog_list[li_arr_curr].spec_type = "M") OR (lo_prog_list[li_arr_curr].spec_type = "S") THEN
                  IF (NVL(lo_prog_list[li_arr_curr].sd_ver,0) <> 1) THEN 
                    LET lb_topstd_check_out = FALSE
                  END IF
                ELSE  
                  LET lb_topstd_check_out = FALSE
                END IF 
              WHEN ls_download_type = cs_download_type_code
                IF NVL(lo_prog_list[li_arr_curr].pg_ver,0) = 0 THEN 
                  LET lb_topstd_check_out = FALSE
                END IF
            END CASE   

            IF NOT lb_topstd_check_out THEN 
              LET ls_err_code = "adz-01864" --241227-00001#1
              LET ls_err_msg  = cs_topstd_user_name,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              LET lo_prog_list[li_arr_curr].prog_selected = "N"
              CONTINUE DIALOG
            END IF  
            
          END IF 
          #end 160420-00014 by ernest 
          
          #171121-00036 begin
          IF (lo_prog_list[li_arr_curr].spec_type = "X") THEN
            LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name
            IF adzp050_get_if_fine_report(ls_prog_name) AND NOT mb_enable_checkout_fr THEN 
              LET ls_err_code = "adz-01280"
              LET ls_err_msg  = "|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              LET lo_prog_list[li_arr_curr].prog_selected = "N"
              CONTINUE DIALOG
            END IF  
          END IF
          #171121-00036 end
          
          #AZZ,ADZ模組在客戶家不能簽出 -- 160504-00002
          IF ((lo_prog_list[li_arr_curr].module_name = "ADZ") OR (lo_prog_list[li_arr_curr].module_name = "AZZ")) AND ms_dgenv = cs_dgenv_customize THEN
            LET ls_err_code = "adz-00421"
            LET ls_err_msg  = lo_prog_list[li_arr_curr].module_name,"|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            LET lo_prog_list[li_arr_curr].prog_selected = "N"
            CONTINUE DIALOG
          END IF

          #170504-00039 begin
          IF (ms_user_name = cs_topstd_user_name) THEN
            LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name 
            LET ls_err_code = "adz-00481"
            LET ls_err_msg  = ls_prog_name," ",ms_download_type," ","|"
            CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
            IF ls_result = cs_response_no THEN
              CONTINUE DIALOG
            END IF
          ELSE
            LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name
            #180530-00008 begin
            IF mb_new_check_out THEN 
              CALL adzp050_new_checkout_get_dzlu_data(ls_download_type,ls_prog_name) RETURNING lb_result,lo_DZLU_T
              IF NOT lb_result THEN 
                LET mb_new_check_out = FALSE
                CONTINUE DIALOG
              END IF  
              LET ls_request_head = lo_DZLU_T[1].DZLU003 
              LET ls_request_head = ls_request_head.trim() 
              LET ls_request_tail = lo_DZLU_T[1].DZLU006 
              LET ls_request_tail = ls_request_tail.trim()
              LET ms_search       = lo_DZLU_T[1].DZLU009   
            ELSE  
            #180530-00008 end
              LET ls_free_desc = " "  #231002-00004#1
              LET ls_sec_desc = " " #231002-00004#1
              #231002-00004#1 begin
              IF ls_download_type = cs_download_type_spec THEN
                CALL adzp050_get_freestyle_unlocksection(ls_prog_name,lo_prog_list[li_arr_curr].identity,ms_lang) RETURNING ls_free_desc,ls_sec_desc   
              END IF
              #231002-00004#1 end
            
              LET ls_err_code = NULL
              IF (ms_erpalm = "Y") AND ls_request_head.trim() IS NOT NULL AND ls_request_tail.trim() IS NOT NULL THEN  
                LET ls_err_code = "adz-01195"
                LET ls_err_msg  = ls_request_head,"#",ls_request_tail,"|",ls_prog_name," ",ms_download_type," ","|",ls_free_desc,"|",ls_sec_desc,"|" --231002-00004#1
              END IF
              
              IF ms_erpalm = "N" OR ls_free_desc <> " " OR ls_sec_desc <> " " THEN #231002-00004#1
                LET ls_err_code = "adz-00363"
                #LET ls_err_msg  = ls_prog_name," ",ms_download_type," ","|"
                LET ls_err_msg  = ls_prog_name," ","|",ls_free_desc,"|",ls_sec_desc,"|" --231002-00004#1
              END IF

              IF ls_err_code IS NOT NULL THEN 
                #OVERWRITE -s #20241021:重新檢查.
                IF ls_free_desc = " " AND ls_sec_desc  = " " THEN #這樣可以避免提示訊息和MESSAGE不一致的問題.總之,就是建議不要簽出,否則要改程式.
                   CALL adzp050_chk_sql_is_overwritten(lo_prog_list[li_arr_curr].prog_name, lo_prog_list[li_arr_curr].pg_ver, lo_prog_list[li_arr_curr].identity) RETURNING ls_overwritten
                END IF
                #OVERWRITE -e

                CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
                IF ls_result = cs_response_no THEN
                  CONTINUE DIALOG
                END IF
              END IF  
              
            END IF #180530-00008 add
          END IF
          #170504-00039 end

          #190520-00006 moved here begin 
          #170905-00019 begin
          IF ((ms_DGENV = cs_dgenv_customize) OR (ms_user_name = cs_topstd_user_name)) AND (ms_download_type = cs_download_type_code) THEN
            LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name
            CALL adzp050_get_if_set_industry_join_standard(ls_prog_name) RETURNING lb_joined
            IF lb_joined THEN
              LET ls_err_code = "adz-01239"
              LET ls_err_msg  = ls_prog_name,"|"
              CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
              IF ls_result = cs_response_no THEN
                CONTINUE DIALOG
              END IF
            END IF 
          END IF
          #170905-00019 end
          #190520-00006 moved here end
          
          #190116-00010 begin
          LET lo_program_info.pi_TYPE   = lo_prog_list[li_arr_curr].spec_type
          LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].module_name
          LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].prog_name
          LET lo_program_info.pi_DESC   = lo_prog_list[li_arr_curr].prog_desc
          #190618-00014 begin
          IF (ls_download_type = cs_download_type_spec) AND adzp050_check_if_simple_sd_exists(lo_prog_list[li_arr_curr].prog_name) THEN
            LET ls_err_code = "adz-01593"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, 1)
          END IF
          #190618-00014 end
          IF (ls_download_type = cs_download_type_spec) AND 
             (NOT lb_full_check_out) AND
             #程式是否已簽出
             NOT sadzp200_alm_check_item_if_exist(lo_program_info.*,cs_user_role_pr) AND
             (
              (lo_prog_list[li_arr_curr].spec_type = "M") OR 
              (lo_prog_list[li_arr_curr].spec_type = "Q") OR 
              (lo_prog_list[li_arr_curr].spec_type = "S")
             ) AND
             lo_prog_list[li_arr_curr].identity = ms_dgenv #190520-00006 
             THEN
                #OVERWRITE -s #20241021:重新檢查.
                CALL adzp050_chk_sql_is_overwritten(lo_prog_list[li_arr_curr].prog_name, lo_prog_list[li_arr_curr].pg_ver, lo_prog_list[li_arr_curr].identity) RETURNING ls_overwritten
                #OVERWRITE -e
            LET ls_err_code = "adz-01557" --是否一併簽出程式 ?
            CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
            LET lb_full_check_out = IIF(ls_result == cs_response_yes,TRUE,FALSE)
          END IF   
          #190116-00010 end
          
          #判斷是否要執行同步簽出規格及程式(只有規格能夠同時簽出)
          LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name #190529-00028
          IF lb_full_check_out AND (ms_download_type = cs_download_type_spec) THEN 
            LET lo_prog_list[li_arr_curr].prog_selected = "Y"

            ##FULL_CHKOUT -s : 要避免改A錯B,所以只針對有規格與程式版次的程式進行處理. : 20240409 mark
            #LET lb_spec_code_has_ver = FALSE
            #IF (lo_prog_list[li_arr_curr].sd_ver IS NOT NULL) AND (lo_prog_list[li_arr_curr].pg_ver IS NOT NULL) THEN
            #  LET lb_spec_code_has_ver = TRUE
            #END IF
            ##FULL_CHKOUT -e
            #CALL adzp050_alm_check_out(cs_download_type_spec) RETURNING lb_result #170504-00039 mark        
            CALL adzp050_alm_check_out(cs_download_type_spec,lo_DZLU_T) RETURNING lb_result #170504-00039        
            IF lb_result THEN 
              LET lo_prog_list[li_arr_curr].prog_selected = "Y"
              ##FULL_CHKOUT -s : 20240409 mark
              #IF lb_spec_code_has_ver THEN
              #  CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),cs_download_type_code,ms_search) RETURNING ls_sql
              #  CALL adzp050_fill_all_list(ls_sql)
              #  FOR li_m=1 TO m_prog_list.getLength()
              #    IF m_prog_list[li_m].prog_name = ls_prog_name THEN
              #      LET m_prog_list[li_m].prog_selected = "Y"
              #      EXIT FOR
              #    END IF
              #  END FOR
              
              #  LET lb_spec_code_has_ver = FALSE
              #END IF
              ##FULL_CHKOUT -e
              #CALL adzp050_alm_check_out(cs_download_type_code) RETURNING lb_result #170504-00039 mark
              CALL adzp050_alm_check_out(cs_download_type_code,lo_DZLU_T) RETURNING lb_result #170504-00039
            END IF  
            #190529-00028 begin
            IF lb_result THEN
              CALL adzp050_check_if_report_utility(ls_prog_name) 
            END IF
            #190529-00028 end
          ELSE
            #CALL adzp050_alm_check_out(ls_download_type) RETURNING lb_result #170504-00039 mark
            CALL adzp050_alm_check_out(ls_download_type,lo_DZLU_T) RETURNING lb_result #170504-00039
            #190529-00028 begin
            IF lb_result THEN
              CALL adzp050_check_if_report_utility(ls_prog_name) 
            END IF
            #190529-00028 end
          END IF
          LET lb_full_check_out = FALSE
          LET mb_new_check_out = FALSE #180530-00008
          #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,NVL(ms_search,ls_module),"",ls_download_type) #20151130 by elena mark
          #BEGIN:20151221 by elena 
          IF ms_view_checkout == "Y" THEN
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
          ELSE
            #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,"",ls_download_type,ms_search)  #20160308 by elena 增加ls_chk_spec_type，避免簽出後查詢資料未參考類型
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search)
          END IF
          #END:20151221 by elena
          CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
          #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena mark
          CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,ls_chk_spec_type,IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
          CALL adzp050_fill_all_list(ls_sql)

        ON ACTION btn_recall

          #Begin:20160304 by elena 依程式建構版次提示使用adzp063方法
          FOR li_index = 1 TO lo_demand_list.getLength()
            IF lo_demand_list[li_index].prog_selected = "Y" THEN

   
               IF lo_demand_list[li_index].version > 1 THEN
                 IF lo_demand_list[li_index].version == 2 THEN
                    LET ls_sql = "select count(*) from dzax_t where dzax001=? "
                    PREPARE query_dzax_t FROM ls_sql
                    EXECUTE query_dzax_t USING lo_demand_list[li_index].prog_name INTO li_cnt 

                    IF li_cnt == 2 THEN
                       #版次大於1，標準轉客製
                       INITIALIZE g_errparam TO NULL
                       LET g_errparam.code =  "adz-00789"
                       LET g_errparam.popup = TRUE
                       CALL cl_err()
                    ELSE
                       #版次大於1，且非標準轉客製
                       INITIALIZE g_errparam TO NULL
                       LET g_errparam.code =  "adz-00787"
                       LET g_errparam.popup = TRUE
                       CALL cl_err()
                    END IF

                  ELSE
                     #版次大於1，且非標準轉客製   
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code =  "adz-00787"
                     LET g_errparam.popup = TRUE
                     CALL cl_err()
                  END IF
                 
               END IF

               IF lo_demand_list[li_index].version == 1 THEN
                  #版次等於1
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code =  "adz-00788"
                  LET g_errparam.popup = TRUE
                  CALL cl_err()
               END IF
             END IF
       END FOR       
   

          #End:20160304 by elena 

          #Begin:20160304 by elena 註解程式
          #LET lb_selected = FALSE
          #LET li_uncheck_out_cnt = 0
          #FOR li_index = 1 TO lo_demand_list.getLength()
          #  IF lo_demand_list[li_index].prog_selected = "Y" THEN
          #    LET lb_selected = TRUE
          #    LET li_uncheck_out_cnt = li_uncheck_out_cnt + 1
          #  END IF 
          #END FOR
          ##未勾選任何項目提示
          #IF NOT lb_selected THEN
          #  LET ls_err_code = "adz-00288"
          #  LET ls_err_msg  = "|"
          #  CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          #  CONTINUE DIALOG
          #END IF 
          ##同時僅能取消簽出一隻程式
          #IF li_uncheck_out_cnt >= 2 THEN
          #  LET ls_err_code = "adz-00358"
          #  LET ls_err_msg  = "|"
          #  CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          #  CONTINUE DIALOG
          #END IF 
          #CALL adzp050_alm_recall(ls_download_type)
          ##CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ms_search,"",ls_download_type)  #20151130 by elena
          ##Begin:20151221 by elena
          #IF ms_view_checkout == "Y" THEN
          #  CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
          #ELSE
          #  CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,"",ls_download_type,ms_search)
          #END IF
          ##End:20151221 by elena
          #CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
          ##CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
          #CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
          #CALL adzp050_fill_all_list(ls_sql)
          #End:20160304 by elena     

        -- 160504-00002 begin   
        ON ACTION btn_release
          LET lb_selected = FALSE
          LET li_release_cnt = 0
          FOR li_index = 1 TO lo_demand_list.getLength()
            IF lo_demand_list[li_index].prog_selected = "Y" THEN
              LET lb_selected = TRUE
              LET li_release_cnt = li_release_cnt + 1
              LET li_release_index = li_index
            END IF 
          END FOR
          #未勾選任何項目提示
          IF NOT lb_selected THEN
            LET ls_err_code = "adz-00852"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          END IF 
          LET lo_USER_INFO.ui_NUMBER = ms_user
          LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
          LET lo_USER_INFO.ui_LANG   = ms_lang
          LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ls_download_type)
          CALL adzp050_set_dzlm_data_from_screen_array(lo_demand_list[li_release_index].*,lo_USER_INFO.*) RETURNING lo_release_DZLM_T.*
          LET ls_role = sadzp50_get_download_match_type(ls_download_type)
          CALL sadzp200_alm_check_if_could_release(lo_release_DZLM_T.*,ls_role) RETURNING ls_result,ls_res_code,lo_mark_info.*,lo_check_out_owner.*
          CASE
            #曾過正&階段<=QC,不能釋出
            WHEN ls_result = cs_release_no
              LET ls_err_code = ls_res_code
              LET ls_err_msg  = "|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              CONTINUE DIALOG 
            #曾過正(dzlm022='P')&階段>QC,或者已經 remark掉修改段就可以釋出   
            WHEN ls_result = cs_release_yes
              LET ls_err_msg = NULL
              IF lo_check_out_owner.cool_ID IS NOT NULL THEN 
                LET ls_err_msg  = lo_check_out_owner.cool_ROLE,"|",lo_check_out_owner.cool_ID,"|"
              END IF 
             CALL sadzp000_msg_question_box(ls_res_code,ls_res_code,ls_err_msg,0) RETURNING ls_result
             IF ls_result = cs_response_yes THEN 
                CALL adzp050_alm_check_in(ls_download_type,TRUE)
                IF ms_view_checkout == "Y" THEN
                  CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
                ELSE
                  CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,"",ls_download_type,ms_search)
                END IF
                CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
                CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
                CALL adzp050_fill_all_list(ls_sql)
              END IF
            #未曾過正,必須要還原(remark掉本次修改)才能釋出   
            WHEN ls_result = cs_release_mark
              LET ls_err_code = ls_res_code
              LET ls_err_msg  = "|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              LET ls_err_code = lo_mark_info.mi_code
              LET ls_err_msg  = "\n",
                                "Line no : ",lo_mark_info.mi_line_no,"\n",
                                "Code : ",lo_mark_info.mi_line_code,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              CONTINUE DIALOG 
          END CASE 
        -- 160504-00002 end
        
        ON ACTION btn_check_in
          LET lb_selected = FALSE
          LET li_check_in_cnt = 0
          FOR li_index = 1 TO lo_demand_list.getLength()
            IF lo_demand_list[li_index].prog_selected = "Y" THEN
              LET lb_selected = TRUE
              LET li_check_in_cnt = li_check_in_cnt + 1
            END IF 
          END FOR
          #未勾選任何項目提示
          IF NOT lb_selected THEN
            LET ls_err_code = "adz-00325"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          END IF 
          #同時僅能簽入一隻程式
          IF li_check_in_cnt >= 2 THEN
            LET ls_err_code = "adz-00362"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          END IF 
          #161004-00011 begin
          IF (ms_DGENV = cs_dgenv_customize) AND (ms_erpalm = "Y") THEN  
             LET ls_err_code = "adz-00903"
             CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,"",0) RETURNING ls_result
             IF ls_result <> cs_response_yes THEN
               CONTINUE DIALOG
             END IF 
          END IF
          #161004-00011 end
          CALL adzp050_alm_check_in(ls_download_type,FALSE)
          #CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ms_search,"",ls_download_type)  #20151130 by elena
          #Begin:20151221 by elena
          IF ms_view_checkout == "Y" THEN
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
          ELSE
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,"",ls_download_type,ms_search)
          END IF
          #End:20151221 by elena
          CALL DIALOG.setArrayAttributes("sr_demand_list", m_demand_list_color)
          #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
          CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
          CALL adzp050_fill_all_list(ls_sql)

        ON ACTION btn_view_template
          LET ls_current_item = DIALOG.getCurrentItem()
          CASE 
            WHEN ls_current_item = "sr_demand_list.lbl_alm_ckb_select" 
              LET li_arr_curr = ARR_CURR()
              LET lo_program_info.pi_MODULE = lo_demand_list[li_arr_curr].module_name
              LET lo_program_info.pi_NAME   = lo_demand_list[li_arr_curr].prog_name
              LET lo_program_info.pi_DESC   = lo_demand_list[li_arr_curr].prog_desc
            WHEN ls_current_item = "sr_proglist.lbl_ckb_select" 
              LET li_arr_curr = ARR_CURR()
              LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].module_name
              LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].prog_name
              LET lo_program_info.pi_DESC   = lo_prog_list[li_arr_curr].prog_desc
          END CASE

          CALL lo_template_list.clear()
          LET lb_result = TRUE
          CALL sadzp050_tple_run(lo_program_info.*,lo_template_list) RETURNING lb_result, lo_template_list

        #180803-00013 begin
        ON ACTION btn_export_list
          CALL adzp050_export_inquiry_list(lo_prog_list,lo_demand_list) RETURNING lb_result,ls_result        
        #180803-00013 end
        
        
        ON ACTION btn_view_alm
          LET ls_current_item = DIALOG.getCurrentItem()
          CASE 
            WHEN ls_current_item = "sr_demand_list.lbl_alm_ckb_select" 
              LET li_arr_curr = ARR_CURR()
              LET lo_program_info.pi_TYPE   = lo_demand_list[li_arr_curr].spec_type
              LET lo_program_info.pi_MODULE = lo_demand_list[li_arr_curr].module_name
              LET lo_program_info.pi_NAME   = lo_demand_list[li_arr_curr].prog_name
              LET lo_program_info.pi_DESC   = lo_demand_list[li_arr_curr].prog_desc
              LET ls_sd_ver                 = lo_demand_list[li_arr_curr].sd_ver #180117-00009
              LET ls_pr_ver                 = lo_demand_list[li_arr_curr].pg_ver #180117-00009
            WHEN ls_current_item = "sr_proglist.lbl_ckb_select" 
              LET li_arr_curr = ARR_CURR()
              LET lo_program_info.pi_TYPE   = lo_prog_list[li_arr_curr].spec_type
              LET lo_program_info.pi_MODULE = lo_prog_list[li_arr_curr].module_name
              LET lo_program_info.pi_NAME   = lo_prog_list[li_arr_curr].prog_name
              LET lo_program_info.pi_DESC   = lo_prog_list[li_arr_curr].prog_desc
              LET ls_sd_ver                 = lo_prog_list[li_arr_curr].sd_ver #180117-00009
              LET ls_pr_ver                 = lo_prog_list[li_arr_curr].pg_ver #180117-00009
          END CASE
          CALL sadzp200_alm_get_owner_list(lo_program_info.*) RETURNING lo_check_out_owner_list 
          LET ls_check_out_owner_list = " " 
          FOR li_check_out_owner_list = 1 TO lo_check_out_owner_list.getLength()
            IF lo_check_out_owner_list[li_check_out_owner_list].cool_ROLE IS NOT NULL THEN
              LET ls_client_info = adzp050_get_client_info_string(lo_program_info.pi_NAME,IIF(lo_check_out_owner_list[li_check_out_owner_list].cool_ROLE == cs_user_role_sd,ls_sd_ver,ls_pr_ver),lo_check_out_owner_list[li_check_out_owner_list].cool_ROLE) #180117-00009
              LET ls_check_out_owner_list = ls_check_out_owner_list,cs_CRLF,
                                            "Role : ",lo_check_out_owner_list[li_check_out_owner_list].cool_ROLE,cs_CRLF, 
                                            "ID : ",lo_check_out_owner_list[li_check_out_owner_list].cool_ID,cs_CRLF,
                                            "Name : ",lo_check_out_owner_list[li_check_out_owner_list].cool_NAME,cs_CRLF,
                                            "Request Number : ",lo_check_out_owner_list[li_check_out_owner_list].cool_REQUEST_NO,cs_CRLF,
                                            "Request Sequence : ",lo_check_out_owner_list[li_check_out_owner_list].cool_SEQUENCE_NO,cs_CRLF, #180117-00009
                                            ls_client_info #180117-00009 
            END IF                                                   
          END FOR
          
          LET ls_err_code = "adz-00389"
          LET ls_err_msg  = lo_program_info.pi_NAME,"|",ls_check_out_owner_list,"|"
          CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, 1)

        ON ACTION btn_merge
          LET g_patch_mode = TRUE
          IF cl_ask_confirm_parm("adz-00488","") THEN
            LET li_arr_curr = ARR_CURR()

            #161027-00001 begin
            IF ms_cursor_focus_on = cs_focus_on_program THEN 
              LET lo_MERGE_SYNC_PARA.msp_prog_name   = lo_prog_list[li_arr_curr].prog_name
              LET lo_MERGE_SYNC_PARA.msp_module_name = lo_prog_list[li_arr_curr].module_name
              LET lo_MERGE_SYNC_PARA.msp_spec_type   = lo_prog_list[li_arr_curr].spec_type
              LET lo_MERGE_SYNC_PARA.msp_dgenv       = lo_prog_list[li_arr_curr].identity
              LET lo_MERGE_SYNC_PARA.msp_merge_code  = lo_prog_list[li_arr_curr].merge_code -- 170307-00058
              LET lo_MERGE_SYNC_PARA.msp_sync_code   = lo_prog_list[li_arr_curr].sync_code -- 170307-00058
              LET lo_prog_list[li_arr_curr].prog_selected = "N"
            ELSE
              LET lo_MERGE_SYNC_PARA.msp_prog_name   = lo_demand_list[li_arr_curr].prog_name
              LET lo_MERGE_SYNC_PARA.msp_module_name = lo_demand_list[li_arr_curr].module_name
              LET lo_MERGE_SYNC_PARA.msp_spec_type   = lo_demand_list[li_arr_curr].spec_type
              LET lo_MERGE_SYNC_PARA.msp_dgenv       = lo_demand_list[li_arr_curr].identity
              LET lo_MERGE_SYNC_PARA.msp_merge_code  = lo_demand_list[li_arr_curr].merge_code -- 170307-00058
              LET lo_MERGE_SYNC_PARA.msp_sync_code   = lo_demand_list[li_arr_curr].sync_code -- 170307-00058
              LET lo_demand_list[li_arr_curr].prog_selected = "N"
            END IF   

            DISPLAY cs_message_tag,"Merge program : ",lo_MERGE_SYNC_PARA.msp_prog_name
            -- 170307-00058 mark begin
            { 
            IF ms_cursor_focus_on = cs_focus_on_demand THEN 
              IF cl_ask_confirm_parm("adz-00925","") THEN
                CALL adzp050_merge_sync_check_in(lo_demand_list[li_arr_curr].*) RETURNING lb_result
                IF lb_result THEN 
                  CALL adzp050_execute_merge_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
                ELSE
                  DISPLAY cs_error_tag,"Check in program not success !!"
                END IF  
              ELSE
                DISPLAY cs_message_tag,"Abort merge procedure."  
              END IF
            ELSE
              CALL adzp050_execute_merge_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
            END IF
            }  
            -- 170307-00058 mark end 

            -- 170307-00058 begin
            IF (ms_cursor_focus_on = cs_focus_on_demand) OR (adzp050_check_if_check_out(lo_MERGE_SYNC_PARA.msp_prog_name)) THEN 
              -- 簽出中
              CASE
                WHEN lo_MERGE_SYNC_PARA.msp_merge_code = "N" 
                  IF cl_ask_confirm_parm("adz-00978","") THEN 
                    CALL cl_progress_bar(3)
                    CALL cl_progress_ing("Checking in ...")
                    CALL adzp050_merge_sync_check_in(lo_demand_list[li_arr_curr].*) RETURNING lb_result
                    IF lb_result THEN 
                      CALL cl_progress_ing("Merging, wait a moment ...")
                      CALL adzp050_execute_merge_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
                      CALL cl_progress_ing("Finalizing ...")
                    ELSE
                      LET ls_err_code = "adz-00778"
                      LET ls_err_msg  = "|"
                      CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                    END IF  
                  END IF
                  #CONTINUE DIALOG
                WHEN lo_MERGE_SYNC_PARA.msp_merge_code = "Y"
                  CALL adzp050_get_merge_patch_no(lo_MERGE_SYNC_PARA.msp_prog_name) RETURNING ls_merge_patch_no
                  LET ls_err_code = "adz-00979"
                  LET ls_err_msg  = ls_merge_patch_no,"|"
                  CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                  CONTINUE DIALOG
              OTHERWISE
                LET ls_err_code = "adz-00977"
                LET ls_err_msg  = "|"
                CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                CONTINUE DIALOG
              END CASE 
            ELSE
              -- 未簽出
              CASE
                WHEN lo_MERGE_SYNC_PARA.msp_merge_code = "N" 
                  CALL cl_progress_bar(2)
                  CALL cl_progress_ing("Merging, wait a moment ...")
                  CALL adzp050_execute_merge_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
                  CALL cl_progress_ing("Finalizing ...")
                WHEN lo_MERGE_SYNC_PARA.msp_merge_code = "Y"
                  CALL adzp050_get_merge_patch_no(lo_MERGE_SYNC_PARA.msp_prog_name) RETURNING ls_merge_patch_no
                  LET ls_err_code = "adz-00976"
                  LET ls_err_msg  = ls_merge_patch_no,"|"
                  CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                  CONTINUE DIALOG
              OTHERWISE
                LET ls_err_code = "adz-00977"
                LET ls_err_msg  = "|"
                CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                CONTINUE DIALOG
              END CASE 
            END IF
            -- 170307-00058 end
            
            #161027-00001 end
            
            {
            #161027-00001 mark begin
            LET ls_prog_name   = lo_prog_list[li_arr_curr].prog_name
            LET ls_module_name = lo_prog_list[li_arr_curr].module_name
            LET ls_spec_type   = lo_prog_list[li_arr_curr].spec_type
            LET ls_dgenv       = lo_prog_list[li_arr_curr].identity
            
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
            IF lo_DZAF_T.DZAF002 IS NOT NULL THEN
              LET lb_result = TRUE
              CALL sadzi888_07_auto_merge(lo_DZAF_T.*) RETURNING lb_result,ls_message
              IF NOT lb_result THEN
                LET ls_err_code = "adz-00489"
                LET ls_err_msg  = ls_message,"|"
                CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
              ELSE              
                LET ls_err_code = "adz-00490"
                LET ls_err_msg  = ""
                CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
              END IF
              #r.c
              IF lb_result THEN
                CALL adzp050_compile_4gl(ls_prog_name,ls_module_name) RETURNING lb_result
                IF NOT lb_result THEN 
                  LET ls_err_code = "adz-00033"
                  LET ls_err_msg  = ""
                  CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                END IF  
              END IF 
              #r.l
              IF lb_result THEN
                CALL adzp050_link_4gl(ls_prog_name,ls_module_name) RETURNING lb_result 
                IF NOT lb_result THEN 
                  LET ls_err_code = "adz-00035"
                  LET ls_err_msg  = ""
                  CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                END IF  
              END IF 
            END IF
            #161027-00001 mark end
            }
          END IF
          
          IF (ms_view_checkout = "Y") THEN
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
          ELSE
            CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search) 
          END IF
          #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
          CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
          CALL adzp050_fill_all_list(ls_sql)
          LET g_patch_mode = FALSE

        ON ACTION btn_sync
          #170626-00037 begin
          IF ms_topind <> cs_industry_type_standard THEN

            LET ls_command = "r.r adzp640"
            DISPLAY cs_command_tag,ls_command
            RUN ls_command WITHOUT WAITING
            
          END IF
          #170626-00037 end
          {
          #170626-00037 mark begin
          IF cl_ask_confirm_parm("adz-00528","") THEN
            LET li_arr_curr = ARR_CURR()

            #161027-00001 begin
            IF ms_cursor_focus_on = cs_focus_on_program THEN 
              LET lo_MERGE_SYNC_PARA.msp_prog_name   = lo_prog_list[li_arr_curr].prog_name
              LET lo_MERGE_SYNC_PARA.msp_module_name = lo_prog_list[li_arr_curr].module_name
              LET lo_MERGE_SYNC_PARA.msp_spec_type   = lo_prog_list[li_arr_curr].spec_type
              LET lo_MERGE_SYNC_PARA.msp_dgenv       = lo_prog_list[li_arr_curr].identity
              LET lo_MERGE_SYNC_PARA.msp_merge_code  = lo_prog_list[li_arr_curr].merge_code -- 170307-00058
              LET lo_MERGE_SYNC_PARA.msp_sync_code   = lo_prog_list[li_arr_curr].sync_code -- 170307-00058
              LET lo_prog_list[li_arr_curr].prog_selected = "N"
            ELSE
              LET lo_MERGE_SYNC_PARA.msp_prog_name   = lo_demand_list[li_arr_curr].prog_name
              LET lo_MERGE_SYNC_PARA.msp_module_name = lo_demand_list[li_arr_curr].module_name
              LET lo_MERGE_SYNC_PARA.msp_spec_type   = lo_demand_list[li_arr_curr].spec_type
              LET lo_MERGE_SYNC_PARA.msp_dgenv       = lo_demand_list[li_arr_curr].identity
              LET lo_MERGE_SYNC_PARA.msp_merge_code  = lo_demand_list[li_arr_curr].merge_code -- 170307-00058
              LET lo_MERGE_SYNC_PARA.msp_sync_code   = lo_demand_list[li_arr_curr].sync_code -- 170307-00058
              LET lo_demand_list[li_arr_curr].prog_selected = "N"
            END IF  

            DISPLAY cs_message_tag,"Synchronize program : ",lo_MERGE_SYNC_PARA.msp_prog_name 
            -- 170307-00058 mark begin
            #IF ms_cursor_focus_on = cs_focus_on_demand THEN 
            #  IF cl_ask_confirm_parm("adz-00924","") THEN
            #    CALL adzp050_merge_sync_check_in(lo_demand_list[li_arr_curr].*) RETURNING lb_result
            #    IF lb_result THEN 
            #      CALL adzp050_execute_sync_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
            #    ELSE
            #      DISPLAY cs_error_tag,"Check in program not success !!"
            #    END IF  
            #  ELSE
            #    DISPLAY cs_message_tag,"Abort synchronize procedure."  
            #  END IF
            #ELSE
            #  CALL adzp050_execute_sync_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
            #END IF
            -- 170307-00058 mark end          
            #161027-00001 end

            -- 170307-00058 begin
            IF (ms_cursor_focus_on = cs_focus_on_demand) OR (adzp050_check_if_check_out(lo_MERGE_SYNC_PARA.msp_prog_name)) THEN 
              -- 簽出中
              CASE
                WHEN lo_MERGE_SYNC_PARA.msp_sync_code = "N" 
                  IF cl_ask_confirm_parm("adz-00982","") THEN 
                    CALL cl_progress_bar(3)
                    CALL cl_progress_ing("Checking in ...")
                    CALL adzp050_merge_sync_check_in(lo_demand_list[li_arr_curr].*) RETURNING lb_result
                    IF lb_result THEN 
                      CALL cl_progress_ing("Synclizeing, wait a moment ...")
                      CALL adzp050_execute_sync_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
                      CALL cl_progress_ing("Finalizing ...")
                    ELSE
                      LET ls_err_code = "adz-00778"
                      LET ls_err_msg  = "|"
                      CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                    END IF  
                  END IF
                  #CONTINUE DIALOG
                WHEN lo_MERGE_SYNC_PARA.msp_sync_code = "Y"
                  CALL adzp050_get_sync_request_no(lo_MERGE_SYNC_PARA.msp_prog_name) RETURNING ls_sync_request_no
                  LET ls_err_code = "adz-00983"
                  LET ls_err_msg  = ls_sync_request_no,"|"
                  CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                  CONTINUE DIALOG
              OTHERWISE
                LET ls_err_code = "adz-00981"
                LET ls_err_msg  = "|"
                CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                CONTINUE DIALOG
              END CASE 
            ELSE
              -- 未簽出
              CASE
                WHEN lo_MERGE_SYNC_PARA.msp_sync_code = "N" 
                  CALL cl_progress_bar(2)
                  CALL cl_progress_ing("Synclizeing, wait a moment ...")
                  CALL adzp050_execute_sync_procedure(lo_MERGE_SYNC_PARA.*) RETURNING lb_result
                  CALL cl_progress_ing("Finalizing ...")
                WHEN lo_MERGE_SYNC_PARA.msp_sync_code = "Y"
                  CALL adzp050_get_sync_request_no(lo_MERGE_SYNC_PARA.msp_prog_name) RETURNING ls_sync_request_no
                  LET ls_err_code = "adz-00980"
                  LET ls_err_msg  = ls_sync_request_no,"|"
                  CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                  CONTINUE DIALOG
              OTHERWISE
                LET ls_err_code = "adz-00981"
                LET ls_err_msg  = "|"
                CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
                CONTINUE DIALOG
              END CASE 
            END IF
            -- 170307-00058 end          
            
            #161027-00001 mark begin
            #LET ls_prog_name   = lo_prog_list[li_arr_curr].prog_name
            #LET ls_module_name = lo_prog_list[li_arr_curr].module_name
            #LET ls_spec_type   = lo_prog_list[li_arr_curr].spec_type
            #LET ls_dgenv       = lo_prog_list[li_arr_curr].identity
            
            #CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
            #IF lo_DZAF_T.DZAF002 IS NOT NULL THEN
            #  LET lb_result = TRUE
            #  CALL sadzp060_4_start_sync(lo_DZAF_T.*) RETURNING lb_result,ls_message
            #  IF NOT lb_result THEN
            #    LET ls_err_code = "adz-00529"
            #    LET ls_err_msg  = ls_message,"|"
            #    CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
            #  ELSE              
            #    LET ls_err_code = "adz-00530"
            #    LET ls_err_msg  = ""
            #    CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
            #  END IF
            #END IF
            #161027-00001 mark end
            
            IF (ms_view_checkout = "Y") THEN
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,"","",ls_download_type,"")
            ELSE
              CALL adzp050_fill_demand_list(ms_erpalm,ms_user,ls_module,ls_chk_spec_type,ls_download_type,ms_search) 
            END IF
            #CALL adzp050_get_all_list_sql(ms_erpalm,NVL(ms_search,ls_module),"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type) RETURNING ls_sql  #20151130 by elena
            CALL adzp050_get_all_list_sql(ms_erpalm,ls_module,"",IIF(ls_get_last_ver == "Y",TRUE,FALSE),ls_download_type,ms_search) RETURNING ls_sql
            CALL adzp050_fill_all_list(ls_sql)
            
          END IF  
          #170626-00037 mark end
          }

        ON ACTION btn_view_sync
          LET li_arr_curr = ARR_CURR()
          IF ms_cursor_focus_on = cs_focus_on_program THEN 
            LET ls_industry_type = lo_prog_list[li_arr_curr].industry_type
            LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name
          ELSE
            LET ls_industry_type = lo_demand_list[li_arr_curr].industry_type
            LET ls_prog_name = lo_demand_list[li_arr_curr].prog_name
          END IF
          #IF ls_industry_type <> ms_topind THEN #170307-00058 mark
            LET ls_command = "r.r adzq620 ",ls_prog_name
            CALL cl_cmdrun_openpipe("r.r",ls_command,FALSE) RETURNING lb_return,ls_retmsg        
          #END IF #170307-00058 mark  

        #161028-00001 begin
        ON ACTION btn_download_standard
          LET lb_selected = FALSE
          FOR li_index = 1 TO lo_prog_list.getLength()
            IF lo_prog_list[li_index].prog_selected = "Y" THEN
              LET lb_selected = TRUE
            END IF 
          END FOR
          FOR li_index = 1 TO lo_demand_list.getLength()
            IF lo_demand_list[li_index].prog_selected = "Y" THEN
              LET lb_selected = TRUE
            END IF 
          END FOR
          IF NOT lb_selected THEN
            LET ls_err_code = "adz-00343"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE DIALOG
          END IF 
          LET li_arr_curr = ARR_CURR()
          IF (ms_download_type = cs_download_type_spec) OR 
             (ms_download_type = cs_download_type_code) OR 
             (ms_download_type = cs_download_type_4rp) OR
             (ms_download_type = cs_download_type_xrp) THEN --230109-00005#1
            #先設定抓取版本必要的參數
            IF ms_cursor_focus_on = cs_focus_on_program THEN 
              LET lo_MERGE_SYNC_PARA.msp_prog_name   = lo_prog_list[li_arr_curr].prog_name
              LET lo_MERGE_SYNC_PARA.msp_prog_desc   = lo_prog_list[li_arr_curr].prog_desc
              LET lo_MERGE_SYNC_PARA.msp_module_name = adzp050_get_standard_module(lo_prog_list[li_arr_curr].module_name)
              LET lo_MERGE_SYNC_PARA.msp_spec_type   = lo_prog_list[li_arr_curr].spec_type
              LET lo_MERGE_SYNC_PARA.msp_identity    = cs_dgenv_standard #lo_prog_list[li_arr_curr].identity
              LET lo_MERGE_SYNC_PARA.msp_dgenv       = cs_dgenv_standard
              LET lo_prog_list[li_arr_curr].prog_selected = "N"
            ELSE
              LET lo_MERGE_SYNC_PARA.msp_prog_name   = lo_demand_list[li_arr_curr].prog_name
              LET lo_MERGE_SYNC_PARA.msp_prog_desc   = lo_demand_list[li_arr_curr].prog_desc
              LET lo_MERGE_SYNC_PARA.msp_module_name = adzp050_get_standard_module(lo_demand_list[li_arr_curr].module_name)
              LET lo_MERGE_SYNC_PARA.msp_spec_type   = lo_demand_list[li_arr_curr].spec_type
              LET lo_MERGE_SYNC_PARA.msp_identity    = cs_dgenv_standard #lo_demand_list[li_arr_curr].identity
              LET lo_MERGE_SYNC_PARA.msp_dgenv       = cs_dgenv_standard
              LET lo_demand_list[li_arr_curr].prog_selected = "N"
            END IF
            #取得當前標準版次
            CALL sadzp050_zip_get_current_version(lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_spec_type,lo_MERGE_SYNC_PARA.msp_dgenv) RETURNING lo_dzaf_t.* #180418-00019
            #沒有標準版次就不能下載
            IF lo_dzaf_t.DZAF002 IS NOT NULL THEN 
              LET lo_MERGE_SYNC_PARA.msp_version = lo_dzaf_t.DZAF002
              LET lo_MERGE_SYNC_PARA.msp_sd_ver  = lo_dzaf_t.DZAF003
              LET lo_MERGE_SYNC_PARA.msp_pr_ver  = lo_dzaf_t.DZAF004
              LET lb_success = TRUE
              CALL adzp050_set_download_progress(0)
              CALL lo_curr_form.setElementHidden("formonly.pgb_main",FALSE)
              CALL adzp050_set_download_progress(50)
              CASE 
                WHEN (ms_download_type = cs_download_type_spec)
                  IF lo_dzaf_t.DZAF003 IS NOT NULL THEN 
                    IF (lo_MERGE_SYNC_PARA.msp_spec_type = "M") OR (lo_MERGE_SYNC_PARA.msp_spec_type = "S") OR (lo_MERGE_SYNC_PARA.msp_spec_type = "F") THEN 
                      CALL adzp050_generate_tsd_file(lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_module_name,lo_MERGE_SYNC_PARA.msp_spec_type,lo_MERGE_SYNC_PARA.msp_sd_ver,lo_MERGE_SYNC_PARA.msp_pr_ver ,lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_sd_ver,lo_MERGE_SYNC_PARA.msp_pr_ver,lo_MERGE_SYNC_PARA.msp_dgenv) RETURNING lb_result
                      CALL adzp050_set_download_progress(100)
                      CALL adzp050_download_form_pack(lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_module_name,lo_MERGE_SYNC_PARA.msp_identity,"","",ms_client_path,cs_zip_name_tzs,ms_erpalm,TRUE) RETURNING lb_result
                    ELSE
                      DISPLAY cs_error_tag,"Standard download not support this spec type : ",lo_MERGE_SYNC_PARA.msp_spec_type   
                      LET lb_success = FALSE
                      LET ls_err_code = "adz-00937"
                      LET ls_err_msg  = lo_MERGE_SYNC_PARA.msp_spec_type,"|"
                      CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                    END IF
                  ELSE  
                    DISPLAY cs_error_tag,"Can not find spec version, skip download."  
                    LET lb_success = FALSE
                    LET ls_err_code = "adz-00934"
                    LET ls_err_msg  = "|"
                    CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                  END IF  
                WHEN (ms_download_type = cs_download_type_code)
                  IF lo_dzaf_t.DZAF004 IS NOT NULL THEN 
                    CALL adzp050_generate_tap_file(lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_module_name,lo_MERGE_SYNC_PARA.msp_pr_ver,lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_pr_ver,lo_MERGE_SYNC_PARA.msp_spec_type,lo_MERGE_SYNC_PARA.msp_dgenv) RETURNING lb_result
                    CALL adzp050_set_download_progress(100)
                    CALL adzp050_download_code_pack(lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_module_name,lo_MERGE_SYNC_PARA.msp_identity,"","",ms_client_path,IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)),ms_erpalm,TRUE) RETURNING lb_result #170208-00008 #190325-00039
                  ELSE
                    DISPLAY cs_error_tag,"Can not find code version, skip download."  
                    LET lb_success = FALSE
                    LET ls_err_code = "adz-00935"
                    LET ls_err_msg  = "|"
                    CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                  END IF
                WHEN (ms_download_type = cs_download_type_4rp) OR
                     (ms_download_type = cs_download_type_xrp) --230109-00005#1
                  IF lo_dzaf_t.DZAF004 IS NOT NULL THEN 
                    LET mb_result = FALSE
                    LET lo_program_info.pi_MODULE = lo_MERGE_SYNC_PARA.msp_module_name
                    LET lo_program_info.pi_NAME   = lo_MERGE_SYNC_PARA.msp_prog_name
                    LET lo_program_info.pi_DESC   = lo_MERGE_SYNC_PARA.msp_prog_desc
                    LET ls_identity               = lo_MERGE_SYNC_PARA.msp_identity
                    CALL mo_template_list.clear() 
                    CALL sadzp050_tple_get_template_records(ms_lang,lo_program_info.*,mo_template_list) RETURNING mb_result, mo_template_list
                    CALL adzp050_set_download_progress(100)
                    CALL adzp050_download_4rp_xrp_pack(DIALOG,cs_run_type_normal,li_arr_curr,lo_MERGE_SYNC_PARA.msp_prog_name,lo_MERGE_SYNC_PARA.msp_module_name,lo_MERGE_SYNC_PARA.msp_spec_type,lo_MERGE_SYNC_PARA.msp_pr_ver,lo_MERGE_SYNC_PARA.msp_identity,"","",ms_client_path,cs_zip_name_tzt,mo_template_list) RETURNING lb_result
                  ELSE
                    DISPLAY cs_error_tag,"Can not find code version, skip download."  
                    LET lb_success = FALSE
                    LET ls_err_code = "adz-00935"
                    LET ls_err_msg  = "|"
                    CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                  END IF
              END CASE
              CALL lo_curr_form.setElementHidden("formonly.pgb_main",TRUE)
              IF lb_success THEN
                CALL cl_ask_confirm3('adz-00940',"")
              END IF
            ELSE 
              DISPLAY cs_error_tag,"There is no any standard version for program ",lo_MERGE_SYNC_PARA.msp_prog_name,", skip download."
              LET ls_err_code = "adz-00936"
              LET ls_err_msg  = lo_MERGE_SYNC_PARA.msp_prog_name,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            END IF  
          ELSE
            DISPLAY cs_error_tag,"Standard download not support for ",ms_download_type," type !"            
            LET ls_err_code = "adz-00933"
            LET ls_err_msg  = ms_download_type,"|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          END IF  
        #161028-00001 end

        #170504-00039 begin
        ON ACTION preview_4fd
          LET ls_current_item = DIALOG.getCurrentItem()
          LET li_arr_curr = ARR_CURR()
          CALL security.RandomGenerator.CreateUUIDString() RETURNING ls_GUID
          LET ls_preview_log = os.Path.join(FGL_GETENV("TEMPDIR"),'adzp050_preview'||ls_GUID||".log")
          DISPLAY cs_message_tag,"Preview log on : ",ls_preview_log 
          CASE
            WHEN ls_current_item = "sr_proglist.lbl_ckb_select"
              LET ls_spec_type = lo_prog_list[li_arr_curr].spec_type
              LET ls_prog_name = lo_prog_list[li_arr_curr].prog_name
            WHEN ls_current_item = "sr_demand_list.lbl_alm_ckb_select"
              LET ls_spec_type = lo_demand_list[li_arr_curr].spec_type
              LET ls_prog_name = lo_demand_list[li_arr_curr].prog_name
          END CASE  
          IF (ls_spec_type <> 'M') AND (ls_spec_type <> 'S') AND (ls_spec_type <> 'Q') AND (ls_spec_type <> 'F') THEN
            LET ls_err_code = "adz-01196"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          ELSE 
            #azzp189 = r.p
            LET ls_command = "r.r azzp189 '",ls_prog_name,"' '",ms_lang,"' | tee '",ls_preview_log,"'"
            DISPLAY cs_command_tag,ls_command
            CALL cl_cmdrun_openpipe("r.r",ls_command,TRUE) RETURNING lb_return,ls_retmsg
            CALL adzp050_check_preview_result(ls_preview_log) RETURNING lb_result,ls_result
            IF NOT lb_result THEN
              LET ls_err_code = "adz-01197"
              LET ls_err_msg  = ls_result,"|"
              CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, 1)
            END IF
            CALL os.Path.delete(ls_preview_log) RETURNING lb_result
          END IF  
        #170504-00039 end
        
        ON ACTION CLOSE
          LET INT_FLAG=FALSE         
          EXIT DIALOG
          
        ON ACTION EXIT
          LET INT_FLAG=FALSE         
          EXIT DIALOG  

        #Begin:170915-00007
        ON ACTION controlg
           CALL cl_cmdrun("adzp009")
        #End:170915-00007
        
      END DIALOG
  OTHERWISE 
    DISPLAY cs_error_tag,"No any argument could be done."   
  END CASE

END FUNCTION

FUNCTION adzp050_finalize(p_fault)
DEFINE
  p_fault BOOLEAN

  #241203-00006 begin
  IF p_fault THEN
    EXIT PROGRAM -1 
  END IF
  #241203-00006 end
  
END FUNCTION

FUNCTION adzp050_get_progress(p_step,p_loop,p_inc)
DEFINE
  p_step INTEGER,
  p_loop INTEGER,
  p_inc  INTEGER
DEFINE
  li_step INTEGER,
  li_loop INTEGER,
  li_inc  INTEGER,
  li_all_step INTEGER,
  li_progress INTEGER 
DEFINE
  li_return     INTEGER,
  li_return_inc INTEGER    

  LET li_step = p_step 
  LET li_loop = p_loop
  LET li_inc  = p_inc  

  LET li_all_step = li_step * li_loop
  LET li_progress = (li_inc/li_all_step)*100

  LET li_inc = li_inc + 1

  LET li_return = li_progress
  LET li_return_inc = li_inc

  IF mb_debug THEN
    DISPLAY "[Return Progress] ",li_return
    DISPLAY "[Return Increase] ",li_return_inc
  END IF 
  
  RETURN li_return, li_return_inc 
  
END FUNCTION 

FUNCTION adzp050_check_version_if_exist(p_download_type,p_program_name,p_sd_version,p_pg_version)
DEFINE
  p_download_type STRING,
  p_program_name  STRING,
  p_sd_version    STRING,  
  p_pg_version    STRING  
DEFINE
  ls_download_type STRING,
  ls_program_name  STRING,
  ls_sd_version    STRING,  
  ls_pg_version    STRING,  
  ls_err_code      STRING,   
  ls_err_msg       STRING
DEFINE
  lb_return BOOLEAN  

  LET ls_download_type = p_download_type
  LET ls_program_name  = p_program_name
  LET ls_sd_version    = p_sd_version  
  LET ls_pg_version    = p_pg_version  

  LET lb_return = TRUE
  
  CASE
    WHEN ls_download_type = cs_download_type_spec
      IF NVL(ls_sd_version.trim(),cs_null_default)=cs_null_default THEN
        LET lb_return = FALSE
        LET ls_err_code = "adz-00298"
        LET ls_err_msg  = ls_program_name,"|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
      END IF  
    WHEN ls_download_type = cs_download_type_code
      IF NVL(ls_pg_version.trim(),cs_null_default)=cs_null_default THEN
        LET lb_return = FALSE
        LET ls_err_code = "adz-00299"
        LET ls_err_msg  = ls_program_name,"|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
      END IF  
  OTHERWISE   
  END CASE

  RETURN lb_return
  
END FUNCTION 

#一般程式下載
FUNCTION adzp050_multi_download(p_DIALOG,p_module_name,p_download_type)
DEFINE
  p_DIALOG        ui.DIALOG,
  p_module_name   STRING,
  p_download_type STRING 
DEFINE 
  ls_module_name   STRING,
  ls_download_type STRING, 
  lo_prog_list     DYNAMIC ARRAY OF T_PROG_LIST,
  li_rec_cnt       INTEGER,
  ls_prog_name     STRING,
  ls_tgl_path      STRING,
  ls_temp_path     STRING,
  ls_client_path   STRING,
  li_file_counts   INTEGER,
  ls_file_counts   STRING, 
  li_loops         INTEGER,
  lb_success       BOOLEAN,
  lb_complete      BOOLEAN,
  ls_spec_type     STRING,
  ls_sd_version    STRING,
  ls_pg_version    STRING,
  li_loop          INTEGER,
  li_loop_cnt      INTEGER,
  li_inc           INTEGER,
  li_progress      INTEGER,
  li_step          INTEGER,
  ls_err_code      STRING,
  ls_err_msg       STRING,
  ls_dgenv         STRING,
  ls_identity      STRING,
  ls_industry_type STRING, #170208-00008
  ls_result        STRING, #170208-00008
  lb_if_download_diff BOOLEAN, #170208-00008
  lb_result        BOOLEAN, #170208-00008   
  lo_DZAF_T        T_DZAF_T,
  #lo_curr_DZAF_T   T_DZAF_T,
  ls_form_zip_ext_name     STRING,
  ls_code_zip_ext_name     STRING,
  ls_all_zip_ext_name      STRING,
  ls_template_zip_ext_name STRING,
  ls_orig_prog_name  STRING,
  ls_orig_sd_version STRING,
  ls_orig_pg_version STRING,
  ls_separator   STRING, 
  li_time_start  DATETIME HOUR TO FRACTION(5),
  li_time_end    DATETIME HOUR TO FRACTION(5)  
DEFINE
  lb_return  BOOLEAN  
  
  LET lo_prog_list.*   = m_prog_list.*
  LET ls_module_name   = p_module_name
  LET ls_download_type = NVL(p_download_type,cs_download_type_all)

  LET ls_separator = os.Path.separator()
  
  LET ls_temp_path   = FGL_GETENV("TEMPDIR")
  LET ls_client_path = ms_client_path 
  LET lb_return      = TRUE
  LET li_loops       = 1

  CALL adzp050_get_download_file_counts() RETURNING li_file_counts

  FOR li_rec_cnt = 1 TO lo_prog_list.getLength()
    LET lb_success  = TRUE
    LET lb_complete = TRUE  
    
    IF lo_prog_list[li_rec_cnt].prog_selected = "Y" THEN

      #已執行下載, 所以將執行過的程式取消打勾    
      LET lo_prog_list[li_rec_cnt].prog_selected = "N"

      LET ls_prog_name   = lo_prog_list[li_rec_cnt].prog_name
      LET ls_module_name = lo_prog_list[li_rec_cnt].module_name
      LET ls_spec_type   = lo_prog_list[li_rec_cnt].spec_type
      LET ls_dgenv       = lo_prog_list[li_rec_cnt].identity

      #180613-00031 begin
      IF sadzp200_ver_check_if_base_is_standard(ls_prog_name) AND 
         lo_prog_list[li_rec_cnt].version = "1" AND
         lo_prog_list[li_rec_cnt].identity = cs_dgenv_customize THEN
        LET ls_err_code = "adz-01390"
        LET ls_err_msg  = ls_prog_name,"|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
        CONTINUE FOR 
      END IF   
      #180613-00031 end

      #230109-00005#1 begin           
      IF (ms_download_type = cs_download_type_xrp) THEN
        CALL sadzp050_tpl_check_tple_info_exists(ls_prog_name,ls_module_name,ms_lang) RETURNING lb_result
        IF NOT lb_result THEN 
          LET ls_err_code = "adz-01756" --XR 必要的樣板設定資料尚未建立,請至 azzi307 建立.
          CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, NULL, 1)
          CONTINUE FOR 
        END IF
      END IF
      #230109-00005#1 end      
      
      #170208-00008 begin
      IF gb_diff_download THEN

        #檢查是否存在來源檔
        IF NOT gb_pc_diff_download THEN #180801-00013#2
          CALL sadzp050_zip_get_if_source_file_exists(ls_prog_name,ls_module_name) RETURNING lb_result 
          #180427-00055 begin
          IF ((ms_DGENV = cs_dgenv_standard) AND (ms_user_name <> cs_topstd_user_name)) AND NOT lb_result THEN
            LET ls_err_code = "adz-01360"
            LET ls_err_msg  = ls_prog_name,"|",ls_prog_name,"|",ls_prog_name,"|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE FOR   
          ELSE 
          #180427-00055 end
            IF NOT lb_result THEN
              LET ls_err_code = "adz-00954"
              LET ls_err_msg  = "|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              CONTINUE FOR   
            END IF
          END IF #180427-00055
        END IF #180801-00013#2
        
        LET lb_if_download_diff = FALSE
        LET ls_industry_type = lo_prog_list[li_rec_cnt].industry_type
        IF ls_industry_type.toLowerCase() = "sd" THEN
          -- 170306-00008 begin
          #檢查是否經過客制
          #如果客制過的標準, 則 dzbi_t 及 dzbj_t 都要檢核
          IF sadzp050_zip_get_if_standard_to_customize(ls_prog_name) THEN
            IF (NOT sadzp050_zip_get_dzbi_if_exists(ls_prog_name)) AND
               (NOT sadzp050_zip_get_dzbj_if_exists(ls_prog_name)) THEN 
              LET lb_if_download_diff = TRUE 
            END IF 
          ELSE 
          -- 170306-00008 end
            IF NOT sadzp050_zip_get_dzbi_if_exists(ls_prog_name) THEN 
              LET lb_if_download_diff = TRUE 
            END IF 
          END IF -- 170306-00008
        ELSE
          IF lo_prog_list[li_rec_cnt].origin_prog IS NULL THEN
            LET ls_err_code = "adz-00990"
            LET ls_err_msg  = ls_prog_name,"|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE FOR   
          END IF
          IF (NOT sadzp050_zip_get_dzbi_if_exists(ls_prog_name)) AND
             (NOT sadzp050_zip_get_dzbj_if_exists(ls_prog_name)) THEN 
            LET lb_if_download_diff = TRUE 
          END IF 
        END IF
        #170504-00039 mark begin
        {  
        IF lb_if_download_diff THEN 
         LET ls_err_code = "adz-00952"
         LET ls_err_msg  = ls_prog_name,"|"
         CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
         IF ls_result = cs_response_no THEN
           CONTINUE FOR   
         END IF
        END IF
        } 
        #170504-00039 mark end
      END IF
      #170208-00008 end

      #取得實際版次的資訊
      CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
      LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].sd_ver
      LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].pg_ver
     
      #Begin:20160308 by elena 判斷是否是行業別程式，行業別程式才重抓版次 
      IF (NVL(lo_prog_list[li_rec_cnt].origin_prog,cs_null_default) <> cs_null_default) AND
         (lo_prog_list[li_rec_cnt].prog_name <> NVL(lo_prog_list[li_rec_cnt].origin_prog,cs_null_default)) THEN
         #取得實際版次的資訊(原始程式)
         CALL sadzp050_zip_get_current_version(lo_prog_list[li_rec_cnt].origin_prog,lo_prog_list[li_rec_cnt].origin_spec_type,lo_prog_list[li_rec_cnt].origin_identity) RETURNING lo_DZAF_T.* #180418-00019
      
         #標準程式
         LET ls_orig_prog_name  = lo_DZAF_T.DZAF001 --lo_prog_list[li_rec_cnt].origin_prog
         LET ls_orig_sd_version = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
         LET ls_orig_pg_version = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

      END IF
      #End:20160308 by elena

      #2014/12/03 by Hiko:補上下載規則
      IF (NOT adzp050_continue_download(lo_DZAF_T.*, ls_download_type)) THEN
         CONTINUE FOR
      END IF

      LET li_loop_cnt = 1
      IF ms_DGENV = "s" THEN #2014/12/03 by Hiko:只有標準環境才會有行業別議題.
         #若程式名稱和原始程式名稱不一樣, 則為行業別程式, 要抓取原始程式為 "tmp", 跑兩次迴圈
         IF (NVL(lo_prog_list[li_rec_cnt].origin_prog,cs_null_default) <> cs_null_default) AND 
            (lo_prog_list[li_rec_cnt].prog_name <> NVL(lo_prog_list[li_rec_cnt].origin_prog,cs_null_default)) THEN
           LET li_loop_cnt = 2
         END IF
      END IF

      DISPLAY "****************************************************************"
      LET li_time_start = CURRENT HOUR TO FRACTION(5)
      DISPLAY "[START] ",ls_prog_name,", Time : ",li_time_start

      #DISPLAY "li_rec_cnt : ",li_rec_cnt
      CALL adzp050_set_progress(0,li_rec_cnt,p_DIALOG)
      CASE 
        #4gl(應用元件),B類
        WHEN (ls_spec_type = "B")
          LET li_inc  = 1
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzr
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end

            #檢核版次資訊是否存在
            IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
              CONTINUE FOR
            END IF

            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
              LET li_step = 2 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              -- 2014.11.03 改為產生及下載 rsd 
              --CALL adzp050_generate_csd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
              CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF   
            
            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
              LET li_step = 1 #Progress bar的程序數
              #2014/12/03 by Hiko:tab,tgl,tgx,4gl一定是最新(Patch或是樣版改變都會重產tab,tgl,tgx,4gl),所以沒有簽出的程式下載只需要重產tap(包含.read)即可.
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_tab(ls_prog_name,ls_sd_version,ls_dgenv) RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv, "1") RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              #End:2014/12/03 by Hiko
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF
            
            IF (mb_download_all OR ls_download_type = cs_download_type_all)  THEN              
              -- 2014.11.03 改為產生及下載 rsd 
              --CALL adzp050_download_csd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            ELSE 
              IF ls_download_type = cs_download_type_spec THEN
                -- 2014.11.03 改為產生及下載 rsd 
                --CALL adzp050_download_csd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
                CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_code THEN
                CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
            END IF
            
            #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
            #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
            
            CALL adzp050_set_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity
            
            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tmr
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        #4fd(子畫面),F類
        WHEN (ls_spec_type = "F")
          LET li_inc = 1
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzs
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity

          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
            
            #檢核版次資訊是否存在
            IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
              CONTINUE FOR
            END IF

            LET li_step = 2 #Progress bar的程序數
            CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
            CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
            CALL adzp050_generate_tsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_pg_version,ls_orig_prog_name,ls_orig_sd_version,ls_orig_pg_version,ls_dgenv) RETURNING lb_success
            IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
            #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
            #CALL adzp050_parse_4fd(ls_prog_name,ls_module_name,ls_sd_version) RETURNING lb_success
            #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
            
            CALL adzp050_download_form_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
            IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
            
            CALL adzp050_set_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver
            
            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tms
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        #4gl,4fd(主程式,子程式),M類或S類
        WHEN (ls_spec_type = "M") OR (ls_spec_type = "S") OR (ls_spec_type = "Q") 
          LET li_inc = 1
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzs
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity

          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
          
            #檢核版次資訊是否存在
            IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
              CONTINUE FOR
            END IF

            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
              LET li_step = 2 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_tsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_pg_version,ls_orig_prog_name,ls_orig_sd_version,ls_orig_pg_version,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_parse_4fd(ls_prog_name,ls_module_name,ls_sd_version) RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
            END IF   

            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
              LET li_step = 1 #Progress bar的程序數
              #Begin:2014/12/03 by Hiko:tab,tgl,tgx,4gl一定是最新(Patch或是樣版改變都會重產tab,tgl,tgx,4gl),所以沒有簽出的程式下載只需要重產tap(包含.read)即可.
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_tab(ls_prog_name,ls_sd_version,ls_dgenv) RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv, "1") RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              #End:2014/12/03 by Hiko
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF   
            
            IF (mb_download_all OR ls_download_type = cs_download_type_all)  THEN              
              CALL adzp050_download_form_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            ELSE 
              IF ls_download_type = cs_download_type_spec THEN
                CALL adzp050_download_form_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_code THEN
                CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
            END IF 

            #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
            CALL adzp050_set_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tms
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        #G, X 類報表, Extra Grid 
        WHEN (ls_spec_type = "G") OR 
             (ls_spec_type = "X") OR
             (ls_spec_type = "K") --230109-00005#1
          LET li_inc = 1
          #下載的副檔名
          LET ls_all_zip_ext_name      = cs_zip_name_tzp
          LET ls_form_zip_ext_name     = cs_zip_name_tzr
          LET ls_code_zip_ext_name     = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_template_zip_ext_name = cs_zip_name_tzt
          LET ls_identity              = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
          
            #檢核版次資訊是否存在
            IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
              CONTINUE FOR
            END IF

            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
              LET li_step = 2 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF
            
            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
              LET li_step = 1 #Progress bar的程序數
              #Begin:2014/12/03 by Hiko:tab,tgl,tgx,4gl一定是最新(Patch或是樣版改變都會重產tab,tgl,tgx,4gl),所以沒有簽出的程式下載只需要重產tap(包含.read)即可.
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_tab(ls_prog_name,ls_pg_version,ls_dgenv) RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv, "1") RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              #End:2014/12/03 by Hiko
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
            END IF
            
            IF (mb_download_all OR ls_download_type = cs_download_type_all)  THEN              
              CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            ELSE 

              IF ls_download_type = cs_download_type_4rp OR
                 ls_download_type = cs_download_type_xrp THEN #230109-00005#1
                CALL adzp050_download_4rp_xrp_pack(p_DIALOG,cs_run_type_normal,li_rec_cnt,ls_prog_name,ls_module_name,ls_spec_type,ls_pg_version,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_template_zip_ext_name,mo_template_list) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_spec THEN
                CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_code THEN
                CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
            END IF 

            CALL adzp050_set_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

            LET ls_all_zip_ext_name      = cs_zip_name_tmp
            LET ls_form_zip_ext_name     = cs_zip_name_tmr
            LET ls_code_zip_ext_name     = cs_zip_name_tmc
            LET ls_template_zip_ext_name = cs_zip_name_tmt
            LET ls_identity              = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        #Web Service,W,Z類
        WHEN (ls_spec_type = "W") OR (ls_spec_type = "Z") 
          LET li_inc = 1
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzr
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
          
            #檢核版次資訊是否存在
            IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
              CONTINUE FOR
            END IF

            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
              LET li_step = 2 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF
            
            IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
              LET li_step = 1 #Progress bar的程序數
              #Begin:2014/12/03 by Hiko:tab,tgl,tgx,4gl一定是最新(Patch或是樣版改變都會重產tab,tgl,tgx,4gl),所以沒有簽出的程式下載只需要重產tap(包含.read)即可.
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_tab(ls_prog_name,ls_sd_version,ls_dgenv) RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv, "1") RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              #End:2014/12/03 by Hiko
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF
            
            IF ls_download_type = cs_download_type_spec THEN
              CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF   
            IF ls_download_type = cs_download_type_code THEN
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,TRUE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF

            CALL adzp050_set_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver
            
            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tmr
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        OTHERWISE
      END CASE
      
      IF lo_prog_list[li_rec_cnt].auto_start = "Y" THEN
        CALL adzp050_start_spec_designer(ls_prog_name,cs_zip_name_tzp)
      END IF
      
      LABEL _complete:

      IF NOT lb_complete THEN
        IF (ms_download_type <> cs_download_type_4rp) AND (ms_download_type <> cs_download_type_xrp) THEN  
          LET ls_err_code = "adz-00162"
          #CALL FGL_WINMESSAGE("錯誤", "下載程式 "||ls_prog_name||" 失敗 !! ", "stop")
          #Begin:2015/12/25 by Hiko
          #LET ls_err_msg  = ls_prog_name,"|",ms_running_process,"|"
          #CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          INITIALIZE g_errparam TO NULL
          LET g_errparam.code  = ls_err_code
          LET g_errparam.replace[1] = ls_prog_name
          LET g_errparam.replace[2] = ms_running_process
          LET g_errparam.popup = TRUE
          CALL cl_err()
          #End:2015/12/25 by Hiko
        END IF  
      END IF
      
      LET li_time_end = CURRENT HOUR TO FRACTION(5) 
      DISPLAY "[END] ",ls_prog_name,", Time : ",li_time_end
      DISPLAY "****************************************************************"
      DISPLAY "[SPEND TIME] ",ls_prog_name,", Time : ",li_time_end - li_time_start
      DISPLAY "****************************************************************"
      LET mi_spend_time = mi_spend_time + (li_time_end - li_time_start)
      
      LET li_loops = li_loops + 1
      IF li_loops > li_file_counts THEN
        LET li_loops = 1
        LET ls_file_counts = li_file_counts
        #程式下載已達最高下載數目是否繼續
        IF NOT cl_ask_confirm_parm("adz-00131",ls_file_counts) THEN
          EXIT FOR
        END IF
      END IF

    END IF
  END FOR

  DISPLAY cs_download_str
  
END FUNCTION

#ALM程式下載
FUNCTION adzp050_multi_alm_download(p_DIALOG,p_module_name,p_download_type)
DEFINE
  p_DIALOG        ui.DIALOG,
  p_module_name   STRING,
  p_download_type STRING
DEFINE 
  ls_module_name   STRING,
  ls_download_type STRING,
  lo_prog_list     DYNAMIC ARRAY OF T_ALM_LIST,
  li_rec_cnt       INTEGER,
  ls_prog_name     STRING,
  ls_tgl_path      STRING,
  ls_temp_path     STRING,
  ls_client_path   STRING,
  li_file_counts   INTEGER,
  ls_file_counts   STRING, 
  li_loops         INTEGER,
  lb_success       BOOLEAN,
  lb_complete      BOOLEAN,
  ls_spec_type     STRING,
  ls_sd_version    STRING,
  ls_pg_version    STRING,
  li_loop          INTEGER,
  li_loop_cnt      INTEGER,
  li_inc           INTEGER,
  li_step          INTEGER,
  li_progress      INTEGER,
  ls_err_code      STRING,
  ls_err_msg       STRING,
  lb_result        BOOLEAN,
  ls_GUID          STRING,
  ls_dgenv         STRING,
  ls_role          STRING,
  li_role_count    INTEGER,
  li_dzan_count    INTEGER,
  ls_identity      STRING,
  ls_industry_type STRING, #170208-00008
  ls_result        STRING, #170208-00008
  lb_if_download_diff BOOLEAN, #170208-00008
  ls_form_zip_ext_name     STRING,
  ls_code_zip_ext_name     STRING,
  ls_all_zip_ext_name      STRING,
  ls_template_zip_ext_name STRING,
  ls_orig_prog_name  STRING,
  ls_orig_sd_version STRING,
  ls_orig_pg_version STRING,
  ls_separator   STRING,
  ls_dl_version  STRING, #170720-00034
  lo_dzhi_t      T_DZHI_T, #170720-00034
  lo_DZAF_T      T_DZAF_T,
  lo_DZAN_T      DYNAMIC ARRAY OF T_DZAN_T, 
  lo_role_arr    T_STATIC_ROLE_LIST,
  lo_USER_INFO   T_USER_INFO,
  lo_DZLM_T      T_DZLM_T,  
  #lo_curr_DZAF_T T_DZAF_T,
  lo_dzaf_t_prev T_DZAF_T,
  lo_dzaf_t_curr T_DZAF_T,
  li_time_start  DATETIME HOUR TO FRACTION(5),
  li_time_end    DATETIME HOUR TO FRACTION(5) 
DEFINE
  lb_return  BOOLEAN  
  
  LET lo_prog_list.*   = m_demand_list.*
  LET ls_module_name   = p_module_name
  LET ls_download_type = NVL(p_download_type,cs_download_type_all)

  LET ls_separator = os.Path.separator()
  
  LET ls_temp_path   = FGL_GETENV("TEMPDIR")
  LET ls_client_path = ms_client_path 
  LET lb_return      = TRUE
  LET li_loops       = 1

  CALL adzp050_get_download_file_counts() RETURNING li_file_counts

  FOR li_rec_cnt = 1 TO lo_prog_list.getLength()
    LET lb_success  = TRUE
    LET lb_complete = TRUE  
    
    IF lo_prog_list[li_rec_cnt].prog_selected = "Y" THEN

      #已執行程序, 所以將執行過的程式取消打勾    
      LET lo_prog_list[li_rec_cnt].prog_selected = "N"

      LET ls_prog_name   = lo_prog_list[li_rec_cnt].prog_name
      LET ls_module_name = lo_prog_list[li_rec_cnt].module_name
      LET ls_spec_type   = lo_prog_list[li_rec_cnt].spec_type
      LET ls_dgenv       = lo_prog_list[li_rec_cnt].identity

      #180613-00031 begin
      IF sadzp200_ver_check_if_base_is_standard(ls_prog_name) AND 
         lo_prog_list[li_rec_cnt].version = "1" AND
         lo_prog_list[li_rec_cnt].identity = cs_dgenv_customize THEN
        LET ls_err_code = "adz-01390"
        LET ls_err_msg  = ls_prog_name,"|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
        CONTINUE FOR 
      END IF   
      #180613-00031 end        

      #230109-00005#1 begin           
      IF (ms_download_type = cs_download_type_xrp) THEN
        CALL sadzp050_tpl_check_tple_info_exists(ls_prog_name,ls_module_name,ms_lang) RETURNING lb_result
        IF NOT lb_result THEN 
          LET ls_err_code = "adz-01756" --XR 必要的樣板設定資料尚未建立,請至 azzi307 建立.
          CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, NULL, 1)
          CONTINUE FOR 
        END IF
      END IF
      #230109-00005#1 end      
      
      #170208-00008 begin
      IF gb_diff_download THEN

        IF NOT gb_pc_diff_download THEN #180801-00013#2
          #檢查是否存在來源檔
          CALL sadzp050_zip_get_if_source_file_exists(ls_prog_name,ls_module_name) RETURNING lb_result 
          IF NOT lb_result THEN
            LET ls_err_code = "adz-00954"
            LET ls_err_msg  = "|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE FOR   
          END IF
        END IF #180801-00013#2
        
        LET lb_if_download_diff = FALSE
        LET ls_industry_type = lo_prog_list[li_rec_cnt].industry_type
        IF ls_industry_type.toLowerCase() = "sd" THEN
          -- 170306-00008 begin
          #檢查是否經過客制
          IF sadzp050_zip_get_if_standard_to_customize(ls_prog_name) THEN
            IF (NOT sadzp050_zip_get_dzbi_if_exists(ls_prog_name)) AND
               (NOT sadzp050_zip_get_dzbj_if_exists(ls_prog_name)) THEN 
              LET lb_if_download_diff = TRUE 
            END IF 
          ELSE
          -- 170306-00008 end
            IF NOT sadzp050_zip_get_dzbi_if_exists(ls_prog_name) THEN 
              LET lb_if_download_diff = TRUE 
            END IF 
          END IF -- 170306-00008
        ELSE
          IF lo_prog_list[li_rec_cnt].origin_prog IS NULL THEN
            LET ls_err_code = "adz-00990"
            LET ls_err_msg  = ls_prog_name,"|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            CONTINUE FOR   
          END IF
          IF (NOT sadzp050_zip_get_dzbi_if_exists(ls_prog_name)) AND
             (NOT sadzp050_zip_get_dzbj_if_exists(ls_prog_name)) THEN 
            LET lb_if_download_diff = TRUE 
          END IF 
        END IF  
        #170504-00039 mark begin
        {
        IF lb_if_download_diff THEN 
         LET ls_err_code = "adz-00952"
         LET ls_err_msg  = ls_prog_name,"|"
         CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
         IF ls_result = cs_response_no THEN
           CONTINUE FOR   
         END IF
        END IF
        } 
        #170504-00039 mark end
      END IF
      #170208-00008 end
      
      #取得實際版次的資訊
      CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
      LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].sd_ver
      LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].pg_ver

      ----------------------------------------------------------------------------------------------------
      #170720-00034 begin
      IF (ls_download_type = cs_download_type_spec) OR (ls_download_type = cs_download_type_code) THEN
        CASE 
          WHEN ls_download_type = cs_download_type_spec 
            LET ls_dl_version = ls_sd_version
          WHEN ls_download_type = cs_download_type_code 
            LET ls_dl_version = ls_pg_version
        END CASE 
        CALL sadzp080_dlul_get_client_info(ls_prog_name,ls_dl_version,"D",ls_download_type,ms_user) RETURNING lo_dzhi_t.*
        CALL sadzp080_dlul_set_dzhi_t_data(lo_dzhi_t.*) RETURNING lb_result
      END IF
      #170720-00034 end
      ----------------------------------------------------------------------------------------------------
      #當識別為 c 且為第一版且已啟動ALM且Interface有效時執行搬移
      LET ls_role = sadzp50_get_download_match_type(ls_download_type)
      LET li_role_count = 1
      LET lo_role_arr[li_role_count] = ls_role
      
      #SD及PR的拋轉程序
      CASE 
        WHEN lo_role_arr[li_role_count] = cs_user_role_sd
          LET ls_GUID = lo_prog_list[li_rec_cnt].DZLM018
        WHEN lo_role_arr[li_role_count] = cs_user_role_pr
          LET ls_GUID = lo_prog_list[li_rec_cnt].DZLM019
      END CASE
      
      #取得現今DZAF的資料
      LET lo_dzaf_t_curr.DZAF001 = ls_prog_name
      LET lo_dzaf_t_curr.DZAF005 = ls_spec_type
      LET lo_dzaf_t_curr.DZAF010 = ls_DGENV
      CALL sadzp200_ver_get_curr_ver_info(lo_dzaf_t_curr.*) RETURNING lo_dzaf_t_curr.*
        
      #2014/12/03 by Hiko:補上下載規則
      IF NOT adzp050_continue_download(lo_dzaf_t_curr.*, ls_download_type) THEN
         CONTINUE FOR
      END IF

      #取得上一版次DZAF的資料
      LET lo_dzaf_t_prev.DZAF001 = ls_prog_name
      LET lo_dzaf_t_prev.DZAF005 = ls_spec_type
      LET lo_dzaf_t_prev.DZAF010 = ls_DGENV
      CALL sadzp200_ver_get_prev_ver_info_by_dgenv(lo_dzaf_t_prev.*,ls_role) RETURNING lo_dzaf_t_prev.*
      
      #IF (lo_dzaf_t_prev.DZAF001 IS NOT NULL) AND (lo_dzaf_t_curr.DZAF001 IS NOT NULL) THEN
        #不為 topstd 時才執行搬移
        IF NOT ((ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard)) THEN
          #呼叫搬移程序
          CALL sadzp060_2_after_check_out_for_download(ls_prog_name, lo_role_arr[li_role_count], lo_dzaf_t_curr.*, lo_dzaf_t_prev.*) RETURNING ms_running_process
          LET lb_result = IIF(ms_running_process IS NULL,TRUE,FALSE)
          IF NOT lb_result THEN LET lb_complete = lb_result GOTO _complete END IF
        END IF  
      #END IF  
      #更新處理碼 #2015/12/04 by Hiko
      #CALL sadzp200_intf_update_process_code(ls_GUID,lo_role_arr[li_role_count],"Y") RETURNING lb_result
      ----------------------------------------------------------------------------------------------------
      ----------------------------------------------------------------------------------------------------
      
      #取得實際版次的資訊
      CALL sadzp050_zip_get_current_version(lo_prog_list[li_rec_cnt].origin_prog,lo_prog_list[li_rec_cnt].origin_spec_type,lo_prog_list[li_rec_cnt].origin_identity) RETURNING lo_DZAF_T.* #180418-00019
      #標準程式
      LET ls_orig_prog_name  = lo_DZAF_T.DZAF001 --lo_prog_list[li_rec_cnt].origin_prog
      LET ls_orig_sd_version = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
      LET ls_orig_pg_version = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

      LET li_loop_cnt = 1
      IF ms_DGENV="s" THEN #2014/12/03 by Hiko:只有標準環境才會有行業別議題.
         #若程式名稱和原始程式名稱不一樣, 則為行業別程式, 要抓取原始程式為 "tmp", 跑兩次迴圈
         IF (NVL(lo_prog_list[li_rec_cnt].origin_prog,cs_null_default) <> cs_null_default) AND 
            (lo_prog_list[li_rec_cnt].prog_name <> NVL(lo_prog_list[li_rec_cnt].origin_prog,cs_null_default)) THEN
           LET li_loop_cnt = 2
         END IF
      END IF
      
      DISPLAY "****************************************************************"
      LET li_time_start = CURRENT HOUR TO FRACTION(5)
      DISPLAY "[START] ",ls_prog_name,", Time : ",li_time_start

      #DISPLAY "li_rec_cnt : ",li_rec_cnt
      CALL adzp050_set_alm_progress(0,li_rec_cnt,p_DIALOG)
      CASE 
        #4gl(應用元件),B類
        WHEN (ls_spec_type = "B")

          LET li_inc  = 1
          
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzr
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
            
            IF li_loop = 1 THEN 
              #檢核版次資訊是否存在
              IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
                CONTINUE FOR
              END IF
        
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                LET li_step = 2 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                -- 2014.11.03 改為產生及下載 rsd 
                --CALL adzp050_generate_csd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
                CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                LET li_step = 4 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko
                IF sadzp060_2_is_regen(ls_prog_name) THEN
                   CALL adzp050_generate_tab(ls_prog_name,ls_sd_version,ls_dgenv) RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
                END IF
                #End:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko
                IF sadzp060_2_is_regen(ls_prog_name) OR sadzp030_tab_file_template_renewed(ls_prog_name) THEN
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv, "1") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                   CALL sadzp060_2_set_regen(ls_prog_name, "N") #2015/11/09 by Hiko:這裡才更新為不須重產.
                ELSE
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv,"3") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                END IF
                #Begin:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
            ELSE
              LET li_step = 1 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc

              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
            END IF  
            
            IF (mb_download_all OR ls_download_type = cs_download_type_all)  THEN              
              -- 2014.11.03 改為產生及下載 rsd 
              --CALL adzp050_download_csd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            ELSE 
              IF ls_download_type = cs_download_type_spec THEN
                -- 2014.11.03 改為產生及下載 rsd 
                --CALL adzp050_download_csd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
                CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_code THEN
                CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
            END IF
            
            #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
            #CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
            
            CALL adzp050_set_alm_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tmr
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        #4fd(子畫面),F類
        WHEN (ls_spec_type = "F")
          LET li_inc  = 1
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzs
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
            
            IF li_loop = 1 THEN 
              #檢核版次資訊是否存在
              IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
                CONTINUE FOR
              END IF
              
              LET li_step = 2 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
              CALL adzp050_generate_tsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_pg_version,ls_orig_prog_name,ls_orig_sd_version,ls_orig_pg_version,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              #CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
              #CALL adzp050_parse_4fd(ls_prog_name,ls_module_name,ls_sd_version) RETURNING lb_success
              #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
            ELSE   
              LET li_step = 1 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              CALL adzp050_generate_tsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_pg_version,ls_orig_prog_name,ls_orig_sd_version,ls_orig_pg_version,ls_dgenv) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
            END IF 
            
            CALL adzp050_download_form_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
            IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
            
            CALL adzp050_set_alm_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tms
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        #4gl,4fd(主程式,子程式)
        WHEN (ls_spec_type = "M") OR (ls_spec_type = "S") OR (ls_spec_type = "Q")
          LET li_inc = 1
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzs
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
            
            IF li_loop = 1 THEN 
            
              #檢核版次資訊是否存在
              IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
                CONTINUE FOR
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                LET li_step = 2 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                CALL adzp050_generate_tsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_pg_version,ls_orig_prog_name,ls_orig_sd_version,ls_orig_pg_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                #CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #CALL adzp050_parse_4fd(ls_prog_name,ls_module_name,ls_sd_version) RETURNING lb_success
                #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              END IF 
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                LET li_step = 4 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko
                IF sadzp060_2_is_regen(ls_prog_name) THEN
                   CALL adzp050_generate_tab(ls_prog_name,ls_sd_version,ls_dgenv) RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
                END IF
                #End:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko
                IF sadzp060_2_is_regen(ls_prog_name) OR sadzp030_tab_file_template_renewed(ls_prog_name) THEN
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv,"1") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                   CALL sadzp060_2_set_regen(ls_prog_name, "N") #2015/11/09 by Hiko:這裡才更新為不須重產.
                ELSE
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv,"3") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                END IF
                #End:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
            ELSE  
              LET li_step = 1 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc

              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                CALL adzp050_generate_tsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_pg_version,ls_orig_prog_name,ls_orig_sd_version,ls_orig_pg_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              END IF 
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
            END IF   
 
            IF (mb_download_all OR ls_download_type = cs_download_type_all) THEN              
              CALL adzp050_download_form_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            ELSE 
              IF ls_download_type = cs_download_type_spec THEN
                CALL adzp050_download_form_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_code THEN
                CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
            END IF 

            #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
            #CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
            CALL adzp050_set_alm_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver

            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tms
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
          
        #G, X 類報表, Extra Grid 
        WHEN (ls_spec_type = "G") OR 
             (ls_spec_type = "X") OR
             (ls_spec_type = "K") --230109-00005#1
          LET li_inc = 1
          #下載的副檔名
          LET ls_all_zip_ext_name      = cs_zip_name_tzp
          LET ls_form_zip_ext_name     = cs_zip_name_tzr
          LET ls_code_zip_ext_name     = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_template_zip_ext_name = cs_zip_name_tzt
          LET ls_identity              = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
          
            IF li_loop = 1 THEN 
              #檢核版次資訊是否存在
              IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
                CONTINUE FOR
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                LET li_step = 2 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                LET li_step = 4 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko:G/X的tab重產是在adzi188就處理了, 所以下載階段完全不需要.
                #CALL adzp050_generate_tab(ls_prog_name,ls_pg_version,ls_dgenv) RETURNING lb_success
                #IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
                #End:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko:G/X的tab重產是在adzi188就處理了, 所以下載階段完全不需要.
                IF sadzp060_2_is_regen(ls_prog_name) OR sadzp030_tab_file_template_renewed(ls_prog_name) THEN
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv,"1") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
                   CALL sadzp060_2_set_regen(ls_prog_name, "N") #2015/11/09 by Hiko:這裡才更新為不須重產.
                ELSE
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv,"3") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                END IF
                #End:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              END IF
            ELSE
              LET li_step = 1 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
              END IF
            END IF  

            IF (mb_download_all OR ls_download_type = cs_download_type_all)  THEN              
              CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            ELSE 
              IF ls_download_type = cs_download_type_4rp OR 
                 ls_download_type = cs_download_type_xrp THEN #230109-00005#1
                CALL adzp050_download_4rp_xrp_pack(p_DIALOG,cs_run_type_alm,li_rec_cnt,ls_prog_name,ls_module_name,ls_spec_type,ls_pg_version,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_template_zip_ext_name,mo_template_list) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_spec THEN
                CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
              IF ls_download_type = cs_download_type_code THEN
                CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF   
            END IF 

            #CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
            #CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)

            CALL adzp050_set_alm_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver
            
            LET ls_all_zip_ext_name      = cs_zip_name_tmp
            LET ls_form_zip_ext_name     = cs_zip_name_tmr
            LET ls_code_zip_ext_name     = cs_zip_name_tmc
            LET ls_template_zip_ext_name = cs_zip_name_tmt
            LET ls_identity              = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        #Web Service W,Z類
        WHEN (ls_spec_type = "W") OR (ls_spec_type = "Z")
          LET li_inc = 1
          #下載的副檔名
          LET ls_all_zip_ext_name  = cs_zip_name_tzp
          LET ls_form_zip_ext_name = cs_zip_name_tzr
          LET ls_code_zip_ext_name = IIF(gb_diff_download,cs_zip_name_tzx,IIF(mb_std_sub_ins_ind,cs_zip_name_tzf,cs_zip_name_tzc)) #170208-00008 #190325-00039
          LET ls_identity          = lo_prog_list[li_rec_cnt].identity
          
          FOR li_loop = 1 TO li_loop_cnt

            #170307-00058 begin
            IF li_loop = 2 THEN 
              LET gb_diff_download = FALSE 
            END IF 
            #170307-00058 end
            
            IF li_loop = 1 THEN 
              #檢核版次資訊是否存在
              IF NOT adzp050_check_version_if_exist(ls_download_type,ls_prog_name,ls_sd_version,ls_pg_version) THEN
                CONTINUE FOR
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                LET li_step = 2 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                LET li_step = 4 #Progress bar的程序數
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko
                IF sadzp060_2_is_regen(ls_prog_name) THEN
                   CALL adzp050_generate_tab(ls_prog_name,ls_sd_version,ls_dgenv) RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
                END IF
                #End:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                #Begin:2015/11/09 by Hiko
                IF sadzp060_2_is_regen(ls_prog_name) OR sadzp030_tab_file_template_renewed(ls_prog_name) THEN
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv,"1") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                   CALL sadzp060_2_set_regen(ls_prog_name, "N") #2015/11/09 by Hiko:這裡才更新為不須重產.
                ELSE
                   CALL adzp050_generate_code_4gl(ls_prog_name,ls_module_name.toLowercase(),ls_pg_version,ls_dgenv,"3") RETURNING lb_success
                   IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF
                END IF
                #End:2015/11/09 by Hiko
                CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
                CALL adzp050_set_alm_progress(li_progress,li_rec_cnt,p_DIALOG)
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
            ELSE
              LET li_step = 1 #Progress bar的程序數
              CALL adzp050_get_progress(li_step,li_loop_cnt,li_inc) RETURNING li_progress,li_inc
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_spec) THEN 
                CALL adzp050_generate_rsd_file(ls_prog_name,ls_module_name,ls_spec_type,ls_sd_version,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
              
              IF (mb_download_all OR ls_download_type = cs_download_type_all OR ls_download_type = cs_download_type_code) THEN 
                CALL adzp050_generate_tap_file(ls_prog_name,ls_module_name,ls_pg_version,ls_orig_prog_name,ls_orig_pg_version,ls_spec_type,ls_dgenv) RETURNING lb_success
                IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
              END IF
            END IF   

            IF ls_download_type = cs_download_type_spec THEN
              CALL adzp050_download_rsd_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_form_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF   
            IF ls_download_type = cs_download_type_code THEN
              CALL adzp050_download_code_pack(ls_prog_name,ls_module_name,ls_identity,ls_tgl_path,ls_temp_path||ls_separator||ls_prog_name||ls_separator,ls_client_path,ls_code_zip_ext_name,ms_erpalm,FALSE) RETURNING lb_success
              IF NOT lb_success THEN LET lb_complete = FALSE GOTO _complete END IF 
            END IF

            CALL adzp050_set_alm_progress(100,li_rec_cnt,p_DIALOG)
            
            LET ls_prog_name   = lo_prog_list[li_rec_cnt].origin_prog
            LET ls_module_name = lo_prog_list[li_rec_cnt].origin_module
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].origin_spec_type
            LET ls_dgenv       = lo_prog_list[li_rec_cnt].origin_identity

            #取得實際版次資訊
            CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

            LET ls_sd_version  = lo_DZAF_T.DZAF003 --lo_prog_list[li_rec_cnt].origin_sd_ver
            LET ls_pg_version  = lo_DZAF_T.DZAF004 --lo_prog_list[li_rec_cnt].origin_pg_ver
            
            LET ls_all_zip_ext_name  = cs_zip_name_tmp
            LET ls_form_zip_ext_name = cs_zip_name_tms
            LET ls_code_zip_ext_name = cs_zip_name_tmc
            LET ls_identity          = lo_prog_list[li_rec_cnt].origin_identity
            
          END FOR   
        OTHERWISE
      END CASE
      
      IF lo_prog_list[li_rec_cnt].auto_start = "Y" THEN
        CALL adzp050_start_spec_designer(ls_prog_name,cs_zip_name_tzp)
      END IF
      
      LABEL _complete:

      IF NOT lb_complete THEN
        IF (ms_download_type <> cs_download_type_4rp) AND (ms_download_type <> cs_download_type_xrp) THEN  
          LET ls_err_code = "adz-00162"
          #Begin:2015/12/25 by Hiko
          #LET ls_err_msg  = ls_prog_name,"|",ms_running_process,"|"
          #CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          INITIALIZE g_errparam TO NULL
          LET g_errparam.code  = ls_err_code
          LET g_errparam.replace[1] = ls_prog_name
          LET g_errparam.replace[2] = ms_running_process
          LET g_errparam.popup = TRUE
          CALL cl_err()
          #End:2015/12/25 by Hiko
        END IF  
        CALL sadzp060_2_set_regen(ls_prog_name, "Y") #2015/11/09 by Hiko:下載失敗強制將更新flag變成Y.
      ELSE 
        #下載成功時要更新下載狀態碼
        LET lo_USER_INFO.ui_NUMBER = ms_user
        LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
        LET lo_USER_INFO.ui_LANG   = ms_lang
        LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ls_download_type)

        {
        #取得實際版次資訊
        CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

        LET lo_prog_list[li_rec_cnt].version = lo_DZAF_T.DZAF002
        LET lo_prog_list[li_rec_cnt].sd_ver  = lo_DZAF_T.DZAF003
        LET lo_prog_list[li_rec_cnt].pg_ver  = lo_DZAF_T.DZAF004
        }
        
        CALL adzp050_set_dzlm_data_from_screen_array(lo_prog_list[li_rec_cnt].*,lo_USER_INFO.*) RETURNING lo_DZLM_T.*
        CALL sadzp200_alm_flush_dzlm_array(lo_DZLM_T.*) RETURNING lo_DZLM_T.*
        CALL sadzp200_alm_update_download_code(lo_DZLM_T.*,lo_USER_INFO.ui_ROLE) RETURNING lb_result
        IF NOT lb_result THEN
          LET ls_err_code = "adz-00306"
          LET ls_err_msg  = ls_prog_name,"|"
          CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
        END IF  
      END IF
      
      LET li_time_end = CURRENT HOUR TO FRACTION(5) 
      DISPLAY "[END] ",ls_prog_name,", Time : ",li_time_end
      DISPLAY "****************************************************************"
      DISPLAY "[SPEND TIME] ",ls_prog_name,", Time : ",li_time_end - li_time_start
      DISPLAY "****************************************************************"
      LET mi_spend_time = mi_spend_time + (li_time_end - li_time_start)
      
      LET li_loops = li_loops + 1
      IF li_loops > li_file_counts THEN
        LET li_loops = 1
        LET ls_file_counts = li_file_counts
        #程式下載已達最高下載數目是否繼續
        IF NOT cl_ask_confirm_parm("adz-00131",ls_file_counts) THEN
          EXIT FOR
        END IF
      END IF

    END IF
  END FOR

  DISPLAY cs_download_str
  
END FUNCTION

FUNCTION adzp050_get_dzaf_data_from_dzan(p_dzan_t)
DEFINE
  p_dzan_t T_DZAN_T
DEFINE
  lo_dzan_t T_DZAN_T
DEFINE 
  lo_dzaf_t T_DZAF_T
  
  LET lo_dzan_t.* = p_dzan_t.*

  CASE 
    WHEN lo_dzan_t.DZAN013 = cs_interface_type_prev
      LET lo_dzaf_t.DZAF001 = lo_dzan_t.DZAN001
      LET lo_dzaf_t.DZAF002 = lo_dzan_t.DZAN002
      LET lo_dzaf_t.DZAF003 = lo_dzan_t.DZAN003
      LET lo_dzaf_t.DZAF004 = lo_dzan_t.DZAN004
      LET lo_dzaf_t.DZAF005 = lo_dzan_t.DZAN005
      LET lo_dzaf_t.DZAF006 = lo_dzan_t.DZAN006
      LET lo_dzaf_t.DZAF007 = lo_dzan_t.DZAN007
      LET lo_dzaf_t.DZAF008 = lo_dzan_t.DZAN008
      LET lo_dzaf_t.DZAF009 = lo_dzan_t.DZAN009
      LET lo_dzaf_t.DZAF010 = lo_dzan_t.DZAN010
    WHEN lo_dzan_t.DZAN013 = cs_interface_type_curr
      LET lo_dzaf_t.DZAF001 = lo_dzan_t.DZAN001
      LET lo_dzaf_t.DZAF002 = lo_dzan_t.DZAN002
      LET lo_dzaf_t.DZAF003 = lo_dzan_t.DZAN003
      LET lo_dzaf_t.DZAF004 = lo_dzan_t.DZAN004
      LET lo_dzaf_t.DZAF005 = lo_dzan_t.DZAN005
      LET lo_dzaf_t.DZAF006 = lo_dzan_t.DZAN006
      LET lo_dzaf_t.DZAF007 = lo_dzan_t.DZAN007
      LET lo_dzaf_t.DZAF008 = lo_dzan_t.DZAN008
      LET lo_dzaf_t.DZAF009 = lo_dzan_t.DZAN009
      LET lo_dzaf_t.DZAF010 = lo_dzan_t.DZAN010
  END CASE 

  RETURN lo_dzaf_t.*
  
END FUNCTION 

#ALM簽出
FUNCTION adzp050_alm_check_out(p_download_type,p_DZLU_T) #170504-00039
DEFINE
  p_download_type STRING,
  p_DZLU_T        DYNAMIC ARRAY OF T_DZLU_T #170504-00039 
DEFINE 
  ls_module_name   STRING,
  ls_download_type STRING, 
  lo_prog_list     DYNAMIC ARRAY OF T_PROG_LIST,
  li_rec_cnt       INTEGER,
  ls_prog_name     STRING,
  ls_spec_type     STRING,
  ls_err_code      STRING,
  ls_err_msg       STRING,
  lb_dzlm_exist    BOOLEAN,
  lb_result        BOOLEAN,
  lb_deliver       BOOLEAN, #200306-00006
  lb_indsd         BOOLEAN, #200928-xxxxx
  lb_joined        BOOLEAN, #170905-00019
  ls_result        STRING, #170905-00019
  li_dzlu_t        INTEGER,
  ls_GUID          STRING,
  ls_update_type   STRING,
  lo_role_arr      T_STATIC_ROLE_LIST,
  lo_rev_role_arr  T_STATIC_ROLE_LIST,
  lo_prog_list_arr DYNAMIC ARRAY OF VARCHAR(30),
  li_role_count    INTEGER,
  li_dzan_count    INTEGER,
  li_prog_list_arr INTEGER,
  lb_complete      BOOLEAN,
  ls_DGENV         STRING,
  ls_list_sql      STRING,
  ls_msg_code      STRING,
  ls_dzlm002       STRING,
  lb_dzlu_result   BOOLEAN,
  lb_run_two_trip  BOOLEAN,
  lb_revision      BOOLEAN,
  lb_had_check_in  BOOLEAN, 
  li_step          INTEGER,
  ls_parameter     STRING,
  lb_std_to_cust   BOOLEAN,
  ls_action        STRING,
  ls_message       STRING,
  li_sd_max_inc_num  INTEGER,
  li_pr_max_inc_num  INTEGER,
  lb_check_out_fault BOOLEAN,
  lb_allow_inc       BOOLEAN,
  li_count         INTEGER, 
  ls_temp_path     STRING,
  ls_separator     STRING,
  lb_gen_Q_hcode   BOOLEAN,
  ls_command       STRING, -- 170307-00058
  ls_retmsg        STRING, -- 170307-00058
  li_check_out_owner_list INTEGER,
  ls_check_out_owner_list STRING,
  ls_check_version STRING,
  lo_BACKUP_DESIGN_DATA_RET DYNAMIC ARRAY OF T_BACKUP_DESIGN_DATA_RET,
  lo_program_info  T_PROGRAM_INFO,
  lo_USER_INFO     T_USER_INFO,
  lo_DZAF_T        T_DZAF_T,
  lo_DZLU_T        DYNAMIC ARRAY OF T_DZLU_T,  
  lo_DZLM_T        T_DZLM_T,
  lo_prev_DZAF_T   T_DZAF_T,
  lo_curr_DZAF_T   T_DZAF_T,
  lo_back_DZAF_T   T_DZAF_T,
  lo_DZAT_T        T_DZAT_PARA,
  lo_standard_DZAF_T  T_DZAF_T,
  lo_backup_design_data_intf T_BACKUP_DESIGN_DATA_INTF,
  lb_alm_exist        BOOLEAN,
  lo_DZAN_T           DYNAMIC ARRAY OF T_DZAN_T, 
  lo_check_out_owner_list DYNAMIC ARRAY OF T_CHECK_OUT_OWNER_LIST,
  ls_cmd           STRING    #20160121 by elena
DEFINE
  lb_return  BOOLEAN  
DEFINE
  lb_sd_bk_finish BOOLEAN, #2015.05.15 by Hiko
  lb_pr_bk_finish BOOLEAN,  #2015.05.15 by Hiko
  lb_sd_bk_dsg_finish BOOLEAN, #2015.05.15 by Hiko
  lb_pr_bk_dsg_finish BOOLEAN, #2015.05.15 by Hiko
  ls_err_msg2 STRING #2015/12/22 by Hiko
  
  LET ls_download_type = p_download_type

  LET lb_complete     = TRUE
  LET lb_result       = TRUE
  
  LET lb_run_two_trip = FALSE
  LET lb_revision     = FALSE
  LET ls_message      = ""
  LET lb_gen_Q_hcode  = FALSE
  
  CALL lo_prog_list_arr.clear()

  LET ls_temp_path = FGL_GETENV("TEMPDIR")
  LET ls_separator = os.Path.separator()
  
  LET lo_USER_INFO.ui_NUMBER = ms_user
  LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
  LET lo_USER_INFO.ui_LANG   = ms_lang
  LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ls_download_type)
  
  #取得DZLU資料
  IF (ms_erpalm = "Y") AND (ms_user_name <> cs_topstd_user_name) THEN
    #170504-00039 begin
    IF (p_DZLU_T.getLength() >= 1) AND p_DZLU_T[1].DZLU003 IS NOT NULL THEN
      LET lo_DZLU_T = p_DZLU_T
      LET lb_dzlu_result = TRUE
      LET li_step = 1
    ELSE 
    #170504-00039 end 
      CALL sadzp200_ckout_run(lo_USER_INFO.ui_ROLE,lo_USER_INFO.ui_NUMBER,lo_USER_INFO.ui_LANG,li_step,FALSE) RETURNING lb_dzlu_result,li_step,lo_DZLU_T
    END IF #170504-00039
  ELSE
    CALL sadzp200_ckout_get_dzlu_without_alm(lo_USER_INFO.ui_ROLE,lo_USER_INFO.ui_NUMBER) RETURNING lb_dzlu_result,lo_DZLU_T
  END IF   

  LET lb_sd_bk_finish = FALSE #2015.05.15 by Hiko
  LET lb_pr_bk_finish = FALSE #2015.05.15 by Hiko
  LET lb_sd_bk_dsg_finish = FALSE #2015.05.15 by Hiko
  LET lb_pr_bk_dsg_finish = FALSE #2015.05.15 by Hiko

  #開始的標記
  LABEL _begin_gen_alm:

  LET lo_USER_INFO.ui_NUMBER = ms_user
  LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
  LET lo_USER_INFO.ui_LANG   = ms_lang
  LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ls_download_type)
   
  LET lo_prog_list.* = m_prog_list.*

  LET ls_DGENV  = ms_DGENV
  LET lb_return = TRUE
  LET lb_run_two_trip = FALSE 
  
  IF lb_dzlu_result THEN 
    FOR li_dzlu_t = 1 TO lo_DZLU_T.getLength()
      IF lo_DZLU_T[li_dzlu_t].DZLU001 IS NOT NULL THEN
        FOR li_rec_cnt = 1 TO lo_prog_list.getLength()

          LET lb_result = TRUE

          #有打勾的程式才做簽出
          IF lo_prog_list[li_rec_cnt].prog_selected = "Y" THEN

            #已執行ALM簽出, 所以將執行過的程式取消打勾    
            LET lo_prog_list[li_rec_cnt].prog_selected = "N"

            LET ls_prog_name   = lo_prog_list[li_rec_cnt].prog_name
            LET ls_module_name = IIF(mb_customize,lo_prog_list[li_rec_cnt].cust_module_name,lo_prog_list[li_rec_cnt].module_name)
            LET ls_spec_type   = lo_prog_list[li_rec_cnt].spec_type
            IF (ms_user_name = cs_topstd_user_name) THEN 
              LET ls_dgenv = sadzp200_ver_get_program_curr_dgenv(ls_prog_name)
            ELSE
              LET ls_dgenv = ms_DGENV
            END IF

            #Begin:2015/12/22 by Hiko:這段是為了版次歸一所做的判斷, 目前已經不需要了.
            ##取得SD,PR最大遞增允許值
            #LET lb_allow_inc = TRUE
            #LET li_sd_max_inc_num = NVL(sadzp200_ver_get_parameter(cs_ver_type_sd,cs_max_increase_number),ci_unlimit_number)
            #LET li_pr_max_inc_num = NVL(sadzp200_ver_get_parameter(cs_ver_type_pr,cs_max_increase_number),ci_unlimit_number)
            #CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
            ##當版次大於最大遞增允許值表示有問題
            #CASE 
            #  WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
            #    LET ls_err_msg = ls_prog_name,"|",lo_DZAF_T.DZAF003,"|",li_sd_max_inc_num,"|"
            #    IF (lo_DZAF_T.DZAF003 > li_sd_max_inc_num) AND (li_sd_max_inc_num <> ci_unlimit_number) THEN
            #      LET lb_allow_inc = FALSE
            #    END IF 
            #  WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
            #    LET ls_err_msg = ls_prog_name,"|",lo_DZAF_T.DZAF004,"|",li_pr_max_inc_num,"|"
            #    IF (lo_DZAF_T.DZAF004 > li_pr_max_inc_num) AND (li_pr_max_inc_num <> ci_unlimit_number)THEN
            #      LET lb_allow_inc = FALSE
            #    END IF 
            #END CASE
            #IF NOT lb_allow_inc THEN
            #  LET ls_err_code = "adz-00553"
            #  CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
            #  #CONTINUE FOR
            #  EXIT FOR #2015/12/22 by Hiko
            #END IF             
            #End:2015/12/22 by Hiko
            
            #確認若為標準程式, 但是卻沒有建構版本的, 不能簽出
            IF (ms_DGENV = cs_dgenv_customize) AND (lo_prog_list[li_rec_cnt].module_name <> lo_prog_list[li_rec_cnt].cust_module_name) AND (lo_prog_list[li_rec_cnt].version IS NULL) THEN
              LET ls_err_code = "adz-00457"
              LET ls_err_msg  = ls_prog_name,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              #CONTINUE FOR
              EXIT FOR #2015/12/22 by Hiko
            END IF   

            #200306-00006 begin
            IF (ms_DGENV = cs_dgenv_standard) and (ms_user_name <> cs_topstd_user_name) THEN  #200413-00022
              CALL adzp050_check_if_deliver_user_could_checkout( 
                                                                 ms_user,
                                                                 ls_module_name,
                                                                 ls_prog_name,
                                                                 ms_topind
                                                               ) RETURNING lb_deliver
              IF NOT lb_deliver THEN 
                LET ls_err_code = "adz-01627"
                LET ls_err_msg  = ls_prog_name,"|",ls_module_name,"|"
                CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                EXIT FOR
              END IF              
            END IF            
            #200306-00006 end
            
            #200928-xxxxx begin
            IF (ms_DGENV = cs_dgenv_standard) and (ms_user_name <> cs_topstd_user_name) AND (ms_topind = cs_indsd_ux) THEN
              CALL adzp050_get_if_indsd_module_exists(ls_module_name,ls_prog_name) RETURNING lb_indsd #201207-xxxxx
              IF NOT lb_indsd THEN 
                LET ls_err_code = "adz-01634"
                LET ls_err_msg  = ls_module_name,"|"
                CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                EXIT FOR
              END IF              
            END IF            
            #200928-xxxxx end
            
            #若在標準環境, 且簽出行業別和程式行業別不同的, 不能簽出
            --IF (ms_erpalm = "Y") AND (ms_DGENV = cs_dgenv_standard) AND (NVL(lo_DZLU_T[li_dzlu_t].DZLU008,cs_null_default) <> NVL(lo_prog_list[li_rec_cnt].industry_type,cs_null_default)) THEN #160803-00006 Marked
            IF (ms_erpalm = "Y") AND (ms_DGENV = cs_dgenv_standard) AND  (ms_topind <> cs_indsd_ux) AND (NVL(lo_DZLU_T[li_dzlu_t].DZLU008,NVL(ms_topind,cs_industry_type_standard)) <> NVL(lo_prog_list[li_rec_cnt].industry_type,NVL(ms_topind,cs_industry_type_standard))) THEN #160803-00006 modified #200928-xxxxx
              LET ls_err_code = "adz-00516"
              LET ls_err_msg  = ls_prog_name,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              #CONTINUE FOR
              EXIT FOR #2015/12/22 by Hiko
            END IF
            
            #確認若為G,X類的且已客制過的標準程式, 不能用topstd簽出
            IF (ms_user_name = cs_topstd_user_name) AND 
               ((ls_spec_type = 'G') OR (ls_spec_type = 'X')) AND 
               (sadzp200_ver_check_if_base_is_standard(ls_prog_name)) AND
               (lo_prog_list[li_rec_cnt].identity = cs_dgenv_customize) THEN
              LET ls_err_code = "adz-00561"
              LET ls_err_msg  = ls_prog_name,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              #CONTINUE FOR
              EXIT FOR #2015/12/22 by Hiko
            END IF            

            {
            #190520-00006 mark begin
            #170905-00019 begin
            IF ((ms_DGENV = cs_dgenv_customize) OR (ms_user_name = cs_topstd_user_name)) AND (ms_download_type = cs_download_type_code) THEN
              CALL adzp050_get_if_set_industry_join_standard(ls_prog_name) RETURNING lb_joined
              IF lb_joined THEN
                LET ls_err_code = "adz-01239"
                LET ls_err_msg  = ls_prog_name,"|"
                CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
                IF ls_result = cs_response_no THEN
                  EXIT FOR
                END IF
              END IF 
            END IF
            #170905-00019 end
            #190520-00006 mark end
            }
            
            -- 170307-00058 begin
            IF (ms_user_name = cs_topstd_user_name) THEN
              IF cl_ask_confirm_parm("adz-00985","") THEN
                CALL ui.Interface.refresh()
                LET ls_command = "r.r adzp990 exp ",ls_prog_name
                CALL cl_cmdrun_openpipe("r.r",ls_command,FALSE) RETURNING lb_return,ls_retmsg
                DISPLAY cs_message_tag,ls_command
                DISPLAY cs_message_tag,ls_retmsg        
              END IF
            END IF            
            -- 170307-00058 end
            
            #Begin:2015/12/22 by Hiko:從下面搬上來.#GET_DZLM
            LET lo_program_info.pi_NAME   = ls_prog_name
            LET lo_program_info.pi_MODULE = ls_module_name
            LET lo_program_info.pi_DESC   = lo_prog_list[li_rec_cnt].prog_desc
            LET lo_program_info.pi_TYPE   = ls_spec_type
            
            #檢核,若程式相同建構版次已經被簽出且簽入,則不能重複簽出
            CALL sadzp200_alm_get_dzlm(lo_program_info.*,cs_user_role_all) RETURNING lo_DZLM_T.*
            
            LET lb_had_check_in = FALSE
            CASE 
              WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
                IF lo_DZLM_T.DZLM008 = cs_check_in THEN
                  LET lb_had_check_in = TRUE
                END IF 
              WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
                IF lo_DZLM_T.DZLM011 = cs_check_in THEN
                  LET lb_had_check_in = TRUE
                END IF 
            END CASE

            IF lb_had_check_in THEN
              LET ls_err_code = "adz-00327"
              LET ls_err_msg  = ls_prog_name,"|"
              CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
              #CONTINUE FOR
              EXIT FOR #2015/12/22 by Hiko
            END IF 
            #End:2015/12/22 by Hiko

            IF NOT lb_revision THEN
               #Begin:2015/12/22 by Hiko:從下面搬上來:SD_TO_CUST
               LET lb_std_to_cust = FALSE
               #IF (NVL(lo_prog_list[li_rec_cnt].identity,cs_null_default) = cs_dgenv_standard AND mb_customize) AND (NOT lb_revision) THEN
               IF (NVL(lo_prog_list[li_rec_cnt].identity,cs_null_default) = cs_dgenv_standard AND mb_customize) THEN #2015/12/22 by Hiko
                 #180613-00031 mark begin
                 {
                 #確認是否執行標準轉客制
                 LET lb_std_to_cust = TRUE
                 LET ls_msg_code = "adz-00324" 
                 IF NOT cl_ask_confirm_parm(ls_msg_code, lo_prog_list[li_rec_cnt].prog_name) THEN
                   LET lb_result = FALSE                
                   #CONTINUE FOR
                   EXIT FOR #2015/12/22 by Hiko:因為不是錯誤, 所以不需要GOTO _complete.
                 #170111-00006 begin  
                 ELSE
                 }
                 #180613-00031 mark end
                   IF adzp050_check_if_unlock_section(lo_prog_list[li_rec_cnt].prog_name,lo_prog_list[li_rec_cnt].pg_ver) THEN
                     LET ls_err_code = "adz-00951"
                     LET ls_err_msg  = lo_prog_list[li_rec_cnt].prog_name,"|"
                     CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, 1)
                   END IF  
                 #170111-00006 end  
                 #END IF #180613-00031 mark
               ELSE
                 #確認是否要簽出:標準簽出或客製簽出.
                 IF (ms_user_name = cs_topstd_user_name) THEN
                   #LET ls_parameter = ls_prog_name," ",ls_download_type," ","|"
                   #170124-00031 begin
                   CASE 
                     WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
                       IF lo_prog_list[li_rec_cnt].sd_ver IS NULL THEN 
                         LET ls_err_code = "adz-00955"
                         LET ls_err_msg  = ls_prog_name,"|"
                         CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                         CONTINUE FOR
                       END IF
                     WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
                       IF lo_prog_list[li_rec_cnt].pg_ver IS NULL THEN 
                         LET ls_err_code = "adz-00956"
                         LET ls_err_msg  = ls_prog_name,"|"
                         CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                         CONTINUE FOR
                       END IF
                   END CASE
                   #170124-00031 end
                   {
                   #170504-00039 mark begin
                   LET ls_parameter = ls_prog_name," ",ls_download_type #2015/12/17 by Hiko:移除後面的字符
                   IF NOT cl_ask_confirm_parm("adz-00481",ls_parameter) THEN
                     LET lb_result = FALSE                
                     #CONTINUE FOR
                     EXIT FOR #2015/12/22 by Hiko:因為不是錯誤, 所以不需要GOTO _complete.
                   END IF
                   #170504-00039 mark end
                   }
                 ELSE
                   #LET ls_parameter = ls_prog_name," ",ls_download_type," ","|"
                   {
                   #170504-00039 mark begin
                   LET ls_parameter = ls_prog_name," ",ls_download_type #2015/12/17 by Hiko:移除後面的字符
                   IF NOT cl_ask_confirm_parm("adz-00363",ls_parameter) THEN
                     LET lb_result = FALSE                
                     #CONTINUE FOR
                     EXIT FOR #2015/12/22 by Hiko:因為不是錯誤, 所以不需要GOTO _complete.
                   END IF
                   #170504-00039 mark end
                   }
                 END IF   
               END IF
            END IF   

            #判斷是否要呼叫 Q 類的 Gen Hard code 程序
            IF (ls_download_type = cs_download_type_code) AND (lo_prog_list[li_rec_cnt].version IS NULL) AND (lo_prog_list[li_rec_cnt].spec_type = "Q") THEN
              LET lb_gen_Q_hcode = TRUE  
            END IF  
            
            #2015/12/22 by Hiko:將整段搬到上面:GET_DZLM

            #2015/12/22 by Hiko:將整段搬到上面:SD_TO_CUST
            
            #依照SD/PR是否有版次決定要產生的版次資訊
            CALL lo_role_arr.clear()
            LET lo_role_arr[1] = sadzp50_get_download_match_type(ls_download_type)
            IF (NVL(lo_prog_list[li_rec_cnt].identity,cs_null_default) = cs_dgenv_standard AND mb_customize) THEN --OR lb_revision THEN  
              CALL adzp050_get_role_list(lo_USER_INFO.ui_ROLE,lo_prog_list[li_rec_cnt].*) RETURNING lo_role_arr
            END IF 

            #取得角色後開始進行簽出動作
            LET lb_check_out_fault = FALSE
            FOR li_role_count = 1 TO lo_role_arr.getLength() 
              -------------------------------------------------------------
              LET lo_USER_INFO.ui_ROLE = lo_role_arr[li_role_count]
              LET lo_DZLU_T[li_dzlu_t].DZLU001 = lo_role_arr[li_role_count]
              -------------------------------------------------------------

              #先取得目前版號資料
              LET lo_DZAF_T.DZAF001 = lo_program_info.pi_NAME
              LET lo_DZAF_T.DZAF005 = lo_program_info.pi_TYPE
              LET lo_DZAF_T.DZAF006 = lo_program_info.pi_MODULE

              #檢核是否正被簽出
              CALL sadzp200_alm_check_item_if_check_out(lo_DZLU_T[li_dzlu_t].*,lo_DZAF_T.*) RETURNING lb_alm_exist
              IF lb_alm_exist THEN
                CALL sadzp200_alm_get_owner_list(lo_program_info.*) RETURNING lo_check_out_owner_list  
                FOR li_check_out_owner_list = 1 TO lo_check_out_owner_list.getLength()
                  IF lo_check_out_owner_list[li_check_out_owner_list].cool_ROLE IS NOT NULL THEN 
                    LET ls_check_out_owner_list = ls_check_out_owner_list,cs_CRLF,
                                                  "Role : ",lo_check_out_owner_list[li_check_out_owner_list].cool_ROLE,cs_CRLF, 
                                                  "ID : ",lo_check_out_owner_list[li_check_out_owner_list].cool_ID,cs_CRLF,
                                                  "Name : ",lo_check_out_owner_list[li_check_out_owner_list].cool_NAME,cs_CRLF,
                                                  "Request Number : ",lo_check_out_owner_list[li_check_out_owner_list].cool_REQUEST_NO,cs_CRLF,
                                                  "Request Sequence : ",lo_check_out_owner_list[li_check_out_owner_list].cool_SEQUENCE_NO,cs_CRLF
                  END IF                                                   
                END FOR
                
                LET ls_err_code = "adz-00287"
                #Begin:2015/12/17 by Hiko:避免簽出失敗出現兩次錯誤訊息.
                #LET ls_err_msg  = ls_prog_name,"|",ls_check_out_owner_list,"|"
                #CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                LET ls_message  = "\n",cl_getmsg("adz-00745", ms_lang),"\n",ls_check_out_owner_list
                #End:2015/12/17 by Hiko
                LET lb_result = FALSE #這裡不能GOTO到失敗Label,以免出現標準轉客製判斷上的錯誤.
              ELSE #沒有被簽出, 可以正常往下執行.
                #先取得現行的版號資料
                LET lo_DZAF_T.DZAF010 = lo_prog_list[li_rec_cnt].identity 
                CALL sadzp200_ver_get_curr_ver_info(lo_DZAF_T.*) RETURNING lo_DZAF_T.*
                IF (ms_user_name = cs_topstd_user_name) THEN 
                  LET lo_DZAF_T.DZAF010 = sadzp200_ver_get_program_curr_dgenv(ls_prog_name)
                ELSE
                  LET lo_DZAF_T.DZAF010 = ms_DGENV
                END IF

                ----------------------------------------------------------------------------------------------------
                ----------------------------------------------------------------------------------------------------
                #2015.04.08 begin
                #先彙整要傳遞的參數
                LET ls_check_version = NULL
                CASE 
                  WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
                    LET ls_check_version = lo_DZAF_T.DZAF003                
                  WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
                    LET ls_check_version = lo_DZAF_T.DZAF004                
                END CASE
                #Begin:20160121 by Hiko
                #IF ls_check_version IS NOT NULL THEN 
                #  LET lo_backup_design_data_intf.BDDI_S_spec_type     = lo_prog_list[li_rec_cnt].spec_type   
                #  LET lo_backup_design_data_intf.BDDI_S_file_name     = lo_prog_list[li_rec_cnt].prog_name
                #  LET lo_backup_design_data_intf.BDDI_S_module_name   = lo_prog_list[li_rec_cnt].module_name
                #  LET lo_backup_design_data_intf.BDDI_S_identity      = lo_prog_list[li_rec_cnt].identity 
                #  LET lo_backup_design_data_intf.BDDI_S_module_path   = ""
                #  LET lo_backup_design_data_intf.BDDI_S_lang          = ms_lang
                #  LET lo_backup_design_data_intf.BDDI_S_download_type = ms_download_type
                #  LET lo_backup_design_data_intf.BDDI_S_erpalm        = ms_erpalm
                #  LET lo_backup_design_data_intf.BDDI_B_readonly      = FALSE
                #  LET lo_backup_design_data_intf.BDDI_B_run_alm       = FALSE
                #  CASE 
                #    WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
                #      LET lo_backup_design_data_intf.BDDI_S_version   = lo_DZAF_T.DZAF003 
                #    WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
                #      LET lo_backup_design_data_intf.BDDI_S_version   = lo_DZAF_T.DZAF004 
                #  END CASE
                #  LET lo_backup_design_data_intf.BDDI_S_dgenv         = lo_DZAF_T.DZAF010 -- 兼顧 topstd
                #  LET lo_backup_design_data_intf.BDDI_O_template_list = mo_template_list
                
                #  #2015.05.15 by Hiko begin
                #  #呼叫產生備份壓縮檔
                #  IF (ms_user_name <> cs_topstd_user_name) THEN
                #    #CALL adzp050_backup_design_data(lo_backup_design_data_intf.*) RETURNING lo_BACKUP_DESIGN_DATA_RET
                #    CASE 
                #      WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd AND (lo_USER_INFO.ui_ROLE = sadzp50_get_download_match_type(ls_download_type))
                #        IF NOT lb_sd_bk_finish THEN
                #          CALL adzp050_backup_design_data(lo_backup_design_data_intf.*) RETURNING lo_BACKUP_DESIGN_DATA_RET
                #          LET lb_sd_bk_finish = TRUE
                #        END IF
                #      WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr AND (lo_USER_INFO.ui_ROLE = sadzp50_get_download_match_type(ls_download_type))
                #        IF NOT lb_pr_bk_finish THEN
                #          CALL adzp050_backup_design_data(lo_backup_design_data_intf.*) RETURNING lo_BACKUP_DESIGN_DATA_RET
                #          LET lb_pr_bk_finish = TRUE
                #        END IF
                #    END CASE
                #  END IF  
                #  #2015.05.15 by Hiko end 
                #END IF                
                #End:20160121 by Hiko
                #2015.04.08 end
                ----------------------------------------------------------------------------------------------------
                ----------------------------------------------------------------------------------------------------
                
                #判斷是否可以進行行業同步
                #20170510 Hiko 指示mark:因為行業同步的門票是在Patch與匯入的時候就已經給了, 所以簽出行業程式不應該重新給這些資料, 會出亂子 
                {
                IF (ms_user_name <> cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard) THEN 
                  CALL sadzp060_4_ins_dzaq_t(lo_DZAF_T.*,lo_DZLU_T[li_dzlu_t].DZLU003,lo_DZLU_T[li_dzlu_t].DZLU006) RETURNING lb_result,ls_message
                  #IF NOT lb_result THEN GOTO _complete END IF #2015/12/22 by Hiko : 就算沒有寫入dzaq_t應該也沒有關係, 不影響簽出.
                END IF
                }
                
                ----------------------------------------------------------------------
                #取得舊的模組名稱(資料複製及搬移使用)
                LET lo_prev_DZAF_T.* = lo_DZAF_T.*
                LET lo_prev_DZAF_T.DZAF006 = lo_prog_list[li_rec_cnt].module_name
                LET lo_prev_DZAF_T.DZAF010 = lo_prog_list[li_rec_cnt].identity 
                ----------------------------------------------------------------------
                #回傳該資料在DZLM是否存在
                CALL sadzp200_alm_check_data_exist(lo_DZLU_T[li_dzlu_t].*,lo_DZAF_T.*) RETURNING lb_dzlm_exist

                #180427-00055 begin
                IF (
                    (ms_download_type = cs_download_type_4rp) OR (lo_prog_list[li_rec_cnt].spec_type = "G") OR 
                    (ms_download_type = cs_download_type_xrp) OR (lo_prog_list[li_rec_cnt].spec_type = "K") -- 230109-00005#1
                   ) AND 
                   (ls_module_name = lo_prog_list[li_rec_cnt].module_name) THEN
                  BEGIN WORK
                  #先刪當下版本及比當下版本大的資料
                  CALL sadzp380_delete_dzgm_version_data(lo_DZAF_T.DZAF001,lo_DZAF_T.DZAF004,lo_DZAF_T.DZAF010) RETURNING lb_result
                  COMMIT WORK
                  BEGIN WORK
                  CALL sadzp380_delete_redundant_4rp_pkg_data(lo_DZAF_T.DZAF001) RETURNING lb_result 
                  COMMIT WORK
                  CALL adzp050_backup_4rp_xrp_package(lo_DZAF_T.*) RETURNING lb_result 
                END IF
                #180427-00055 end

                BEGIN WORK 
                  #若使用者為 topstd 則不增加版號
                  IF ((ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard)) THEN
                    #取得既有版號
                    CALL sadzp200_ver_get_curr_ver_info(lo_DZAF_T.*) RETURNING lo_DZAF_T.*
                    IF lo_DZAF_T.DZAF002 IS NULL THEN ROLLBACK WORK GOTO _complete END IF 
                  ELSE   
                    #取得新版號
                    CALL sadzp200_ver_get_new_ver_info(lo_DZAF_T.*,lo_USER_INFO.ui_ROLE,lb_dzlm_exist) RETURNING lb_result,lo_DZAF_T.*
                    IF NOT lb_result THEN ROLLBACK WORK GOTO _complete END IF 
                  END IF 
                  #彙整入DZLM_T 
                  CALL security.RandomGenerator.CreateUUIDString() RETURNING ls_GUID
                  CALL sadzp200_alm_set_dzlm_mix_info(lo_DZLU_T[li_dzlu_t].*,lo_DZAF_T.*,lo_program_info.*,ls_GUID) RETURNING lb_result,ls_update_type
                  IF NOT lb_result THEN ROLLBACK WORK GOTO _complete END IF
                  ----------------------------------------------------------------------
                  #呼叫產生規格或程式的介面資料(資料複製及搬移使用)
                  LET lo_curr_DZAF_T.* = lo_DZAF_T.*
                  CALL sadzp200_intf_set_interface_data(ls_GUID,lo_USER_INFO.ui_ROLE,lo_prev_DZAF_T.*,lo_curr_DZAF_T.*) RETURNING lb_result
                  IF NOT lb_result THEN ROLLBACK WORK GOTO _complete END IF
                ----------------------------------------------------------------------
                  
                COMMIT WORK

                CALL adzp050_set_download_upload_log(lo_DZAF_T.*,lo_USER_INFO.ui_ROLE,cs_check_out) -- 180327-00002 #180604-00040

              END IF #結束:檢核是否被簽出
              
              -------------------------------------------------------------------
              -------------------------------------------------------------------
           
              LABEL _complete:

              IF NOT lb_result THEN
                #執行簽出時失敗
                LET lb_check_out_fault = TRUE
                --LET lb_complete = FALSE #170504-00039 
                LET ls_err_code = "adz-00284"
                #Begin:2015/12/17 by Hiko
                #LET ls_err_msg  = ls_prog_name,"|",ls_message,"|"
                #CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                INITIALIZE g_errparam TO NULL
                LET g_errparam.code  = ls_err_code
                LET g_errparam.replace[1] = ls_prog_name
                LET g_errparam.replace[2] = ls_message
                LET g_errparam.popup = TRUE
                CALL cl_err()
                #End:2015/12/17 by Hiko
                LET ls_message = ""
                EXIT FOR #2015/12/17 by Hiko
              END IF
            END FOR

            ----------------------------------------------------------------------------------------------------
            ----------------------------------------------------------------------------------------------------

            #重設 Role
            LET lo_USER_INFO.ui_ROLE = sadzp50_get_download_match_type(ls_download_type)
            
            #2015.04.08 begin
            #沒有錯誤才作備份(150908-00004)
            IF NOT lb_check_out_fault THEN 
              #Begin:2015/12/22 by Hiko : 乾脆全部移除, 加快速度.
              #LET ls_check_version = NULL
              #CASE 
              #  WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
              #    LET ls_check_version = lo_prev_DZAF_T.DZAF003                
              #  WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
              #    LET ls_check_version = lo_prev_DZAF_T.DZAF004                
              #END CASE
              #IF ls_check_version IS NOT NULL THEN 
              #  -- 執行 After download 之前先呼叫 sadzp060_3_backup_design_data 執行備份
              #  #先取得目前版號資料
              #  #取得上一版次DZAF的資料
              #  LET lo_prev_dzaf_t.DZAF001 = ls_prog_name
              #  LET lo_prev_dzaf_t.DZAF005 = ls_spec_type
              #  LET lo_prev_dzaf_t.DZAF010 = ls_DGENV
              #  CALL sadzp200_ver_get_prev_ver_info_by_dgenv(lo_prev_dzaf_t.*,lo_USER_INFO.ui_ROLE) RETURNING lo_prev_dzaf_t.*
              #  CALL sadzp200_alm_get_dzlm(lo_program_info.*,cs_user_role_all) RETURNING lo_DZLM_T.*
              #  LET lo_dzat_t.DZAT001   = lo_DZLM_T.DZLM002  #程式代號(PK)            
              #  CASE 
              #    WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
              #      LET lo_dzat_t.DZAT002   = lo_DZLM_T.DZLM006 #版次(PK)                
              #    WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
              #      LET lo_dzat_t.DZAT002   = lo_DZLM_T.DZLM009 #版次(PK)                
              #  END CASE
              #  LET lo_dzat_t.DZAT003   = lo_DZLM_T.DZLM001       #建構類型(M/S/F/B/G/X..) 
              #  LET lo_dzat_t.DZAT004   = lo_USER_INFO.ui_ROLE    #簽出類型(PK)(SD/PR)     
              #  LET lo_dzat_t.DZAT005   = lo_DZLM_T.DZLM012       #需求單號                
              #  LET lo_dzat_t.DZAT006   = lo_DZLM_T.DZLM015       #需求單項次              
              #  LET lo_dzat_t.DZAT007   = CURRENT HOUR TO SECOND  #簽出日期                
              #  LET lo_dzat_t.DZAT008   = lo_DZLM_T.DZLM004       #模組                    
              #  #LET lo_dzat_t.DZAT009   = ls_file_name  #實體檔案(tzs/tzc)       
              #  #LET lo_dzat_t.DZAT010   = ls_file_name  #實體檔案(tzt)           
              #  LET lo_dzat_t.DZAT013   = ls_DGENV  #客製(PK)                
              #  CASE 
              #    WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
              #      LET lo_dzat_t.OLD_REV   = lo_prev_dzaf_t.DZAF003  #SD舊版次         
              #    WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
              #      LET lo_dzat_t.OLD_REV   = lo_prev_dzaf_t.DZAF004  #PR舊版次         
              #  END CASE
              #  LET lo_dzat_t.OLD_IDEN  = lo_prev_dzaf_t.DZAF010  #舊客製
              
              #  FOR li_count = 1 TO lo_BACKUP_DESIGN_DATA_RET.getLength()
              #    IF lo_BACKUP_DESIGN_DATA_RET[li_count].BDDR_S_download_type = cs_download_type_4rp THEN
              #      LET lo_dzat_t.TZT_PATH  = lo_BACKUP_DESIGN_DATA_RET[li_count].BDDR_S_src_path||ls_separator||lo_BACKUP_DESIGN_DATA_RET[li_count].BDDR_S_file_name  #TZT的路徑,DZAT003=G才需要 
              #    END IF
              #    IF lo_BACKUP_DESIGN_DATA_RET[li_count].BDDR_S_download_type = cs_download_type_spec OR
              #       lo_BACKUP_DESIGN_DATA_RET[li_count].BDDR_S_download_type = cs_download_type_code THEN
              #       LET lo_dzat_t.FILE_PATH = lo_BACKUP_DESIGN_DATA_RET[li_count].BDDR_S_src_path||ls_separator||lo_BACKUP_DESIGN_DATA_RET[li_count].BDDR_S_file_name  #TZS/TZC的路徑      
              #    END IF    
              #  END FOR                 
              
              #  #2015.05.15 by Hiko begin
              #  #呼叫備份設計資料的 function
              #  IF (ms_user_name <> cs_topstd_user_name) THEN
              #    #CALL sadzp060_3_backup_design_data(lo_dzat_t.*) RETURNING lb_result
              #    CASE 
              #      WHEN lo_USER_INFO.ui_ROLE = cs_user_role_sd
              #        IF NOT lb_sd_bk_dsg_finish THEN
              #          #CALL sadzp060_3_backup_design_data(lo_dzat_t.*) RETURNING lb_result #2015/11/09 by Hiko
              #          LET lb_sd_bk_dsg_finish = TRUE
              #        END IF
              #      WHEN lo_USER_INFO.ui_ROLE = cs_user_role_pr
              #        IF NOT lb_pr_bk_dsg_finish THEN
              #          #CALL sadzp060_3_backup_design_data(lo_dzat_t.*) RETURNING lb_result #2015/11/09 by Hiko
              #          LET lb_pr_bk_dsg_finish = TRUE
              #        END IF
              #    END CASE
              #  END IF  
              #  LET lb_result = TRUE #備份失敗不影響流程, 因此還原預設值.
              #  #2015.05.15 by Hiko end 
              #END IF
              #End:2015/12/22 by Hiko
              
              CALL sadzp060_2_dzay_t(ls_prog_name, lo_prev_DZAF_T.dzaf010, "1") #2015/11/09 by Hiko
            END IF             
            #2015.04.08 end
            
            ----------------------------------------------------------------------------------------------------
            ----------------------------------------------------------------------------------------------------
            
            #=============================== After Download Begin ===========================================
            #建構版次不為空的時候進行搬移
            #IF (lo_prog_list[li_rec_cnt].version IS NOT NULL) AND NOT lb_check_out_fault THEN
            #2014.11.21 改為沒有版次一樣呼叫 sadzp060_2_after_check_out_for_download
            IF NOT lb_check_out_fault THEN
            
              #當識別為 c 且為第一版且已啟動ALM且Interface有效時執行搬移
              LET li_role_count = 1
              CALL lo_rev_role_arr.clear()
              LET lo_rev_role_arr[li_role_count] = lo_USER_INFO.ui_ROLE
              LET lb_complete = TRUE
              
              #設定程式資訊 
              LET lo_program_info.pi_NAME   = ls_prog_name
              LET lo_program_info.pi_MODULE = ls_module_name
              LET lo_program_info.pi_DESC   = lo_prog_list[li_rec_cnt].prog_desc
              LET lo_program_info.pi_TYPE   = ls_spec_type

              CALL sadzp080_dlul_kill_expired_data(ls_prog_name,"180") RETURNING lb_result #170720-00034
              CALL sadzp200_alm_get_dzlm(lo_program_info.*,cs_user_role_all) RETURNING lo_DZLM_T.*
              
              #標準轉客制時要做SD及PR的拋轉程序
              LET ls_dzlm002 = lo_DZLM_T.DZLM002
              IF mb_customize AND (lo_DZLM_T.DZLM005 = '1') AND sadzp200_ver_check_if_base_is_standard(ls_prog_name) THEN 

                DISPLAY cs_information_tag,"Transform program from standard to customize." 
                 
                #先取得角色清單(有版次的表示有該角色)  
                CALL sadzp200_alm_get_dzlm_role_list(lo_DZLM_T.*) RETURNING lo_rev_role_arr
                FOR li_role_count = 1 TO lo_rev_role_arr.getLength()
                  CASE 
                    WHEN lo_rev_role_arr[li_role_count] = cs_user_role_sd
                      LET ls_GUID = lo_DZLM_T.DZLM018
                    WHEN lo_rev_role_arr[li_role_count] = cs_user_role_pr
                      LET ls_GUID = lo_DZLM_T.DZLM019
                  END CASE
                  
                  #取得現今DZAF的資料
                  LET lo_curr_DZAF_T.DZAF001 = ls_prog_name
                  LET lo_curr_DZAF_T.DZAF005 = ls_spec_type
                  LET lo_curr_DZAF_T.DZAF010 = ls_DGENV
                  CALL sadzp200_ver_get_curr_ver_info(lo_curr_DZAF_T.*) RETURNING lo_curr_DZAF_T.*

                  #取得上一版次DZAF的資料
                  LET lo_prev_dzaf_t.DZAF001 = ls_prog_name
                  LET lo_prev_dzaf_t.DZAF005 = ls_spec_type
                  LET lo_prev_dzaf_t.DZAF010 = ls_DGENV
                  CALL sadzp200_ver_get_prev_ver_info_by_dgenv(lo_prev_dzaf_t.*,lo_role_arr[li_role_count]) RETURNING lo_prev_dzaf_t.*

                  #2014.11.21 改為沒有版次一樣呼叫 sadzp060_2_after_check_out_for_download
                  #IF (lo_prev_dzaf_t.DZAF001 IS NOT NULL) AND (lo_curr_dzaf_t.DZAF001 IS NOT NULL) THEN
                    #不為 topstd 時才執行搬移.
                    IF NOT ((ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard)) THEN
                      #呼叫搬移程序
                      #Begin:2015/12/04 by Hiko:回傳值改為ls_err_msg
                      #CALL sadzp060_2_after_check_out_for_download(ls_prog_name, lo_rev_role_arr[li_role_count], lo_curr_dzaf_t.*, lo_prev_dzaf_t.*) RETURNING ms_running_process
                      #LET lb_result = IIF(ms_running_process IS NULL,TRUE,FALSE)
                      CALL sadzp060_2_after_check_out_for_download(ls_prog_name, lo_rev_role_arr[li_role_count], lo_curr_dzaf_t.*, lo_prev_dzaf_t.*) RETURNING ls_err_msg
                      LET lb_result = IIF(ls_err_msg IS NULL,TRUE,FALSE)
                      #標準轉客製搬移不成功就不特別處理,由使用者自行透過adzp063的第4選項還原標準.
                      #End:2015/12/04 by Hiko
                      #搬移不成功則進行刪除.刪除失敗就算了. 
                      IF NOT lb_result THEN
                        LET ls_action = "4"
                        #CALL sadzp063_1_del_design_data(lo_prev_dzaf_t.*, ls_action) RETURNING lb_result,ls_err_msg2 #2015/12/25 by Hiko:改在_movefault處理
                        #Begin:2015/12/17 by Hiko
                        #IF NOT lb_result THEN
                        #  LET ls_err_code = "adz-00164"
                        #  LET ls_err_msg  = "|"
                        #  CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                        #END IF
                        #End:2015/12/17 by Hiko
                        LET lb_result = FALSE

                        EXIT FOR #2015/12/25 by Hiko:這樣當規格轉客製過程有錯誤的時候就不會繼續跑程式的部分了.
                      #171121-00036 begin #從原本上面呼叫sadzp060_2_after_check_out_for_download之後執行搬下來
                      ELSE  
                        #Begin:20160121 by elena 
                        IF lo_rev_role_arr[li_role_count] = cs_user_role_pr THEN
                           LET ls_cmd = "r.l ",ls_prog_name," ALL >/dev/null 2>&1"
                           DISPLAY "adzp050 : ",ls_cmd
                           RUN ls_cmd WITHOUT WAITING  #背景執行r.1
                        END IF
                        #End:20160121 by elena
                      #171121-00036 end
                      END IF
                    END IF  
                  #END IF  
                  #更新處理碼 #2015/12/04 by Hiko
                  #CALL sadzp200_intf_update_process_code(ls_GUID,lo_rev_role_arr[li_role_count],"Y") RETURNING lb_result
                  --IF NOT lb_result THEN EXIT FOR END IF
                END FOR 

                IF NOT lb_result THEN LET lb_complete = lb_result GOTO _moveing_fault END IF
              ELSE #正常的標準/客製簽出.
                DISPLAY cs_information_tag,"Generate program." 
                #不然只做SD或PR
                CASE 
                  WHEN lo_rev_role_arr[li_role_count] = cs_user_role_sd
                    LET ls_GUID = lo_DZLM_T.DZLM018
                    LET ls_action = "1" #2015/12/17 by Hiko:規格簽出失敗還原使用
                  WHEN lo_rev_role_arr[li_role_count] = cs_user_role_pr
                    LET ls_GUID = lo_DZLM_T.DZLM019
                    LET ls_action = "2" #2015/12/17 by Hiko:程式簽出失敗還原使用
                END CASE
                
                #取得現今DZAF的資料
                LET lo_curr_DZAF_T.DZAF001 = ls_prog_name
                LET lo_curr_DZAF_T.DZAF005 = ls_spec_type
                LET lo_curr_DZAF_T.DZAF010 = ls_DGENV
                CALL sadzp200_ver_get_curr_ver_info(lo_curr_DZAF_T.*) RETURNING lo_curr_DZAF_T.*
                  
                #取得上一版次DZAF的資料
                LET lo_prev_dzaf_t.DZAF001 = ls_prog_name
                LET lo_prev_dzaf_t.DZAF005 = ls_spec_type
                LET lo_prev_dzaf_t.DZAF010 = ls_DGENV
                CALL sadzp200_ver_get_prev_ver_info_by_dgenv(lo_prev_dzaf_t.*,lo_role_arr[li_role_count]) RETURNING lo_prev_dzaf_t.*

                #呼叫sadzp210_gen_hardcode_to_freestyle
                IF lb_gen_Q_hcode THEN 
                  LET lb_gen_Q_hcode = FALSE
                  CALL sadzp210_gen_hardcode_to_freestyle(ls_prog_name) RETURNING lb_result,ls_err_msg #2015/12/25 by Hiko:ls_message改成ls_err_msg
                  IF NOT lb_result THEN
                    DISPLAY cs_error_tag," Call sadzp210_gen_hardcode_to_freestyle fault : ",ls_err_msg 
                    LET lb_complete = lb_result 
                    GOTO _moveing_fault 
                  END IF
                END IF
                
                #2014.11.21 改為沒有版次一樣呼叫 sadzp060_2_after_check_out_for_download
                #IF (lo_prev_dzaf_t.DZAF001 IS NOT NULL) AND (lo_curr_dzaf_t.DZAF001 IS NOT NULL) THEN
                  #不為 topstd 時才執行搬移
                  IF NOT ((ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard)) THEN
                    #呼叫搬移程序
                    #Begin:2015/12/04 by Hiko:回傳值改為ls_err_msg
                    #CALL sadzp060_2_after_check_out_for_download(ls_prog_name, lo_rev_role_arr[li_role_count], lo_curr_dzaf_t.*, lo_prev_dzaf_t.*) RETURNING ms_running_process
                    #LET lb_result = IIF(ms_running_process IS NULL,TRUE,FALSE)
                    CALL sadzp060_2_after_check_out_for_download(ls_prog_name, lo_rev_role_arr[li_role_count], lo_curr_dzaf_t.*, lo_prev_dzaf_t.*) RETURNING ls_err_msg
                    LET lb_result = IIF(ls_err_msg IS NULL,TRUE,FALSE)
                    #Begin:2015/12/25 by Hiko:統一改在_moveing_fault處理.
                    ##Begin:2015/12/04 by Hiko:搬移不成功則進行刪除.刪除失敗就算了.
                    #IF NOT lb_result THEN
                    #  CALL sadzp063_1_del_design_data(lo_prev_dzaf_t.*, ls_action) RETURNING lb_result,ls_err_msg2
                    #END IF
                    ##End:2015/12/04 by Hiko
                    #End:2015/12/25 by Hiko
                    IF NOT lb_result THEN LET lb_complete = lb_result GOTO _moveing_fault END IF
                  END IF  
                #END IF  
                #更新處理碼 #2015/12/04 by Hiko
                #CALL sadzp200_intf_update_process_code(ls_GUID,lo_rev_role_arr[li_role_count],"Y") RETURNING lb_result
              END IF 
              
              ----------------------------------------------------------------------------------------------------
              ----------------------------------------------------------------------------------------------------
              
              LABEL _moveing_fault:

              IF NOT lb_complete THEN #搬移時失敗
                #Begin:2015/12/04 by Hiko:還原註解,簽出過程失敗需要還原.
                #LET ls_err_code = "adz-00318"
                #LET ls_err_msg  = ls_prog_name,"|"
                #CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)

                #Begin:2015/12/25 by Hiko
                #LET ls_err_code = "adz-00737"
                IF ls_action="4" THEN #表示這是標準轉客製失敗的還原
                   LET ls_err_code = "adz-00748" #簽出成功但產生新版客製設計資料過程失敗, 即將進行反簽出動作. 結束之後請查明原因後再重新簽出.
                ELSE
                   LET ls_err_code = "adz-00737" #簽出成功但產生新版設計資料過程失敗,請查明原因後再重新簽出.
                END IF
                #End:2015/12/25 by Hiko

                INITIALIZE g_errparam TO NULL
                LET g_errparam.code  = ls_err_code
                LET g_errparam.extend = ls_err_msg #2015/12/25 by Hiko:ls_message改成ls_err_msg
                LET g_errparam.popup = TRUE
                CALL cl_err()

                CALL sadzp063_1_del_design_data(lo_prev_dzaf_t.*, ls_action) RETURNING lb_result,ls_err_msg2 #2015/12/25 by Hiko:改在_movefault處理

                #{
                #不是topstd且不是標準轉客製才做版次還原,標準轉客製就由使用者透過adzp063來做還原標準的動作. #2015/12/25 by Hiko:改成系統直接就還原標準,以免使用者忘了做這個動作然後又下載,造成更混亂的問題.
                IF (lo_curr_DZAF_T.dzaf010 = lo_prev_dzaf_t.dzaf010) THEN
                   #搬移失敗時恢復前版次
                   BEGIN WORK
                   LET lb_result = TRUE
                   #topstd只能刪除簽出資料,不能刪除版次資料.
                   IF (ms_user_name<>cs_topstd_user_name) THEN
                      CALL sadzp200_ver_delete_data(lo_DZLM_T.*,ls_DGENV) RETURNING lb_result
                      IF NOT lb_result THEN GOTO _delete_fault END IF 
                   END IF

                   CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result
                   IF NOT lb_result THEN GOTO _delete_fault END IF
                      
                   LABEL _delete_fault:
                   
                   IF lb_result THEN 
                     COMMIT WORK
                   ELSE
                     ROLLBACK WORK
                     #執行搬移時失敗恢復版次時失敗
                     LET ls_err_code = "adz-00320"
                     #Begin:2015/12/22 by Hiko
                     #LET ls_err_msg  = ls_prog_name,"|"
                     #CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code  = ls_err_code
                     LET g_errparam.popup = TRUE
                     CALL cl_err()
                     #End:2015/12/22 by Hiko
                   END IF   
                END IF
                #}
                #End:2015/12/04 by Hiko
                
                EXIT FOR #2015/12/22 by Hiko
              ELSE #搬移成功
                LET ls_dzlm002 = lo_DZLM_T.DZLM002

                #當為客製環境,
                IF mb_customize AND (lo_DZLM_T.DZLM005 = '1') AND sadzp200_ver_check_if_base_is_standard(ls_prog_name) THEN 
                   
                  #成功時刪除DZLM的資料以便再簽出第二版
                  CALL sadzp200_alm_get_dzlm(lo_program_info.*,cs_user_role_all) RETURNING lo_DZLM_T.*
                  CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result

                  #收集要重作第二次簽出的程式名稱
                  LET lo_prog_list_arr[lo_prog_list_arr.getLength()+1] = lo_program_info.pi_NAME
                  
                  LET lb_run_two_trip = TRUE
                  LET lb_revision     = TRUE
                  
                END IF 
              END IF
            END IF #結束:沒有簽出失敗
            #=============================== After Download end ===========================================
          END IF #結束:有打勾的程式才做簽出.
        END FOR #lo_prog_list.getLength()
      END IF   
    END FOR #lo_DZLU_T.getLength()
  END IF   

  LABEL _run_two_trip:

  #重新Reload清單後再將收集到的要S轉C的程式勾起來
  IF lb_run_two_trip THEN 
    #CALL adzp050_get_all_list_sql(ms_erpalm,ms_search,"",TRUE,ls_download_type) RETURNING ls_list_sql  #20151130 by elena
    CALL adzp050_get_all_list_sql(ms_erpalm,ls_module_name,"",TRUE,ls_download_type,ms_search) RETURNING ls_list_sql
    CALL adzp050_fill_all_list(ls_list_sql)
    FOR li_rec_cnt = 1 TO m_prog_list.getLength()
      FOR li_prog_list_arr = 1 TO lo_prog_list_arr.getLength()
        IF lo_prog_list_arr[li_prog_list_arr] IS NOT NULL THEN
          IF m_prog_list[li_rec_cnt].prog_name = lo_prog_list_arr[li_prog_list_arr] THEN
            LET m_prog_list[li_rec_cnt].prog_selected = "Y"
          END IF 
        END IF 
      END FOR     
    END FOR      
    CALL lo_prog_list_arr.clear()
    GOTO _begin_gen_alm
  END IF   

  IF NOT lb_result OR NOT lb_complete THEN
    LET lb_return = FALSE
  END IF

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_get_role_list(p_role,p_prog_list)
DEFINE
  p_role      STRING,
  p_prog_list T_PROG_LIST
DEFINE
  ls_role        STRING,
  lo_prog_list   T_PROG_LIST,
  lo_role_arr    T_STATIC_ROLE_LIST,
  li_role_count  INTEGER
DEFINE
  lo_return T_STATIC_ROLE_LIST

  LET ls_role = p_role
  LET lo_prog_list.* = p_prog_list.*

  LET li_role_count = 1
  
  IF ((lo_prog_list.sd_ver IS NOT NULL) OR (ls_role = cs_user_role_sd)) THEN
    LET lo_role_arr[li_role_count] = cs_user_role_sd
    LET li_role_count = li_role_count + 1 
  END IF 
  
  IF ((lo_prog_list.pg_ver IS NOT NULL) OR (ls_role = cs_user_role_pr))THEN 
    LET lo_role_arr[li_role_count] = cs_user_role_pr 
    LET li_role_count = li_role_count + 1 
  END IF 

  CALL lo_role_arr.deleteElement(li_role_count)
  
  LET lo_return = lo_role_arr

  RETURN lo_return
  
END FUNCTION 

#ALM取消簽出
FUNCTION adzp050_alm_recall(p_download_type)
DEFINE
  p_download_type STRING 
DEFINE 
  ls_module_name   STRING,
  ls_download_type STRING, 
  lo_prog_list     DYNAMIC ARRAY OF T_ALM_LIST,
  li_rec_cnt       INTEGER,
  ls_prog_name     STRING,
  ls_spec_type     STRING,
  ls_err_code      STRING,
  ls_err_msg       STRING,
  ls_DGENV         STRING,
  lb_result        BOOLEAN,
  lb_commit        BOOLEAN,
  ls_update_type   STRING,
  ls_GUID          STRING,
  li_dzan_count    INTEGER,
  ls_parameter     STRING,
  ls_retmsg        STRING, 
  lo_role_arr      T_STATIC_ROLE_LIST,
  lo_DZAN_T        DYNAMIC ARRAY OF T_DZAN_T,
  ls_action        STRING,
  #lo_curr_DZAF_T   T_DZAF_T,
  lo_dzaf_t_prev   T_DZAF_T,
  lo_dzaf_t_curr   T_DZAF_T,
  li_role_count    INTEGER,
  ls_command       STRING, 
  ls_result        STRING,
  lo_program_info  T_PROGRAM_INFO,
  lo_USER_INFO     T_USER_INFO,
  lo_DZAF_T        T_DZAF_T,
  lo_DZLM_T        T_DZLM_T  
DEFINE
  lb_return  BOOLEAN,  
  ls_err_msg2 STRING #2015/12/22 by Hiko
  
  LET lo_prog_list.*   = m_demand_list.*
  LET ls_download_type = p_download_type

  LET lb_return  = TRUE

  LET lo_USER_INFO.ui_NUMBER = ms_user
  LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
  LET lo_USER_INFO.ui_LANG   = ms_lang
  LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ls_download_type)
  LET ls_action = IIF(lo_USER_INFO.ui_ROLE=="SD","1","2")

  LET ls_DGENV = ms_DGENV
  
  FOR li_rec_cnt = 1 TO lo_prog_list.getLength()
    LET lb_result = TRUE
    
    IF lo_prog_list[li_rec_cnt].prog_selected = "Y" THEN

      #依照SD/PR是否有版次決定要取消簽出的版次資訊
      LET ls_prog_name   = lo_prog_list[li_rec_cnt].prog_name
      LET lo_role_arr[1] = lo_USER_INFO.ui_ROLE
      IF NVL(lo_prog_list[li_rec_cnt].identity,cs_null_default) = cs_dgenv_customize AND mb_customize AND  
         lo_prog_list[li_rec_cnt].version = '1' AND sadzp200_ver_check_if_base_is_standard(ls_prog_name) THEN 
        CALL adzp050_get_alm_role_list(lo_USER_INFO.ui_ROLE,lo_prog_list[li_rec_cnt].*) RETURNING lo_role_arr
      END IF
            
      FOR li_role_count = 1 TO lo_role_arr.getLength() 
        -------------------------------------------------------------
        LET lo_USER_INFO.ui_ROLE = lo_role_arr[li_role_count]
        -------------------------------------------------------------
        #已執行ALM取消簽出, 所以將執行過的程式取消打勾    
        LET lo_prog_list[li_rec_cnt].prog_selected = "N"

        LET ls_prog_name   = lo_prog_list[li_rec_cnt].prog_name
        LET ls_module_name = lo_prog_list[li_rec_cnt].module_name
        LET ls_spec_type   = lo_prog_list[li_rec_cnt].spec_type
        
        #取得實際版次資訊
        CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019

        LET lo_prog_list[li_rec_cnt].version = lo_DZAF_T.DZAF002
        LET lo_prog_list[li_rec_cnt].sd_ver  = lo_DZAF_T.DZAF003
        LET lo_prog_list[li_rec_cnt].pg_ver  = lo_DZAF_T.DZAF004
        
        CALL adzp050_set_dzlm_data_from_screen_array(lo_prog_list[li_rec_cnt].*,lo_USER_INFO.*) RETURNING lo_DZLM_T.* 
        CALL sadzp200_alm_flush_dzlm_array(lo_DZLM_T.*) RETURNING lo_DZLM_T.*

        #當版次為 1 時不能取消簽出
        IF lo_prog_list[li_rec_cnt].version = "1" THEN  
          LET lb_result = FALSE
          LET ls_err_code = "adz-00310"
          LET ls_err_msg  = ls_prog_name,"|"
          #CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          CALL sadzp000_msg_question_box(ls_err_code,ls_err_code,ls_err_msg,0) RETURNING ls_result
          IF ls_result = cs_response_yes THEN 
            IF sadzp200_ver_check_if_base_is_standard(ls_prog_name) THEN
              IF (ms_DGENV = cs_dgenv_customize) THEN 
                LET ls_command = "r.r adzp063 4 ",ls_prog_name
              ELSE
                LET ls_command = "r.r adzp063 3 ",ls_prog_name
              END IF 
            ELSE
              LET ls_command = "r.r adzp063 3 ",ls_prog_name
            END IF 
            CALL cl_cmdrun_openpipe("r.r",ls_command,FALSE) RETURNING lb_return,ls_retmsg
          END IF
          EXIT FOR   
        END IF   
        IF NOT lb_result THEN LET lb_commit = FALSE GOTO _finished END IF

        #確認是否要取消簽出
        LET ls_parameter = lo_prog_list[li_rec_cnt].prog_name,"|",lo_prog_list[li_rec_cnt].version,"|"
        IF NOT cl_ask_confirm_parm("adz-00356",ls_parameter) THEN
          CONTINUE FOR
        END IF 
        
        -------------------------------------------------------------------------
        --------------------------- begin ALM 相關資訊 ----------------------------
        #取得現今DZAF的資料
        LET lo_dzaf_t_curr.DZAF001 = ls_prog_name
        LET lo_dzaf_t_curr.DZAF005 = ls_spec_type
        LET lo_dzaf_t_curr.DZAF010 = ls_DGENV
        CALL sadzp200_ver_get_curr_ver_info(lo_dzaf_t_curr.*) RETURNING lo_dzaf_t_curr.*
        
        LET lo_program_info.pi_NAME   = ls_prog_name
        LET lo_program_info.pi_MODULE = ls_module_name
        LET lo_program_info.pi_DESC   = lo_prog_list[li_rec_cnt].prog_desc
        LET lo_program_info.pi_TYPE   = ls_spec_type

        BEGIN WORK
        
        LET lb_commit = TRUE
        #先刪除介面檔資料
        --CALL sadzp200_intf_delete_interface_data(lo_USER_INFO.ui_ROLE,lo_DZLM_T.*) RETURNING lb_result
        --IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF
        #依據要取消的ROLE將相關資料清空並重新回傳
        CALL sadzp200_alm_preset_dzlm(lo_DZLM_T.*,lo_USER_INFO.ui_ROLE) RETURNING lo_DZLM_T.*
        #依據角色清空對應的版次欄位
        CALL sadzp200_alm_set_dzlm(lo_DZLM_T.*,lo_USER_INFO.ui_ROLE) RETURNING lb_result,ls_update_type
        IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF

        #檢核DZLM資料是否還有效(還存在SD或PR的資訊)
        #針對 topstd 做處理
        IF (ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard) THEN
          IF NOT sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_out) AND NOT sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_in) THEN
            #當DZLM中的SD或PR項的板次都不存在時, 表示該簽出均已取消, DZLM的資訊可刪除
            CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result
            IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
          ELSE
            #檢核DZLM資料是否還有簽出的
            CALL sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_out) RETURNING lb_result
            IF NOT lb_result THEN
              #當DZLM中的SD或PR項均無簽出者,則 DZLM 資訊更新遷入日期結案
              --CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result
              CALL sadzp200_alm_update_check_in_date(lo_DZLM_T.*) RETURNING lb_result
              IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
            END IF
          END IF
        ELSE
          IF NOT sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_out) AND NOT sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_in) THEN
            #當DZLM中的SD或PR項的板次都不存在時, 表示該簽出均已取消, DZLM及DZAF的資訊均可刪除
            CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result
            IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
            CALL sadzp200_ver_delete_data(lo_DZLM_T.*,ls_DGENV) RETURNING lb_result
            IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
          ELSE
            #更新版次資訊(DZAF_T)
            LET lo_DZAF_T.DZAF001 = lo_program_info.pi_NAME
            LET lo_DZAF_T.DZAF002 = lo_DZLM_T.DZLM005
            LET lo_DZAF_T.DZAF005 = lo_program_info.pi_TYPE
            LET lo_DZAF_T.DZAF006 = lo_program_info.pi_MODULE
            #先取得現行的DZAF版次相關資料
            CALL sadzp200_ver_get_curr_ver_info(lo_DZAF_T.*) RETURNING lo_DZAF_T.*
            #遞減對應的版次號碼
            CALL sadzp200_ver_decreas_dzaf_ver(lo_DZAF_T.*,lo_USER_INFO.ui_ROLE) RETURNING lo_DZAF_T.*
            #更新資料庫
            CALL sadzp200_ver_set_ver(lo_DZAF_T.*,lo_USER_INFO.ui_ROLE) RETURNING lb_result
            IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
            #檢核DZLM資料是否還有簽出的
            CALL sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_out) RETURNING lb_result
            IF NOT lb_result THEN
              #當DZLM中的SD或PR項均無簽出者,則 DZLM 資訊更新遷入日期結案
              --CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result
              CALL sadzp200_alm_update_check_in_date(lo_DZLM_T.*) RETURNING lb_result
              IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
            END IF
          END IF
        END IF   
        
        LABEL _CheckWork:
        
        IF lb_commit THEN 
          COMMIT WORK
        ELSE
          ROLLBACK WORK
          GOTO _check_result
        END IF
        
        ---------------------------- end ALM 相關資訊 ----------------------------
        -------------------------------------------------------------------------
        
        -------------------------------------------------------------------------
        ---------------------------- begin After recall -------------------------
        
        #取得上一版次DZAF的資料
        LET lo_dzaf_t_prev.DZAF001 = ls_prog_name
        LET lo_dzaf_t_prev.DZAF005 = ls_spec_type
        LET lo_dzaf_t_prev.DZAF010 = ls_DGENV
        CALL sadzp200_ver_get_prev_ver_info_by_dgenv(lo_dzaf_t_prev.*,lo_role_arr[li_role_count]) RETURNING lo_dzaf_t_prev.*
        IF lo_dzaf_t_prev.DZAF002 IS NULL THEN INITIALIZE lo_dzaf_t_prev TO NULL END IF 
        
        #檢核版次是否為 1 , 若是, 則不能取消簽出          
        IF NOT lo_prog_list[li_rec_cnt].version = "1" THEN  
          #不為 topstd 的時候才能取消簽出
          IF NOT ((ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard)) THEN
            CALL sadzp060_2_after_recall(ls_prog_name, lo_role_arr[li_role_count], lo_dzaf_t_curr.*, lo_dzaf_t_prev.*) RETURNING ls_err_msg
            LET lb_result = IIF(ls_err_msg IS NULL,TRUE,FALSE)
          END IF   
        END IF   
        IF NOT lb_result THEN LET lb_commit = FALSE GOTO _check_result END IF
        
        {
        IF (lo_dzaf_t_prev.DZAF001 IS NOT NULL AND lo_dzaf_t_curr.DZAF001 IS NOT NULL) OR
           (lo_dzaf_t_prev.DZAF001 IS NULL AND lo_dzaf_t_curr.DZAF001 IS NULL) THEN 
          IF lo_dzaf_t_prev.DZAF002 IS NULL THEN  
            LET lb_result = FALSE
            LET ls_err_code = "adz-00310"
            LET ls_err_msg  = ls_prog_name,"|"
            CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          ELSE
            CALL sadzp060_2_after_recall(ls_prog_name, lo_role_arr[li_role_count], lo_dzaf_t_curr.*, lo_dzaf_t_prev.*) RETURNING ls_err_msg
            LET lb_result = IIF(ls_err_msg IS NULL,TRUE,FALSE)
          END IF   
          IF NOT lb_result THEN LET lb_commit = FALSE GOTO _check_result END IF
        END IF
        } 
        
        ----------------------------- end After recall -------------------------
        -------------------------------------------------------------------------

        LABEL _check_result:
        
        IF NOT lb_commit THEN
          LET ls_err_code = "adz-00297"
          LET ls_err_msg  = ls_prog_name,"|",ls_err_msg,"|"
          CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          CALL sadzp063_1_del_design_data(lo_dzaf_t_prev.*, ls_action) RETURNING lb_result,ls_err_msg2
          #Begin:2015/12/17 by Hiko
          #IF NOT lb_result THEN 
          #  LET ls_err_code = "adz-00164"
          #  LET ls_err_msg  = "|"
          #  CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          #END IF 
          #End:2015/12/17 by Hiko
        ELSE  
          LET ls_err_code = "adz-00432"
          LET ls_err_msg  = ls_prog_name,"|"
          CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, 1)
        END IF

        LABEL _finished:
        
      END FOR
    END IF
  END FOR

END FUNCTION

#ALM簽入
FUNCTION adzp050_alm_check_in(p_download_type,p_release)
DEFINE
  p_download_type STRING,
  p_release       BOOLEAN #160504-00002
DEFINE 
  ls_download_type STRING, 
  lb_release       BOOLEAN, #160504-00002 
  lo_prog_list     DYNAMIC ARRAY OF T_ALM_LIST,
  li_rec_cnt       INTEGER,
  ls_prog_name     STRING,
  ls_parameter     STRING,
  ls_err_code      STRING,
  ls_err_msg       STRING,
  ls_DGENV         STRING,
  ls_command       STRING, #170411-00044
  ls_prog_path     STRING, #170411-00044
  lb_result        BOOLEAN,
  lb_commit        BOOLEAN,
  lo_USER_INFO     T_USER_INFO,
  lo_DZAF_T        T_DZAF_T,  
  lo_DZLM_T        T_DZLM_T  
DEFINE
  lb_return  BOOLEAN  
  
  LET lo_prog_list.*   = m_demand_list.*
  LET ls_download_type = p_download_type
  LET lb_release       = p_release #160504-00002

  LET lb_return  = TRUE
  LET lb_commit  = TRUE

  LET lo_USER_INFO.ui_NUMBER = ms_user
  LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
  LET lo_USER_INFO.ui_LANG   = ms_lang
  LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ls_download_type)

  LET ls_DGENV = ms_DGENV
  
  FOR li_rec_cnt = 1 TO lo_prog_list.getLength()
    LET lb_result = TRUE
    
    IF lo_prog_list[li_rec_cnt].prog_selected = "Y" AND lo_prog_list[li_rec_cnt].prog_name IS NOT NULL THEN

      #已執行過簽入, 所以將執行過的程式取消打勾    
      LET lo_prog_list[li_rec_cnt].prog_selected = "N"
      LET ls_prog_name = lo_prog_list[li_rec_cnt].prog_name

      #確認是否要簽入
      IF NOT lb_release THEN #160504-00002
        LET ls_parameter = ls_prog_name,"|"
        IF NOT cl_ask_confirm_parm("adz-00359",ls_parameter) THEN
          CONTINUE FOR
        END IF
      END IF #160504-00002

      #161027-00001 begin
      CALL adzp050_check_if_could_check_in(ls_download_type,lo_prog_list[li_rec_cnt].module_name,lo_prog_list[li_rec_cnt].prog_name) RETURNING lb_result
      IF NOT lb_result THEN
        LET ls_err_code = "adz-00923"
        LET ls_err_msg  = "|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
        CONTINUE FOR
      END IF
      #161027-00001 end
        
      #取得實際版次資訊
      CALL sadzp050_zip_get_current_version(lo_prog_list[li_rec_cnt].prog_name,lo_prog_list[li_rec_cnt].spec_type,lo_prog_list[li_rec_cnt].identity) RETURNING lo_DZAF_T.* #180418-00019

      LET lo_prog_list[li_rec_cnt].version = lo_DZAF_T.DZAF002
      LET lo_prog_list[li_rec_cnt].sd_ver  = lo_DZAF_T.DZAF003
      LET lo_prog_list[li_rec_cnt].pg_ver  = lo_DZAF_T.DZAF004

      #確認簽入的程式在dzba_t中是否有存在
      IF lo_USER_INFO.ui_ROLE = cs_ver_type_pr THEN 
        CALL adzp050_check_dzba_if_exist(ls_prog_name,lo_prog_list[li_rec_cnt].pg_ver,lo_prog_list[li_rec_cnt].identity) RETURNING lb_result        
        IF NOT lb_result THEN 
          LET ls_err_code = "adz-00563"
          LET ls_err_msg  = "|"
          CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
          CONTINUE FOR
        END IF 
      END IF 
      
      CALL adzp050_set_dzlm_data_from_screen_array(lo_prog_list[li_rec_cnt].*,lo_USER_INFO.*) RETURNING lo_DZLM_T.* 
      CALL sadzp200_alm_flush_dzlm_array(lo_DZLM_T.*) RETURNING lo_DZLM_T.*

      -------------------------------------------------------------------
      -------------------------- ALM 相關資訊 ----------------------------
      
      BEGIN WORK

      IF lb_release THEN 
        #160504-00002 begin 
        CALL sadzp200_alm_update_check_in_code(lo_DZLM_T.*,cs_user_role_sd) RETURNING lb_result
        IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF
        CALL sadzp200_alm_update_check_in_code(lo_DZLM_T.*,cs_user_role_pr) RETURNING lb_result
        IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF
        #160504-00002 end 
      ELSE
        CALL sadzp200_alm_update_check_in_code(lo_DZLM_T.*,lo_USER_INFO.ui_ROLE) RETURNING lb_result
        IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF
      END IF  

      #檢核DZLM資料是否還有簽出的
      CALL sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_out) RETURNING lb_result
      IF NOT lb_result THEN
        #當DZLM中的SD或PR項均無簽出者,則 DZLM 資訊更新遷入日期結案
        #topstd 的時候刪除 dzlm_t data
        IF ((ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard)) THEN
          CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result
          IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
        ELSE 
          CALL sadzp200_alm_update_check_in_date(lo_DZLM_T.*) RETURNING lb_result
          IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF 
        END IF 
      END IF
      #刪除介面檔資料
      --CALL sadzp200_intf_delete_interface_data(lo_USER_INFO.ui_ROLE,lo_DZLM_T.*) RETURNING lb_result
      --IF NOT lb_result THEN LET lb_commit = FALSE GOTO _CheckWork END IF
      
      -------------------------------------------------------------------
      -------------------------------------------------------------------
      
      LABEL _CheckWork:
      
      IF lb_commit THEN 
        COMMIT WORK
        CALL adzp050_set_download_upload_log(lo_DZAF_T.*,lo_USER_INFO.ui_ROLE,cs_check_in) -- 180327-00002 #180604-00040
      ELSE
        ROLLBACK WORK
      END IF

      LABEL _check_result:
      
      IF NOT lb_commit THEN
        LET ls_err_code = "adz-00326"
        LET ls_err_msg  = ls_prog_name,"|",ls_err_msg,"|"
        CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
      {
      #20170816 mark begin
      #170411-00044 begin
      ELSE
        IF (ls_download_type = cs_download_type_code) AND ((ms_user_name = cs_topstd_user_name) OR (ms_DGENV = cs_dgenv_customize)) THEN 
          LET ls_prog_path = os.Path.join(os.Path.join(FGL_GETENV(lo_DZLM_T.DZLM004),'4gl'),ls_prog_name||'.4gl')
          LET ls_command = "r.r adzp056 '",ls_prog_name,"' '",ls_prog_path,"' '",lo_DZLM_T.DZLM001,"' '",lo_DZLM_T.DZLM004,"'" 
          DISPLAY cs_command_tag,ls_command
          RUN ls_command WITHOUT WAITING
        END IF  
      #170411-00044 end
      #20170816 mark end
      }
      END IF
      
    END IF
  END FOR

  {
  #簽入程序結束
  LET ls_err_code = "adz-00337"
  LET ls_err_msg  = "|"
  CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
  }
END FUNCTION

#161027-00001 begin
FUNCTION adzp050_merge_sync_check_in(p_demand_list)
DEFINE
  p_demand_list T_ALM_LIST
DEFINE 
  lo_demand_list   T_ALM_LIST,
  ls_download_type STRING,
  li_rec_cnt       INTEGER,
  ls_prog_name     STRING,
  ls_parameter     STRING,
  ls_err_code      STRING,
  ls_err_msg       STRING,
  lb_result        BOOLEAN,
  lb_commit        BOOLEAN,
  lo_USER_INFO     T_USER_INFO,
  lo_DZAF_T        T_DZAF_T,  
  lo_DZLM_T        T_DZLM_T  
DEFINE
  lb_return  BOOLEAN  
  
  LET lo_demand_list.* = p_demand_list.*

  LET lb_return  = TRUE
  LET lb_commit  = TRUE

  LET lo_USER_INFO.ui_NUMBER = ms_user
  LET lo_USER_INFO.ui_NAME   = cl_get_accountname(ms_user)
  LET lo_USER_INFO.ui_LANG   = ms_lang
  LET lo_USER_INFO.ui_ROLE   = sadzp50_get_download_match_type(ls_download_type)

  #取得實際版次資訊
  CALL sadzp050_zip_get_current_version(lo_demand_list.prog_name,lo_demand_list.spec_type,lo_demand_list.identity) RETURNING lo_DZAF_T.* #180418-00019
  LET lo_demand_list.version = lo_DZAF_T.DZAF002
  LET lo_demand_list.sd_ver  = lo_DZAF_T.DZAF003
  LET lo_demand_list.pg_ver  = lo_DZAF_T.DZAF004

  CALL adzp050_set_dzlm_data_from_screen_array(lo_demand_list.*,lo_USER_INFO.*) RETURNING lo_DZLM_T.* 
  CALL sadzp200_alm_flush_dzlm_array(lo_DZLM_T.*) RETURNING lo_DZLM_T.*

  -------------------------------------------------------------------
  -------------------------- ALM 相關資訊 ----------------------------
  
  BEGIN WORK

  #160504-00002 begin 
  CALL sadzp200_alm_update_check_in_code(lo_DZLM_T.*,cs_user_role_sd) RETURNING lb_result
  IF NOT lb_result THEN LET lb_commit = FALSE GOTO _check_result END IF
  CALL sadzp200_alm_update_check_in_code(lo_DZLM_T.*,cs_user_role_pr) RETURNING lb_result
  IF NOT lb_result THEN LET lb_commit = FALSE GOTO _check_result END IF
  #160504-00002 end 

  #檢核DZLM資料是否還有簽出的
  CALL sadzp200_alm_check_data_valid(lo_DZLM_T.*,cs_check_out) RETURNING lb_result
  IF NOT lb_result THEN
    #當DZLM中的SD或PR項均無簽出者,則 DZLM 資訊更新遷入日期結案
    #topstd 的時候刪除 dzlm_t data
    IF ((ms_user_name = cs_topstd_user_name) AND (ms_DGENV = cs_dgenv_standard)) THEN
      CALL sadzp200_alm_delete_dzlm_data(lo_DZLM_T.*) RETURNING lb_result
      IF NOT lb_result THEN LET lb_commit = FALSE GOTO _check_result END IF 
    ELSE 
      CALL sadzp200_alm_update_check_in_date(lo_DZLM_T.*) RETURNING lb_result
      IF NOT lb_result THEN LET lb_commit = FALSE GOTO _check_result END IF 
    END IF 
  END IF
  
  -------------------------------------------------------------------
  -------------------------------------------------------------------
  
  LABEL _check_result:
  
  IF lb_commit THEN 
    COMMIT WORK
  ELSE
    ROLLBACK WORK
  END IF

  IF NOT lb_commit THEN
    LET ls_err_code = "adz-00326"
    LET ls_err_msg  = ls_prog_name,"|",ls_err_msg,"|"
    CALL sadzp000_msg_show_error(ls_err_code, ls_err_code, ls_err_msg, 1)
  END IF

  LET lb_return = lb_commit

  RETURN lb_return

END FUNCTION
#161027-00001 end

FUNCTION adzp050_get_alm_role_list(p_role,p_prog_list)
DEFINE
  p_role      STRING,
  p_prog_list T_ALM_LIST
DEFINE
  ls_role        STRING,
  lo_prog_list   T_ALM_LIST,
  lo_role_arr    T_STATIC_ROLE_LIST,
  li_role_count  INTEGER
DEFINE
  lo_return T_STATIC_ROLE_LIST

  LET ls_role = p_role
  LET lo_prog_list.* = p_prog_list.*

  LET li_role_count = 1

  IF ((lo_prog_list.sd_ver IS NOT NULL) OR (ls_role = cs_user_role_sd))  THEN
    LET lo_role_arr[li_role_count] = cs_user_role_sd
    LET li_role_count = li_role_count + 1 
  END IF 
  
  IF ((lo_prog_list.pg_ver IS NOT NULL) OR (ls_role = cs_user_role_pr)) THEN 
    LET lo_role_arr[li_role_count] = cs_user_role_pr 
    LET li_role_count = li_role_count + 1 
  END IF 

  LET lo_return = lo_role_arr

  RETURN lo_return
  
END FUNCTION 

FUNCTION adzp050_set_dzlm_data_from_screen_array(p_alm_list,p_USER_INFO)
DEFINE 
  p_alm_list  T_ALM_LIST,
  p_USER_INFO T_USER_INFO
DEFINE 
  lo_alm_list   T_ALM_LIST,
  lo_USER_INFO  T_USER_INFO,
  lo_DZLM_T     T_DZLM_T  
DEFINE 
  lo_return T_DZLM_T  

  LET lo_alm_list.*  = p_alm_list.*
  LET lo_USER_INFO.* = p_USER_INFO.*

  LET lo_DZLM_T.DZLM001 = lo_alm_list.spec_type
  LET lo_DZLM_T.DZLM002 = lo_alm_list.prog_name
  LET lo_DZLM_T.DZLM003 = lo_alm_list.prog_desc
  LET lo_DZLM_T.DZLM004 = lo_alm_list.module_name
  LET lo_DZLM_T.DZLM005 = lo_alm_list.version
  LET lo_DZLM_T.DZLM006 = lo_alm_list.sd_ver
  LET lo_DZLM_T.DZLM007 = lo_USER_INFO.ui_NUMBER
  LET lo_DZLM_T.DZLM008 = cs_check_out
  LET lo_DZLM_T.DZLM009 = lo_alm_list.pg_ver
  LET lo_DZLM_T.DZLM010 = lo_USER_INFO.ui_NUMBER
  LET lo_DZLM_T.DZLM011 = cs_check_out
  LET lo_DZLM_T.DZLM012 = lo_alm_list.DZLM012
  LET lo_DZLM_T.DZLM013 = lo_alm_list.DZLM013
  LET lo_DZLM_T.DZLM014 = lo_alm_list.DZLM014
  LET lo_DZLM_T.DZLM015 = lo_alm_list.DZLM015
  LET lo_DZLM_T.DZLM018 = lo_alm_list.DZLM018
  LET lo_DZLM_T.DZLM019 = lo_alm_list.DZLM019
  LET lo_DZLM_T.DZLM020 = lo_alm_list.DZLM020
  LET lo_DZLM_T.DZLM021 = lo_alm_list.DZLM021

  LET lo_return.* = lo_DZLM_T.*

  RETURN lo_return.*  
  
END FUNCTION 

FUNCTION adzp050_find_and_fill_combobox(p_component_name,p_sql)
DEFINE
  p_component_name STRING,
  p_sql           STRING
DEFINE 
  lo_combobox ui.ComboBox
  
  LET lo_combobox = ui.ComboBox.forName(p_component_name)
  CALL adzp050_fill_combobox(lo_combobox,p_sql)
  
END FUNCTION

FUNCTION adzp050_fill_combobox(p_combobox,p_sql)
DEFINE 
  p_combobox ui.ComboBox,
  p_sql      STRING
DEFINE
  ls_sql    STRING,
  li_count  INTEGER, 
  lo_module RECORD 
              combobox_name VARCHAR(50),
              combobox_desc VARCHAR(255)
            END RECORD  

  LET ls_sql = p_sql
 
  PREPARE lpre_combobox FROM ls_sql
  DECLARE lcur_combobox SCROLL CURSOR FOR lpre_combobox

  CALL p_combobox.clear()
  
  LET li_count = 0

  OPEN lcur_combobox
  FOREACH lcur_combobox INTO lo_module.*  
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF
    CALL p_combobox.addItem(lo_module.combobox_name,lo_module.combobox_desc)
    LET li_count = li_count + 1
  END FOREACH
  CLOSE lcur_combobox

  FREE lcur_combobox
  FREE lpre_combobox

END FUNCTION

FUNCTION adzp050_download_program_pack(p_file_name,p_module_name,p_identity,p_module_path,p_source_path,p_destination_path,p_download_type,p_erpalm,p_readonly)
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_identity         STRING, 
  p_module_path      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_download_type    STRING,
  p_erpalm            STRING,
  p_readonly          BOOLEAN   
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_identity         STRING, 
  ls_module_path      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_source_file      STRING,
  ls_destination_file STRING,
  ls_download_type    STRING,
  ls_erpalm           STRING,
  lb_readonly         BOOLEAN,  
  lb_result           BOOLEAN 
DEFINE
  lb_return BOOLEAN 

  LET ls_file_name        = p_file_name        
  LET ls_module_name      = p_module_name        
  LET ls_identity         = p_identity
  LET ls_module_path      = p_module_path        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        
  LET ls_download_type    = p_download_type
  LET ls_erpalm           = p_erpalm
  LET lb_readonly         = p_readonly
  
  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_program_pack"
  
  #DISPLAY "Compressing files to TZP ..."
  CALL sadzp050_zip_compress_to_program_zip(ls_file_name,ls_module_name,ls_identity,ls_module_path,ms_lang,ls_download_type,ls_erpalm,lb_readonly,TRUE) RETURNING lb_result,ls_source_path,ls_file_name
  IF NOT lb_result THEN GOTO _return END IF 

  #DISPLAY "Downloading TZP file ..."
  CALL sadzp050_zip_download_program_zip(ls_file_name,ls_module_name,ls_source_path,ls_destination_path,ls_download_type,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF 

  LABEL _return:

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_download_code_pack(p_file_name,p_module_name,p_identity,p_module_path,p_source_path,p_destination_path,p_download_type,p_erpalm,p_readonly)
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_identity         STRING,
  p_module_path      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_download_type    STRING,
  p_erpalm            STRING,
  p_readonly          BOOLEAN    
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_identity         STRING,
  ls_module_path      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_download_type    STRING,  
  ls_erpalm           STRING,
  lb_readonly         BOOLEAN,  
  ls_source_file      STRING,
  ls_destination_file STRING,
  lb_result           BOOLEAN,
  ls_message          STRING
DEFINE
  lb_return BOOLEAN 

  LET ls_file_name        = p_file_name        
  LET ls_module_name      = p_module_name        
  LET ls_identity         = p_identity
  LET ls_module_path      = p_module_path        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        
  LET ls_download_type    = p_download_type
  LET ls_erpalm           = p_erpalm
  LET lb_readonly         = p_readonly

  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_code_pack"
  
  CALL adzp050_show_message_designer()

  #DISPLAY "Compressing files to TZP ..."
  LET ls_message = "Compressing files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_compress_to_code_zip(ls_file_name,ls_module_name,ls_identity,ls_module_path,ms_lang,ls_download_type,ls_erpalm,lb_readonly,TRUE) RETURNING lb_result,ls_source_path,ls_file_name
  IF NOT lb_result THEN GOTO _return END IF

  #DISPLAY "Downloading TZP file ..."
  LET ls_message = "Downloading compressed file."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_download_code_zip(ls_file_name,ls_module_name,ls_source_path,ls_destination_path,ls_download_type,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF 

  LABEL _return:

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_download_4rp_xrp_pack(p_DIALOG,p_run_type,p_arr_curr,p_file_name,p_module_name,p_type,p_version,p_identity,p_module_path,p_source_path,p_destination_path,p_download_type,p_template_list)
DEFINE
  p_DIALOG           ui.DIALOG,
  p_run_type         STRING,
  p_arr_curr         INTEGER,
  p_file_name        STRING,
  p_module_name      STRING,
  p_type             STRING,
  p_version          STRING, 
  p_identity         STRING,
  p_module_path      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_download_type    STRING,  
  p_template_list    DYNAMIC ARRAY OF T_TEMPLATE_LIST_R
DEFINE
  ls_run_type         STRING,
  li_arr_curr         INTEGER,
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_type             STRING,
  ls_version          STRING, 
  ls_identity         STRING,
  ls_module_path      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_download_type    STRING,  
  ls_source_file      STRING,
  ls_destination_file STRING,
  ls_client_temp_path STRING,
  ls_message          STRING,
  lb_result           BOOLEAN,
  lb_run_alm          BOOLEAN  
DEFINE
  lb_return BOOLEAN 

  LET ls_run_type         = p_run_type
  LET li_arr_curr         = p_arr_curr
  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name    
  LET ls_type             = p_type
  LET ls_version          = p_version
  LET ls_identity         = p_identity  
  LET ls_module_path      = p_module_path        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        
  LET ls_download_type    = p_download_type

  LET lb_run_alm = IIF(ls_run_type == cs_run_type_alm,TRUE,FALSE)
  
  LET ls_client_temp_path = cs_client_temp_dir,cs_dos_separator

  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_4rp_xrp_pack"
  
  CALL adzp050_show_message_designer()

  IF lb_run_alm THEN CALL adzp050_set_alm_progress(25,li_arr_curr,p_DIALOG) ELSE CALL adzp050_set_progress(25,li_arr_curr,p_DIALOG) END IF 
  LET ls_message = "Compress 4rp/xrp files to tzt."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_compress_to_4rp_xrp_zip(ls_file_name,ls_module_name,ls_type,ls_version,ls_identity,ls_module_path,ms_lang,ms_dgenv,ls_download_type,p_template_list,lb_run_alm) RETURNING lb_result,ls_source_path,ls_file_name
  IF NOT lb_result THEN GOTO _return END IF

  IF lb_run_alm THEN CALL adzp050_set_alm_progress(50,li_arr_curr,p_DIALOG) ELSE CALL adzp050_set_progress(50,li_arr_curr,p_DIALOG) END IF 
  LET ls_message = "Create/Backup client directory."
  CALL adzp050_show_process_message(ls_message)
  CALL adzp050_create_client_directory(ls_file_name,ls_destination_path,ls_module_name) RETURNING lb_result #20160111 by elena 增加 ls_module_name參數
  IF NOT lb_result THEN GOTO _return END IF

  IF lb_run_alm THEN CALL adzp050_set_alm_progress(75,li_arr_curr,p_DIALOG) ELSE CALL adzp050_set_progress(75,li_arr_curr,p_DIALOG) END IF 
  LET ls_message = "Download tzt file."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_download_4rp_zip(ls_file_name,ls_module_name,ls_source_path,ls_client_temp_path,ls_download_type,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF

  IF lb_run_alm THEN CALL adzp050_set_alm_progress(100,li_arr_curr,p_DIALOG) ELSE CALL adzp050_set_progress(100,li_arr_curr,p_DIALOG) END IF 
  LET ls_message = "Extract tzt file to destination."
  CALL adzp050_show_process_message(ls_message)
  CALL adzp050_extract_zip_to_program_directory(ls_file_name,ls_destination_path,ls_module_name) RETURNING lb_result  #20160111 by elena 增加 ls_module_name參數
  IF NOT lb_result THEN GOTO _return END IF
  
  LABEL _return:

  IF NOT lb_result THEN
    #CALL sadzp000_msg_show_error(ls_message, "adz-00275", ls_type, 1)
    CALL sadzp000_msg_show_error(ls_message, "adz-01767", ms_download_type||cs_divide||ls_file_name||cs_divide, 1)
  END IF 

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_create_client_directory(p_file_name,p_work_path,p_module_name) #20160111 by elena 增加 p_module_name參數
DEFINE
  p_file_name   STRING, 
  p_work_path   STRING,
  p_module_name STRING   #20160111 by elena
DEFINE
  ls_file_name STRING, 
  ls_work_path STRING,
  ls_command   STRING,
  ls_separator STRING,
  ls_7zip_path  STRING,
  ls_source    STRING,
  ls_destination STRING,
  lb_result    BOOLEAN 

  LET ls_file_name = p_file_name

  #BEGIN:20160111 by elena 是否下載至各模組資料夾
  IF ms_modulefolder = "Y" THEN
    LET ls_work_path = p_work_path,p_module_name.ToLowerCase(),"\\"
  ELSE
    LET ls_work_path = p_work_path
  END IF
  #END:20160111 by elena

  LET ls_separator = os.Path.separator()
  LET ls_7zip_path = FGL_GETENV("UTL"),ls_separator,"3rd",ls_separator,"7zip",ls_separator

  ------------------------------------------------------------------------------
  #測試是否有解壓程式
  LET ls_command = cs_client_temp_dir,cs_dos_separator,"7za.exe"
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN 
    DISPLAY cs_message_tag,"Check compress/uncompress program OK !!" 
  ELSE 
    DISPLAY cs_warning_tag,"Check compress/uncompress program unsuccess !!" 
  
    #建立 Client 暫存目錄
    LET ls_command = "cmd.exe /C \"mkdir ",cs_client_temp_dir,""
    CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
    IF lb_result THEN DISPLAY cs_message_tag,"Create client temp directory OK !" ELSE DISPLAY cs_warning_tag,"Create client temp directory unsuccess : ",ls_command END IF
    IF lb_result THEN CALL sadzp050_zip_grant_clinet_permission(cs_client_temp_dir,TRUE) RETURNING lb_result END IF #170111-00006

    #將暫存目錄設為隱藏
    {
    LET ls_command = "cmd.exe /C \"attrib +h ",cs_client_temp_dir,""
    CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
    IF lb_result THEN DISPLAY cs_message_tag,"Set client temp directory hidden OK !" ELSE DISPLAY cs_warning_tag,"Set client temp directory hidden unsuccess : ",ls_command END IF
    }
    
    DISPLAY cs_message_tag,"Downloading compress/uncompress program ....." 
    #下載7za.exe到 c:\t100temp
    LET ls_source      = ls_7zip_path,"7za.exe"
    LET ls_destination = cs_client_temp_dir,cs_dos_separator,"7za.exe"
    TRY
      LET lb_result = TRUE
      CALL FGL_PUTFILE(ls_source,ls_destination)
      CALL sadzp050_zip_grant_clinet_permission(ls_destination,FALSE) RETURNING lb_result #170111-00006
    CATCH
      LET lb_result = FALSE
    END TRY   
    IF lb_result THEN DISPLAY cs_message_tag,"Download compress/uncompress program OK !" ELSE DISPLAY cs_error_tag,"Download compress/uncompress program unsuccess : ",ls_command GOTO _return END IF
    
  END IF 
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  
  #移除前一次備份目錄
  LET ls_command = "cmd.exe /C \"rmdir /Q /S ",ls_work_path,ls_file_name,".bak","" 
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Remove backup report directory ",ls_file_name,".bak"," OK !" ELSE DISPLAY cs_warning_tag,"Remove backup report directory ",ls_file_name,".bak"," unsuccess : ",ls_command END IF

  #將原目錄更名為備份目錄
  LET ls_command = "cmd.exe /C \"rename ",ls_work_path,ls_file_name," ",ls_file_name,".bak","" 
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Rename report directory ",ls_file_name," to ",ls_file_name,".bak"," OK !" ELSE DISPLAY cs_warning_tag,"Rename report directory ",ls_file_name," to ",ls_file_name,".bak"," unsuccess : ",ls_command END IF

  {  
  #建立備份目錄
  LET ls_command = "cmd.exe /C \"mkdir ",ls_work_path,ls_file_name,".bak","" 
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Create backup report directory OK !" ELSE DISPLAY cs_warning_tag,"Create backup report directory unsuccess : ",ls_command END IF
  
  #將原目錄內容複製到備份目錄
  LET ls_command = "cmd.exe /C \"copy ",ls_work_path,ls_file_name,cs_dos_separator,cs_dos_separator,"*.* ",ls_work_path,ls_file_name,".bak","" 
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Copy original files to backup directory OK !" ELSE DISPLAY cs_warning_tag,"Copy original files to backup directory unsuccess : ",ls_command END IF
  
  #移除原目錄
  LET ls_command = "cmd.exe /C \"rmdir /Q /S ",ls_work_path,ls_file_name,""
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Remove original report directory OK !" ELSE DISPLAY cs_warning_tag,"Remove original report directory unsuccess : ",ls_command END IF
  }

  #建立程式目錄
  LET ls_command = "cmd.exe /C \"mkdir ",ls_work_path,ls_file_name,"" 
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Create report directory ",ls_file_name," OK !" ELSE DISPLAY cs_error_tag,"Create report directory ",ls_file_name," unsuccess : ",ls_command GOTO _return END IF

  ------------------------------------------------------------------------------

  LABEL _return:

  RETURN lb_result
  
END FUNCTION 

FUNCTION adzp050_extract_zip_to_program_directory(p_file_name,p_work_path,p_module_name) #20160111 by elena 增加 p_module_name參數
DEFINE
  p_file_name     STRING, 
  p_work_path     STRING,
  p_module_name   STRING   #20160111 by elena
DEFINE
  ls_file_name   STRING, 
  ls_work_path   STRING,
  ls_command     STRING,
  lb_result      BOOLEAN,
  ls_full_path   STRING #170111-00006

  LET ls_file_name = p_file_name
   
  #BEGIN:20160111 by elena 是否下載至指定模組
  IF ms_modulefolder="Y" THEN
    LET ls_work_path = p_work_path,p_module_name.ToLowerCase(),"\\"
  ELSE
    LET ls_work_path = p_work_path
  END IF
  #END:20160111 by elena

  #將壓縮檔內容解縮到程式目錄中
  LET ls_full_path = ls_work_path,cs_dos_separator,ls_file_name
  LET ls_command = cs_client_temp_dir,cs_dos_separator,"7za.exe x -aoa ",cs_client_temp_dir,cs_dos_separator,ls_file_name,cs_download_string,".tzt -o",ls_full_path
  DISPLAY cs_command_tag,ls_command
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Extract files OK !!" ELSE DISPLAY cs_error_tag,"Extract files unsuccess !!" GOTO _return END IF
  IF lb_result THEN CALL sadzp050_zip_grant_clinet_permission(ls_full_path,TRUE) RETURNING lb_result END IF #170111-00006
  
  #將.vfy檔設為隱藏
  {
  LET ls_command = "cmd.exe /C \"attrib +h ",ls_work_path,cs_dos_separator,ls_file_name,cs_dos_separator,ls_file_name,".vfy",""
  DISPLAY cs_command_tag,ls_command
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Set verify file hidden OK !" ELSE DISPLAY cs_warning_tag,"Set verify file hidden unsuccess : ",ls_command END IF
  }
  
  {
  LET ls_command = cs_client_temp_dir,cs_dos_separator,"7za.exe x -aoa ",cs_client_temp_dir,cs_dos_separator,ls_file_name,".tzt -o",ls_work_path,cs_dos_separator,ls_file_name,".bak"
  DISPLAY cs_command_tag,ls_command
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_result])
  IF lb_result THEN DISPLAY cs_message_tag,"Extract files OK !!" ELSE DISPLAY cs_error_tag,"Extract files unsuccess !!" END IF

  LET ls_command = "cmd.exe /C \"attrib +h ",ls_work_path,cs_dos_separator,ls_file_name,".bak",cs_dos_separator,ls_file_name,".vfy",""
  DISPLAY cs_command_tag,ls_command
  CALL ui.Interface.frontCall("standard", "execute", [ls_command,1], [lb_reisult])
  IF lb_result THEN DISPLAY cs_message_tag,"Set backup verify file hidden OK !" ELSE DISPLAY cs_warning_tag,"Set backup verify file hidden unsuccess : ",ls_command END IF

  }

  LABEL _return:

  RETURN lb_result
  
END FUNCTION 

FUNCTION adzp050_download_form_pack(p_file_name,p_module_name,p_identity,p_module_path,p_source_path,p_destination_path,p_download_type,p_erpalm,p_readonly)
DEFINE
  p_file_name         STRING,
  p_module_name       STRING,
  p_identity          STRING,
  p_module_path       STRING,
  p_source_path       STRING,
  p_destination_path  STRING,
  p_download_type     STRING,
  p_erpalm            STRING,
  p_readonly          BOOLEAN  
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_identity         STRING,
  ls_module_path      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_source_file      STRING,
  ls_destination_file STRING,
  ls_download_type    STRING,
  ls_erpalm           STRING,
  lb_readonly         BOOLEAN,  
  lb_result           BOOLEAN,
  ls_message          STRING
DEFINE
  lb_return BOOLEAN 

  LET ls_file_name        = p_file_name        
  LET ls_module_name      = p_module_name       
  LET ls_identity         = p_identity   
  LET ls_module_path      = p_module_path        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        
  LET ls_download_type    = p_download_type
  LET ls_erpalm           = p_erpalm
  LET lb_readonly         = p_readonly

  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_form_pack"
  
  CALL adzp050_show_message_designer()
  
  #DISPLAY "Compressing files to TZP ..."
  LET ls_message = "Compressing files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_compress_to_form_zip(ls_file_name,ls_module_name,ls_identity,ls_module_path,ms_lang,ls_download_type,ls_erpalm,lb_readonly,TRUE) RETURNING lb_result,ls_source_path,ls_file_name
  IF NOT lb_result THEN GOTO _return END IF

  #DISPLAY "Downloading TZP file ..."
  LET ls_message = "Downloading Compressed files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_download_form_zip(ls_file_name,ls_module_name,ls_source_path,ls_destination_path,ls_download_type,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF 

  LABEL _return:

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_download_csd_pack(p_file_name,p_module_name,p_identity,p_module_path,p_source_path,p_destination_path,p_download_type,p_erpalm,p_readonly)
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_identity         STRING, 
  p_module_path      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_download_type     STRING,
  p_erpalm            STRING,
  p_readonly          BOOLEAN   
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_identity         STRING, 
  ls_module_path      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_source_file      STRING,
  ls_destination_file STRING,
  ls_download_type    STRING,
  ls_erpalm           STRING,
  lb_readonly         BOOLEAN,  
  lb_result           BOOLEAN,
  ls_message          STRING
DEFINE
  lb_return BOOLEAN 

  LET ls_file_name        = p_file_name        
  LET ls_module_name      = p_module_name        
  LET ls_identity         = p_identity
  LET ls_module_path      = p_module_path        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        
  LET ls_download_type    = p_download_type
  LET ls_erpalm           = p_erpalm
  LET lb_readonly         = p_readonly

  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_csd_pack"
  
  CALL adzp050_show_message_designer()
  
  LET ls_message = "Compressing files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_compress_to_csd_zip(ls_file_name,ls_module_name,ls_identity,ls_module_path,ms_lang,ls_download_type,ls_erpalm,lb_readonly,TRUE) RETURNING lb_result,ls_source_path,ls_file_name
  IF NOT lb_result THEN GOTO _return END IF
  
  LET ls_message = "Downloading compressed files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_download_csd_zip(ls_file_name,ls_module_name,ls_source_path,ls_destination_path,ls_download_type,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF 

  LABEL _return:

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_download_rsd_pack(p_file_name,p_module_name,p_identity,p_module_path,p_source_path,p_destination_path,p_download_type,p_erpalm,p_readonly)
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_identity         STRING,
  p_module_path      STRING,
  p_source_path      STRING,
  p_destination_path STRING,
  p_download_type     STRING,
  p_erpalm            STRING,
  p_readonly          BOOLEAN   
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_identity         STRING,
  ls_module_path      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_source_file      STRING,
  ls_destination_file STRING,
  ls_download_type    STRING,
  ls_erpalm           STRING,
  lb_readonly         BOOLEAN,  
  lb_result           BOOLEAN,
  ls_message          STRING
DEFINE
  lb_return BOOLEAN 

  LET ls_file_name        = p_file_name        
  LET ls_module_name      = p_module_name    
  LET ls_identity         = p_identity
  LET ls_module_path      = p_module_path        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        
  LET ls_download_type    = p_download_type
  LET ls_erpalm           = p_erpalm
  LET lb_readonly         = p_readonly

  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_rsd_pack"
  
  CALL adzp050_show_message_designer()
  
  LET ls_message = "Compressing files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_compress_to_rsd_zip(ls_file_name,ls_module_name,ls_identity,ls_module_path,ms_lang,ls_download_type,ls_erpalm,lb_readonly,TRUE) RETURNING lb_result,ls_source_path,ls_file_name
  IF NOT lb_result THEN GOTO _return END IF
  
  LET ls_message = "Downloading compressed file ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_download_rsd_zip(ls_file_name,ls_module_name,ls_source_path,ls_destination_path,ls_download_type,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF 

  LABEL _return:
  
  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_download_designer_pack(p_file_name,p_module_name,p_source_path,p_destination_path)
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_source_file      STRING,
  ls_destination_file STRING,
  lb_result           BOOLEAN,
  ls_message          STRING
DEFINE
  lb_return BOOLEAN 
  
  LET ls_file_name        = p_file_name        
  LET ls_module_name      = p_module_name        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        

  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_designer_pack"
  
  CALL adzp050_show_message_designer()
  
  #DISPLAY "Compressing files to Designer ZIP ..."
  LET ls_message = "Compressing BASE files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_compress_to_designer_zip(ls_file_name,ls_module_name,ms_lang) RETURNING ls_source_path

  #DISPLAY "Downloading Designer ZIP file ..."
  LET ls_message = "Downloading BASE compressed file ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_download_designer_zip(ls_file_name,ls_module_name,ls_source_path,ls_destination_path,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF 

  LABEL _return:

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

##230109-00005#1 begin
FUNCTION adzp050_download_xr_pack(p_file_name,p_module_name,p_source_path,p_destination_path)
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_source_path      STRING,
  p_destination_path STRING
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_source_path      STRING,
  ls_destination_path STRING,
  ls_source_file      STRING,
  ls_destination_file STRING,
  lb_result           BOOLEAN,
  ls_message          STRING
DEFINE
  lb_return BOOLEAN 
  
  LET ls_file_name        = p_file_name        
  LET ls_module_name      = p_module_name        
  LET ls_source_path      = p_source_path        
  LET ls_destination_path = p_destination_path        

  LET ls_source_file      = ls_source_path,ls_file_name
  LET ls_destination_file = ls_destination_path,ls_file_name

  LET ms_running_process = "adzp050_download_xr_pack"
  
  CALL adzp050_show_message_designer()
  
  #DISPLAY "Compressing files to Designer ZIP ..."
  LET ls_message = "Compressing XR files ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_compress_to_xr_zip(ls_file_name,ls_module_name,ms_lang) RETURNING ls_source_path

  #DISPLAY "Downloading Designer ZIP file ..."
  LET ls_message = "Downloading XR compressed file ..."
  CALL adzp050_show_process_message(ls_message)
  CALL sadzp050_zip_download_designer_zip(ls_file_name,ls_module_name,ls_source_path,ls_destination_path,ms_modulefolder) RETURNING lb_result #20151231 by elena 增加ms_modulefolder參數
  IF NOT lb_result THEN GOTO _return END IF 

  LABEL _return:

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION
##230109-00005#1 end

FUNCTION adzp050_fill_all_list(p_sql)
DEFINE
  p_sql STRING
DEFINE
  li_count INTEGER,
  ls_sql   STRING

  LET ls_sql = p_sql
  #DISPLAY cs_message_tag,ls_sql

  PREPARE lpre_all_list FROM ls_sql
  DECLARE lcur_all_list CURSOR FOR lpre_all_list

  CALL m_prog_list.clear()
  
  LET li_count = 1
  
  FOREACH lcur_all_list INTO m_prog_list[li_count].*    
    #Begin:2014/08/25 by Hiko:客戶沒有行業別的開發需求,所以要將原本行業別對應的標準程式相關都改成和行業別代號相同.
    IF mb_customize THEN
       LET m_prog_list[li_count].origin_prog = m_prog_list[li_count].prog_name
       LET m_prog_list[li_count].origin_module = m_prog_list[li_count].module_name
       LET m_prog_list[li_count].origin_spec_type = m_prog_list[li_count].spec_type
       LET m_prog_list[li_count].origin_sd_ver = m_prog_list[li_count].sd_ver
       LET m_prog_list[li_count].origin_pg_ver = m_prog_list[li_count].pg_ver
       LET m_prog_list[li_count].origin_identity = m_prog_list[li_count].identity
    END IF
    #Begin:2014/08/25 by Hiko
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF
    LET li_count = li_count + 1
  END FOREACH
  CALL m_prog_list.deleteElement(li_count)
  
END FUNCTION 

FUNCTION adzp050_get_all_list_sql(p_erpalm,p_module_name,p_spec_type,p_max_ver,p_download_type,p_search)
DEFINE
  p_erpalm        STRING,
  p_module_name   STRING,
  p_spec_type     STRING,
  p_max_ver       BOOLEAN,
  p_download_type STRING,
  p_search        STRING  #20151130 by elena   
DEFINE 
  ls_erpalm           STRING,
  ls_module_name      STRING,
  ls_spec_type        STRING,  
  lb_max_ver          BOOLEAN,  
  ls_download_type    STRING,
  ls_search           STRING,  #20151130 by elena   
  ls_sql              STRING,
  ls_gzza_sql         STRING,
  ls_gzza_sql_cond    STRING,
  ls_gzde_sql         STRING,
  ls_gzde_sql_cond    STRING,
  ls_gzdf_de_sql      STRING,
  ls_gzdf_de_sql_cond STRING,
  ls_gzdf_za_sql      STRING,
  ls_gzdf_za_sql_cond STRING,
  ls_dzlm_sql         STRING,
  ls_exclude_sql      STRING,
  ls_gzja_sql         STRING,
  ls_gzja_sql_cond    STRING,
  ls_dzca_sql         STRING,
  ls_dzca_sql_cond    STRING,
  ls_cols_sql         STRING,
  ls_cols_sql_cond    STRING,
  ls_cols_sql_download_cond STRING,
  ls_sql_view_mergeable STRING,
  ls_module_sql_cond  STRING,
  ls_DGENV            STRING,
  ls_rtn_like         STRING,
  ls_rtn_escape       STRING, 
  ls_full_sql         STRING, #170504-00039
  ls_anti_aws_sql     STRING, #170802-00027
  ls_exclude_aws_sql  STRING, #190115-00047
  ls_exclude_azz_sql  STRING, #190613-00006
  ls_exclude_adz_sql  STRING, #230109-00005#1
  ls_exclude_uls_sql  STRING, #20240627:NORMAL  
  ls_sql_alm          STRING, #20160330 by ernest
  ls_sql_view_std_to_cust STRING, #161028-00001
  ls_sql_turn_freestyle   STRING, #180424-00038
  ls_sql_unlock_session   STRING #180424-00038

  LET ls_erpalm        = p_erpalm
  LET ls_module_name   = p_module_name 
  LET ls_spec_type     = p_spec_type
  LET lb_max_ver       = p_max_ver
  LET ls_download_type = p_download_type
  LET ls_search        = p_search  #20151130 by elena

  LET ls_DGENV = ms_DGENV
  
  #先排除條件中有跳脫碼的資料
  #CALL adzp050_get_cond_with_escape(ls_module_name) RETURNING ls_rtn_like,ls_rtn_escape  #20151130 by elena
  CALL adzp050_get_cond_with_escape(ls_search) RETURNING ls_rtn_like,ls_rtn_escape  

  IF NVL(ls_spec_type,"!@#") <> "!@#" THEN
    #Begin:200215-00009
    &ifdef is_pgs
    LET ls_cols_sql = "SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) row_num, cols.* FROM ("
    &endif
    &ifdef is_ora
    LET ls_cols_sql = "select rownum row_num, cols.* from ( "
    &endif
    LET ls_cols_sql_cond = " ) cols where 1=1 and cols.col07 = '",ls_spec_type,"'"
    #End:200215-00009
  ELSE
    #Begin:200215-00009
    &ifdef is_pgs
    LET ls_cols_sql = "SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) row_num, cols.* FROM ("
    &endif
    &ifdef is_ora
    LET ls_cols_sql = "select rownum row_num, cols.* from ( "
    &endif
    LET ls_cols_sql_cond = " ) cols where 1=1 "
    #End:200215-00009
  END IF

  #過濾下載清單為 SPEC 或是 CODE
  #非同時下載SPEC或CODE時使用
  IF NOT mb_download_all THEN
    IF ls_download_type.toUpperCase() = cs_download_type_spec THEN
      IF ls_spec_type IS NOT NULL THEN
        LET ls_cols_sql_download_cond = " and cols.col07 in ('", ls_spec_type ,"')"    #200215-00009
      ELSE
        #SPEC_MSFQ -s #規格才有精簡效果.
        #LET ls_cols_sql_download_cond = " and cols.col07 in ('B','M','S','G','X','Q','F','W','Z')"    #200215-00009
        IF mb_show_simple_chk THEN
           LET ls_cols_sql_download_cond = " and cols.col07 in ('M','S')",
                                           " and SUBSTR(cols.col08,4,1) IN ('i','m','t')" #ITM
        ELSE
          LET ls_cols_sql_download_cond = " and cols.col07 in ('B','M','S','G','X','Q','F','W','Z')"    #200215-00009
        END IF
        #SPEC_MSFQ -e
      END IF
    END IF 
    IF ls_download_type.toUpperCase() = cs_download_type_code THEN
      IF ls_spec_type IS NOT NULL THEN
        LET ls_cols_sql_download_cond = " and cols.col07 in ('", ls_spec_type ,"')"    #200215-00009
      ELSE
        LET ls_cols_sql_download_cond = " and cols.col07 in ('B','M','S','G','X','Q','W','Z','K')"    #200215-00009 #230109-00005#1
      END IF
    END IF 
    IF (ls_download_type.toUpperCase() = cs_download_type_4rp) THEN
      IF ls_spec_type IS NOT NULL THEN
        LET ls_cols_sql_download_cond = " and cols.col07 in ('", ls_spec_type ,"')"    #200215-00009
      ELSE
        LET ls_cols_sql_download_cond = " and cols.col07 in ('R','G')"    #200215-00009
      END IF
    END IF 
    #230109-00005#1 begin
    IF (ls_download_type.toUpperCase() = cs_download_type_xrp) THEN 
      IF ls_spec_type IS NOT NULL THEN
        LET ls_cols_sql_download_cond = " and cols.col07 in ('", ls_spec_type ,"')"
      ELSE
        LET ls_cols_sql_download_cond = " and cols.col07 in ('K')"
      END IF
    END IF
   #230109-00005#1 end 
  ELSE 
    LET ls_cols_sql_download_cond = ""  
  END IF 

  #IF ls_module_name IS NOT NULL OR ls_rtn_like IS NOT NULL THEN
  #  LET ls_module_sql_cond = " AND (          ",
  #                           "          COLS.COL05 = '",ls_module_name.toUpperCase(),"'  ",
  #                           "       OR COLS.COL05 LIKE '%",ls_rtn_like.toUpperCase(),"%'",ls_rtn_escape,
  #                           "       OR COLS.COL08 LIKE '%",ls_rtn_like.toLowerCase(),"%'",ls_rtn_escape,
  #                           "       OR COLS.COL09 LIKE '%",ls_rtn_like,"%'",ls_rtn_escape,
  #                           "     )          "
  #ELSE
  #  LET ls_module_sql_cond = " AND 1=1 "
  #END IF 

  IF ls_module_name IS NULL AND ls_search IS NULL THEN
    LET ls_module_sql_cond = " and 1=1 "    #200215-00009
  ELSE
    IF ls_module_name IS NOT NULL THEN
      LET ls_module_sql_cond = " and (   cols.col05 = '",ls_module_name.toUpperCase(),"'  )   "    #200215-00009
    END IF

    IF ls_search IS NOT NULL THEN
      #Begin:200215-00009
      LET ls_module_sql_cond = ls_module_sql_cond, " and (          ",
                                                   "          cols.col05 like '%",ls_rtn_like.toUpperCase(),"%'",ls_rtn_escape,
                                                   "       or cols.col08 like '%",ls_rtn_like.toLowerCase(),"%'",ls_rtn_escape,
                                                   "       or cols.col09 like '%",ls_rtn_like,"%'",ls_rtn_escape,
                                                   "     )          "
      #End:200215-00009
    END IF

  END IF

  IF ms_view_mergeable = "Y" THEN 
    LET ls_sql_view_mergeable = " and cols.col24 = 'N' and cols.col17 = '",cs_dgenv_customize,"' "    #200215-00009
  ELSE 
    LET ls_sql_view_mergeable = ""
  END IF 

  #161028-00001 begin
  IF ms_view_std_to_cust = "Y" THEN
    #Begin:200215-00009
    LET ls_sql_view_std_to_cust = " and exists (                                           ",
                                  "              select 1                                  ",
                                  "                from dzaf_t af                          ",
                                  "               where af.dzaf001 = cols.col08            ",
                                  "              having max(af.dzaf010) <> min(af.dzaf010) ",
                                  "            )                                           "
    #End:200215-00009
  ELSE
    LET ls_sql_view_std_to_cust = ""
  END IF
  #161028-00001 end

  #180424-00038 begin
  IF ms_turn_freestyle = "Y" THEN
    #Begin:200215-00009
    LET ls_sql_turn_freestyle = " and exists (                                                      ",
                                "              select 1                                             ",
                                "                from dzax_t ax                                     ",
                                "               where ax.dzax001 = cols.col08                       ",
                                "                 and ax.dzax002 <> 'B'                             ", #180803-00013
                                "                 and ax.dzax003 = 'Y'                              ",
                                "                 and ax.dzaxstus = 'Y'                             ",
                                "                 and ax.dzax006 = (                                ",
                                "                                    select min(af.dzaf010) dzaf010 ",
                                "                                      from dzaf_t af               ",
                                "                                     where af.dzaf001 = ax.dzax001 ",
                                "                                  )                                ",
                                "            )                                                      "
    #End:200215-00009
  ELSE
    LET ls_sql_turn_freestyle = ""
  END IF

  IF ms_unlock_session = "Y" THEN
    #Begin:200215-00009
    LET ls_sql_unlock_session = " and exists (                                                       ",
                                "              select *                                              ",
                                "                from dzbc_t bc                                      ",
                                "               where bc.dzbc001  = cols.col08                       ",
                                "                 and bc.dzbc005 <> 's'                              ",
                                "                 and bc.dzbcstus = 'Y'                              ",
                                "                 and bc.dzbc007  = (                                ",
                                "                                     select min(af.dzaf010) dzaf010 ",
                                "                                       from dzaf_t af               ",
                                "                                      where af.dzaf001 = bc.dzbc001 ",
                                "                                   )                                ",
                                "            )                                                       " 
    #End:200215-00009
  ELSE
    LET ls_sql_unlock_session = ""
  END IF
  #180424-00038 end
  
  #=============================== begin Where 條件 =============================
  #Begin:200215-00009
  LET ls_gzza_sql_cond = " and 1=1 "
  LET ls_gzde_sql_cond = " and 1=1 "
  LET ls_gzdf_de_sql_cond = " and 1=1 "
  LET ls_gzdf_za_sql_cond = " and 1=1 "
  LET ls_gzja_sql_cond = " and 1=1 "
  LET ls_dzca_sql_cond = " and 1=1 "
  #End:200215-00009
    
  #=============================== end Where 條件 =============================
   
  #170504-00039 begin
  #Begin:200215-00009
  LET ls_full_sql = "select distinct                                                       ",       
                    "       ''                                                      col01, ",
                    "       'N'                                                     col02, ",
                    "       'N'                                                     col03, ",
                    #"       nvl(                                                           ",
                    #"           zba.gzzb002,                                               ",
                    #"           nvl(p_ls.ind_type,'",cs_industry_type_standard,"')         ",
                    #"          )                                                    col04, ",
                    "       coalesce(                                                           ",
                    "           zba.gzzb002,                                               ",
                    "           coalesce(p_ls.ind_type,'",cs_industry_type_standard,"')         ",
                    "          )                                                    col04, ",
                    #"       decode(                                                        ",
                    #"              p_ls.cust_type,                                         ",
                    #"              '",cs_dgenv_customize,"',                               ",
                    #"              nvl(ozj.gzzj001,p_ls.mod_name),                         ",
                    #"              decode( caf.cdzaf010,                                   ",
                    #"                      '",cs_dgenv_customize,"',                       ",
                    #"                      nvl(ozj.gzzj001,p_ls.mod_name),                 ",
                    #"                      p_ls.mod_name                                   ",
                    #"                    )                                                 ",
                    #"             )                                                 col05, ",
                    "         case p_ls.cust_type                                          ",
		                "           when '",cs_dgenv_customize,"' then  coalesce(ozj.gzzj001,p_ls.mod_name) ",
		                "           else (case caf.cdzaf010                                    ",
		                "                   when '",cs_dgenv_customize,"'  then  coalesce(ozj.gzzj001,p_ls.mod_name) ",
		                "                   else p_ls.mod_name end) end                 col05, ",
                    #"       nvl(ozj.gzzj001,p_ls.mod_name)                          col06, ",
                    "       coalesce(ozj.gzzj001,p_ls.mod_name)                     col06, ",
                    "       p_ls.prog_type                                          col07, ",
                    "       p_ls.prog_name                                          col08, ",
                    "       p_ls.prog_desc                                          col09, ",
                    "       ''                                                      col10, ",
                    #"       decode(caf.cdzaf001,null,saf.sdzaf002,caf.cdzaf002)     col11, ", 
                    #"       decode(caf.cdzaf001,null,saf.sdzaf003,caf.cdzaf003)     col12, ",
                    #"       decode( '",ls_erpalm,"','Y','R','W')                    col13, ", 
                    #"       decode(caf.cdzaf001,null,saf.sdzaf004,caf.cdzaf004)     col14, ",
                    #"       decode( '",ls_erpalm,"','Y','R','W')                    col15, ", 
                    "       case when caf.cdzaf001 is null then saf.sdzaf002 else caf.cdzaf002 end  col11,",
                    "       case when caf.cdzaf001 is null then saf.sdzaf003 else caf.cdzaf003 end  col12,",
                    "       case '",ls_erpalm,"' when 'Y' then 'R' else 'W' end    col13,  ",
                    "       case when caf.cdzaf001 is null then saf.sdzaf004 else caf.cdzaf004 end  col14,",
                    "       case '",ls_erpalm,"' when 'Y' then 'R' else 'W' end    col15,  ",
                    "       0                                                       col16, ",
                    #"       decode(caf.cdzaf001,null,saf.sdzaf010,caf.cdzaf010)     col17, ",
                    "       case when caf.cdzaf001 is null then saf.sdzaf010 else caf.cdzaf010 end  col17,",
                    "       zba.gzzb003                                             col18, ",
                    #"       decode(zba.cdzaf001,null,zba.sdzaf006,zba.cdzaf006)     col19, ",
                    #"       decode(zba.cdzaf001,null,zba.sdzaf005,zba.cdzaf005)     col20, ",
                    #"       decode(zba.cdzaf001,null,zba.sdzaf003,zba.cdzaf003)     col21, ",
                    #"       decode(zba.cdzaf001,null,zba.sdzaf004,zba.cdzaf004)     col22, ",
                    #"       decode(zba.cdzaf001,null,zba.sdzaf010,zba.cdzaf010)     col23, ",
                    #"       decode(ap.dzap001,null,'',ap.dzap010)                   col24, ", 
                    #"       decode(aq.dzaq001,null,'',aq.dzaq010)                   col25  ", 
                    "       case when zba.cdzaf001 is null then zba.sdzaf006 else zba.cdzaf006 end  col19,",
					          "       case when zba.cdzaf001 is null then zba.sdzaf005 else zba.cdzaf005 end  col20,",
					          "       case when zba.cdzaf001 is null then zba.sdzaf003 else zba.cdzaf003 end  col21,",
					          "       case when zba.cdzaf001 is null then zba.sdzaf004 else zba.cdzaf004 end  col22,",
					          "       case when zba.cdzaf001 is null then zba.sdzaf010 else zba.cdzaf010 end  col23,",
					          "       case when ap.dzap001 is null then '' else ap.dzap010  end               col24,",
					          "       case when aq.dzaq001 is null then '' else aq.dzaq010  end               col25 ",
                    "  from (                                                              ",
                    ms_program_list,                                                        
                    "       ) p_ls                                                         ",
                    "  left outer join dzap_t ap on ap.dzap001 = p_ls.prog_name            ",            
                    "  left outer join dzaq_t aq on aq.dzaq001 = p_ls.prog_name            ",             
                    "  left outer join (                                                   ",       
                    ms_dzaf_t_o_view,                                                      
                    "                  ) zba                                               ",       
                    "    on zba.gzzb001 = p_ls.prog_name                                   ",           
                    "  left outer join (                                                   ",        
                    ms_dzaf_t_s_view,                                                      
                    "                  ) saf                                               ",        
                    "                  on saf.sdzaf001 = p_ls.prog_name                    ",            
                    "  left outer join (                                                   ",        
                    ms_dzaf_t_c_view,                                                      
                    "                  ) caf                                               ",        
                    "                  on caf.cdzaf001 = p_ls.prog_name                    ",            
                    "  left outer join (                                                   ",        
                    ms_gzzj_t_view,                                                        
                    "                  ) ozj                                               ",        
                    "                  on ozj.gzzj003 = p_ls.mod_name                      ",        
                    " where 1=1                                                            "        
  #End:200215-00009
  #170504-00039 end
  
  #BEGIN:20160330 by ernest
  IF ms_erpalm = "Y" THEN
    {
    #180613-00031 mark begin
    LET ls_sql_alm = " AND EXISTS (                                ",
                     "              SELECT 1                       ",
                     "                FROM DZLU_T LU               ",
                     "               WHERE LU.DZLU003 = LM.DZLM012 ",
                     "            )                                "
    #180613-00031 mark end                 
    }                 
    LET ls_sql_alm = "" #180613-00031 
  ELSE
    LET ls_sql_alm = ""
  END IF
  #END:20160330 by ernest
                    
  #判斷抓取在 dzlm 中沒有的版本
  #Begin:200215-00009
  LET ls_dzlm_sql = "and not exists (                                         ",
                    "                 select 1                                ",
                    "                   from dzlm_t lm                        ",
                    "                  where lm.dzlm001 <> 'T'                ",
                    "                    and lm.dzlm014 = '",ms_erpver,"'     ", #180306-00007    
                    "                    and lm.dzlm002 = cols.col08          ",
                    --"                    and lm.dzlm004 = cols.col05          ",
                    "                    and (                                ", 
                    "                          (lm.dzlm007 = '",ms_user,"' and lm.dzlm008 = 'O' and 'SD' = '",sadzp50_get_download_match_type(ls_download_type),"') ",
                    "                          or                             ",
                    "                          (lm.dzlm010 = '",ms_user,"' and lm.dzlm011 = 'O' and 'PR' = '",sadzp50_get_download_match_type(ls_download_type),"') ",
                    "                        )                                ",
                    "                    and lm.dzlm017 is null               ",
                    ls_sql_alm, #20160330 by ernest
                    "               )                                         "

  LET ls_exclude_sql = "  and not exists (                                                ",
                       "                   select 1                                       ",
                       "                     from gzzi_t zi                               ",
                       "                    where zi.gzzi001 = cols.col08                 ",
                       "                 )                                                "
  #End:200215-00009

  #170802-00027 begin
  IF (ms_DGENV = cs_dgenv_customize) THEN
    #Begin:200215-00009
    LET ls_anti_aws_sql = " and not exists (                                                    ",
                          "                  select 1                                           ",
                          "                    from gzcb_t cb                                   ",
                          "                   where cb.gzcb001 = '268'                          ",
                          "                     and not exists (                                ",
                          "                                      select 1                       ",
                          "                                        from dzaf_t af               ",
                          "                                       where af.dzaf010 = 'c'        ",
                          "                                         and af.dzaf001 = cb.gzcb003 ", 
                          "                                    )                                ",
                          "                     and cb.gzcb003 = cols.col08                     ",
                          "                )                                                    "
    #End:200215-00009
  ELSE
    LET ls_anti_aws_sql = ""
  END IF   
  #170802-00027 end

  #190115-00047 begin
  #Begin:200215-00009
  LET ls_exclude_aws_sql = " and not exists (                                ",
                           "                  select 1                       ",
                           "                    from gzcb_t cb               ",
                           "                   where cb.gzcb001 = '336'      ",
                           "                     and cb.gzcb003 = cols.col08 ",
                           "                )                                "
  #End:200215-00009
  #190115-00047 end

  #230109-00005#1 begin
  LET ls_exclude_adz_sql = " and not exists (                                ",
                           "                  select 1                       ",
                           "                    from gzcb_t cb               ",
                           "                   where cb.gzcb001 = '388'      ",
                           "                     and cb.gzcb003 = cols.col08 ",
                           "                )                                "
  #230109-00005#1 end

  #190613-00006 begin
  IF (ms_DGENV = cs_dgenv_customize) OR (ms_user_name = cs_topstd_user_name) THEN
    #Begin:200215-00009
    LET ls_exclude_azz_sql = " and not exists (                                                    ",
                             "                  select 1                                           ",
                             "                    from dzbx_t bx                                   ", 
                             "                   where bx.dzbx001 = cols.col08                     ",
                             "                     and not exists (                                ", 
                             "                                      select 1                       ",
                             "                                        from dzaf_t af               ",
                             "                                       where af.dzaf001 = bx.dzbx001 ",
                             "                                         and af.dzaf010 = 'c'        ",
                             "                                    )                                ",
                             "                )                                                    "
    #End:200215-00009
  ELSE
    LET ls_exclude_azz_sql = ""
  END IF  
  #190613-00006 end

  #20241023 -s : 不過濾清單,瀏覽清單與簽出時提示即可.
 ##20240627:NORMAL begin
 #LET ls_exclude_uls_sql = ""
 #IF mb_show_simple_chk THEN
 #  LET ls_exclude_uls_sql = " and not exists (                                                     ",
 #                           "                 select 1                                             ",
 #                           "                   from (                                             ",
 #                           "                         select bc.dzbc001 prog_no                    ",
 #                           "                           from dzbc_t bc                             ",
 #                           "                          where 1=1                                   ",
 #                           "                            and bc.dzbc001  = cols.col08              ", --prog
 #                           "                            and bc.dzbc002  = cols.col14              ", --ver 
 #                           "                            and bc.dzbc005 <> 's'                     ",
 #                           "                            and bc.dzbcstus = 'Y'                     ",
 #                           "                            and bc.dzbc007  = cols.col17              ", --identify
 #                           "                         union                                        ",
 #                           "                         select ax.dzax001 prog_no                    ",
 #                           "                           from dzax_t ax                             ",
 #                           "                          where 1=1                                   ",
 #                           "                            and ax.dzax001  = cols.col08              ", --prog       
 #                           "                            and ax.dzax003  = 'Y'                     ",
 #                           "                            and ax.dzaxstus = 'Y'                     ",
 #                           "                            and ax.dzax006  = cols.col17              ", --identify
 #                           "                            and exists (                              ",
 #                           "                                         select 1 from dzaf_t         ",
 #                           "                                          where dzaf001 = ax.dzax001  ",
 #                           "                                            and dzaf005 in ('M','S')  ",
 #                           "                                            and dzaf010 = ax.dzax006  ",
 #                           "                                       )                              ",
 #                           "                        ) uls                                         ",
 #                           "                  where uls.prog_no = cols.col08                      ",
 #                           "                )                                                     " 
 #END IF
 ##20240627:NORMAL end
  #20241023 -e
    
  LET ls_sql = ls_cols_sql,
               {
               ls_gzza_sql,
               " UNION ALL ",
               ls_gzde_sql,
               " UNION ALL ",
               ls_gzdf_de_sql,
               " UNION ALL ",
               ls_gzdf_za_sql,
               " UNION ALL ",
               ls_gzja_sql,
               " UNION ALL ",
               ls_dzca_sql,
               }
               ls_full_sql, #170504-00039
               #Begin:200215-00009
               &ifdef is_msv
               " ",
               &else
               "order by 5,7,8",
               &endif
               #End:200215-00009
               ls_cols_sql_cond,
               ls_cols_sql_download_cond,
               ls_module_sql_cond,
               ls_dzlm_sql,
               ls_exclude_sql,
               --ls_anti_aws_sql, #170802-00027 #181129-00034 mark
               ls_exclude_aws_sql, #190115-00047
               ls_exclude_azz_sql, #190613-00006
               ls_exclude_adz_sql, #230109-00005#1
               ls_exclude_uls_sql, #20240627
               ls_sql_view_mergeable,
               ls_sql_view_std_to_cust, #161028-00001
               ls_sql_turn_freestyle, #180424-00038
               ls_sql_unlock_session #180424-00038

  #170124-00031 begin             
  IF mb_initial_run AND (ms_search.trim() IS NULL) THEN #230109-00005#1
    #Begin:200215-00009
    &ifdef is_pgs
    LET ls_sql = "SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) row_num, cols.* FROM ( "
    &endif
    &ifdef is_ora
    LET ls_sql = "select rownum row_num, cols.* from ( "
    &endif
    LET ls_sql = ls_sql,
                 "                                      select null col01,null col02,null col03,null col04,null col05, ",   
                 "                                             null col06,null col07,null col08,null col09,null col10, ",  
                 "                                             null col11,null col12,null col13,null col14,null col15, ",  
                 "                                             null col16,null col17,null col18,null col19,null col20, ",  
                 "                                             null col21,null col22,null col23,null col24,null col25  ",  
                 "                                        from dual                                                    ",
                 "                                   ) cols where 1=2                                                  "
    #End:200215-00009
  END IF
  #170124-00031 end
  
  IF mb_debug THEN
    DISPLAY "\n",
            "****************************** begin Main SQL ******************************","\n",
            ls_sql,"\n",
            "******************************* end Main SQL *******************************","\n"
  END IF

  RETURN ls_sql
  
END FUNCTION

FUNCTION adzp050_fill_demand_list(p_erpalm,p_user,p_module_name,p_spec_type,p_download_type,p_search)  #20151130 by elena  add p_search
DEFINE 
  p_erpalm        STRING,
  p_user          STRING,
  p_module_name   STRING,
  p_spec_type     STRING,
  p_download_type STRING,
  p_search        STRING   #20151130 by elena
DEFINE 
  ls_erpalm          STRING,
  ls_user            STRING,
  ls_module_name     STRING,
  ls_spec_type       STRING,
  ls_download_type   STRING,
  ls_search          STRING, #20151130 by elena
  ls_rtn_like        STRING,
  ls_rtn_escape      STRING, 
  ls_dzlm_sql_cond   STRING,
  ls_main_sql        STRING,  
  ls_cols_sql        STRING,
  ls_cols_sql_cond   STRING,
  ls_cols_sql_download_cond STRING,
  ls_module_sql_cond STRING,
  ls_DGENV           STRING, 
  ls_sql             STRING,
  li_count           INTEGER, 
  ls_sql_alm         STRING, #20160330 by ernest
  ls_sql_view_std_to_cust STRING, #161028-00001
  ls_sql_turn_freestyle   STRING, #180424-00038
  ls_sql_unlock_session   STRING #180424-00038

  LET ls_erpalm        = p_erpalm
  LET ls_user          = p_user
  LET ls_module_name   = p_module_name
  LET ls_spec_type     = p_spec_type
  LET ls_download_type = p_download_type
  LET ls_search        = p_search  #20151130 by elena  

  LET ls_DGENV = ms_DGENV

  #先排除條件中有跳脫碼的資料
  #CALL adzp050_get_cond_with_escape(ls_module_name) RETURNING ls_rtn_like,ls_rtn_escape
  CALL adzp050_get_cond_with_escape(ls_search) RETURNING ls_rtn_like,ls_rtn_escape

  IF NVL(ls_spec_type,"!@#") <> "!@#" THEN
    #Begin:200215-00009
    &ifdef is_pgs
    LET ls_cols_sql = "SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) row_num, cols.* FROM ("
    &endif
    &ifdef is_ora
    LET ls_cols_sql = "select rownum row_num, cols.* from ( "
    &endif
    LET ls_cols_sql_cond = " ) cols where cols.col06 = '",ls_spec_type,"'"
    #End:200215-00009
  ELSE
    #Begin:200215-00009
    &ifdef is_pgs
    LET ls_cols_sql = "SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) row_num, cols.* FROM ("
    &endif
    &ifdef is_ora
    LET ls_cols_sql = "select rownum row_num, cols.* from ( "
    &endif
    LET ls_cols_sql_cond = " ) cols where 1=1 "
    #End:200215-00009
  END IF

  #過濾下載清單為 SPEC 或是 CODE
  #非同時下載SPEC或CODE時使用
  IF NOT mb_download_all THEN
    IF ls_download_type.toUpperCase() = cs_download_type_spec THEN
       IF ls_spec_type IS NOT NULL THEN
          LET ls_cols_sql_download_cond = " and cols.col06 in ('", ls_spec_type ,"')"    #200215-00009
       ELSE
          LET ls_cols_sql_download_cond = " and cols.col06 in ('B','M','S','G','X','Q','F','W','Z')"    #200215-00009
       END IF
    END IF 
    IF ls_download_type.toUpperCase() = cs_download_type_code THEN
      IF ls_spec_type IS NOT NULL THEN
         LET ls_cols_sql_download_cond = " and cols.col06 in ('", ls_spec_type ,"')"    #200215-00009
      ELSE
         LET ls_cols_sql_download_cond = " and cols.col06 in ('B','M','S','G','X','Q','W','Z','K')"    #200215-00009 #230109-00005#1
      END IF
    END IF 
    IF (ls_download_type.toUpperCase() = cs_download_type_4rp) THEN
      IF ls_spec_type IS NOT NULL THEN
         LET ls_cols_sql_download_cond = " and cols.col06 in ('", ls_spec_type ,"')"    #200215-00009
      ELSE
         LET ls_cols_sql_download_cond = " and cols.col06 in ('R','G')"    #200215-00009
      END IF
    END IF 
    #230109-00005#1 begin
    IF (ls_download_type.toUpperCase() = cs_download_type_xrp) THEN 
      IF ls_spec_type IS NOT NULL THEN
         LET ls_cols_sql_download_cond = " and cols.col06 in ('", ls_spec_type ,"')"
      ELSE
         LET ls_cols_sql_download_cond = " and cols.col06 in ('K')"
      END IF
    END IF 
    #230109-00005#1 end
  ELSE 
    LET ls_cols_sql_download_cond = ""  
  END IF
 
  #BEGIN:20151130 by elena 調整查詢條件
  IF ls_module_name IS NULL AND ls_rtn_like IS NULL THEN
    LET ls_module_sql_cond = " and 1=1 "    #200215-00009
  ELSE

    IF ls_module_name IS NOT NULL THEN
    #IF ls_module_name IS NOT NULL OR ls_rtn_like IS NOT NULL THEN
      #Begin:200215-00009
      LET ls_module_sql_cond = " and (          ",
                               "          cols.col05 = '",ls_module_name.toUpperCase(),"'  ",
                              # "       OR COLS.COL05 LIKE '%",ls_rtn_like.toUpperCase(),"%'",ls_rtn_escape,
                              # "       OR COLS.COL07 LIKE '%",ls_rtn_like.toLowerCase(),"%'",ls_rtn_escape,
                              # "       OR COLS.COL08 LIKE '%",ls_rtn_like,"%'",ls_rtn_escape,
                               "     )          "
      #End:200215-00009

    END IF

    IF ls_rtn_like IS NOT NULL THEN
      #Begin:200215-00009
      LET ls_module_sql_cond = ls_module_sql_cond, "and (        ",
                                                   "       cols.col05 like '%",ls_rtn_like.toUpperCase(),"%'",ls_rtn_escape,
                                                   "       or cols.col07 like '%",ls_rtn_like.toLowerCase(),"%'",ls_rtn_escape,
                                                   "       or cols.col08 like '%",ls_rtn_like,"%'",ls_rtn_escape,
                                                   "     )          "
      #End:200215-00009

    END IF
    #ELSE
    #  LET ls_module_sql_cond = " AND 1=1 "
    #END IF
  END IF
  #END:20151130 by elena 
#  { 
#  IF ls_module_name IS NULL THEN
#    LET ls_dzlm_sql_cond = " AND 1=1 "
#  ELSE
#    LET ls_dzlm_sql_cond = "AND (                                                      ",                                           
#                           "         LM.DZLM004 = '",ls_module_name.toUpperCase(),"'   ",                 
#                           "      OR LM.DZLM004 LIKE '%",ls_rtn_like.toUpperCase(),"%' ",ls_rtn_escape,   
#                           "      OR LM.DZLM002 LIKE '%",ls_rtn_like.toLowerCase(),"%' ",ls_rtn_escape,   
#                           "      OR LM.DZLM003 LIKE '%",ls_rtn_like,"%'               ",ls_rtn_escape,   
#                           "    )                                                      "                                            
#  END IF
#  }


  #BEGIN:20151130 by elena:查詢條件調整

  IF ls_module_name IS NULL AND ls_rtn_like IS NULL THEN
    LET ls_dzlm_sql_cond = " and 1=1 "    #200215-00009
  ELSE
    IF ls_module_name IS NOT NULL THEN
      LET ls_dzlm_sql_cond = "and lm.dzlm004 = '",ls_module_name.toUpperCase(),"'   "    #200215-00009
 
    END IF

    IF ls_rtn_like IS NOT NULL THEN
      #Begin:200215-00009
      LET ls_dzlm_sql_cond = ls_dzlm_sql_cond, "and (                                                      ",
                                               "      lm.dzlm004 like '%",ls_rtn_like.toUpperCase(),"%' ",ls_rtn_escape,
                                               "      or lm.dzlm002 like '%",ls_rtn_like.toLowerCase(),"%' ",ls_rtn_escape,
                                               "      or lm.dzlm003 like '%",ls_rtn_like,"%'               ",ls_rtn_escape,
                                               "    ) "
      #End:200215-00009
    END IF
  END IF
  #END:20151130 by elena
  
  #BEGIN:20160330 by ernest
  IF ms_erpalm = "Y" THEN
    {
    #180613-00031 mark begin
    LET ls_sql_alm = " AND EXISTS (                                ",
                     "              SELECT 1                       ",
                     "                FROM DZLU_T LU               ",
                     "               WHERE LU.DZLU003 = LM.DZLM012 ",
                     "            )                                "
    #180613-00031 mark end                 
    }                 
    LET ls_sql_alm = "" #180613-00031 
  ELSE
    LET ls_sql_alm = ""
  END IF
  #END:20160330 by ernest

  #161028-00001 begin
  IF ms_view_std_to_cust = "Y" THEN
    #Begin:200215-00009
    LET ls_sql_view_std_to_cust = " and exists (                                           ",
                                  "              select 1                                  ",
                                  "                from dzaf_t af                          ",
                                  "               where af.dzaf001 = lm.dzlm002            ",
                                  "              having max(af.dzaf010) <> min(af.dzaf010) ",
                                  "            )                                           "
    #End:200215-00009
  ELSE
    LET ls_sql_view_std_to_cust = ""
  END IF 
  #161028-00001 end

  #180424-00038 begin
  IF ms_turn_freestyle = "Y" THEN
    #Begin:200215-00009
    LET ls_sql_turn_freestyle = " and exists (                                                      ",
                                "              select 1                                             ",
                                "                from dzax_t ax                                     ",
                                "               where ax.dzax001 = lm.dzlm002                       ",
                                "                 and ax.dzax002 <> 'B'                             ", #180803-00013
                                "                 and ax.dzax003 = 'Y'                              ",
                                "                 and ax.dzaxstus = 'Y'                             ",
                                "                 and ax.dzax006 = (                                ",
                                "                                    select min(af.dzaf010) dzaf010 ",
                                "                                      from dzaf_t af               ",
                                "                                     where af.dzaf001 = ax.dzax001 ",
                                "                                  )                                ",
                                "            )                                                      "
    #End:200215-00009
  ELSE
    LET ls_sql_turn_freestyle = ""
  END IF

  IF ms_unlock_session = "Y" THEN
    #Begin:200215-00009
    LET ls_sql_unlock_session = " and exists (                                                       ",
                                "              select *                                              ",
                                "                from dzbc_t bc                                      ",
                                "               where bc.dzbc001  = lm.dzlm002                       ",
                                "                 and bc.dzbc005 <> 's'                              ",
                                "                 and bc.dzbcstus = 'Y'                              ",
                                "                 and bc.dzbc007  = (                                ",
                                "                                     select min(af.dzaf010) dzaf010 ",
                                "                                       from dzaf_t af               ",
                                "                                      where af.dzaf001 = bc.dzbc001 ",
                                "                                   )                                ",
                                "            )                                                       " 
    #End:200215-00009
  ELSE
    LET ls_sql_unlock_session = ""
  END IF
  #180424-00038 end
  
  #170504-00039 begin
  #Begin:200215-00009
  LET ls_main_sql = " select distinct                                                                ", 
                    "        ''                                                     col01,           ", 
                    "        'N'                                                    col02,           ", 
                    "        'N'                                                    col03,           ", 
                    "        nvl(zba.gzzb002,p_ls.ind_type)                         col04,           ", 
                    "        lm.dzlm004                                             col05,           ", 
                    "        p_ls.prog_type                                         col06,           ", 
                    "        lm.dzlm002                                             col07,           ", 
                    "        lm.dzlm003                                             col08,           ", 
                    "        ''                                                     col09,           ", 
                    "        lm.dzlm005                                             col10,           ", 
                    #"        decode(                                                                 ", 
                    #"                lm.dzlm006,                                                     ", 
                    #"                null,decode(                                                    ", 
                    #"                            caf.cdzaf001,                                       ", 
                    #"                            null,saf.sdzaf003,                                  ", 
                    #"                            caf.cdzaf003                                        ", 
                    #"                           ),                                                   ", 
                    #"                lm.dzlm006                                                      ", 
                    #"              )                                                col11,           ", 
                    #"        decode(lm.dzlm008,'O','W','R')                         col12,           ", 
                    #"        decode(                                                                 ", 
                    #"                lm.dzlm009,                                                     ", 
                    #"                null,decode(                                                    ", 
                    #"                            caf.cdzaf001,                                       ", 
                    #"                            null,saf.sdzaf004,                                  ", 
                    #"                            caf.cdzaf004                                        ", 
                    #"                           ),                                                   ", 
                    #"                lm.dzlm009                                                      ", 
                    #"              )                                                col13,           ", 
                    #"        decode(lm.dzlm011,'O','W','R')                         col14,           ", 
                    "        case when lm.dzlm006 is null                                            ",
		                "          then (case when caf.cdzaf001 is null                                  ",
		                "                  then saf.sdzaf003                                             ",
		                "                  else caf.cdzaf003 end)                                        ",
		                "          else lm.dzlm006 end                                  col11,           ",
		                "        case lm.dzlm008 when 'O' then 'W' else 'R' end         col12,           ",
		                "        case when lm.dzlm009 is null                                            ",
		                "          then (case when caf.cdzaf001 is null                                  ",
		                "                  then saf.sdzaf004                                             ",
		                "                  else caf.cdzaf004 end)                                        ",
		                "          else lm.dzlm009 end                                  col13,           ",
		                "        case lm.dzlm011 when 'O' then 'W' else 'R' end         col14,           ",
                    "        0                                                      col15,           ", 
                    #"        decode(caf.cdzaf001,null,saf.sdzaf010,caf.cdzaf010)    col16,           ", 
                    "        case when caf.cdzaf001 is null then saf.sdzaf010 else caf.cdzaf010 end col16, ", 
                    "        zba.gzzb003                                            col17,           ", 
                    #"        decode(zba.cdzaf001,null,zba.sdzaf006,zba.cdzaf006)    col18,           ", 
                    #"        decode(zba.cdzaf001,null,zba.sdzaf005,zba.cdzaf005)    col19,           ", 
                    #"        decode(zba.cdzaf001,null,zba.sdzaf003,zba.cdzaf003)    col20,           ", 
                    #"        decode(zba.cdzaf001,null,zba.sdzaf004,zba.cdzaf004)    col21,           ", 
                    #"        decode(zba.cdzaf001,null,zba.sdzaf010,zba.cdzaf010)    col22,           ", 
                    "        case when zba.cdzaf001 is null then zba.sdzaf006 else zba.cdzaf006 end  col18,",
		                "        case when zba.cdzaf001 is null then zba.sdzaf005 else zba.cdzaf005 end  col19,",
		                "        case when zba.cdzaf001 is null then zba.sdzaf003 else zba.cdzaf003 end  col20,",
		                "        case when zba.cdzaf001 is null then zba.sdzaf004 else zba.cdzaf004 end  col21,",
		                "        case when zba.cdzaf001 is null then zba.sdzaf010 else zba.cdzaf010 end  col22,",
                    "        lm.dzlm012                                             col23,           ", 
                    "        lm.dzlm013                                             col24,           ", 
                    "        lm.dzlm014                                             col25,           ", 
                    "        lm.dzlm015                                             col26,           ", 
                    "        lm.dzlm018                                             col27,           ", 
                    "        lm.dzlm019                                             col28,           ", 
                    "        lm.dzlm020                                             col29,           ", 
                    "        lm.dzlm021                                             col30,           ", 
                    #"        decode(ap.dzap001,null,'',ap.dzap010)                  col31,           ", 
                    #"        decode(aq.dzaq001,null,'',aq.dzaq010)                  col32            ", 
                    "        case when ap.dzap001 is null then '' else ap.dzap010 end  col31,        ",
		                "        case when aq.dzaq001 is null then '' else aq.dzaq010 end  col32         ",
                    "   from dzlm_t lm                                                               ", 
                    "   left outer join (                                                            ", 
                    "                    select de.gzde001 prog_name,                                ", 
                    "                           de.gzde003 prog_type,                                ", 
                    "                           de.gzde009 ind_type                                  ", 
                    "                      from gzde_t de                                            ",
                    "                    union                                                       ", 
                    "                    select za.gzza001 prog_name,                                ", 
                    "                           'M'        prog_type,                                ", 
                    "                           za.gzza015 ind_type                                  ", 
                    "                      from gzza_t za                                            ", 
                    "                    union                                                       ", 
                    "                    select df.gzdf002 prog_name,                                ", 
                    "                           'F'        prog_type,                                ", 
                    "                           nvl(za.gzza015,nvl(de.gzde009,'sd')) ind_type        ", 
                    "                      from gzdf_t df                                            ", 
                    "                      left join gzza_t za on za.gzza001 = df.gzdf001            ", 
                    "                      left join gzde_t de on de.gzde001 = df.gzdf001            ", 
                    "                    union                                                       ", 
                    "                    select ga.gzja001 prog_name,                                ", 
                    "                           'Z'        prog_type,                                ", 
                    "                           ga.gzja006 ind_type                                  ", 
                    "                      from gzja_t ga                                            ", 
                    "                    union                                                       ", 
                    "                    select ca.dzca001 prog_name,                                ", 
                    "                           'Q'        prog_type,                                ", 
                    "                           ca.dzca007 ind_type                                  ", 
                    "                      from dzca_t ca                                            ", 
                    "                   ) p_ls on p_ls.prog_name = lm.dzlm002                        ", 
                    "   left outer join dzap_t ap on ap.dzap001   = lm.dzlm002                       ", 
                    "   left outer join dzaq_t aq on aq.dzaq001   = lm.dzlm002                       ", 
                    "   left outer join (                                                            ", 
                    ms_dzaf_t_o_view,    
                    "                   ) zba on zba.gzzb001 = lm.dzlm002                            ",                     
                    "  left outer join (                                                             ", 
                    ms_dzaf_t_s_view,    
                    "                  ) saf on saf.sdzaf001 = lm.dzlm002                            ",       
                    "  left outer join (                                                             ", 
                    ms_dzaf_t_c_view,    
                    "                  ) caf                                                         ", 
                    "                  on caf.cdzaf001 = lm.dzlm002                                  ", 
                    "  where lm.dzlm001 not in ('T','MT','MG','MV')                                  ",                  
                    "    and lm.dzlm014 = '",ms_erpver,"'                                            ", #180306-00007    
                    "    and lm.dzlm017 is null                                                      ", 
                    "    and (                                                                       ",     
                    "          (                                                                     ", 
                    "            lm.dzlm008 = 'O'                                                    ", 
                    "            and lm.dzlm007 = '",ls_user,"'                                      ", 
                    "            and 'SD' = '",sadzp50_get_download_match_type(ls_download_type),"') ",     
                    "          or                                                                    ",     
                    "          (                                                                     ", 
                    "            lm.dzlm011 = 'O'                                                    ", 
                    "            and lm.dzlm010 = '",ls_user,"'                                      ", 
                    "            and 'PR' = '",sadzp50_get_download_match_type(ls_download_type),"'  ", 
                    "          )                                                                     ", 
                    "        )                                                                       ",     
                    ls_dzlm_sql_cond,                       
                    ls_sql_alm, 
                    ls_sql_view_std_to_cust,  
                    ls_sql_turn_freestyle, #180424-00038
                    ls_sql_unlock_session, #180424-00038
                    &ifdef is_msv
                    " "
                    &else
                    "  order by 5,7                                                                  "     
                    &endif
  #End:200215-00009
  #170504-00039 end

  LET ls_sql = ls_cols_sql,
               ls_main_sql,
               ls_cols_sql_cond,
               ls_cols_sql_download_cond,
               ls_module_sql_cond
               
  IF mb_debug THEN
    DISPLAY "\n",
            "****************************** begin ALM Main SQL ******************************","\n",
            ls_sql,"\n",
            "******************************* end ALM Main SQL *******************************","\n"
  END IF 
  
  CALL m_demand_list.clear()  
  CALL m_demand_list_color.clear()  
   
  PREPARE lpre_demand_list FROM ls_sql
  DECLARE lcur_demand_list CURSOR FOR lpre_demand_list

  CALL m_demand_list.clear()
  
  LET li_count = 1
  
  FOREACH lcur_demand_list INTO m_demand_list[li_count].*    
    #Begin:2014/08/25 by Hiko:客戶沒有行業別的開發需求,所以要將原本行業別對應的標準程式相關都改成和行業別代號相同.
    IF mb_customize THEN
       LET m_demand_list[li_count].origin_prog = m_demand_list[li_count].prog_name
       LET m_demand_list[li_count].origin_module = m_demand_list[li_count].module_name
       LET m_demand_list[li_count].origin_spec_type = m_demand_list[li_count].spec_type
       LET m_demand_list[li_count].origin_sd_ver = m_demand_list[li_count].sd_ver
       LET m_demand_list[li_count].origin_pg_ver = m_demand_list[li_count].pg_ver
       LET m_demand_list[li_count].origin_identity = m_demand_list[li_count].identity
    END IF
    #Begin:2014/08/25 by Hiko
    IF SQLCA.sqlcode THEN
      EXIT FOREACH
    END IF

    {
    IF m_demand_list[li_count].sd_read_write = "W" THEN
      LET m_demand_list_color[li_count].sd_ver = "green reverse"
    ELSE   
      LET m_demand_list_color[li_count].sd_ver = NULL
    END IF 
    
    IF m_demand_list[li_count].pg_read_write = "W" THEN
      LET m_demand_list_color[li_count].pg_ver = "green reverse"
    ELSE   
      LET m_demand_list_color[li_count].pg_ver = NULL
    END IF
    }
    
    LET li_count = li_count + 1
    
  END FOREACH
  CALL m_demand_list.deleteElement(li_count)

END FUNCTION


FUNCTION adzp050_generate_tsd_file(p_prog_name, p_module_name, p_spec_type, p_sd_version,p_pr_version,p_std_program,p_std_sd_version,p_std_pr_version,p_dgenv)
DEFINE
  p_prog_name      STRING,
  p_module_name    STRING,
  p_spec_type      STRING,
  p_sd_version     STRING,
  p_pr_version     STRING,
  p_std_program    STRING,
  p_std_sd_version STRING,
  p_std_pr_version STRING,
  p_dgenv          STRING  
DEFINE 
  ls_prog_name      STRING,
  ls_module_name    STRING,
  ls_spec_type      STRING,
  ls_sd_version     STRING,
  ls_pr_version     STRING,
  ls_std_program    STRING,
  ls_std_sd_version STRING,
  ls_std_pr_version STRING,
  ls_dgenv          STRING,  
  ls_run_cmd        STRING,
  ls_message        STRING,
  lb_result         BOOLEAN
DEFINE
  lb_return BOOLEAN  

  LET ls_prog_name      = p_prog_name
  LET ls_module_name    = p_module_name
  LET ls_spec_type      = p_spec_type
  LET ls_sd_version     = p_sd_version
  LET ls_pr_version     = p_pr_version
  #Begin:170517-00046
  #LET ls_std_program    = p_std_program
  #LET ls_std_sd_version = p_std_sd_version
  #LET ls_std_pr_version = p_std_pr_version
  IF (ms_user_name = cs_topstd_user_name) THEN
     LET ls_std_program = ls_prog_name
     LET ls_std_sd_version = ls_sd_version
     LET ls_std_pr_version = ls_pr_version
  ELSE
     LET ls_std_program = p_std_program
     LET ls_std_sd_version = p_std_sd_version
     LET ls_std_pr_version = p_std_pr_version
  END IF
  #End:170517-00046
  LET ls_dgenv          = p_dgenv

  LET ms_running_process = 'sadzp040_util_generate_tsd'
  
  CALL adzp050_show_message_designer()

  LET ls_message = "Calling function ..."
  CALL adzp050_show_process_message(ls_message)
  
  CALL sadzp040_util_generate_tsd(ls_prog_name,ls_module_name,ls_sd_version,ls_spec_type,ls_std_program,ls_std_sd_version,ls_DGENV) RETURNING lb_result
  
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
  END IF 

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_generate_rsd_file(p_prog_name, p_module_name, p_spec_type, p_version,p_dgenv)
DEFINE
  p_prog_name   STRING,
  p_module_name STRING,
  p_spec_type   STRING,
  p_version     STRING,
  p_dgenv       STRING
DEFINE 
  ls_prog_name   STRING,
  ls_module_name STRING,
  ls_spec_type   STRING,
  ls_version     STRING,
  ls_dgenv       STRING,
  ls_run_cmd     STRING,
  ls_message     STRING,
  lb_result      BOOLEAN
DEFINE
  lb_return BOOLEAN  

  LET ls_prog_name   = p_prog_name
  LET ls_module_name = p_module_name
  LET ls_spec_type   = p_spec_type
  LET ls_version     = p_version
  LET ls_dgenv       = p_dgenv

  LET ms_running_process = 'adzp050_generate_rsd_file'
  
  CALL adzp050_show_message_designer()

  LET ls_message = "Calling function ..."
  CALL adzp050_show_process_message(ls_message)
  
  LET ls_run_cmd = "CALL sadzp030_tsd_gen_rsd : ","\n",
                   "           Program Name -> '",ls_prog_name,"'\n",
                   "            Module Name -> '",ls_module_name,"'\n",
                   "               Revision -> '",ls_version,"'\n",
                   "                   Type -> '",ls_spec_type,"\n",
                   "                  DGENV -> '",ls_dgenv,"'" 
  CALL adzp050_get_debug_info(ls_run_cmd)
  DISPLAY cs_parameter_tag,ls_run_cmd

  CALL sadzp030_tsd_gen_rsd(ls_prog_name, ls_module_name, ls_version, ls_spec_type, ls_dgenv) RETURNING lb_result
  
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
  END IF 

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_generate_csd_file(p_prog_name, p_module_name, p_spec_type, p_version,p_dgenv)
DEFINE
  p_prog_name   STRING,
  p_module_name STRING,
  p_spec_type   STRING,
  p_version     STRING,
  p_dgenv       STRING
DEFINE 
  ls_prog_name   STRING,
  ls_module_name STRING,
  ls_spec_type   STRING,
  ls_version     STRING,
  ls_dgenv       STRING,
  ls_run_cmd     STRING,
  ls_message     STRING,
  lb_result      BOOLEAN
DEFINE
  lb_return BOOLEAN  

  LET ls_prog_name   = p_prog_name
  LET ls_module_name = p_module_name
  LET ls_spec_type   = p_spec_type
  LET ls_version     = p_version
  LET ls_dgenv       = p_dgenv

  LET ms_running_process = 'adzp050_generate_csd_file'
  
  CALL adzp050_show_message_designer()

  LET ls_message = "Calling function ..."
  CALL adzp050_show_process_message(ls_message)
  
  LET ls_run_cmd = "CALL sadzp040_1_gen_csd : ","\n",
                   "           Program Name -> '",ls_prog_name,"'\n",
                   "            Module Name -> '",ls_module_name,"'\n",
                   "               Revision -> '",ls_version,"'\n",
                   "                   Type -> '",ls_spec_type,"\n",
                   "                  DGENV -> '",ls_dgenv,"'"
                   
  CALL adzp050_get_debug_info(ls_run_cmd)
  DISPLAY cs_parameter_tag,ls_run_cmd
  
  CALL sadzp040_1_gen_csd(ls_prog_name, ls_module_name, ls_version, ls_spec_type, ls_dgenv) RETURNING lb_result
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
  END IF 

  LET lb_return = lb_result
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_parse_4fd(p_prog_name, p_module_name, p_version, p_dgenv)
DEFINE
  p_prog_name    STRING,
  p_module_name  STRING,
  p_version      STRING,
  p_dgenv        STRING 
DEFINE
  ls_prog_name    STRING,
  ls_module_name  STRING,
  ls_version      STRING,
  ls_dgenv        STRING, 
  ls_module_env   STRING,
  ls_sub_root     STRING,
  li_chdir_result STRING,
  lb_result       BOOLEAN,
  ls_message      STRING,
  ls_debug_info   STRING,
  ls_retinfo      STRING,
  ls_err_no       STRING

  LET ls_prog_name    = p_prog_name
  LET ls_module_name  = p_module_name.toLowerCase()
  LET ls_version      = p_version.Trim()
  LET ls_dgenv        = p_dgenv

  LET ls_err_no = "adz-00137"
  
  LET ls_sub_root   = "4fd"
  LET ls_module_env = os.Path.join(FGL_GETENV(p_module_name.toUpperCase()),ls_sub_root)

  CALL os.Path.chdir(ls_module_env) RETURNING li_chdir_result
  
  LET ls_message  = "Parse form (4fd) "||ls_prog_name

  LET lb_result = TRUE
  TRY
    DISPLAY "sadzp168_3 version : ",ls_version 
    LET ls_debug_info = ls_message,"\n",
                        "Call sadzp168_3 : Program Name -> ",ls_prog_name,"\n",
                        "                  Module Name  -> ",ls_module_name,"\n",
                        "                  Version      -> ",ls_version,"\n",
                        "                  DGENV        -> ",ls_dgenv    

    CALL adzp050_get_debug_info(ls_debug_info)
    DISPLAY cs_parameter_tag,ls_debug_info
    CALL sadzp168_3(ls_module_name, ls_prog_name,ls_version,ls_dgenv) RETURNING lb_result,ls_retinfo
    DISPLAY cs_message_tag,ls_retinfo
  CATCH
    LET lb_result = FALSE
  END TRY  
  
  IF NOT lb_result THEN
    DISPLAY "[",ls_err_no,"]",cl_getmsg(ls_err_no, ms_lang)
  END IF
  
  RETURN lb_result    
  
END FUNCTION

FUNCTION adzp050_generate_tab(p_prog_name,p_version,p_dgenv)
DEFINE
  p_prog_name STRING,
  p_version   STRING,
  p_dgenv     STRING
DEFINE
  ls_prog_name     STRING,
  ls_version       STRING,
  ls_dgenv         STRING,
  ls_message       STRING,
  ls_form_style    STRING,
  ls_debug_info    STRING,
  lb_result        BOOLEAN

  LET ls_prog_name = p_prog_name
  LET ls_version   = p_version
  LET ls_dgenv     = p_dgenv
  
  LET lb_result = TRUE

  LET ms_running_process = 'adzp050_generate_tab'
  
  CALL adzp050_show_message_generator()
  
  {
  #呼叫adzp030_1產出 tab 檔案 
  CALL adzp050_get_program_type(ls_prog_name) RETURNING lo_program_type.*
  
  IF lo_program_type.temp_name IS NULL THEN
    LET lb_result  = FALSE
    LET ls_message = "Error : Can't find templete define by program : ",ls_prog_name," in DZFQ_T, can't generate TAB file."
  ELSE  
  }

  LET ls_message = "Calling function ..."
  CALL adzp050_show_process_message(ls_message)
  
  LET ls_message = "CALL sadzp030_tab_gen()"
  DISPLAY cs_information_tag,ls_message
  
  LET ls_form_style = "" #2014.03.12 改為不傳遞 Form Style
  #LET ls_version = "1"
  #CALL adzp050_get_form_style(ls_prog_name,ls_version) RETURNING ls_form_style
  LET ls_debug_info = "Call sadzp030_tab_gen : Program Name -> ",ls_prog_name,"\n",
                      "                        Form Style   -> ",ls_form_style,"\n",
                      "                        Version      -> ",ls_version,"\n",
                      "                        DGENV        -> ",ls_dgenv
  DISPLAY cs_parameter_tag,ls_debug_info
  CALL sadzp030_tab_gen(ls_prog_name,ls_version,ls_form_style,ls_dgenv) RETURNING lb_result
  CALL adzp050_get_debug_info(ls_debug_info)
  
  {
  END IF
  }
  
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
    CALL sadzp000_msg_show_error(ls_message, "adz-00038", NULL, 1)
  END IF
  
  RETURN lb_result
  
END FUNCTION

FUNCTION adzp050_generate_code_4gl(p_prog_name, p_module_name,p_version,p_dgenv, p_rc3_type)
DEFINE
  p_prog_name   STRING,
  p_module_name STRING,
  p_version     STRING,
  p_dgenv       STRING,
  p_rc3_type    STRING #2015/11/09 by Hiko:r.c3第四參數的類型
DEFINE 
  ls_prog_name         STRING,
  ls_module_name       STRING,
  ls_version           STRING,
  ls_dgenv             STRING,
  ls_run_cmd           STRING,
  lb_result            BOOLEAN,
  ls_message           STRING,
  ls_parameters        STRING,
  ls_prev_working_path STRING,
  ls_curr_working_path STRING
DEFINE
  lb_return  BOOLEAN  

  LET ls_prog_name   = p_prog_name
  LET ls_module_name = p_module_name
  LET ls_version     = p_version 
  LET ls_dgenv       = p_dgenv
  
  LET ms_running_process = 'adzp050_generate_code_4gl'
  
  CALL adzp050_show_message_generator()

  LET ls_message = "Calling command ..."
  CALL adzp050_show_process_message(ls_message)
  
  CALL os.Path.pwd() RETURNING ls_prev_working_path
  LET ls_curr_working_path = os.Path.join(FGL_GETENV(ls_module_name.toUpperCase()),"4gl")
  CALL adzp050_change_working_path(ls_curr_working_path)

  #第四個參數為 0 表示全部做完編譯以下的事情.
  #第四個參數為 1 表示做完產生與組合,但不做編譯和鏈結.
  #第四個參數為 2 表示只做組合器以後的事:包含編譯和鏈結.
  #第四個參數為 3 表示只做組合器以後的事:不做編譯和鏈結. #2015/11/09 by Hiko
  LET ls_parameters = ls_prog_name," ","''"," ",ls_version," ",p_rc3_type," ",ls_dgenv
  
  LET ls_run_cmd = "r.c3"," ",ls_parameters
  CALL adzp050_get_debug_info(ls_run_cmd)
  
  LET ls_message = cs_command_tag," ",ls_run_cmd
  DISPLAY cs_information_tag,ls_message
  
  CALL cl_cmdrun_openpipe("r.c3",ls_run_cmd,TRUE) RETURNING lb_result,ls_message
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
    CALL adzp050_rev_view_logresult(ls_message)
  END IF 
    
  CALL adzp050_change_working_path(ls_prev_working_path)

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_compile_4gl(p_prog_name, p_module_name)
DEFINE
  p_prog_name   STRING,
  p_module_name STRING
DEFINE 
  ls_prog_name         STRING,
  ls_module_name       STRING,
  ls_run_cmd           STRING,
  lb_result            BOOLEAN,
  ls_message           STRING,
  ls_parameters        STRING,
  ls_prev_working_path STRING,
  ls_curr_working_path STRING
DEFINE
  lb_return  BOOLEAN  

  LET ls_prog_name   = p_prog_name
  LET ls_module_name = p_module_name
  
  LET ms_running_process = 'adzp050_compile_4gl'
  
  CALL os.Path.pwd() RETURNING ls_prev_working_path
  LET ls_curr_working_path = os.Path.join(FGL_GETENV(ls_module_name.toUpperCase()),"4gl")
  CALL adzp050_change_working_path(ls_curr_working_path)

  LET ls_parameters = ls_prog_name
  
  LET ls_run_cmd = "r.c"," ",ls_parameters
  
  LET ls_message = cs_command_tag," ",ls_run_cmd
  DISPLAY ls_message
  
  CALL cl_cmdrun_openpipe("r.c",ls_run_cmd,TRUE) RETURNING lb_result,ls_message
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
  END IF 
    
  CALL adzp050_change_working_path(ls_prev_working_path)

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_link_4gl(p_prog_name, p_module_name)
DEFINE
  p_prog_name   STRING,
  p_module_name STRING
DEFINE 
  ls_prog_name         STRING,
  ls_module_name       STRING,
  ls_run_cmd           STRING,
  lb_result            BOOLEAN,
  ls_message           STRING,
  ls_parameters        STRING,
  ls_prev_working_path STRING,
  ls_curr_working_path STRING
DEFINE
  lb_return  BOOLEAN  

  LET ls_prog_name   = p_prog_name
  LET ls_module_name = p_module_name
  
  LET ms_running_process = 'adzp050_link_4gl'
  
  CALL os.Path.pwd() RETURNING ls_prev_working_path
  LET ls_curr_working_path = os.Path.join(FGL_GETENV(ls_module_name.toUpperCase()),"4gl")
  CALL adzp050_change_working_path(ls_curr_working_path)

  LET ls_parameters = ls_prog_name
  
  LET ls_run_cmd = "r.l"," ",ls_parameters
  
  LET ls_message = cs_command_tag," ",ls_run_cmd
  DISPLAY ls_message
  
  CALL cl_cmdrun_openpipe("r.l",ls_run_cmd,TRUE) RETURNING lb_result,ls_message
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
  END IF 
    
  CALL adzp050_change_working_path(ls_prev_working_path)

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_generate_tap_file(p_prog_name,p_module_name,p_version,p_std_prog_name,p_std_version,p_spec_type,p_dgenv)
DEFINE
  p_prog_name     STRING,
  p_module_name   STRING,
  p_version       STRING,
  p_std_prog_name STRING,
  p_std_version   STRING,
  p_spec_type     STRING,
  p_dgenv         STRING
DEFINE 
  ls_prog_name     STRING,
  ls_module_name   STRING,
  ls_version       STRING,
  ls_std_prog_name STRING,
  ls_std_version   STRING,
  ls_spec_type     STRING,
  ls_dgenv         STRING,
  ls_run_cmd       STRING,
  ls_message       STRING,
  ls_topind        STRING, #190325-00039
  ls_std_module_name STRING, #170725-00043
  ls_ind_prog      STRING, #170725-00043
  ls_std_prog      STRING, #170725-00043
  lo_DZAF_T        T_DZAF_T, #170725-00043
  lb_result        BOOLEAN
DEFINE
  lb_return BOOLEAN  

  LET ls_prog_name     = p_prog_name
  LET ls_module_name   = p_module_name
  LET ls_version       = p_version
  #Begin:170517-00046
  #LET ls_std_prog_name = p_std_prog_name
  #LET ls_std_version   = p_std_version
  IF (ms_user_name = cs_topstd_user_name) THEN
     LET ls_std_prog_name = ls_prog_name
     LET ls_std_version   = ls_version
  ELSE
     LET ls_std_prog_name = p_std_prog_name
     LET ls_std_version   = p_std_version
  END IF
  #End:170517-00046
  LET ls_spec_type     = p_spec_type
  LET ls_dgenv         = p_dgenv

  LET ms_running_process = 'adzp050_generate_tap_file'
  
  CALL adzp050_show_message_designer()
  
  LET ls_message = "Running command ..."
  CALL adzp050_show_process_message(ls_message)

  #190325-00039 begin
  LET ls_topind = NULL
  IF mb_std_sub_ins_ind THEN
    LET ls_topind = NVL(ms_topind,cs_industry_type_standard) 
  END IF
  #190325-00039 end
  
  LET ls_run_cmd = "r.r adzp110 '",ls_prog_name,"' '",ls_module_name.toLowerCase(),"' '",ls_version,"' '",ls_std_prog_name,"' '",ls_std_version,"' '",ls_spec_type,"' '",ls_dgenv,"' '",ls_topind,"'" #190325-00039
  CALL adzp050_get_debug_info(ls_run_cmd)

  DISPLAY cs_message_tag,"Generate normal tap file." #170725-00043
  LET ls_message = cs_command_tag," ",ls_run_cmd
  DISPLAY ls_message
  
  CALL cl_cmdrun_openpipe("r.r adzp110",ls_run_cmd,TRUE) RETURNING lb_result,ls_message
  IF NOT lb_result THEN
    DISPLAY cs_error_tag,ls_message
    CALL adzp050_rev_view_logresult(ls_message)
  END IF 

  #170725-00043 begin
  CALL sadzp050_zip_get_ind_std_prog_contrast(ls_prog_name) RETURNING ls_ind_prog,ls_std_prog
  IF ls_ind_prog <> ls_std_prog THEN 
    CALL sadzp050_zip_get_current_version(ls_std_prog,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
    LET ls_std_prog_name   = lo_DZAF_T.DZAF001
    LET ls_std_module_name = lo_DZAF_T.DZAF006
    LET ls_std_version     = lo_DZAF_T.DZAF004
    
    LET ls_run_cmd = "r.r adzp110 '",ls_std_prog_name,"' '",ls_std_module_name.toLowerCase(),"' '",ls_std_version,"' '' '' '",ls_spec_type,"' '",ls_dgenv,"'"
    CALL adzp050_get_debug_info(ls_run_cmd)

    DISPLAY cs_message_tag,"Generate stantard tap file."
    LET ls_message = cs_command_tag,ls_run_cmd
    DISPLAY ls_message
    
    CALL cl_cmdrun_openpipe("r.r adzp110",ls_run_cmd,TRUE) RETURNING lb_result,ls_message
    IF NOT lb_result THEN
      DISPLAY cs_error_tag,ls_message
      #CALL adzp050_rev_view_logresult(ls_message)
    END IF 
  END IF
  #170725-00043 end

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_get_form_style(p_prog_name,p_ver)
DEFINE
  p_prog_name  STRING,
  p_ver        STRING 
DEFINE
  ls_prog_name  STRING,
  ls_ver        STRING, 
  ls_sql        STRING,
  ls_form_style VARCHAR(50),
  ls_return     STRING

  LET ls_prog_name = p_prog_name
  LET ls_ver       = p_ver

  #Begin:200215-00009
  LET ls_sql = "select fq.dzfq001 form_style           ",
               "  from dzfq_t fq                       ",
               " where fq.dzfq004 = '",ls_prog_name,"' ",
               "   and fq.dzfq003 = '1'                "  #'",ls_ver,"'"  #2013.12.03 修改為寫死 "1"
  #End:200215-00009
               
  PREPARE lpre_get_form_style FROM ls_sql
  DECLARE lcur_get_form_style CURSOR FOR lpre_get_form_style

  OPEN lcur_get_form_style
  FETCH lcur_get_form_style INTO ls_form_style
  CLOSE lcur_get_form_style
  
  FREE lpre_get_form_style
  FREE lcur_get_form_style  

  LET ls_return = ls_form_style
  
  RETURN ls_return
  
END FUNCTION

FUNCTION adzp050_get_program_type(p_program_name)
DEFINE
  p_program_name STRING
DEFINE
  ls_sql           STRING,
  ls_program_name  STRING,
  lo_program_type  T_PROGRAM_TYPE
DEFINE
  lo_return  T_PROGRAM_TYPE

  LET ls_program_name = p_program_name

  #取得程式樣板型態
  #Begin:200215-00009
  LET ls_sql = "select fq.dzfq003 temp_ver,               ",
               "       fq.dzfq005 temp_type,              ",
               "       fq.dzfq001 temp_name               ",
               "  from dzfq_t fq                          ",
               " where fq.dzfq004  = '",ls_program_name,"'",
               "   and fq.dzfq003  = '1'                  ",
               "   and fq.dzfqstus = 'Y'                  "
  #End:200215-00009

  PREPARE lpre_get_program_type FROM ls_sql
  DECLARE lcur_get_program_type CURSOR FOR lpre_get_program_type
  OPEN lcur_get_program_type
  FETCH lcur_get_program_type INTO lo_program_type.*
  CLOSE lcur_get_program_type
  FREE lcur_get_program_type
  FREE lpre_get_program_type

  LET lo_return.* = lo_program_type.*
  
  RETURN lo_return.*
  
END FUNCTION

FUNCTION adzp050_set_window_title(p_spec_type)
DEFINE
  p_spec_type VARCHAR(10) 
DEFINE
  ls_spec_type    STRING,
  ls_zone         STRING,
  ls_dgenv        STRING, #170307-00058
  ls_cust         STRING, #170307-00058
  ls_topind       STRING, #170307-00058
  ls_topalm       STRING, #180427-00055
  ls_erpver       STRING, #PGS-02160
  ls_form_title   STRING,
  ls_window_title STRING

  LET ls_spec_type = NVL(p_spec_type,cs_download_type_all)
  
  CALL FGL_GETENV("ZONE") RETURNING ls_zone
  CALL FGL_GETENV("DGENV") RETURNING ls_dgenv #170307-00058
  CALL FGL_GETENV("CUST") RETURNING ls_cust #170307-00058
  CALL FGL_GETENV("TOPIND") RETURNING ls_topind #170307-00058
  CALL FGL_GETENV("TOPALM") RETURNING ls_topalm #180427-00055
  LET ls_erpver = NVL(FGL_GETENV("ERPVER_ALM"),FGL_GETENV("ERPVER")) #PGS-02160

  LET ls_window_title = " [",ls_spec_type,"] ", #190116-00010
                        " [Zone : ",ls_zone,"] ",
                        " [User : ",ms_user,"] ",
                        " [DGENV : ",ls_dgenv,"] ", #170307-00058
                        " [CUST : ",ls_cust,"] ", #170307-00058
                        " [LANG : ",ms_lang,"]", #240429-00011(by 02160) 
                        " [TOPIND : ",ms_topind,"] ", #170307-00058
                        " [TOPALM : ",ls_topalm,"] ", #180427-00055                        
                        " [ERPVER : ",ls_erpver,"] " #PGS-02160               
  
  CALL ui.Interface.getText() RETURNING ls_form_title
  LET ls_form_title = ls_form_title,ls_window_title
  
  CALL FGL_SETTITLE(ls_form_title)

END FUNCTION

FUNCTION adzp050_start_spec_designer(ps_program,ps_ext_name)
DEFINE
  ps_program  STRING,
  ps_ext_name STRING
DEFINE 
  ls_path   STRING, 
  li_result INTEGER
  
  LET ls_path = "\"",cs_default_client_path,ps_program,".",ps_ext_name,"\""
  #DISPLAY "ls_path:",ls_path
  CALL ui.Interface.frontCall("standard", "execute", [ls_path,1], [li_result])
  
END FUNCTION

FUNCTION adzp050_get_download_file_counts()
DEFINE
  ls_sql         STRING,
  ls_file_counts VARCHAR(10), 
  li_return      INTEGER

  #Begin:200215-00009
  LET ls_sql = "select ej.dzej005  filecounts            ",
               "  from dzej_t ej                         ",
               " where ej.dzej001 = 'adzp050_parameters' ",
               "   and ej.dzej003 = 'Program'            ",
               "   and ej.dzej004 = 'FileCounts'         "
  #End:200215-00009
                              
  PREPARE lpre_get_download_file_counts FROM ls_sql
  DECLARE lcur_get_download_file_counts CURSOR FOR lpre_get_download_file_counts

  OPEN lcur_get_download_file_counts
  FETCH lcur_get_download_file_counts INTO ls_file_counts
  CLOSE lcur_get_download_file_counts
  
  FREE lpre_get_download_file_counts
  FREE lcur_get_download_file_counts  

  LET li_return = NVL(ls_file_counts,"0")
  
  RETURN li_return
  
END FUNCTION

FUNCTION adzp050_get_4fd_exists(p_prog_name,p_module_name)
DEFINE 
  p_prog_name   STRING,
  p_module_name STRING
DEFINE
  ls_prog_name   STRING,
  ls_module_name STRING,
  ls_module_path STRING,
  ls_4fd_path    STRING,
  ls_4fd_name    STRING,
  lb_exist_4fd   BOOLEAN
DEFINE
  lb_return BOOLEAN  
  
  LET ls_prog_name   = p_prog_name
  LET ls_module_name = p_module_name

  LET ls_module_path = FGL_GETENV(ls_module_name)
  LET ls_4fd_path    = os.Path.join(ls_module_path,"4fd")
  LET ls_4fd_name    = os.Path.join(ls_4fd_path,ls_prog_name||".4fd")

  CALL os.Path.exists(ls_4fd_name) RETURNING lb_exist_4fd

  LET lb_return = lb_exist_4fd

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_check_dzaq_if_exist(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  lb_return     BOOLEAN,
  ls_sql        STRING,
  li_rec_count  INTEGER,
  lv_dzaq010    VARCHAR(5)

  LET ls_prog_name = p_prog_name

  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from dzaq_t aq                       ",
               " where aq.dzaq001 = '",ls_prog_name,"' "
  #End:200215-00009
 
  PREPARE lpre_check_dzaq_if_exist FROM ls_sql
  DECLARE lcur_check_dzaq_if_exist CURSOR FOR lpre_check_dzaq_if_exist
  OPEN lcur_check_dzaq_if_exist
  FETCH lcur_check_dzaq_if_exist INTO li_rec_count
  CLOSE lcur_check_dzaq_if_exist
  FREE lcur_check_dzaq_if_exist
  FREE lpre_check_dzaq_if_exist

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_check_dzaq_if_synced(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  lb_return     BOOLEAN,
  ls_sql        STRING,
  lv_dzaq010    VARCHAR(5)

  LET ls_prog_name = p_prog_name

  #取得資料
  #Begin:200215-00009
  LET ls_sql = "select coalesce(aq.dzaq010,'N') dzaq010 ",
               "  from dzaq_t aq                        ",
               " where aq.dzaq001 = '",ls_prog_name,"'  "
  #End:200215-00009
 
  PREPARE lpre_check_dzaq_if_synced FROM ls_sql
  DECLARE lcur_check_dzaq_if_synced CURSOR FOR lpre_check_dzaq_if_synced
  OPEN lcur_check_dzaq_if_synced
  FETCH lcur_check_dzaq_if_synced INTO lv_dzaq010
  CLOSE lcur_check_dzaq_if_synced
  FREE lcur_check_dzaq_if_synced
  FREE lpre_check_dzaq_if_synced

  IF (lv_dzaq010 IS NOT NULL) AND (lv_dzaq010 = "N") THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF
  
  RETURN lb_return
  
END FUNCTION

-- VER1_FLAG begin
FUNCTION adzp050_check_dzsa_if_exist(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  lb_return     BOOLEAN,
  ls_sql        STRING,
  li_rec_count  INTEGER

  LET ls_prog_name = p_prog_name

  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from dzsa_t sa                       ",
               " where sa.dzsa001 = '",ls_prog_name,"' "
  #End:200215-00009
 
  PREPARE lpre_check_dzsa_if_exist FROM ls_sql
  DECLARE lcur_check_dzsa_if_exist CURSOR FOR lpre_check_dzsa_if_exist
  OPEN lcur_check_dzsa_if_exist
  FETCH lcur_check_dzsa_if_exist INTO li_rec_count
  CLOSE lcur_check_dzsa_if_exist
  FREE lcur_check_dzsa_if_exist
  FREE lpre_check_dzsa_if_exist

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_check_dzpa_if_exist(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  lb_return     BOOLEAN,
  ls_sql        STRING,
  li_rec_count  INTEGER

  LET ls_prog_name = p_prog_name

  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from dzpa_t pa                       ",
               " where pa.dzpa001 = '",ls_prog_name,"' "
  #End:200215-00009
 
  PREPARE lpre_check_dzpa_if_exist FROM ls_sql
  DECLARE lcur_check_dzpa_if_exist CURSOR FOR lpre_check_dzpa_if_exist
  OPEN lcur_check_dzpa_if_exist
  FETCH lcur_check_dzpa_if_exist INTO li_rec_count
  CLOSE lcur_check_dzpa_if_exist
  FREE lcur_check_dzpa_if_exist
  FREE lpre_check_dzpa_if_exist

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF
  
  RETURN lb_return
  
END FUNCTION
-- VER1_FLAG end

FUNCTION adzp050_check_dzba_if_exist(p_prog_name,p_version,p_dgenv)
DEFINE
  p_prog_name  STRING,
  p_version    STRING,
  p_dgenv      STRING
DEFINE
  ls_prog_name  STRING,
  ls_version    STRING,
  ls_dgenv      STRING,
  lb_return     BOOLEAN,
  ls_sql        STRING,
  li_rec_count  INTEGER

  LET ls_prog_name = p_prog_name.trim()
  LET ls_version   = p_version.trim()
  LET ls_dgenv     = p_dgenv.trim()
  
  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from dzba_t ba                       ",
               " where ba.dzba001 = '",ls_prog_name,"' ",
               "   and ba.dzba002 = ",ls_version,"     ",
               "   and ba.dzba010 = '",ls_dgenv,"'     "
  #End:200215-00009
 
  PREPARE lpre_check_dzba_if_exist FROM ls_sql
  DECLARE lcur_check_dzba_if_exist CURSOR FOR lpre_check_dzba_if_exist
  OPEN lcur_check_dzba_if_exist
  FETCH lcur_check_dzba_if_exist INTO li_rec_count
  CLOSE lcur_check_dzba_if_exist
  FREE lcur_check_dzba_if_exist
  FREE lpre_check_dzba_if_exist

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_change_working_path(p_working_path)
DEFINE
  p_working_path STRING
DEFINE
  ls_curr_working_path STRING,
  ls_pwd               STRING,
  ls_status            STRING,
  li_chdir_status      INTEGER
  
  LET ls_curr_working_path = p_working_path
  LET ls_status = ""
  
  CALL os.Path.chdir(ls_curr_working_path) RETURNING li_chdir_status
  CASE
    WHEN li_chdir_status = 0
      LET ls_status = "FAULT"
    WHEN li_chdir_status = 1
      LET ls_status = "SUCCESS" 
    OTHERWISE
      LET ls_status = ""
  END CASE
  
  DISPLAY cs_information_tag,"Changing path to : ",ls_curr_working_path," --> ",ls_status
  CALL os.Path.pwd() RETURNING ls_pwd
  DISPLAY cs_information_tag,"Current working path : ",ls_pwd
  
END FUNCTION

FUNCTION adzp050_set_progress(p_progress,p_rec_cnt,p_DIALOG)
DEFINE 
  p_progress INTEGER,
  p_rec_cnt  INTEGER,
  p_DIALOG   ui.Dialog
DEFINE 
  li_progress     INTEGER,
  li_scr_line     INTEGER,
  li_rec_cnt      INTEGER

  LET li_progress = p_progress
  LET li_rec_cnt  = p_rec_cnt

  CALL p_DIALOG.setCurrentRow("sr_proglist", li_rec_cnt)
  CALL ui.Interface.refresh()
  CALL SCR_LINE() RETURNING li_scr_line 
  #DISPLAY "li_rec_cnt : ",li_rec_cnt
  #DISPLAY "li_scr_line : ",li_scr_line
  LET m_prog_list[li_rec_cnt].progress = li_progress
  DISPLAY li_progress TO sr_proglist[li_rec_cnt].lbl_progress
  DISPLAY li_progress TO formonly.pgb_main #161004-00011
  CALL ui.Interface.refresh()
  
END FUNCTION 

FUNCTION adzp050_set_alm_progress(p_progress,p_rec_cnt,p_DIALOG)
DEFINE 
  p_progress INTEGER,
  p_rec_cnt  INTEGER,
  p_DIALOG   ui.Dialog
DEFINE 
  li_progress     INTEGER,
  li_scr_line     INTEGER,
  li_rec_cnt      INTEGER

  LET li_progress = p_progress
  LET li_rec_cnt  = p_rec_cnt

  CALL p_DIALOG.setCurrentRow("sr_demand_list", li_rec_cnt)
  CALL ui.Interface.refresh()
  CALL SCR_LINE() RETURNING li_scr_line 
  #DISPLAY "li_rec_cnt : ",li_rec_cnt
  #DISPLAY "li_scr_line : ",li_scr_line
  LET m_demand_list[li_rec_cnt].progress = li_progress
  DISPLAY li_progress TO sr_demand_list[li_rec_cnt].lbl_alm_progress
  DISPLAY li_progress TO formonly.pgb_main #161004-00011
  CALL ui.Interface.refresh()
  
END FUNCTION 

FUNCTION adzp050_get_cond_with_escape(p_value)
DEFINE
  p_value STRING
DEFINE
  lo_str_buf base.StringBuffer, 
  ls_value   STRING
DEFINE
  ls_return     STRING,
  ls_rtn_escape STRING 
  
  LET ls_value = p_value.trim()

  LET lo_str_buf = base.StringBuffer.create()
  CALL lo_str_buf.append(ls_value)

  IF lo_str_buf.getIndexOf("_",1) > 0 THEN
    CALL lo_str_buf.replace("_","\\_",0)
    LET ls_return     = lo_str_buf.toString()
    LET ls_rtn_escape = "ESCAPE '\\'"
  ELSE
    LET ls_return     = ls_value
    LET ls_rtn_escape = ""
  END IF

  RETURN ls_return, ls_rtn_escape

END FUNCTION

FUNCTION adzp050_set_alm_element_visible(p_DIALOG)
DEFINE
  p_DIALOG ui.Dialog
DEFINE
  lo_curr_window ui.Window,
  lo_curr_form   ui.Form,
  lb_visible     BOOLEAN

  LET lb_visible = IIF(ms_erpalm == "N",TRUE,FALSE)

  LET lo_curr_window = ui.Window.getCurrent()
  LET lo_curr_form   = lo_curr_window.getForm()

  CALL lo_curr_form.setElementHidden("formonly.chk_view_mergeable",NOT mb_customize)
  
  --CALL lo_curr_form.setElementHidden("grd_alm",lb_visible)
  --CALL lo_curr_form.setElementHidden("tbl_alm",lb_visible)
  --CALL lo_curr_form.setElementHidden("btn_check_in",NOT lb_visible) -- 待 ALM 完工後解除
  
END FUNCTION 

#SIMPLE -s
FUNCTION adzp050_set_simple_visible(p_form, p_flag)
DEFINE
  p_form ui.Form,
  p_flag BOOLEAN #ITM
DEFINE
  lb_hidden      BOOLEAN
  
  IF ms_download_type<>cs_download_type_spec THEN #不是規格就不做.
    RETURN
  END IF

  #LET lb_hidden = IIF(p_flag == "Y",TRUE,FALSE)
  LET lb_hidden = p_flag #ITM
  
  #連續簽出的功能,不能隱藏.
  #CALL p_form.setElementHidden("btn_request",lb_hidden) #隱藏:需求單功能
  #CALL p_form.setElementHidden("formonly.ed_request_head",lb_hidden) #隱藏:需求單-單號
  #CALL p_form.setElementHidden("formonly.ed_request_tail",lb_hidden) #隱藏:需求單-項次

  CALL p_form.setElementHidden("formonly.chk_view_checkout",lb_hidden) #隱藏:顯示所有簽出程式
  CALL p_form.setElementHidden("formonly.chk_view_std_to_cust",lb_hidden) #隱藏:只顯示標準轉客製程式
  CALL p_form.setElementHidden("formonly.chk_modulefolder",lb_hidden) #隱藏:下載至模組資料夾
  CALL p_form.setElementHidden("formonly.chk_turn_freestyle",lb_hidden) #隱藏:僅顯示free stlyle的程式清單
  CALL p_form.setElementHidden("formonly.chk_unlock_session",lb_hidden) #隱藏:僅顯示解開section的程式清單
  CALL p_form.setElementHidden("formonly.chk_view_mergeable",lb_hidden) #隱藏:僅顯示解開section的程式清單

  CALL p_form.setElementHidden("btn_batch_check_out",lb_hidden) #隱藏:批次簽出入及下載
  CALL p_form.setElementHidden("btn_release",lb_hidden) #隱藏:釋出
END FUNCTION 
#SIMPLE -e

FUNCTION adzp050_set_debug_mode(p_enable)
DEFINE
  p_enable BOOLEAN
DEFINE
  lo_curr_window ui.Window,
  lo_curr_form   ui.Form,
  lb_visible     BOOLEAN

  LET lb_visible = NOT p_enable

  LET mb_debug = p_enable

  LET lo_curr_window = ui.Window.getCurrent()
  LET lo_curr_form   = lo_curr_window.getForm()
  
  CALL lo_curr_form.setFieldHidden("lbl_get_last_version",lb_visible)
  CALL lo_curr_form.setFieldHidden("chk_enable_alm",lb_visible)
  CALL lo_curr_form.setFieldHidden("chk_enable_customize",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_sd_rw",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_pg_rw",lb_visible)
  #CALL lo_curr_form.setFieldHidden("lbl_merge_code",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_gzzb003",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_origin_sd_ver",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_origin_pg_ver",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_origin_module",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_origin_spec_type",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_origin_identity",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_identity",lb_visible)
  CALL lo_curr_form.setFieldHidden("cust_module_name",lb_visible)

  CALL lo_curr_form.setFieldHidden("lbl_alm_sd_rw",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_pg_rw",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_gzzb003",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_identity",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_origin_module",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_origin_spec_type",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_origin_sd_ver",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_origin_pg_ver",lb_visible)
  CALL lo_curr_form.setFieldHidden("lbl_alm_origin_identity",lb_visible)
  
  CALL lo_curr_form.setFieldHidden("dzlm012",lb_visible)
  CALL lo_curr_form.setFieldHidden("dzlm013",lb_visible)
  CALL lo_curr_form.setFieldHidden("dzlm014",lb_visible)
  CALL lo_curr_form.setFieldHidden("dzlm015",lb_visible)
  CALL lo_curr_form.setFieldHidden("dzlm018",lb_visible)
  CALL lo_curr_form.setFieldHidden("dzlm019",lb_visible)
  CALL lo_curr_form.setFieldHidden("dzlm020",lb_visible)
  CALL lo_curr_form.setFieldHidden("dzlm021",lb_visible)
  
END FUNCTION 

FUNCTION adzp050_set_customize_visible(p_customize)
DEFINE
  p_customize BOOLEAN
DEFINE
  lo_curr_window ui.Window,
  lo_curr_form   ui.Form,
  lb_hidden      BOOLEAN

  LET lb_hidden = NOT p_customize

  LET lo_curr_window = ui.Window.getCurrent()
  LET lo_curr_form   = lo_curr_window.getForm()
  
  CALL lo_curr_form.setFieldHidden("lbl_org_merge_code",lb_hidden)
  CALL lo_curr_form.setFieldHidden("lbl_alm_merge_code",lb_hidden)

  IF (ms_topind= cs_industry_type_standard) THEN 
    CALL lo_curr_form.setFieldHidden("lbl_org_sync_code",TRUE)
    CALL lo_curr_form.setFieldHidden("lbl_alm_sync_code",TRUE)
  ELSE 
    CALL lo_curr_form.setFieldHidden("lbl_org_sync_code",NOT lb_hidden)
    CALL lo_curr_form.setFieldHidden("lbl_alm_sync_code",NOT lb_hidden)
  END IF  
  
END FUNCTION 

FUNCTION adzp050_get_debug_info(p_info)
DEFINE
  p_info STRING 
  
  IF mb_debug THEN
    DISPLAY "[Debug] ",p_info
    LET ms_debug_message = ms_debug_message,p_info,"\n"
  END IF   
  
END FUNCTION 

FUNCTION adzp050_show_debug_info()
  IF mb_debug THEN
    DISPLAY "[ Debug messages ] ","\n",ms_debug_message
    LET ms_debug_message = ""
  END IF   
END FUNCTION 

FUNCTION adzp050_show_message_designer()
DEFINE
  lo_curr_time DATETIME YEAR TO SECOND

  LET lo_curr_time = cl_get_current()
  
  DISPLAY "[",lo_curr_time,"]",cs_message_half_separator,cs_message_designer,cs_message_half_separator
  
END FUNCTION

FUNCTION adzp050_show_process_message(p_message)
DEFINE
  p_message STRING
DEFINE
  lo_curr_time DATETIME YEAR TO SECOND

  LET lo_curr_time = cl_get_current()
  
  DISPLAY "[",lo_curr_time,"]",p_message
  
END FUNCTION

FUNCTION adzp050_show_message_generator()
DEFINE
  lo_curr_time DATETIME YEAR TO SECOND

  LET lo_curr_time = cl_get_current()
  
  DISPLAY "[",lo_curr_time,"]",cs_message_half_separator,cs_message_generator,cs_message_half_separator
  
END FUNCTION

FUNCTION sadzp50_get_download_match_type(p_download_type)
DEFINE
  p_download_type STRING
DEFINE
  ls_return STRING  

  CASE 
    WHEN (p_download_type = "SPEC") 
      LET ls_return = cs_ver_type_sd
    WHEN (p_download_type = "CODE" OR 
          p_download_type = "4RP" OR 
          p_download_type = "XRP") #230109-00005#1 
      LET ls_return = cs_ver_type_pr
  END CASE
  
  RETURN ls_return
  
END FUNCTION 

FUNCTION adzp050_trim(p_string)
DEFINE
  p_string STRING 

  RETURN p_string.trim()

END FUNCTION 

FUNCTION adzp050_refill_combobox(p_customize,p_lang)
DEFINE
  p_customize BOOLEAN,
  p_lang      STRING
DEFINE
  lb_customize BOOLEAN,
  ls_lang      STRING,
  ls_sql       STRING,
  ls_customize_sql STRING

  LET lb_customize = p_customize
  LET ls_lang = p_lang

  IF (lb_customize) OR (ms_user_name = cs_topstd_user_name) THEN
    #Begin:200215-00009
    LET ls_customize_sql = "union all                                          ",
                           "select zj.gzzj001                     module_name  ",
                          #"       ZJ.GZZJ001||'. '||ZOL.GZZOL003 MODULE_DESC  ", #170504-00039:移除選項說明
                           "  from gzzj_t zj                                   ",
                          #"  LEFT OUTER JOIN GZZOL_T ZOL                      ",
                          #"               ON ZOL.GZZOL001 = ZJ.GZZJ003        ",
                          #"              AND ZOL.GZZOL002 = '",ls_lang,"'     ",
                           " where not exists (                                ",
                           "                    select 1                       ",
                           "                      from gzzo_t zo               ",
                           "                     where zo.gzzo001 = zj.gzzj001 ",
                           "                  )                                ",
                           "   and zj.gzzj003 not in (",ms_exclude_module,")   " 
    #End:200215-00009
  ELSE
    LET ls_customize_sql = ""
  END IF 
  
  #Begin:200215-00009
  LET ls_sql = "select zo.gzzo001                     module_name  ",
              #"       ZO.GZZO001||'. '||ZOL.GZZOL003 MODULE_DESC  ", #170504-00039:移除選項說明
               "  from gzzo_t zo                                   ",
              #"  LEFT OUTER JOIN GZZOL_T ZOL                      ",
              #"               ON ZOL.GZZOL001 = ZO.GZZO001        ",
              #"              AND ZOL.GZZOL002 = '",ls_lang,"'     ",
               " where zo.gzzo001 not in (",ms_exclude_module,")   ",
               ls_customize_sql,
               " order by 1                                        "
  #End:200215-00009

  CALL adzp050_find_and_fill_combobox("formonly.cb_downloadmodule",ls_sql)

  #180704-00026 begin  
  #Begin:200215-00009
  &ifdef is_msv
  LET ls_sql = "select gzcb002                 spec_type,  ",
               "       gzcb002+'. '+gzcbl004   spec_name   ",
               "  from gzcb_t cb                           ",
               "  left outer join gzcbl_t                  ",
               "               on gzcb001  = gzcbl001      ",
               "              and gzcb002  = gzcbl002      ",
               "              and gzcbl003 = '",ls_lang,"' ",
               " where cb.gzcb001 = 114                    "
              #"   AND CB.GZCB002 <> 'T'                   " #170517-00046
  &else
  #End:200215-00009
  &ifdef is_pgs
  LET ls_sql = "select gzcb002                 spec_type,  ",
               "       gzcb002||'. '||gzcbl004 spec_name   ",
               "  from gzcb_t cb                           ",
               "  left outer join gzcbl_t                  ",
               "               on gzcb001  = gzcbl001      ",
               "              and gzcb002  = gzcbl002      ",
               "              and gzcbl003 = '",ls_lang,"' ",
               " where cb.gzcb001 = 114                    "
              #"   AND CB.GZCB002 <> 'T'                   " #170517-00046
  &else
  LET ls_sql = "SELECT GZCB002                 SPEC_TYPE,  ",
               "       GZCB002||'. '||GZCBL004 SPEC_NAME   ",
               "  FROM GZCB_T CB                           ",
               "  LEFT OUTER JOIN GZCBL_T                  ",
               "               ON GZCB001  = GZCBL001      ",
               "              AND GZCB002  = GZCBL002      ",
               "              AND GZCBL003 = '",ls_lang,"' ",
               " WHERE CB.GZCB001 = 114                    "
              #"   AND CB.GZCB002 <> 'T'                   " #170517-00046
  &endif
  &endif
  #200215-00009
  #180704-00026 end  
              
  #Begin:170517-00046
  IF ms_download_type=cs_download_type_code THEN
     LET ls_sql = ls_sql," and cb.gzcb002 not in ('T','F')"    #200215-00009
  ELSE
     LET ls_sql = ls_sql," and cb.gzcb002 <> 'T'"    #200215-00009
  END IF
  #End:170517-00046

  #SPEC_MSFQ -s
  IF ms_download_type=cs_download_type_spec THEN
    IF mb_show_simple_chk THEN
      LET ls_sql = ls_sql," and cb.gzcb002 in ('M','S')"
    END IF
  END IF
  #SPEC_MSFQ -e

  CALL adzp050_find_and_fill_combobox("formonly.cb_spec_type",ls_sql)
  
  #Begin:200215-00009
  LET ls_sql = "select gzcb002                 spec_type   ",
              #"       GZCB002||'. '||GZCBL004 SPEC_NAME   ", #170504-00039:移除選項說明
               "  from gzcb_t cb                           ",
              #"  LEFT OUTER JOIN GZCBL_T                  ",
              #"               ON GZCB001  = GZCBL001      ",
              #"              AND GZCB002  = GZCBL002      ",
              #"              AND GZCBL003 = '",ls_lang,"' ",
               " where cb.gzcb001 = 114                    "
              #"   AND CB.GZCB002 <> 'T'                   " #170517-00046
  #End:200215-00009
  #Begin:170517-00046
  IF ms_download_type=cs_download_type_code THEN
     LET ls_sql = ls_sql," and cb.gzcb002 not in ('T','F')"    #200215-00009
  ELSE
     LET ls_sql = ls_sql," and cb.gzcb002 <> 'T'"    #200215-00009
  END IF
  #End:170517-00046

  #SPEC_MSFQ -s
  IF ms_download_type=cs_download_type_spec THEN
    IF mb_show_simple_chk THEN
      LET ls_sql = ls_sql," and cb.gzcb002 in ('M','S')"
    END IF
  END IF
  #SPEC_MSFQ -e

  CALL adzp050_find_and_fill_combobox("formonly.lbl_spec_type",ls_sql)
  CALL adzp050_find_and_fill_combobox("formonly.lbl_alm_spec_type",ls_sql)

  
END FUNCTION 

FUNCTION adzp050_set_virtual_view()

  #Begin:200215-00009
  LET ms_dzaf_t_o_view = " select zb.*, osaf.*, ocaf.*                                                                                                    ",
                         "   from (                                                                                                                       ", 
                         "          select zbo.gzzb001,zbo.gzzb002,zbo.gzzb003                                                                            ", #170802-00027 begin
                         "            from gzzb_t zbo                                                                                                     ",
                         "           where zbo.gzzb001 <> zbo.gzzb003                                                                                     ",
                         "             and not exists (                                                                                                   ",
                         "                              select 1                                                                                          ",
                         "                                from dzas_t aso                                                                                 ",
                         "                               where zbo.gzzb001 = aso.dzas001                                                                  ",
                         "                            )                                                                                                   ",
                         "          union                                                                                                                 ",
                         "          select aso.dzas001 gzzb001,aso.dzas002 gzzb002,aso.dzas003 gzzb003                                                    ",
                         "            from dzas_t aso                                                                                                     ",
                         "           where aso.dzas001 <> aso.dzas003                                                                                     ",
                         "             and aso.dzas004 in ('B','S','F','Q')                                                                               ", #170802-00027 end
                         "        ) zb                                                                                                                    ",
                         "   left outer join (                                                                                                            ",
                         "                     select af.dzaf001 sdzaf001,af.dzaf002 sdzaf002,af.dzaf003 sdzaf003,af.dzaf004 sdzaf004,af.dzaf005 sdzaf005,",
                         "                            af.dzaf006 sdzaf006,af.dzaf007 sdzaf007,af.dzaf008 sdzaf008,af.dzaf009 sdzaf009,af.dzaf010 sdzaf010 ",
                         "                       from dzaf_t af                                                                                           ",
                         "                      where af.dzaf002 =                                                                                        ",
                         "                            (                                                                                                   ",
                         "                             select max(coalesce(afm.dzaf002,0)) max_ver                                                        ",
                         "                               from dzaf_t afm                                                                                  ",
                         "                              where afm.dzaf001 = af.dzaf001                                                                    ",
                         "                                and afm.dzaf005 = af.dzaf005                                                                    ",
                         --"                                and afm.dzaf007 = af.dzaf007                                                                    ",
                         --"                                and afm.dzaf008 = af.dzaf008                                                                    ",
                         "                                and afm.dzaf010 = af.dzaf010                                                                    ",
                         "                            )                                                                                                   ",
                         "                        and af.dzaf010 = '",cs_dgenv_standard,"'                                                                ",
                         "                   ) osaf                                                                                                       ",
                         "     on osaf.sdzaf001 = zb.gzzb003                                                                                              ",
                         "   left outer join (                                                                                                            ",
                         "                     select af.dzaf001 cdzaf001,af.dzaf002 cdzaf002,af.dzaf003 cdzaf003,af.dzaf004 cdzaf004,af.dzaf005 cdzaf005,",
                         "                            af.dzaf006 cdzaf006,af.dzaf007 cdzaf007,af.dzaf008 cdzaf008,af.dzaf009 cdzaf009,af.dzaf010 cdzaf010 ",
                         "                       from dzaf_t af                                                                                           ",
                         "                      where af.dzaf002 =                                                                                        ",
                         "                            (                                                                                                   ",
                         "                             select max(coalesce(afm.dzaf002,0)) max_ver                                                        ",
                         "                               from dzaf_t afm                                                                                  ",
                         "                              where afm.dzaf001 = af.dzaf001                                                                    ",
                         "                                and afm.dzaf005 = af.dzaf005                                                                    ",
                         --"                                and afm.dzaf007 = af.dzaf007                                                                    ",
                         --"                                and afm.dzaf008 = af.dzaf008                                                                    ",
                         "                                and afm.dzaf010 = af.dzaf010                                                                    ",
                         "                            )                                                                                                   ",
                         "                        and af.dzaf010 = '",cs_dgenv_customize,"'                                                               ",
                         "                   ) ocaf                                                                                                       ",
                         "     on ocaf.cdzaf001 = zb.gzzb003                                                                                              "
                       
  LET ms_dzaf_t_s_view = " select af.dzaf001 sdzaf001,af.dzaf002 sdzaf002,af.dzaf003 sdzaf003,af.dzaf004 sdzaf004,af.dzaf005 sdzaf005, ",
                         "        af.dzaf006 sdzaf006,af.dzaf007 sdzaf007,af.dzaf008 sdzaf008,af.dzaf009 sdzaf009,af.dzaf010 sdzaf010  ",
                         "   from dzaf_t af                                                                                            ",
                         "  where af.dzaf002 =                                                                                         ",
                         "        (                                                                                                    ",
                         "         select max(coalesce(afm.dzaf002,0)) max_ver                                                         ",
                         "           from dzaf_t afm                                                                                   ",
                         "          where afm.dzaf001 = af.dzaf001                                                                     ",
                         "            and afm.dzaf005 = af.dzaf005                                                                     ",
                         --"            and afm.dzaf007 = af.dzaf007                                                                   ",
                         --"            and afm.dzaf008 = af.dzaf008                                                                   ",
                         "            and afm.dzaf010 = af.dzaf010                                                                     ",
                         "        )                                                                                                    ",
                         "    and af.dzaf010 = '",cs_dgenv_standard,"'                                                                 "
                         
  LET ms_dzaf_t_c_view = " select af.dzaf001 cdzaf001,af.dzaf002 cdzaf002,af.dzaf003 cdzaf003,af.dzaf004 cdzaf004,af.dzaf005 cdzaf005, ",
                         "        af.dzaf006 cdzaf006,af.dzaf007 cdzaf007,af.dzaf008 cdzaf008,af.dzaf009 cdzaf009,af.dzaf010 cdzaf010  ",
                         "   from dzaf_t af                                                                                            ",
                         "  where af.dzaf002 =                                                                                         ",
                         "        (                                                                                                    ",
                         "         select max(coalesce(afm.dzaf002,0)) max_ver                                                         ",
                         "           from dzaf_t afm                                                                                   ",
                         "          where afm.dzaf001 = af.dzaf001                                                                     ",
                         "            and afm.dzaf005 = af.dzaf005                                                                     ",
                         --"            and afm.dzaf007 = af.dzaf007                                                                     ",
                         --"            and afm.dzaf008 = af.dzaf008                                                                     ",
                         "            and afm.dzaf010 = af.dzaf010                                                                     ",
                         "        )                                                                                                    ",
                         "    and af.dzaf010 = '",cs_dgenv_customize,"'                                                                " 

  LET ms_gzzj_t_view = " select *                                            ",
                       "   from gzzj_t zj                                    ",
                       "  where not exists (                                 ",
                       "                     select 1                        ",
                       "                       from gzzo_t zo                ",
                       "                      where zo.gzzo001 = zj.gzzj001  ",
                       "                   )                                 ",
                       "    and zj.gzzj001 <> zj.gzzj003                     " 

  #170504-00039 begin                         
  LET ms_program_list = "select *                                                                  ",
                        "  from (                                                                  ",
                        "        select za.gzza003   mod_name,                                     ",
                        "               za.gzza001   prog_name,                                    ",
                        "               'M'          prog_type,                                    ",
                        "               za.gzza011   cust_type,                                    ",
                        "               za.gzza015   ind_type,                                     ",
                        "               zal.gzzal003 prog_desc                                     ",
                        "          from gzza_t za                                                  ",
                        "          left outer join gzzal_t zal on zal.gzzal001 = za.gzza001        ",
                        "                                     and zal.gzzal002 = '",ms_lang,"'     ",
                        "         where 1=1                                                        ",
                        "           and za.gzza003 not in (",ms_exclude_module,")                  ",         
                        "           and coalesce(za.gzza016,'Y') = 'Y'                             ",
                        "           and za.gzza002 <> 'S'                                          ",
                        "           and coalesce(za.gzzastus,'Y') = 'Y'                            ", #180913-00035 
                        "        union                                                             ",
                        "        select de.gzde002    mod_name,                                    ",
                        "               de.gzde001    prog_name,                                   ",
                        "               de.gzde003    prog_type,                                   ",
                        "               de.gzde008    cust_type,                                   ",
                        "               de.gzde009    ind_type,                                    ",
                        "               del.gzdel003  prog_desc                                    ",
                        "          from gzde_t de                                                  ",
                        "          left outer join gzdel_t del on del.gzdel001 = de.gzde001        ",
                        "                                     and del.gzdel002 = '",ms_lang,"'     ",
                        "         where 1=1                                                        ",
                        "           and coalesce(de.gzde007,'Y') = 'Y'                             ",
                        "           and de.gzde002 not in (",ms_exclude_module,")                  ",         
                        "           and coalesce(de.gzdestus,'Y') = 'Y'                            ", #180913-00035 
                        "        union                                                             ",
                        "        select de.gzde002   mod_name,                                     ",
                        "               zdf.gzdf002  prog_name,                                    ",
                        "               'F'          prog_type,                                    ",
                        "               zdf.gzdf003  cust_type,                                    ",
                        "               de.gzde009   ind_type,                                     ",
                        "               dfl.gzdfl003 prog_desc                                     ",
                        "         from gzdf_t zdf                                                  ",
                        "        inner join gzde_t de on de.gzde001 = zdf.gzdf001                  ",
                        "                            and de.gzde002 not in (",ms_exclude_module,") ",
                        "                            and coalesce(de.gzdestus,'Y') = 'Y'           ", #180913-00035         
                        "         left outer join gzdfl_t dfl on dfl.gzdfl001 = zdf.gzdf002        ",
                        "                                    and dfl.gzdfl002 = '",ms_lang,"'      ",
                        "        union                                                             ",
                        "        select za.gzza003   mod_name,                                     ",
                        "               zdf.gzdf002  prog_name,                                    ",
                        "               'F'          prog_type,                                    ",
                        "               zdf.gzdf003  cust_type,                                    ",
                        "               za.gzza015   ind_type,                                     ",
                        "               dfl.gzdfl003 prog_desc                                     ",
                        "         from gzdf_t zdf                                                  ",
                        "        inner join gzza_t za on za.gzza001 = zdf.gzdf001                  ",
                        "                            and za.gzza003 not in (",ms_exclude_module,") ",         
                        "                            and coalesce(za.gzzastus,'Y') = 'Y'           ", #180913-00035         
                        "         left outer join gzdfl_t dfl on dfl.gzdfl001 = zdf.gzdf002        ",
                        "                                    and dfl.gzdfl002 = '",ms_lang,"'      ",
                        "        union                                                             ",
                        "        select ja.gzja002    mod_name,                                    ",
                        "               ja.gzja001    prog_name,                                   ",
                        "               'Z'           prog_type,                                   ",
                        "               ja.gzja005    cust_type,                                   ",
                        "               ja.gzja006    ind_type,                                    ",
                        "               jal.gzjal003  prog_desc                                    ",
                        "        from gzja_t ja                                                    ",
                        "        left outer join gzjal_t jal on jal.gzjal001 = ja.gzja001          ",
                        "                                   and jal.gzjal002 = '",ms_lang,"'       ",
                        "        where ja.gzja002 not in (",ms_exclude_module,")                   ",         
                        "          and coalesce(ja.gzjastus,'Y') = 'Y'                             ", #180913-00035         
                        "        union                                                             ",
                        #"        select decode(dzca002,'c','CQRY','QRY') mod_name,                 ",
                        "         select case dzca002 when 'c' then 'CQRY' else 'QRY' end mod_name,",
                        "               dzca001                          prog_name,                ",
                        "               'Q'                              prog_type,                ",
                        "               dzca002                          cust_type,                ",
                        "               dzca007                          ind_type,                 ",
                        "               cal.dzcal003                     prog_desc                 ",
                        "          from dzca_t zca                                                 ",
                        "          left outer join dzcal_t cal on cal.dzcal001 = zca.dzca001       ",
                        "                                     and cal.dzcal002 = '",ms_lang,"'     ",
                        "         where zca.dzca006 = 'Y'                                          ",
                        "           and coalesce(zca.dzcastus,'Y') = 'Y'                           ", #180913-00035         
                        "       ) pl                                                               ",
                        " where 1=1                                                                "
  #170504-00039 end
  #End:200215-00009
  
END FUNCTION

#觀看 Log
FUNCTION adzp050_rev_view_logresult(p_message)
DEFINE
  p_message     STRING
DEFINE  
  txt_LogResult STRING

  LET txt_LogResult = p_message
  
  CALL adzp050_rev_open_logresult_form()

  DISPLAY BY NAME txt_LogResult
  MENU
    ON ACTION btn_ok
      EXIT MENU  

    ON ACTION CLOSE
      EXIT MENU
  END MENU

  CALL adzp050_rev_close_logresult_form()
  
END FUNCTION

#開啟看 Log 的Form
FUNCTION adzp050_rev_open_logresult_form()

  &ifndef DEBUG
    OPEN WINDOW w_sadzp050_log WITH FORM cl_ap_formpath("ADZ","sadzp050_log")
  &else
    OPEN WINDOW w_sadzp050_log WITH FORM "sadzp050_log"
  &endif
  
  CURRENT WINDOW IS w_sadzp050_log
  
END FUNCTION

#關閉看 Log 的Form
FUNCTION adzp050_rev_close_logresult_form()

  CLOSE WINDOW w_sadzp050_log
  
END FUNCTION

##########################################################################
# Access Modifier : PRIVATE
# Descriptions    : 取得規格識別碼的舊版版次資料
# Input parameter : po_curr_dzaf 目前的程式版次資訊
#                 : p_download_type 下載類型(SPEC/CODE)
# Return code     : BOOLEAN TRUE:執行成功;FALSE:執行失敗
# Date & Author   : 2014/12/03 by Hiko
##########################################################################
PRIVATE FUNCTION adzp050_continue_download(po_curr_dzaf, p_download_type)
   DEFINE po_curr_dzaf    T_DZAF_T,
          p_download_type STRING
   DEFINE ls_trigger       STRING,
          l_construct_type LIKE dzaf_t.dzaf005,
          li_cnt           SMALLINT,
          li_cnt2          SMALLINT, #2015/12/04 by Hiko
          ls_err_msg       STRING

   TRY
      LET ls_trigger = "call adzp050_continue_download() start..."
      DISPLAY ls_trigger

      LET l_construct_type = po_curr_dzaf.dzaf005 CLIPPED

      CASE p_download_type
         WHEN cs_download_type_spec
            #建構類型M/S/F/Q若沒有4fd設計資料,則不可以下載畫面和規格.
            #Begin:20160223 by elena
            #IF l_construct_type='M' OR l_construct_type='S' OR l_construct_type='F' THEN --OR l_construct_type='Q' THEN
            IF l_construct_type MATCHES "[MSFQ]" THEN
            #END:20160223 by elena
               SELECT COUNT(1) INTO li_cnt
                 FROM dzfi_t
                WHERE dzfi001=po_curr_dzaf.dzaf001
                  AND dzfi002=po_curr_dzaf.dzaf003
                  AND dzfi009=po_curr_dzaf.dzaf010
              ##Begin:2015/12/04 by Hiko
              #SELECT COUNT(*) INTO li_cnt2
              #  FROM dzfq_t
              # WHERE dzfq004=po_curr_dzaf.dzaf001
              #   AND dzfq003=1 #版次就只會是1
              ##End:2015/12/04 by Hiko
              #IF li_cnt=0 OR li_cnt2=0 THEN
               IF li_cnt=0 THEN
                  INITIALIZE g_errparam TO NULL
                  LET g_errparam.code  = "adz-00466"
                  LET g_errparam.popup = TRUE
                  LET g_errparam.replace[1] = po_curr_dzaf.dzaf001
                  LET g_errparam.replace[2] = po_curr_dzaf.dzaf003
                  CALL cl_err()
                  RETURN FALSE                 
               END IF
            END IF
         WHEN cs_download_type_code
            #建構類型M/S/G/X/Q版次>1的時候,若沒有程式設計資料,則不可以下載規格.
            #Begin:20160223 by elena
            #IF l_construct_type='M' OR l_construct_type='S' OR l_construct_type='G' OR l_construct_type='X' OR l_construct_type='Q' THEN
            IF l_construct_type <> 'F' THEN
            #End:20160223 by elena
               IF po_curr_dzaf.dzaf004>1 THEN
                  {
                  SELECT COUNT(*) INTO li_cnt
                    FROM dzba_t
                   WHERE dzba001=po_curr_dzaf.dzaf001
                     AND dzba002=po_curr_dzaf.dzaf004
                     AND dzba010=po_curr_dzaf.dzaf010
                  }   
                  SELECT COUNT(1) INTO li_cnt
                    FROM dzbc_t
                   WHERE dzbc001=po_curr_dzaf.dzaf001
                     AND dzbc002=po_curr_dzaf.dzaf004
                     AND dzbc007=po_curr_dzaf.dzaf010
                  IF li_cnt=0 THEN
                     INITIALIZE g_errparam TO NULL
                     LET g_errparam.code  = "adz-00467"
                     LET g_errparam.popup = TRUE
                     LET g_errparam.replace[1] = po_curr_dzaf.dzaf001
                     LET g_errparam.replace[2] = po_curr_dzaf.dzaf004
                     CALL cl_err()
                     RETURN FALSE                 
                  END IF
               END IF
            END IF
      END CASE

      LET ls_trigger = "call adzp050_continue_download() finish!"
      DISPLAY ls_trigger

      RETURN TRUE
   CATCH 
      LET ls_err_msg = "ERROR : call adzp050_continue_download() check program revision failure!"
      DISPLAY ls_err_msg
      RETURN FALSE
   END TRY
END FUNCTION

FUNCTION adzp050_backup_design_data(p_backup_design_data_intf)
DEFINE
  p_backup_design_data_intf T_BACKUP_DESIGN_DATA_INTF
DEFINE
  lo_BACKUP_DESIGN_DATA_RET DYNAMIC ARRAY OF T_BACKUP_DESIGN_DATA_RET,
  ls_form_zip_ext_name      STRING,
  ls_code_zip_ext_name      STRING,
  ls_template_zip_ext_name  STRING,
  li_index                  INTEGER

  LET li_index = 0 
  
  CASE
  
    WHEN p_backup_design_data_intf.BDDI_S_spec_type = "B"
      LET ls_form_zip_ext_name = cs_zip_name_tzr
      LET ls_code_zip_ext_name = cs_zip_name_tzc
      CASE p_backup_design_data_intf.BDDI_S_download_type
        WHEN cs_download_type_spec
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_rsd_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_form_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_spec
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_form_zip_ext_name 
        WHEN cs_download_type_code
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_code_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_code_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_code
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_code_zip_ext_name 
      END CASE 
        
    WHEN p_backup_design_data_intf.BDDI_S_spec_type = "F"
      LET ls_form_zip_ext_name = cs_zip_name_tzs
      #LET ls_code_zip_ext_name = cs_zip_name_tzc
      LET li_index = li_index + 1
      CALL sadzp050_zip_compress_to_form_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_form_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
      LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_spec
      LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_form_zip_ext_name 
      
    WHEN (p_backup_design_data_intf.BDDI_S_spec_type = "M") OR
         (p_backup_design_data_intf.BDDI_S_spec_type = "S") OR
         (p_backup_design_data_intf.BDDI_S_spec_type = "Q")
      LET ls_form_zip_ext_name = cs_zip_name_tzs
      LET ls_code_zip_ext_name = cs_zip_name_tzc
      CASE p_backup_design_data_intf.BDDI_S_download_type
        WHEN cs_download_type_spec
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_form_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_form_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_spec
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_form_zip_ext_name 
        WHEN cs_download_type_code
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_code_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_code_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_code
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_code_zip_ext_name 
      END CASE 
         
    WHEN (p_backup_design_data_intf.BDDI_S_spec_type = "G") OR
         (p_backup_design_data_intf.BDDI_S_spec_type = "X") OR
         (p_backup_design_data_intf.BDDI_S_spec_type = "K") #230109-00005#1
         
      LET ls_template_zip_ext_name = cs_zip_name_tzt
      LET ls_form_zip_ext_name     = cs_zip_name_tzr
      LET ls_code_zip_ext_name     = cs_zip_name_tzc
      
      CASE 
        WHEN (p_backup_design_data_intf.BDDI_S_download_type = cs_download_type_4rp) OR 
             (p_backup_design_data_intf.BDDI_S_download_type = cs_download_type_xrp) #230109-00005#1 
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_4rp_xrp_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_spec_type,p_backup_design_data_intf.BDDI_S_version,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,p_backup_design_data_intf.BDDI_S_dgenv,ls_template_zip_ext_name,p_backup_design_data_intf.BDDI_O_template_list,p_backup_design_data_intf.BDDI_B_run_alm) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = p_backup_design_data_intf.BDDI_S_download_type -- cs_download_type_4rp #230109-00005#1 
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_template_zip_ext_name
          #如果是 G or K 類, 則包壓縮包時還要包 CODE 包  
          IF (p_backup_design_data_intf.BDDI_S_spec_type = "G") OR 
             (p_backup_design_data_intf.BDDI_S_spec_type = "K") THEN #230109-00005#1
            LET li_index = li_index + 1
            CALL sadzp050_zip_compress_to_code_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_code_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
            LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_code
            LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_code_zip_ext_name
          END IF      
          
        WHEN (p_backup_design_data_intf.BDDI_S_download_type= cs_download_type_spec)
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_rsd_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_form_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_spec
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_form_zip_ext_name
          
        WHEN (p_backup_design_data_intf.BDDI_S_download_type = cs_download_type_code)
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_code_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_code_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_code
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_code_zip_ext_name 
          #如果是 G 類, 則包壓縮包時還要包 4RP 包  
          IF (p_backup_design_data_intf.BDDI_S_spec_type = "G") OR 
             (p_backup_design_data_intf.BDDI_S_spec_type = "K") THEN #230109-00005#1 
            LET li_index = li_index + 1
            CALL sadzp050_zip_compress_to_4rp_xrp_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_spec_type,p_backup_design_data_intf.BDDI_S_version,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,p_backup_design_data_intf.BDDI_S_dgenv,ls_template_zip_ext_name,p_backup_design_data_intf.BDDI_O_template_list,p_backup_design_data_intf.BDDI_B_run_alm) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
            LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = IIF(p_backup_design_data_intf.BDDI_S_spec_type == "G",cs_download_type_4rp,cs_download_type_xrp) #230109-00005#1   
            LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_template_zip_ext_name
          END IF  
      END CASE 
         
    WHEN (p_backup_design_data_intf.BDDI_S_spec_type = "W") OR
         (p_backup_design_data_intf.BDDI_S_spec_type = "Z") 
      LET ls_form_zip_ext_name = cs_zip_name_tzr
      LET ls_code_zip_ext_name = cs_zip_name_tzc
      CASE p_backup_design_data_intf.BDDI_S_download_type
        WHEN cs_download_type_spec
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_rsd_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_form_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_spec
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_form_zip_ext_name 
        WHEN cs_download_type_code
          LET li_index = li_index + 1
          CALL sadzp050_zip_compress_to_code_zip(p_backup_design_data_intf.BDDI_S_file_name,p_backup_design_data_intf.BDDI_S_module_name,p_backup_design_data_intf.BDDI_S_identity,p_backup_design_data_intf.BDDI_S_module_path,p_backup_design_data_intf.BDDI_S_lang,ls_code_zip_ext_name,p_backup_design_data_intf.BDDI_S_erpalm,p_backup_design_data_intf.BDDI_B_readonly,FALSE) RETURNING lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_B_result ,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_src_path,lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_download_type = cs_download_type_code
          LET lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name = lo_BACKUP_DESIGN_DATA_RET[li_index].BDDR_S_file_name,'.',ls_code_zip_ext_name 
      END CASE 

  END CASE 

  RETURN lo_BACKUP_DESIGN_DATA_RET
  
END FUNCTION 

#161027-00001 begin
FUNCTION adzp050_check_if_could_check_in(p_type,p_module_name,p_program_name)
DEFINE
  p_type         STRING,
  p_module_name  STRING,
  p_program_name STRING
DEFINE
  ls_type         STRING,
  ls_module_name  STRING,
  ls_program_name STRING,
  ls_module_path  STRING,
  ls_curr_path    STRING,
  ls_sub_path     STRING,
  ls_run_cmd      STRING,
  lb_result       BOOLEAN
DEFINE
  lb_return BOOLEAN  

  LET ls_type = p_type
  LET ls_module_name  = p_module_name.toUpperCase()
  LET ls_program_name = p_program_name

  LET lb_return = TRUE

  CALL os.Path.pwd() RETURNING ls_curr_path

  CASE
    WHEN ls_type = cs_download_type_spec
      LET ls_sub_path = "4fd"
      LET ls_run_cmd  = "r.f"
      LET ls_program_name = ls_program_name," tiptop" #171129-00026
    WHEN ls_type = cs_download_type_code
      LET ls_sub_path = "4gl"
      LET ls_run_cmd  = "r.c"
  OTHERWISE 
    LET ls_sub_path = NULL
    LET ls_run_cmd  = NULL
    LET lb_result   = TRUE -- 170410-00061
  END CASE 

  IF ls_sub_path IS NOT NULL THEN 
    LET ls_module_path = os.Path.join(FGL_GETENV(ls_module_name),ls_sub_path)
    DISPLAY cs_message_tag,"Patch change to : ",ls_module_path
    CALL os.Path.chdir(ls_module_path) RETURNING lb_result
    CALL adzp050_check_compile_status(ls_run_cmd,ls_program_name) RETURNING lb_result
  END IF  
  
  LET lb_return = lb_result

  CALL os.Path.chdir(ls_curr_path) RETURNING lb_result

  RETURN lb_return
  
END FUNCTION 

FUNCTION adzp050_check_compile_status(p_runcmd,p_program)
DEFINE
  p_runcmd   STRING,
  p_program  STRING
DEFINE 
  ls_runcmd       STRING,
  ls_program       STRING,
  lb_result        BOOLEAN, 
  lo_channel       base.Channel,
  ls_exp_file_path STRING,
  ls_message       STRING,
  ls_err_message   STRING,
  ls_all_message   STRING,
  ls_command       STRING,
  li_line_num      INTEGER
DEFINE
  lb_return  BOOLEAN 

  LET ls_runcmd  = p_runcmd
  LET ls_program = p_program

  LET lb_result = TRUE
  LET lb_return = TRUE
  LET li_line_num = 0
  LET ls_all_message = ""
  
  LET lo_channel = base.Channel.create()
  CALL lo_channel.setDelimiter("")

  LET ls_command = ls_runcmd," ",ls_program 
  DISPLAY cs_command_tag,ls_command

  #執行
  CALL lo_channel.openPipe(ls_command,"r")
  
  WHILE TRUE
    CALL lo_channel.readLine() RETURNING ls_message
    IF lo_channel.isEof() THEN
      EXIT WHILE
    END IF

    LET li_line_num = li_line_num + 1
    DISPLAY "[",(li_line_num USING "&&&&&"),"] ",ls_message

    LET ls_all_message = ls_all_message,ls_message,"\n"

    LET ls_err_message = ls_message.toUpperCase()
    IF ls_err_message.getIndexOf("ERROR" ,1) THEN
      LET lb_result = FALSE
    END IF
  END WHILE
  CALL lo_channel.close()

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_execute_merge_procedure(p_MERGE_SYNC_PARA)
DEFINE
  p_MERGE_SYNC_PARA T_MERGE_SYNC_PARA
DEFINE
  lo_MERGE_SYNC_PARA T_MERGE_SYNC_PARA,
  lo_DZAF_T      T_DZAF_T,
  ls_prog_name   STRING,
  ls_module_name STRING,
  ls_spec_type   STRING,
  ls_dgenv       STRING,
  lb_result      BOOLEAN, 
  ls_message     STRING,
  ls_err_code    STRING, 
  ls_err_msg     STRING
DEFINE
  lb_return BOOLEAN  

  LET lo_MERGE_SYNC_PARA.* = p_MERGE_SYNC_PARA.*

  LET lb_return = TRUE

  LET ls_prog_name   = lo_MERGE_SYNC_PARA.msp_prog_name
  LET ls_module_name = lo_MERGE_SYNC_PARA.msp_module_name
  LET ls_spec_type   = lo_MERGE_SYNC_PARA.msp_spec_type
  LET ls_dgenv       = lo_MERGE_SYNC_PARA.msp_dgenv
          
  CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
  IF lo_DZAF_T.DZAF002 IS NOT NULL THEN
    LET lb_result = TRUE
    CALL sadzi888_07_auto_merge(lo_DZAF_T.*) RETURNING lb_result,ls_message
    IF NOT lb_result THEN
      LET ls_err_code = "adz-00489"
      LET ls_err_msg  = ls_message,"|"
      CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
    ELSE              
      LET ls_err_code = "adz-00490"
      LET ls_err_msg  = ""
      CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
    END IF
    #r.c
    IF lb_result THEN
      CALL adzp050_compile_4gl(ls_prog_name,ls_module_name) RETURNING lb_result
      IF NOT lb_result THEN 
        LET ls_err_code = "adz-00033"
        LET ls_err_msg  = ""
        CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
      END IF  
    END IF 
    #r.l
    IF lb_result THEN
      CALL adzp050_link_4gl(ls_prog_name,ls_module_name) RETURNING lb_result 
      IF NOT lb_result THEN 
        LET ls_err_code = "adz-00035"
        LET ls_err_msg  = ""
        CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
      END IF  
    END IF 
  END IF

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_execute_sync_procedure(p_MERGE_SYNC_PARA)
DEFINE
  p_MERGE_SYNC_PARA T_MERGE_SYNC_PARA
DEFINE
  lo_MERGE_SYNC_PARA T_MERGE_SYNC_PARA,
  lo_DZAF_T      T_DZAF_T,
  ls_prog_name   STRING,
  ls_module_name STRING,
  ls_spec_type   STRING,
  ls_dgenv       STRING,
  lb_result      BOOLEAN, 
  ls_message     STRING,
  ls_err_code    STRING, 
  ls_err_msg     STRING
DEFINE
  lb_return BOOLEAN  

  LET lo_MERGE_SYNC_PARA.* = p_MERGE_SYNC_PARA.*

  LET lb_return = TRUE

  LET ls_prog_name   = lo_MERGE_SYNC_PARA.msp_prog_name
  LET ls_module_name = lo_MERGE_SYNC_PARA.msp_module_name
  LET ls_spec_type   = lo_MERGE_SYNC_PARA.msp_spec_type
  LET ls_dgenv       = lo_MERGE_SYNC_PARA.msp_dgenv
          
  CALL sadzp050_zip_get_current_version(ls_prog_name,ls_spec_type,ls_dgenv) RETURNING lo_DZAF_T.* #180418-00019
  IF lo_DZAF_T.DZAF002 IS NOT NULL THEN
    LET lb_result = TRUE
    CALL sadzp060_4_start_sync(lo_DZAF_T.*) RETURNING lb_result,ls_message
    IF NOT lb_result THEN
      LET ls_err_code = "adz-00529"
      LET ls_err_msg  = ls_message,"|"
      CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
    ELSE              
      LET ls_err_code = "adz-00530"
      LET ls_err_msg  = ""
      CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
    END IF
  END IF

  LET lb_return = lb_result

  RETURN lb_return
  
END FUNCTION
#161027-00001 end

#xxxxxx-xxxxx begin
FUNCTION adzp050_gen_environment_path()
DEFINE
  ls_GUID     STRING,
  ls_tempdir  STRING,
  ls_env_dir  STRING,
  lb_result   BOOLEAN
DEFINE
  ls_return  STRING  

  LET ls_tempdir = FGL_GETENV("TEMPDIR")
  CALL security.RandomGenerator.CreateUUIDString() RETURNING ls_GUID
  LET ls_env_dir = "adzp050_env_",ls_GUID
  DISPLAY cs_message_tag,"adzp050 env dir : ",ls_env_dir
  CALL os.Path.chdir(ls_tempdir) RETURNING lb_result
  CALL os.Path.mkdir(ls_env_dir) RETURNING lb_result

  LET ls_return = os.Path.join(ls_tempdir,ls_env_dir)

  RETURN ls_return
  
END FUNCTION

FUNCTION adzp050_gen_environment_xml_file(p_env_path)
DEFINE
  p_env_path  STRING
DEFINE
  ls_env_path  STRING,
  lb_result    BOOLEAN,
  lo_xml_aps_document  xml.DomDocument,
  lo_xml_exp_elements  xml.DomNode,
  lo_exp_node_xml      xml.DomNode

  LET ls_env_path = p_env_path
  CALL os.Path.chdir(ls_env_path) RETURNING lb_result
  
  #產出 XML 標頭
  LET lo_xml_aps_document = xml.DomDocument.CreateDocument("environment")
  LET lo_xml_exp_elements = lo_xml_aps_document.getDocumentElement()
  CALL lo_xml_exp_elements.setAttribute("program_no","adzp050")
  LET lo_exp_node_xml = lo_xml_exp_elements.appendChildElement("download")
  CALL lo_exp_node_xml.setAttribute("on_module_path","N")

  #開檔將String Buffer寫入實體檔案
  CALL lo_xml_aps_document.setFeature("format-pretty-print", "TRUE")
  CALL lo_xml_aps_document.save(cs_adzp050_env_file)

  IF os.Path.exists(cs_adzp050_env_file) THEN 
    DISPLAY cs_message_tag,"adzp050 environment file generate success !"
  ELSE
    DISPLAY cs_error_tag,"adzp050 environment file generate fail !"
  END IF  
  
END FUNCTION

FUNCTION adzp050_get_environment_xml_file(p_env_path,p_client_path)
DEFINE
  p_env_path    STRING,
  p_client_path STRING
DEFINE
  ls_env_path         STRING,
  ls_client_path      STRING,
  lb_result           BOOLEAN,
  ls_source_file      STRING,
  ls_destination_file STRING,
  ls_separator        STRING
DEFINE
  lb_return BOOLEAN  
  
  LET ls_env_path    = p_env_path
  LET ls_client_path = p_client_path

  LET lb_return = TRUE
  LET ls_separator = os.Path.separator()
  
  CALL os.Path.chdir(ls_env_path) RETURNING lb_result  

  LET ls_source_file      = ls_client_path,"\\mta\\",cs_adzp050_env_file
  LET ls_destination_file = ls_env_path,ls_separator,cs_adzp050_env_file

  DISPLAY cs_message_tag,"Source file : ",ls_source_file
  DISPLAY cs_message_tag,"Destination file : ",ls_destination_file

  TRY
    CALL FGL_GETFILE(ls_source_file,ls_destination_file)
    DISPLAY cs_message_tag,"Upload ",cs_adzp050_env_file," success ! "
  CATCH
    LET lb_return = FALSE 
    DISPLAY cs_warning_tag,"Upload ",cs_adzp050_env_file," fault ! "
  END TRY  

  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_set_environment_xml_file(p_env_path,p_client_path)
DEFINE
  p_env_path    STRING,
  p_client_path STRING
DEFINE
  ls_env_path         STRING,
  ls_client_path      STRING,
  lb_result           BOOLEAN,
  ls_source_file      STRING,
  ls_destination_file STRING,
  ls_separator        STRING
DEFINE
  lb_return BOOLEAN  
  
  LET ls_env_path    = p_env_path
  LET ls_client_path = p_client_path

  LET lb_return = TRUE
  LET ls_separator = os.Path.separator()
  
  CALL os.Path.chdir(ls_env_path) RETURNING lb_result  

  LET ls_source_file      = ls_env_path,ls_separator,cs_adzp050_env_file
  LET ls_destination_file = ls_client_path,"\\mta\\",cs_adzp050_env_file

  DISPLAY cs_message_tag,"Source file : ",ls_source_file
  DISPLAY cs_message_tag,"Destination file : ",ls_destination_file

  TRY
    CALL FGL_PUTFILE(ls_source_file,ls_destination_file)
    DISPLAY cs_message_tag,"Download ",cs_adzp050_env_file," success ! "
    CALL sadzp050_zip_grant_clinet_permission(ls_destination_file,FALSE) RETURNING lb_result #170111-00006
  CATCH
    LET lb_return = FALSE 
    DISPLAY cs_warning_tag,"Download ",cs_adzp050_env_file," fault ! "
  END TRY  

  RETURN lb_return
  
END FUNCTION
#xxxxxx-xxxxx end

#161028-00001 begin
FUNCTION adzp050_get_standard_module(p_module_name)
DEFINE
  p_module_name  STRING
DEFINE
  ls_module_name     STRING,
  ls_sql             STRING,
  ls_standard_module VARCHAR(50),
  ls_return          STRING

  LET ls_module_name = p_module_name

  #Begin:200215-00009
  LET ls_sql = "select zj.gzzj003                        ",
               "  from gzzj_t zj                         ",
               " where zj.gzzj001 = '",ls_module_name,"' ",
               " order by zj.gzzj001                     "
  #End:200215-00009
                              
  PREPARE lpre_get_standard_module FROM ls_sql
  DECLARE lcur_get_standard_module CURSOR FOR lpre_get_standard_module

  OPEN lcur_get_standard_module
  FETCH lcur_get_standard_module INTO ls_standard_module
  CLOSE lcur_get_standard_module
  
  FREE lpre_get_standard_module
  FREE lcur_get_standard_module  

  LET ls_return = ls_standard_module
  
  RETURN ls_return
  
END FUNCTION

FUNCTION adzp050_set_download_progress(p_progress)
DEFINE
  p_progress INTEGER
DEFINE
  li_progress INTEGER

  LET li_progress = p_progress
  
  DISPLAY li_progress TO formonly.pgb_main
  CALL ui.Interface.refresh()
  
END FUNCTION
#161028-00001 end

#170111-00006 begin
FUNCTION adzp050_check_if_unlock_section(p_program_name,p_prog_ver)
DEFINE
  p_program_name  STRING,
  p_prog_ver      STRING
DEFINE
  ls_program_name  STRING,
  ls_prog_ver      STRING,
  ls_sql           STRING,
  li_count         INTEGER
DEFINE  
  lb_return  BOOLEAN

  LET ls_program_name = p_program_name
  LET ls_prog_ver     = NVL(p_prog_ver.trim(),"0")

  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from dzbc_t                          ",
               " where dzbc001 = '",ls_program_name,"' ",
               "   and dzbc002 = ",ls_prog_ver,"       ",
               "   and dzbc005 = 'm'                   ",
               "   and dzbc007 = 's'                   "
  #End:200215-00009
                               
  PREPARE lpre_check_if_unlock_section FROM ls_sql
  DECLARE lcur_check_if_unlock_section CURSOR FOR lpre_check_if_unlock_section

  OPEN lcur_check_if_unlock_section
  FETCH lcur_check_if_unlock_section INTO li_count
  CLOSE lcur_check_if_unlock_section
  
  FREE lpre_check_if_unlock_section
  FREE lcur_check_if_unlock_section  

  LET lb_return = IIF(li_count > 0,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION
#170111-00006 end

-- 170307-00058 begin
FUNCTION adzp050_get_merge_patch_no(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  ls_sql        STRING,
  ls_patch_no   VARCHAR(50),
  ls_return     STRING

  LET ls_prog_name = p_prog_name

  #Begin:200215-00009
  LET ls_sql = "select ap.dzap003                      ",
               "  from dzap_t ap                       ",
               " where ap.dzap001 = '",ls_prog_name,"' "
  #End:200215-00009
                               
  PREPARE lpre_get_merge_patch_no FROM ls_sql
  DECLARE lcur_get_merge_patch_no CURSOR FOR lpre_get_merge_patch_no

  OPEN lcur_get_merge_patch_no
  FETCH lcur_get_merge_patch_no INTO ls_patch_no
  CLOSE lcur_get_merge_patch_no
  
  FREE lpre_get_merge_patch_no
  FREE lcur_get_merge_patch_no  

  LET ls_return = ls_patch_no
  
  RETURN ls_return
  
END FUNCTION

FUNCTION adzp050_get_sync_request_no(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  ls_sql        STRING,
  ls_request_no VARCHAR(50),
  ls_return     STRING

  LET ls_prog_name = p_prog_name

  #Begin:200215-00009
  &ifdef is_msv
  LET ls_sql = "select aq.dzaq003+'#'+aq.dzaq002 req_no   ",
               "  from dzaq_t aq                          ",
               " where aq.dzaq001 = '",ls_prog_name,"'    "
  &else
  #End:200215-00009
  LET ls_sql = "select aq.dzaq003||'#'||aq.dzaq002 req_no ",
               "  from dzaq_t aq                          ",
               " where aq.dzaq001 = '",ls_prog_name,"'    "
  &endif  
  #200215-00009
                               
  PREPARE lpre_get_sync_request_no FROM ls_sql
  DECLARE lcur_get_sync_request_no CURSOR FOR lpre_get_sync_request_no

  OPEN lcur_get_sync_request_no
  FETCH lcur_get_sync_request_no INTO ls_request_no
  CLOSE lcur_get_sync_request_no
  
  FREE lpre_get_sync_request_no
  FREE lcur_get_sync_request_no  

  LET ls_return = ls_request_no
  
  RETURN ls_return
  
END FUNCTION

FUNCTION adzp050_check_if_check_out(p_program_name)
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
  LET ls_sql = "select count(1)                            ",
               "  from dzlm_t lm                           ",
               " where lm.dzlm002 = '",ls_program_name,"'  ",
               "   and lm.dzlm014 = '",ms_erpver,"'        ", #180306-00007    
               "   and (coalesce(lm.dzlm008,'X') = 'O'     ",
               "        or coalesce(lm.dzlm011,'X') = 'O') "
  #End:200215-00009
                                  
  PREPARE lpre_check_if_check_out FROM ls_sql
  DECLARE lcur_check_if_check_out CURSOR FOR lpre_check_if_check_out

  OPEN lcur_check_if_check_out
  FETCH lcur_check_if_check_out INTO li_count
  CLOSE lcur_check_if_check_out
  
  FREE lpre_check_if_check_out
  FREE lcur_check_if_check_out  

  LET lb_return = IIF(li_count > 0,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_check_patch_no_if_set()
DEFINE
  ls_sql    STRING,
  li_count  INTEGER
DEFINE  
  lb_return  BOOLEAN

  #Begin:200215-00009
  LET ls_sql = "select count(1)   ",
               "  from dzbk_t bk  ",
               " where 1=1        "
  #End:200215-00009
                                  
  PREPARE lpre_check_patch_no_if_set FROM ls_sql
  DECLARE lcur_check_patch_no_if_set CURSOR FOR lpre_check_patch_no_if_set

  OPEN lcur_check_patch_no_if_set
  FETCH lcur_check_patch_no_if_set INTO li_count
  CLOSE lcur_check_patch_no_if_set
  
  FREE lpre_check_patch_no_if_set
  FREE lcur_check_patch_no_if_set  

  LET lb_return = IIF(li_count > 0,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION
-- 170307-00058 end

#170504-00039 begin
FUNCTION adzp050_check_preview_result(p_preview_log)
DEFINE
  p_preview_log   STRING
DEFINE
  ls_preview_log  STRING,
  lb_success      BOOLEAN,
  li_line_count   INTEGER,
  ls_text         STRING,
  lb_error        BOOLEAN,
  lo_channel_read base.Channel
DEFINE
  lb_return BOOLEAN,
  ls_return STRING  
  
  LET ls_preview_log  = p_preview_log
  LET lo_channel_read = base.Channel.create()
  
  LET lb_success = TRUE
  LET lb_error   = FALSE
  
  TRY 
    CALL lo_channel_read.openFile(ls_preview_log,"r")
  CATCH
    LET lb_success = FALSE
    DISPLAY cs_error_tag,"Open log file ",ls_preview_log," fault !!"
  END TRY  

  IF lb_success THEN
  
    LET li_line_count = 1
    
    WHILE TRUE
      IF lo_channel_read.isEof() THEN 
        EXIT WHILE
      END IF

      LET ls_text = lo_channel_read.readLine()
      IF ls_text IS NOT NULL THEN 
        LET ls_return = ls_return,"\n",
                        ls_text
        LET ls_text = ls_text.toUpperCase()                
        IF ls_text.getIndexOf('ERROR',1) > 0 THEN
          LET lb_error = TRUE
        END IF 
      END IF  

      LET li_line_count = li_line_count + 1
      
    END WHILE
    
  END IF
  
  CALL lo_channel_read.close()
  
  IF lb_error THEN
    LET lb_return = FALSE 
  ELSE
    LET lb_return = TRUE 
  END IF 
  
  RETURN lb_return,ls_return
  
END FUNCTION
#170504-00039 end

#170905-00019 begin
FUNCTION adzp050_get_if_set_industry_join_standard(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  ls_sql        STRING,
  li_count      INTEGER
DEFINE  
  lb_return  BOOLEAN

  LET ls_prog_name = p_prog_name
  
  LET lb_return = FALSE
  LET li_count = 0

  #Begin:200215-00009
  LET ls_sql = "select count(1)                     ", 
               "  from gzoj_t                       ", 
               " where gzoj001 = '",ls_prog_name,"' "  
  #End:200215-00009
                               
  PREPARE lpre_get_if_set_industry_join_standard FROM ls_sql
  DECLARE lcur_get_if_set_industry_join_standard CURSOR FOR lpre_get_if_set_industry_join_standard

  OPEN lcur_get_if_set_industry_join_standard
  FETCH lcur_get_if_set_industry_join_standard INTO li_count
  CLOSE lcur_get_if_set_industry_join_standard
  
  FREE lpre_get_if_set_industry_join_standard
  FREE lcur_get_if_set_industry_join_standard  

  LET lb_return = IIF(li_count > 0,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION
#170905-00019 end

#171121-00036 begin
FUNCTION adzp050_get_if_fine_report(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE
  ls_prog_name  STRING,
  ls_sql        STRING,
  li_count      INTEGER
DEFINE  
  lb_return  BOOLEAN

  LET ls_prog_name = p_prog_name
  
  LET lb_return = FALSE
  LET li_count = 0

  #Begin:200215-00009
  LET ls_sql = "select count(1) cnts                ",
               "  from gzde_t                       ",
               " where gzde001 = '",ls_prog_name,"' ",
               "   and gzde006 = '3'                "
  #End:200215-00009
                                  
  PREPARE lpre_get_if_fine_report FROM ls_sql
  DECLARE lcur_get_if_fine_report CURSOR FOR lpre_get_if_fine_report

  OPEN lcur_get_if_fine_report
  FETCH lcur_get_if_fine_report INTO li_count
  CLOSE lcur_get_if_fine_report
  
  FREE lpre_get_if_fine_report
  FREE lcur_get_if_fine_report  

  LET lb_return = IIF(li_count > 0,TRUE,FALSE)
  
  RETURN lb_return
  
END FUNCTION
#171121-00036 end

#180117-00009 begin
FUNCTION adzp050_get_client_info_string(p_prog_name,p_construct_ver,p_role)
DEFINE
  p_prog_name     STRING,
  p_construct_ver STRING,
  p_role          STRING
DEFINE
  ls_prog_name     STRING,
  ls_construct_ver STRING,
  ls_dl_type       STRING,
  ls_client_info   STRING,
  lo_download_client_info T_DOWNLOAD_CLIENT_INFO
DEFINE  
  ls_return  STRING

  LET ls_prog_name     = p_prog_name
  LET ls_construct_ver = p_construct_ver
  LET ls_dl_type       = IIF(p_role == cs_user_role_sd,cs_download_type_spec,cs_download_type_code)

  CALL adzp050_get_client_info(ls_prog_name,ls_construct_ver,ls_dl_type) RETURNING lo_download_client_info.*
  LET ls_client_info = "User_name : ",NVL(lo_download_client_info.dci_user_name,cs_client_msg_na),cs_CRLF,
                       "IP : ",NVL(lo_download_client_info.dci_IP,cs_client_msg_na),cs_CRLF,
                       --"Computer_name : ",lo_download_client_info.dci_computer_name,cs_CRLF, 
                       "RDP Client Name : ",NVL(lo_download_client_info.dci_rdp_client_name,cs_client_msg_na),cs_CRLF

  LET ls_return = ls_client_info

  RETURN ls_return
  
END FUNCTION
  
FUNCTION adzp050_get_client_info(p_prog_name,p_construct_ver,p_dl_type)
DEFINE
  p_prog_name     STRING,
  p_construct_ver STRING,
  p_dl_type       STRING
DEFINE
  ls_prog_name     STRING,
  ls_construct_ver STRING,
  ls_dl_type       STRING,
  ls_sql           STRING,
  lo_download_client_info T_DOWNLOAD_CLIENT_INFO
DEFINE  
  lo_return  T_DOWNLOAD_CLIENT_INFO

  LET ls_prog_name     = p_prog_name
  LET ls_construct_ver = p_construct_ver
  LET ls_dl_type       = p_dl_type
  
  #Begin:200215-00009
  LET ls_sql = "select hi.dzhi004,hi.dzhi005,hi.dzhi006,hi.dzhi009   ", 
               "  from dzhi_t hi                                     ", 
               " where hi.dzhi001 = '",ls_prog_name,"'               ", 
               "   and hi.dzhi002 = coalesce(",ls_construct_ver,",0) ", 
               "   and hi.dzhi003 = 'D'                              ", 
               "   and hi.dzhi007 = '",ls_dl_type,"'                 "
  #End:200215-00009
                                  
  PREPARE lpre_get_client_info FROM ls_sql
  DECLARE lcur_get_client_info CURSOR FOR lpre_get_client_info

  OPEN lcur_get_client_info
  FETCH lcur_get_client_info INTO lo_download_client_info.*
  CLOSE lcur_get_client_info
  
  FREE lpre_get_client_info
  FREE lcur_get_client_info  

  LET lo_return.* = lo_download_client_info.*

  RETURN lo_return.*
  
END FUNCTION
#180117-00009 end

#180327-00002 begin
FUNCTION adzp050_set_download_upload_log(p_DZAF_T,p_ROLE,p_check_type) #180604-00040
DEFINE
  p_DZAF_T     T_DZAF_T,
  p_ROLE       STRING,
  p_check_type STRING  #180604-00040
DEFINE  
  lo_DZAF_T     T_DZAF_T,
  ls_ROLE       STRING,
  ls_check_type STRING, #180604-00040
  ls_js         STRING,
  ls_action     STRING
#呼叫cl_cmdrun用
DEFINE la_param RECORD
         prog   STRING,
         param  DYNAMIC ARRAY OF STRING
       END RECORD
#呼叫adzp058用
DEFINE 
  obj_adzp058     util.JSONObject,
  lr_adzp058_info type_adzp058_info

  LET lo_DZAF_T.*   = p_DZAF_T.*
  LET ls_ROLE       = p_ROLE
  LET ls_check_type = p_check_type #180604-00040

  IF ls_check_type = cs_check_out THEN #180604-00040
    LET ls_action = IIF(ls_ROLE==cs_user_role_sd,cs_spec_checkout,cs_code_checkout)
  ELSE #180604-00040 begin
    LET ls_action = IIF(ls_ROLE==cs_user_role_sd,cs_spec_checkin,cs_code_checkin)
  END IF #180604-00040 end 

  LET lr_adzp058_info.action               = ls_action  #cs_spec_up/cs_code_up/cs_spec_checkout/cs_code_checkout
  LET lr_adzp058_info.key                  = NULL
  LET lr_adzp058_info.proglist[1].prog     = lo_DZAF_T.DZAF001 -- "aiti456"
  LET lr_adzp058_info.proglist[1].TYPE     = lo_DZAF_T.DZAF005 -- "M"
  LET lr_adzp058_info.proglist[1].cons_ver = lo_DZAF_T.DZAF002 -- 2
  LET lr_adzp058_info.proglist[1].spec_ver = lo_DZAF_T.DZAF003 
  LET lr_adzp058_info.proglist[1].code_ver = lo_DZAF_T.DZAF004
  LET lr_adzp058_info.proglist[1].identity = lo_DZAF_T.DZAF010 -- "s"

  LET obj_adzp058 = util.JSONObject.CREATE()
  LET obj_adzp058 = util.JSONObject.fromFGL(lr_adzp058_info)
 
  #呼叫cl_cmdrun
  LET la_param.prog = "adzp058"
  LET la_param.param[1] = obj_adzp058.toString()
  LET ls_js = util.JSON.stringify(la_param)

  CALL cl_cmdrun(ls_js)
   
END FUNCTION 
#180327-00002 end

#180427-00055 begin
FUNCTION adzp050_backup_4rp_xrp_package(p_dzaf_t)
DEFINE
  p_dzaf_t  T_DZAF_T
DEFINE
  lo_dzaf_t        T_DZAF_T,
  lo_template_list DYNAMIC ARRAY OF T_TEMPLATE_LIST_R,
  lo_program_info  T_PROGRAM_INFO,
  ls_command       STRING,
  ls_version       STRING,
  lb_result        BOOLEAN,
  ls_4rp_zip_path  STRING
DEFINE
  lb_return BOOLEAN  

  LET lo_dzaf_t.* = p_dzaf_t.*
  LET lb_return = TRUE
  
  LET lo_program_info.pi_MODULE = lo_dzaf_t.DZAF006
  LET lo_program_info.pi_NAME   = lo_dzaf_t.DZAF001
  LET lo_program_info.pi_DESC   = NULL
  CALL lo_template_list.clear() 
  CALL sadzp050_tple_get_template_records(ms_lang,lo_program_info.*,lo_template_list) RETURNING mb_result, lo_template_list
  
  #取得既有版號
  CALL sadzp200_ver_get_curr_ver_info(lo_DZAF_T.*) RETURNING lo_DZAF_T.*
  IF NOT lo_dzaf_t.DZAF002 IS NULL THEN
    LET ls_version = lo_DZAF_T.DZAF004
    CALL adzp050_backup_4rp_xrp_pack(lo_DZAF_T.DZAF001,lo_DZAF_T.DZAF006,lo_DZAF_T.DZAF005,ls_version.trim(),lo_DZAF_T.DZAF010,lo_template_list) RETURNING lb_result,ls_4rp_zip_path #230109-00005#1
    LET ls_command = "r.r adzp380 -WT BAK -4RP '",lo_DZAF_T.DZAF001,"' -VER '",ls_version.trim(),"' -CUST '",lo_DZAF_T.DZAF010,"' -PATH '",ls_4rp_zip_path,"'"
    DISPLAY cs_command_tag,ls_command
    RUN ls_command WITHOUT WAITING
  ELSE
    LET lb_return = FALSE
  END IF  

  RETURN lb_return

END FUNCTION

FUNCTION adzp050_backup_4rp_xrp_pack(p_file_name,p_module_name,p_type,p_version,p_identity,p_template_list)
DEFINE
  p_file_name        STRING,
  p_module_name      STRING,
  p_type             STRING,
  p_version          STRING, 
  p_identity         STRING,
  p_template_list    DYNAMIC ARRAY OF T_TEMPLATE_LIST_R
DEFINE
  ls_file_name        STRING,
  ls_module_name      STRING,
  ls_type             STRING,
  ls_version          STRING, 
  ls_identity         STRING,
  ls_return_path      STRING,
  ls_return_name      STRING,
  lb_result           BOOLEAN
DEFINE
  lb_return       BOOLEAN,
  ls_rtn_zip_pzth STRING

  LET ls_file_name        = p_file_name
  LET ls_module_name      = p_module_name    
  LET ls_type             = p_type
  LET ls_version          = p_version
  LET ls_identity         = p_identity  

  LET lb_result = TRUE

  CALL sadzp050_zip_compress_to_4rp_xrp_zip(ls_file_name,ls_module_name,ls_type,ls_version,ls_identity,NULL,ms_lang,ms_dgenv,cs_zip_name_tzt,p_template_list,FALSE) RETURNING lb_result,ls_return_path,ls_return_name

  IF NOT lb_result THEN
    LET ls_rtn_zip_pzth = NULL
    DISPLAY cs_warning_tag,"Backup 4RP/XR package for '",ls_file_name,"' version '",ls_version,"' failed."
  END IF 

  LET lb_return = lb_result
  LET ls_return_name = ls_return_name,".",cs_zip_name_tzt
  LET ls_rtn_zip_pzth = os.Path.join(ls_return_path,ls_return_name)
  
  RETURN lb_return,ls_rtn_zip_pzth
  
END FUNCTION
#180427-00055 end

#180530-00008 begin
FUNCTION adzp050_new_checkout_get_dzlu_data(p_work_type,p_prog_name)
DEFINE
  p_work_type  STRING,
  p_prog_name  STRING
DEFINE
  ls_work_type  STRING,
  ls_prog_name  STRING,
  ls_run_cmd    STRING,
  lb_result     BOOLEAN,
  ls_message    STRING,
  ls_spec_type  STRING,
  ls_req_no     STRING,
  ls_seq_no     STRING,
  lo_dzlu_t     DYNAMIC ARRAY OF T_DZLU_T
DEFINE
  lb_return BOOLEAN,
  lo_return DYNAMIC ARRAY OF T_DZLU_T

  LET ls_work_type = p_work_type
  LET ls_prog_name = p_prog_name
  
  LET lb_return = TRUE
  INITIALIZE lo_dzlu_t TO NULL
  INITIALIZE lo_return TO NULL

  LET ls_run_cmd = "r.r adzp057 -WT ",ls_work_type," -PROG ",ls_prog_name
  DISPLAY cs_command_tag,ls_run_cmd
  CALL adzp050_run_adzp057(ls_run_cmd) RETURNING lb_result,ls_message
  IF lb_result THEN
    IF ls_message.getIndexOf(cs_tag_cancel,1) > 0 THEN
      LET lb_return = FALSE
    ELSE
      LET ls_req_no = ls_message.subString(ls_message.getIndexOf(cs_tag_req_no,1)+cs_tag_req_no.getLength(),ls_message.getIndexOf(cs_tag_seq_no,1)-1)
      LET ls_seq_no = ls_message.subString(ls_message.getIndexOf(cs_tag_seq_no,1)+cs_tag_seq_no.getLength(),ls_message.getLength())
      LET ls_spec_type = sadzp50_get_download_match_type(ls_work_type)
      CALL adzp050_get_dzlu_data(ls_req_no,ls_seq_no,ls_spec_type) RETURNING lo_dzlu_t
      LET lo_return = lo_dzlu_t
    END IF  
  ELSE
    LET lb_return = FALSE
  END IF 

  RETURN lb_return,lo_return
  
END FUNCTION

FUNCTION adzp050_run_adzp057(p_command)
DEFINE
  p_command   STRING
DEFINE 
  ls_command  STRING,
  lo_channel  base.Channel,
  ls_message  STRING
DEFINE
  lb_return  BOOLEAN,
  ls_return  STRING 

  LET ls_command = p_command

  LET lb_return = FALSE
  LET ls_return = NULL
  
  LET lo_channel = base.Channel.create()
  CALL lo_channel.setDelimiter("")

  #執行
  CALL lo_channel.openPipe(ls_command,"r")
  
  WHILE TRUE
    CALL lo_channel.readLine() RETURNING ls_message
    IF lo_channel.isEof() THEN
      EXIT WHILE
    END IF

    IF ls_message.getIndexOf(cs_tag_accept ,1) OR ls_message.getIndexOf(cs_tag_cancel ,1) THEN
      LET ls_return = ls_message
      LET lb_return = TRUE
      EXIT WHILE
    END IF
    
  END WHILE
  CALL lo_channel.close()

  RETURN lb_return,ls_return
  
END FUNCTION

FUNCTION adzp050_get_dzlu_data(p_req_no,p_seq_no,p_spec_type)
DEFINE
  p_req_no     STRING,
  p_seq_no     STRING,
  p_spec_type  STRING
DEFINE
  ls_req_no     STRING,
  ls_seq_no     STRING,
  ls_spec_type  STRING,
  ls_sql        STRING,
  lo_dzlu_t     T_DZLU_T  
DEFINE
  lo_return DYNAMIC ARRAY OF T_DZLU_T  

  LET ls_req_no    = p_req_no.trim()
  LET ls_seq_no    = p_seq_no.trim()
  LET ls_spec_type = p_spec_type.trim()
  
  #Begin:200215-00009
  LET ls_sql = "select dzlu001, dzlu002, dzlu003, dzlu004, dzlu005,", 
               "       dzlu006, dzlu007, dzlu008, dzlu009          ",
               "  from dzlu_t                                      ",
               " where 1=1                                         ",
               "   and dzlu001 = '",ls_spec_type,"'                ",
               "   and dzlu003 = '",ls_req_no,"'                   ",
               "   and dzlu006 = '",ls_seq_no,"'                   "
  #End:200215-00009
 
  PREPARE lpre_get_dzlu_data FROM ls_sql
  DECLARE lcur_get_dzlu_data CURSOR FOR lpre_get_dzlu_data
  OPEN lcur_get_dzlu_data
  FETCH lcur_get_dzlu_data INTO lo_dzlu_t.*
  CLOSE lcur_get_dzlu_data
  FREE lcur_get_dzlu_data
  FREE lpre_get_dzlu_data

  LET lo_return[1].* = lo_dzlu_t.*
  
  RETURN lo_return
  
END FUNCTION
#180530-00008 end

#180803-00013 begin
FUNCTION adzp050_export_inquiry_list(p_prog_list,p_alm_list)
DEFINE
  p_prog_list  DYNAMIC ARRAY OF T_PROG_LIST,
  p_alm_list   DYNAMIC ARRAY OF T_ALM_LIST
DEFINE  
  lo_exp_csv_list DYNAMIC ARRAY OF T_EXPORT_CSV_LIST,
  lo_str_buf      base.StringBuffer,
  ls_csv_header   STRING,
  ls_csv_contents STRING,
  ls_file_name    STRING,
  ls_path_name    STRING,
  ls_full_name    STRING,
  ls_datetime     STRING,
  lb_result       BOOLEAN,
  ls_err_code     STRING,
  ls_err_msg      STRING,
  ls_result       STRING,
  li_loop         INTEGER
DEFINE 
  lb_return  BOOLEAN,
  ls_return  STRING    

  INITIALIZE lo_exp_csv_list TO NULL
  
  CALL adzp050_get_prog_inquiry_list(p_prog_list,lo_exp_csv_list) RETURNING lo_exp_csv_list
  CALL adzp050_get_alm_inquiry_list(p_alm_list,lo_exp_csv_list) RETURNING lo_exp_csv_list

  LET lo_str_buf = base.StringBuffer.create()
  LET ls_csv_header = '"industry_type","module_name","spec_type","prog_name","prog_desc","version","sd_ver","pg_ver","check_out",',"\n"
  CALL lo_str_buf.append(ls_csv_header)

  FOR li_loop = 1 TO lo_exp_csv_list.getLength()
    LET ls_csv_contents = '"',lo_exp_csv_list[li_loop].ecl_industry_type,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_module_name,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_spec_type,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_prog_name,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_prog_desc,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_version,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_sd_ver,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_pg_ver,'",',
                          '"',lo_exp_csv_list[li_loop].ecl_check_out,'",',"\n"
    CALL lo_str_buf.append(ls_csv_contents)
  END FOR

  LET ls_csv_contents = NULL
  CALL lo_str_buf.toString() RETURNING ls_csv_contents
  LET ls_datetime = sadzp050_get_datetime_string()
  LET ls_file_name = "adzp050_export_csv_"||ls_datetime||".csv"
  LET ls_path_name = FGL_GETENV("TEMPDIR")
  LET ls_full_name = os.Path.join(ls_path_name,ls_file_name)
  CALL sadzp050_write_csv_file(ls_full_name,ls_csv_contents) RETURNING lb_result
  DISPLAY cs_message_tag,"Export inquiry list to csv file : ",ls_full_name,", result : ",IIF(lb_result,"Sucessed","Failed")
  IF lb_result THEN
    CALL sadzp050_download_file(ls_path_name,ls_file_name,ms_lang) RETURNING lb_result,ls_result
    DISPLAY cs_message_tag,"Download csv file : ",ls_result,", result : ",IIF(lb_result,"Sucessed","Failed")
    IF lb_result THEN 
      LET ls_err_code = "adz-01236"
      LET ls_err_msg  = ls_result,"|"
      CALL sadzp000_msg_show_info(ls_err_code, ls_err_code, ls_err_msg, TRUE)
    END IF
  END IF

  LET lb_return = lb_result
  LET ls_return = ls_file_name
  
  RETURN lb_return, ls_return

END FUNCTION

FUNCTION adzp050_get_prog_inquiry_list(p_prog_list,p_exp_csv_list)
DEFINE
  p_prog_list    DYNAMIC ARRAY OF T_PROG_LIST,
  p_exp_csv_list DYNAMIC ARRAY OF T_EXPORT_CSV_LIST
DEFINE  
  lo_prog_list    DYNAMIC ARRAY OF T_PROG_LIST,
  lo_exp_csv_list DYNAMIC ARRAY OF T_EXPORT_CSV_LIST,
  li_csv_count    INTEGER,
  li_loop         INTEGER
DEFINE
  lo_return  DYNAMIC ARRAY OF T_EXPORT_CSV_LIST
  
  LET lo_prog_list = p_prog_list
  LET lo_exp_csv_list = p_exp_csv_list

  FOR li_loop = 1 TO lo_prog_list.getLength()
    IF lo_prog_list[li_loop].prog_name IS NOT NULL THEN
      LET li_csv_count = lo_exp_csv_list.getLength() + 1
      LET lo_exp_csv_list[li_csv_count].ecl_industry_type = lo_prog_list[li_loop].industry_type
      LET lo_exp_csv_list[li_csv_count].ecl_module_name   = lo_prog_list[li_loop].module_name  
      LET lo_exp_csv_list[li_csv_count].ecl_spec_type     = lo_prog_list[li_loop].spec_type    
      LET lo_exp_csv_list[li_csv_count].ecl_prog_name     = lo_prog_list[li_loop].prog_name    
      LET lo_exp_csv_list[li_csv_count].ecl_prog_desc     = lo_prog_list[li_loop].prog_desc    
      LET lo_exp_csv_list[li_csv_count].ecl_version       = lo_prog_list[li_loop].version      
      LET lo_exp_csv_list[li_csv_count].ecl_sd_ver        = lo_prog_list[li_loop].sd_ver       
      LET lo_exp_csv_list[li_csv_count].ecl_pg_ver        = lo_prog_list[li_loop].pg_ver       
      LET lo_exp_csv_list[li_csv_count].ecl_check_out     = "N"       
    END IF
  END FOR

  LET lo_return = lo_exp_csv_list

  RETURN lo_return

END FUNCTION

FUNCTION adzp050_get_alm_inquiry_list(p_alm_list,p_exp_csv_list)
DEFINE
  p_alm_list      DYNAMIC ARRAY OF T_ALM_LIST,
  p_exp_csv_list  DYNAMIC ARRAY OF T_EXPORT_CSV_LIST
DEFINE  
  lo_alm_list     DYNAMIC ARRAY OF T_ALM_LIST,
  lo_exp_csv_list DYNAMIC ARRAY OF T_EXPORT_CSV_LIST,
  li_csv_count    INTEGER,
  li_loop         INTEGER
DEFINE
  lo_return  DYNAMIC ARRAY OF T_EXPORT_CSV_LIST
  
  LET lo_alm_list = p_alm_list
  LET lo_exp_csv_list = p_exp_csv_list

  FOR li_loop = 1 TO lo_alm_list.getLength()
    IF lo_alm_list[li_loop].prog_name IS NOT NULL THEN
      LET li_csv_count = lo_exp_csv_list.getLength() + 1
      LET lo_exp_csv_list[li_csv_count].ecl_industry_type = lo_alm_list[li_loop].industry_type
      LET lo_exp_csv_list[li_csv_count].ecl_module_name   = lo_alm_list[li_loop].module_name  
      LET lo_exp_csv_list[li_csv_count].ecl_spec_type     = lo_alm_list[li_loop].spec_type    
      LET lo_exp_csv_list[li_csv_count].ecl_prog_name     = lo_alm_list[li_loop].prog_name    
      LET lo_exp_csv_list[li_csv_count].ecl_prog_desc     = lo_alm_list[li_loop].prog_desc    
      LET lo_exp_csv_list[li_csv_count].ecl_version       = lo_alm_list[li_loop].version      
      LET lo_exp_csv_list[li_csv_count].ecl_sd_ver        = lo_alm_list[li_loop].sd_ver       
      LET lo_exp_csv_list[li_csv_count].ecl_pg_ver        = lo_alm_list[li_loop].pg_ver       
      LET lo_exp_csv_list[li_csv_count].ecl_check_out     = "Y"       
    END IF
  END FOR

  LET lo_return = lo_exp_csv_list

  RETURN lo_return

END FUNCTION
#180803-00013 end

#181129-00005 begin
FUNCTION adzp050_check_working_space_valid()
DEFINE 
  lch_pipe    base.Channel,
  ls_command  STRING

  IF mb_adzp460_exist THEN 
    LET ls_command = "r.r adzp460"
    DISPLAY cs_command_tag,ls_command
    LET lch_pipe = base.Channel.create()
    CALL lch_pipe.openPipe(ls_command, "r")    
    --RUN ls_command WITHOUT WAITING
  END IF
  
END FUNCTION
#181129-00005 end

#181129-00034 begin
FUNCTION adzp050_check_if_avoid_edit_aws_prog(p_prog_name)
DEFINE
  p_prog_name STRING
DEFINE
  ls_prog_name STRING,
  ls_sql       STRING,
  li_rec_count INTEGER
DEFINE
  lb_return  BOOLEAN
  
  LET ls_prog_name = p_prog_name

  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from gzcb_t cb                       ",
               " where cb.gzcb001 = '268'              ",
               "   and cb.gzcb003 = '",ls_prog_name,"' "
  #End:200215-00009
               
  PREPARE lpre_check_if_avoid_edit_aws_prog FROM ls_sql
  DECLARE lcur_check_if_avoid_edit_aws_prog CURSOR FOR lpre_check_if_avoid_edit_aws_prog
  OPEN lcur_check_if_avoid_edit_aws_prog
  FETCH lcur_check_if_avoid_edit_aws_prog INTO li_rec_count
  CLOSE lcur_check_if_avoid_edit_aws_prog
  FREE lcur_check_if_avoid_edit_aws_prog
  FREE lpre_check_if_avoid_edit_aws_prog

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF  
  
  RETURN lb_return
  
END FUNCTION
#181129-00034 end

#190325-00039 begin
FUNCTION adzp050_check_if_sub_ins_ind_prog(p_prog_name,p_ind_type)
DEFINE
  p_prog_name STRING,
  p_ind_type  STRING
DEFINE
  ls_prog_name STRING,
  ls_ind_type  STRING,
  ls_sql       STRING,
  li_rec_count INTEGER
DEFINE
  lb_return  BOOLEAN
  
  LET ls_prog_name = p_prog_name
  LET ls_ind_type  = p_ind_type

  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from gzok_t ok                       ",
               " where ok.gzok001 = '",ls_prog_name,"' ",
               "   and ok.gzok002 = '",ls_ind_type,"'  " 
  #End:200215-00009
               
  PREPARE lpre_check_if_sub_ins_ind_prog FROM ls_sql
  DECLARE lcur_check_if_sub_ins_ind_prog CURSOR FOR lpre_check_if_sub_ins_ind_prog
  OPEN lcur_check_if_sub_ins_ind_prog
  FETCH lcur_check_if_sub_ins_ind_prog INTO li_rec_count
  CLOSE lcur_check_if_sub_ins_ind_prog
  FREE lcur_check_if_sub_ins_ind_prog
  FREE lpre_check_if_sub_ins_ind_prog

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF  
  
  RETURN lb_return
  
END FUNCTION
#190325-00039 end

#190529-00028 begin
FUNCTION adzp050_check_if_report_utility(p_prog_name)
DEFINE
  p_prog_name  STRING
DEFINE 
  ls_prog_name     STRING,
  ls_adzp178       STRING,
  lch_pipe         base.Channel,
  lb_program_exist BOOLEAN,
  ls_command       STRING

  LET ls_prog_name = p_prog_name

  LET ls_adzp178 = "adzp178"
  CALL sadzp050_zip_check_program_exists(ls_adzp178) RETURNING lb_program_exist
  
  IF lb_program_exist THEN 
    LET ls_command = "r.r ",ls_adzp178," 7 ",ls_prog_name
    DISPLAY cs_command_tag,ls_command
    LET lch_pipe = base.Channel.create()
    CALL lch_pipe.openPipe(ls_command, "r")    
    --RUN ls_command WITHOUT WAITING
  END IF
  
END FUNCTION
#190529-00028 end

#190618-00014 begin
FUNCTION adzp050_check_if_simple_sd_exists(p_prog_name)
DEFINE
  p_prog_name STRING
DEFINE
  ls_prog_name STRING,
  ls_sql       STRING,
  li_rec_count INTEGER
DEFINE
  lb_return  BOOLEAN
  
  LET ls_prog_name = p_prog_name

  #取得資料筆數
  #Begin:200215-00009
  LET ls_sql = "select count(1)                        ",
               "  from dzzc_t zc                       ",
               " where zc.dzzc001 = '",ls_prog_name,"' "
  #End:200215-00009
               
  PREPARE lpre_check_if_simple_sd_exists FROM ls_sql
  DECLARE lcur_check_if_simple_sd_exists CURSOR FOR lpre_check_if_simple_sd_exists
  OPEN lcur_check_if_simple_sd_exists
  FETCH lcur_check_if_simple_sd_exists INTO li_rec_count
  CLOSE lcur_check_if_simple_sd_exists
  FREE lcur_check_if_sub_ins_ind_prog
  FREE lpre_check_if_simple_sd_exists

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF  
  
  RETURN lb_return
  
END FUNCTION
#190618-00014 end

#200306-00006 begin
FUNCTION adzp050_check_if_deliver_user_could_checkout(p_user,p_mod_name,p_prog_name,p_topind)
DEFINE
  p_user      STRING,
  p_mod_name  STRING,
  p_prog_name STRING,
  p_topind    STRING
DEFINE
  ls_user      STRING,
  ls_mod_name  STRING,
  ls_prog_name STRING,
  ls_topind    STRING,
  ls_sql       STRING,
  lb_result    BOOLEAN,
  ls_status    STRING,
  li_rec_count INTEGER
DEFINE
  lb_return  BOOLEAN
  
  LET ls_user      = p_user
  LET ls_mod_name  = p_mod_name
  LET ls_prog_name = p_prog_name
  LET ls_topind    = p_topind

  LET lb_return = TRUE  
  
  CALL adzp050_check_if_deliver_user_exists(ls_user,ls_topind) RETURNING lb_result,ls_status
  IF lb_result AND ls_status = "Y" THEN 
    CALL adzp050_get_if_exists_mod_or_prod(ls_topind,ls_prog_name,ls_mod_name) RETURNING lb_result
    IF NOT lb_result THEN 
      LET lb_return = FALSE  
    END IF
  ELSE
    IF lb_result AND ls_status = "N" THEN
      LET lb_return = FALSE  
    END IF
  END IF
  
  RETURN lb_return
  
END FUNCTION

FUNCTION adzp050_check_if_deliver_user_exists(p_user,p_topind)
DEFINE
  p_user    STRING,
  p_topind  STRING
DEFINE
  ls_user      STRING,
  ls_topind    STRING,
  ls_sql       STRING,
  ls_status    VARCHAR(1),
  li_rec_count INTEGER
DEFINE
  lb_return  BOOLEAN,
  ls_return  STRING
  
  LET ls_user   = p_user
  LET ls_topind = p_topind

  LET ls_return = "N"
  
  #取得資料筆數
  LET ls_sql = "select count(*),coalesce(li.dzli003,'N') dzli003 ",
               "  from dzli_t li                                 ",
               " where li.dzli001 = '",ls_user,"'                ",
               "   and li.dzli002 = '",ls_topind,"'              ",
               " group by coalesce(li.dzli003,'N')               " 
  TRY                
    PREPARE lpre_check_if_deliver_user_exists FROM ls_sql
    DECLARE lcur_check_if_deliver_user_exists CURSOR FOR lpre_check_if_deliver_user_exists
    OPEN lcur_check_if_deliver_user_exists
    FETCH lcur_check_if_deliver_user_exists INTO li_rec_count,ls_status
    CLOSE lcur_check_if_deliver_user_exists
    FREE lcur_check_if_sub_ins_ind_prog
    FREE lpre_check_if_deliver_user_exists
  CATCH
    LET li_rec_count = 0
    LET ls_status = "N"
  END TRY  

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
    LET ls_return = "N"
  ELSE
    LET lb_return = TRUE
  END IF  
  LET ls_return = ls_status
  
  RETURN lb_return,ls_return
  
END FUNCTION

FUNCTION adzp050_get_if_exists_mod_or_prod(p_topind,p_prog_name,p_mod_name)
DEFINE
  p_topind     STRING,
  p_mod_name   STRING,
  p_prog_name  STRING
DEFINE
  ls_topind     STRING,
  ls_mod_name   STRING,
  ls_prog_name  STRING,
  ls_sql        STRING,
  li_rec_count  INTEGER
DEFINE
  lb_return  BOOLEAN

  LET ls_topind    = p_topind
  LET ls_mod_name  = p_mod_name
  LET ls_prog_name = p_prog_name

  #取得資料筆數
  LET ls_sql = "select (ljo.cnts + lko.cnts) cnts              ", --相加大於0表示模組或程式符合可簽出規則
               "  from (                                       ",
               "        select count(*) cnts                   ",
               "          from dzlj_t lj                       ",
               "         where lj.dzlj001 = '",ls_mod_name,"'  ",
               "           and lj.dzlj002 = '",ls_topind,"'    ",
               "       ) ljo,                                  ",
               "       (                                       ",
               "        select count(*) cnts                   ",
               "          from dzlk_t lk                       ",
               "         where lk.dzlk001 = '",ls_prog_name,"' ",
               "           and lk.dzlk002 = '",ls_topind,"'    ",
               "       ) lko                                   ",
               " where 1=1                                     "
                 
  TRY                                                      
    PREPARE lpre_get_if_exists_mod_or_prod FROM ls_sql
    DECLARE lcur_get_if_exists_mod_or_prod CURSOR FOR lpre_get_if_exists_mod_or_prod
    OPEN lcur_get_if_exists_mod_or_prod
    FETCH lcur_get_if_exists_mod_or_prod INTO li_rec_count
    CLOSE lcur_get_if_exists_mod_or_prod
    FREE lcur_check_if_sub_ins_ind_prog
    FREE lpre_get_if_exists_mod_or_prod
  CATCH  
    LET lb_return = FALSE
  END TRY  

  IF li_rec_count = 0 THEN
    LET lb_return = FALSE
  ELSE
    LET lb_return = TRUE
  END IF  
  
  RETURN lb_return
  
END FUNCTION
#200306-00006 end

#20200928-xxxxx begin
FUNCTION adzp050_get_if_indsd_module_exists(p_mod_name,p_prog_name) #201207-xxxxx
DEFINE
  p_mod_name   STRING,
  p_prog_name  STRING  #201207-xxxxx
DEFINE
  ls_mod_name   STRING,
  ls_prog_name  STRING,  #201207-xxxxx
  ls_sql        STRING,
  li_rec_count  INTEGER
DEFINE
  lb_return  BOOLEAN

  LET ls_mod_name  = p_mod_name.toUpperCase()
  LET ls_prog_name = p_prog_name.toLowerCase()
  
  LET li_rec_count = 0

  #取得資料筆數
  LET ls_sql = "select count(*) cnts                  ", 
               "  from gzcb_t cb                      ",
               " where cb.gzcb001 = 1212              ",
               "   and cb.gzcb003 = 'Y'               ",
               "   and cb.gzcb002 = '",ls_mod_name,"' "
                 
  TRY                                                      
    PREPARE lpre_get_if_indsd_module_exists FROM ls_sql
    DECLARE lcur_get_if_indsd_module_exists CURSOR FOR lpre_get_if_indsd_module_exists
    OPEN lcur_get_if_indsd_module_exists
    FETCH lcur_get_if_indsd_module_exists INTO li_rec_count
    CLOSE lcur_get_if_indsd_module_exists
    FREE lcur_get_if_indsd_module_exists
    FREE lpre_get_if_indsd_module_exists
  CATCH  
    LET lb_return = FALSE
  END TRY  

  IF li_rec_count = 0 THEN
    IF ls_prog_name.getIndexOf("_ux",1) > 0 THEN 
      LET lb_return = TRUE
    ELSE 
      LET lb_return = FALSE
    END IF  
  ELSE
    LET lb_return = TRUE
  END IF  
  
  RETURN lb_return
  
END FUNCTION
#20200928-xxxxx end

#201207-xxxxx begin
FUNCTION adzp050_get_if_ux_program(p_prog_name)
DEFINE
  p_prog_name   STRING
DEFINE
  ls_prog_name  STRING,
  ls_sql        STRING,
  li_rec_count  INTEGER
DEFINE
  lb_return  BOOLEAN

  LET ls_prog_name = p_prog_name.toLowerCase()

  IF ls_prog_name.getIndexOf("_ux",1) > 0 THEN 
    LET lb_return = TRUE
  ELSE
    LET lb_return = FALSE
  END IF
  
  RETURN lb_return
  
END FUNCTION
#201207-xxxxx end

#31PGS-02431-20200424 ---s
FUNCTION adzp050_dwn_notice(p_prog_name)
   DEFINE   p_prog_name           STRING
   DEFINE   l_cmd                 STRING
   DEFINE   l_logname             STRING
   DEFINE   l_log_path            STRING
   DEFINE   lo_collect_messages   STRING 
   DEFINE   lch_cmd               base.Channel                                                                                                                         
   DEFINE   ls_str                STRING
   DEFINE   ls_err_msg            STRING                                                                                                                                               
   DEFINE   ls_result             STRING 


   LET ls_str     = ''
   LET ls_err_msg = ''
 
   LET l_cmd = "r.dwn_notice ",p_prog_name
   DISPLAY "xxdwn_notice:",l_cmd
  #LET l_cmd = "r.dwn_notice aapi011"
   RUN l_cmd
   LET l_logname = "d_notice.",p_prog_name,".txt"
   LET l_log_path = os.Path.join(FGL_GETENV("TEMPDIR"),l_logname) 
   LET lch_cmd = base.Channel.create()
   CALL lch_cmd.openFile(l_log_path, "r")                                                                                                    
   WHILE lch_cmd.read(ls_result)
      LET ls_str = ls_str CLIPPED,ls_result CLIPPED ,'\n'
   END WHILE
   CALL lch_cmd.close()

   LET ls_err_msg = ls_str
   INITIALIZE g_errparam TO NULL
   LET g_errparam.type = "2" #資訊                                                                                                                               
   LET g_errparam.code = "adz-00023"
   LET g_errparam.popup = TRUE
   LET g_errparam.replace[1] = ls_err_msg
   CALL cl_err()
END FUNCTION
#31PGS-02431-20200424 ---e

#231002-00004#1 begin
FUNCTION adzp050_get_freestyle_unlocksection(p_prog_name,p_dgenv,p_lang)
DEFINE
  p_dgenv      STRING,
  p_prog_name  STRING,
  p_lang       STRING
DEFINE
  ls_prog_name  STRING,
  ls_dgenv      STRING,
  ls_lang       STRING,
  ls_sql        STRING,
  li_ax_cnt     INTEGER,
  li_bc_cnt     INTEGER,
  lb_result     BOOLEAN,
  ls_free_desc  VARCHAR(1000),
  ls_sec_desc   VARCHAR(1000),
  li_rec_count  INTEGER
DEFINE
  ls_rtn_free_desc  STRING,
  ls_rtn_sec_desc   STRING
DEFINE
  ls_message2 STRING #PROG_INFO

  LET ls_prog_name = p_prog_name
  LET ls_dgenv     = p_dgenv
  LET ls_lang      = p_lang

  LET lb_result = TRUE 
  
  LET ls_sql = "SELECT AX.CNTS AX_CNTS,                                                   ",
               "       CASE WHEN AX.CNTS > 0 THEN VT.FREE_DESC ELSE ' ' END FREE_DESC,    ",
               "       BC.CNTS BC_CNTS,                                                   ",
               "       CASE WHEN BC.CNTS > 0 THEN VT.SEC_DESC ELSE ' ' END SEC_DESC       ",
               "  FROM (                                                                  ",
               "         SELECT '",ls_prog_name,"'  FILENAME,                             ",
               "                '",ls_dgenv,"'      DGENV,                                ",
               "                ZE1.GZZE003         SEC_DESC,                             ",
               "                ZE2.GZZE003         FREE_DESC                             ",
               "           FROM DUAL                                                      ",
               "           JOIN GZZE_T ZE1                                                ",
               "             ON ZE1.GZZE001 = 'adz-01785'                                 ",
               "            AND ZE1.GZZE002 = '",ls_lang,"'                               ",
               "           JOIN GZZE_T ZE2                                                ",
               "             ON ZE2.GZZE001 = 'adz-01786'                                 ",
               "            AND ZE2.GZZE002 = '",ls_lang,"'                               ",
               "       ) VT                                                               ",
               "  LEFT OUTER JOIN (                                                       ",
               "                    SELECT AX.DZAX001, AX.DZAX006, COUNT(*) CNTS          ", --FREE STYLE
               "                      FROM DZAX_T AX                                      ",
               "                     WHERE 1=1                                            ",
               "                       AND AX.DZAXSTUS = 'Y'                              ",
               "                       AND AX.DZAX003 = 'Y'                               ",
               "                     GROUP BY AX.DZAX001, AX.DZAX006                      ",
               "                   ) AX                                                   ",
               "               ON AX.DZAX001 = VT.FILENAME                                ",
               "              AND AX.DZAX006 = VT.DGENV                                   ",
               "  LEFT OUTER JOIN (                                                       ",
               "                    SELECT BC.DZBC001, BC.DZBC007, COUNT(*) CNTS          ", --解開 SECTION                      
               "                      FROM DZBD_T BD                                      ",
               "                      INNER JOIN DZBC_T BC                                ",
               "                              ON BC.DZBC001  = BD.DZBD001                 ",
               "                             AND BC.DZBC004  = BD.DZBD003                 ",
               "                             AND BC.DZBC003  = BD.DZBD002                 ",
               "                             AND BC.DZBC005  = BD.DZBD004                 ",
               "                     WHERE BC.DZBCSTUS = 'Y'                              ",
               "                       AND BC.DZBC002  = (                                ",
               "                                           SELECT MAX(AF.DZAF004)         ",
               "                                             FROM DZAF_T AF               ",
               "                                            WHERE AF.DZAF001 = BD.DZBD001 ",
               "                                              AND AF.DZAF010 = BC.DZBC007 ", 
               "                                         )                                ",
               "                       AND BD.DZBD004  <> 's'                             ",
               "                     GROUP BY BC.DZBC001, BC.DZBC007                      ",     
               "                   ) BC                                                   ",
               "               ON BC.DZBC001 = VT.FILENAME                                ",
               "              AND BC.DZBC007 = VT.DGENV                                   ",
               " WHERE 1=1                                                                "
                 
  TRY                                                      
    PREPARE lpre_get_freestyle_unlocksection FROM ls_sql
    DECLARE lcur_get_freestyle_unlocksection CURSOR FOR lpre_get_freestyle_unlocksection
    OPEN lcur_get_freestyle_unlocksection
    FETCH lcur_get_freestyle_unlocksection INTO li_ax_cnt,ls_free_desc,li_bc_cnt,ls_sec_desc
    CLOSE lcur_get_freestyle_unlocksection
    FREE lcur_get_freestyle_unlocksection
    FREE lpre_get_freestyle_unlocksection
  CATCH  
    LET lb_result = FALSE
  END TRY  

  LET ls_rtn_free_desc = ls_free_desc
  LET ls_rtn_sec_desc = ls_sec_desc
  
  #PROG_INFO -s
  CALL sadzp000_msg_get_message("adz-01806",ls_lang) RETURNING ls_message2 #,所以畫面增減欄位需要人工撰寫對應的程式段落

  IF ls_rtn_free_desc <> " " THEN
     LET ls_rtn_free_desc = ls_rtn_free_desc,ls_message2
  END IF

  IF ls_rtn_sec_desc <> " " AND ls_rtn_free_desc = " " THEN
     LET ls_rtn_sec_desc = ls_rtn_sec_desc,ls_message2
  END IF
  #PROG_INFO -e

  RETURN ls_rtn_free_desc,ls_rtn_sec_desc
  
END FUNCTION
#231002-00004#1 end

#PROG_INFO -s
FUNCTION adzp050_show_prog_info(p_prog_name, p_prog_ver, p_identity)
DEFINE p_prog_name STRING,
       p_prog_ver  SMALLINT,
       p_identity  STRING
DEFINE ls_sql       STRING,
       li_cnt1      SMALLINT,
       li_cnt2      SMALLINT,
       ls_message1  STRING,
       ls_message2  STRING,
       ls_prog_info STRING

  IF p_prog_ver IS NULL THEN
    LET p_prog_ver = 0
  END IF
  
  LET ls_sql = "select count(1)                                      ",
               "  from dzax_t ax                                     ",
               " where ax.dzax001 = '",p_prog_name,"'                ",
               "   and ax.dzax003 = 'Y'                              ",
               "   and ax.dzaxstus = 'Y'                             ",
              #"   and ax.dzax006 = (                                ",
              #"                      select min(af.dzaf010) dzaf010 ",
              #"                        from dzaf_t af               ",
              #"                       where af.dzaf001 = ax.dzax001 ",
              #"                         and af.dzaf005 IN ('M','S') ",
              #"                    )                                " 
               "   and ax.dzax006 = '",p_identity,"'                 ", 
               "   and exists (select 1 from dzaf_t                  ",
               "                where dzaf001 = ax.dzax001           ",
               "                  and dzaf005 in ('M','S')           ",
               "                  and dzaf010 = ax.dzax006)          "
  PREPARE prep_turn_freestyle FROM ls_sql
  EXECUTE prep_turn_freestyle INTO li_cnt1
  FREE prep_turn_freestyle 

  LET ls_sql = "select count(1)                                       ",
               "  from dzbc_t bc                                      ",
               " where bc.dzbc001  = '",p_prog_name,"'                ",
               "   and bc.dzbc002  = ",p_prog_ver                      ,
               "   and bc.dzbc005 <> 's'                              ",
               "   and bc.dzbcstus = 'Y'                              ",
              #"   and bc.dzbc007  = (                                ",
              #"                       select min(af.dzaf010) dzaf010 ",
              #"                         from dzaf_t af               ",
              #"                        where af.dzaf001 = bc.dzbc001 ",
              #"                         and af.dzaf005 IN ('M','S')  ",
              #"                     )                                " 
               "   and bc.dzbc007  = '",p_identity,"'"
  PREPARE prep_unlock_section FROM ls_sql
  EXECUTE prep_unlock_section INTO li_cnt2
  FREE prep_unlock_section 

  CALL sadzp000_msg_get_message("adz-01806",ms_lang) RETURNING ls_message2 #,所以畫面增減欄位需要人工撰寫對應的程式段落

  CASE
    WHEN li_cnt1>0 AND li_cnt2>0
      CALL sadzp000_msg_get_message("adz-01805",ms_lang) RETURNING ls_message1 #%1 已經解開section且轉為free style
      CALL sadzp000_msg_replace_message(ls_message1,p_prog_name) RETURNING ls_message1
      LET ls_prog_info = ls_message1,ls_message2

    WHEN li_cnt2>0
      CALL sadzp000_msg_get_message("adz-01803",ms_lang) RETURNING ls_message1 #%1 已經解開section
      CALL sadzp000_msg_replace_message(ls_message1,p_prog_name) RETURNING ls_message1
      LET ls_prog_info = ls_message1,ls_message2

    WHEN li_cnt1>0
      CALL sadzp000_msg_get_message("adz-01804",ms_lang) RETURNING ls_message1 #%1 已經轉為free style
      CALL sadzp000_msg_replace_message(ls_message1,p_prog_name) RETURNING ls_message1
      LET ls_prog_info = ls_message1,ls_message2
    
    OTHERWISE
      LET ls_prog_info = ""

  END CASE

  MESSAGE ls_prog_info ATTRIBUTE (RED)

  RETURN ls_prog_info
END FUNCTION
#PROG_INFO -e
 
#OVERWRITE -s
FUNCTION adzp050_chk_sql_is_overwritten(p_prog_name, p_prog_ver, p_identity)
DEFINE p_prog_name STRING,
       p_prog_ver  SMALLINT,
       p_identity  STRING
DEFINE ls_sql      STRING,
       li_i        SMALLINT,
       li_j        SMALLINT,
       ls_apt_list STRING,
       ls_message1 STRING,
       ls_message2 STRING
DEFINE la_overwritten_list DYNAMIC ARRAY OF RECORD
                           add_point    LIKE dzba_t.dzba003, #add-point名稱
                           section_mark LIKE dzba_t.dzba009  #下方硬框架註解
                           END RECORD
DEFINE ls_return STRING

  IF p_prog_ver IS NULL THEN
    LET p_prog_ver = 0
  END IF

  LET ls_sql = "select distinct dzba003,dzba009                                                                   ",
               "  from dzba_t                                                                                     ",
               " inner join dzbb_t on dzbb001=dzba001 and dzbb002=dzba003 and dzbb003=dzba004 and dzbb004=dzba005 ",
               " inner join dzej_t on dzej001='ADZP163_MODI_ADDPOINT' and dzej002=dzbb002                         ",
               " where dzba001 = '",p_prog_name,"'                                                                ",
               "   and dzba002 = ",p_prog_ver                                                                      ,
               "   and dzba003 <> 'statechange.b_update'                                                          ",
               "   and dzba010 = '",p_identity,"'                                                                 ",
               "   and ((dzba009 = 'Y') or (dzbb098 like '%'||dzej003||'%'))                                      ",
               " order by dzba003                                                                                 "
  #DISPLAY "[debug]adzp050_chk_sql_is_overwritten:dzba_t ls_sql=",ls_sql #tode
  PREPARE lpre_overwritten_list FROM ls_sql
  DECLARE lcur_overwritten_list CURSOR FOR lpre_overwritten_list
  LET li_i = 1
  FOREACH lcur_overwritten_list INTO la_overwritten_list[li_i].*    
    LET li_i = li_i + 1
  END FOREACH
  CALL la_overwritten_list.deleteElement(li_i)

  LET ls_apt_list = NULL
  FOR li_j=1 TO la_overwritten_list.getLength()
    IF ls_apt_list IS NULL THEN
      LET ls_apt_list = la_overwritten_list[li_j].add_point CLIPPED
    ELSE
      LET ls_apt_list = ls_apt_list,",",la_overwritten_list[li_j].add_point CLIPPED
    END IF
  END FOR

  IF ls_apt_list IS NOT NULL THEN
    CALL sadzp000_msg_get_message("adz-01809",ms_lang) RETURNING ls_message1 #溫馨提醒:工具偵測到Section區塊的SQL有被覆寫的狀況,規格欄位調整後可能需要人工調整SQL.
    #20241021 -s : 單純提醒,不條列細節,避免誤判,就讓開發人員自己去找即可.
    #CALL sadzp000_msg_get_message("adz-01810",ms_lang) RETURNING ls_message2 #需要檢查的add-point有 %1
    #CALL sadzp000_msg_replace_message(ls_message2,ls_apt_list) RETURNING ls_message2
    #LET ls_return = ls_message1,"\n",ls_message2
    LET ls_return = ls_message1
    MESSAGE ls_return ATTRIBUTE (RED) #20241021 -add
    #20241021 -e
  END IF

  RETURN ls_return
END FUNCTION
#OVERWRITE -e

#241203-00006#1 begin
FUNCTION adzp050_check_if_prod_center()
DEFINE
  ls_sql      STRING,
  lv_obj_type VARCHAR(60),
  ls_obj_type STRING
DEFINE
  lb_return  BOOLEAN  

  #取得資料筆數
  &ifdef is_pgs
  LET ls_sql = "select upper(dos.object_type) obj_type ",
               "  from dba_objects dos                 ",
               " where dos.object_name = 'dzlm_t'      ",
               "   and dos.owner = 'ds'                "
  &else
  LET ls_sql = "SELECT UPPER(DOS.OBJECT_TYPE) OBJ_TYPE ",
               "  FROM DBA_OBJECTS DOS                 ",
               " WHERE DOS.OBJECT_NAME = 'DZLM_T'      ",
               "   AND DOS.OWNER = 'DS'                "
  &endif
    
  PREPARE lpre_check_if_prod_center FROM ls_sql
  DECLARE lcur_check_if_prod_center CURSOR FOR lpre_check_if_prod_center
  OPEN lcur_check_if_prod_center
  FETCH lcur_check_if_prod_center INTO lv_obj_type
  CLOSE lcur_check_if_prod_center
  FREE lcur_check_if_prod_center
  FREE lpre_check_if_prod_center

  LET ls_obj_type = lv_obj_type

  LET lb_return = FALSE 
  IF (ls_obj_type = "VIEW") OR (ls_obj_type = "FOREIGN TABLE") THEN 
    LET lb_return = TRUE 
  ELSE 
    LET lb_return = FALSE 
  END IF  
  
  RETURN lb_return
  
END FUNCTION
#241203-00006#1 end
