      *>--- conformance-case
      *> id: leap_second_in_a_false_path_does_not_act
      *> rules: [GR-7.1-T2.10, 2014-GR-7.1-T1.12, 2014-GR-7.3.15.3-7,
      *>    GR-7.3.17.4-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.1 table 2 (§2014:7.1 table 1): the LEAP-SECOND
      *> directive is processed in the compilation stage, whose input is
      *> the structured compilation group (§2023:7.2.1), and the lines
      *> of a false path are not there. So no directive with ON is in
      *> effect, and "a LEAP-SECOND directive with the OFF phrase is
      *> implied" (§2023:7.3.17.4 GR1): the seconds of a formatted time
      *> are "less than 60" (GR7).
      *> A compiler that applies the directive before the IF directive
      *> takes 235960 for a time and shows VALID twice.
       >>DEFINE F AS 1
       >>IF F = 2
       >>LEAP-SECOND ON
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPFP.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION TEST-FORMATTED-DATETIME ("hhmmss" "235959") = 0
               DISPLAY "59 VALID"
           ELSE
               DISPLAY "59 NOT VALID"
           END-IF.
           IF FUNCTION TEST-FORMATTED-DATETIME ("hhmmss" "235960") = 0
               DISPLAY "60 VALID"
           ELSE
               DISPLAY "60 NOT VALID"
           END-IF.
           STOP RUN.
