#+ Version..: T100-
#+ 
#+ 產生q_total的帳號:tiptop
#+ 產生q_total的時間:2026-08-12 14:14:53
PUBLIC FUNCTION q_azzi650(lc_form)
   DEFINE lc_form STRING
   CASE lc_form
      WHEN "q_ecaa001" CALL q_ecaa001()
      WHEN "q_faac001" CALL q_faac001()
      WHEN "q_glaa" CALL q_glaa()
      WHEN "q_glac002_8" CALL q_glac002_8()
      WHEN "q_gzcb001" CALL q_gzcb001()
      WHEN "q_mmcu001" CALL q_mmcu001()
      WHEN "q_nman001" CALL q_nman001()
      WHEN "q_ooai001" CALL q_ooai001()
      WHEN "q_oocq002" CALL q_oocq002()
      WHEN "q_ooef001" CALL q_ooef001()
      WHEN "q_ooef001_2" CALL q_ooef001_2()
      WHEN "q_ooeg001_9" CALL q_ooeg001_9()
      WHEN "q_pmaa001_4" CALL q_pmaa001_4()
      WHEN "q_pmam001" CALL q_pmam001()
      WHEN "q_stae001_5" CALL q_stae001_5()
      WHEN "q_xmah001" CALL q_xmah001()
      WHEN "no_show" EXIT CASE
   END CASE
END FUNCTION
