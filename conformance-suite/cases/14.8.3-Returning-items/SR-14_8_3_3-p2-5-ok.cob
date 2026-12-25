      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-5-ok
      *> rules: [2002-SR-14.7.2.2-p2, 2014-SR-14.8.2.2-p2,
      *>    SR-14.8.3.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of SR-14_8_3_3-p2-5:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSIGN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(4).
       PROCEDURE DIVISION.
       MAIN.
           CALL "RETSIGNS-C" AS NESTED RETURNING W
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSIGNS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(4).
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM RETSIGNS-C.
       END PROGRAM RETSIGN-C.
