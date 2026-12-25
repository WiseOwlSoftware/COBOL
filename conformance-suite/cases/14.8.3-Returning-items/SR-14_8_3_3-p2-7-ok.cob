      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-7-ok
      *> rules: [2002-SR-14.7.2.2-p2, 2014-SR-14.8.2.2-p2,
      *>    SR-14.8.3.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of SR-14_8_3_3-p2-7:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
           CALL "SUBP-C" AS NESTED RETURNING X
           DISPLAY "OK"
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT PROGRAM.
       END PROGRAM SUBP-C.
       END PROGRAM MAINP-C.
