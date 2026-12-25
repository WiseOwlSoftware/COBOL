      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_1-2-ok
      *> rules: [2002-SR-14.7.2.2-L3.1, 2014-SR-14.8.2.2-L3.1,
      *>    GR-14.8.3.3-L3.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_7_2_2-L3_1-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE-2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC Z(4)9.99 LOCALE  SIZE IS 20.
       PROCEDURE DIVISION.
           CALL "SUBP-C" AS NESTED RETURNING X
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC Z(4)9.99 LOCALE  SIZE IS 20.
       PROCEDURE DIVISION RETURNING R.
           MOVE 5 TO R
           EXIT PROGRAM.
       END PROGRAM SUBP-C.
       END PROGRAM MAINP-C.
