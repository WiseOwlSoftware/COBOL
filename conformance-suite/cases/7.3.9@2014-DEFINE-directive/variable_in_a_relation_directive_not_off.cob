      *>--- conformance-case
      *> id: variable_in_a_relation_directive_not_off
      *> rules: [2014-GR-7.3.9.3-2, 2002-GR-7.2.9.3-2, GR-7.3.11.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-GR-7_3_9_3-2: another DEFINE directive
      *> after the one with the OFF phrase gives V its value again
      *> (§2014:7.3.9.3 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OFF1C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>DEFINE V OFF
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "ONE"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
