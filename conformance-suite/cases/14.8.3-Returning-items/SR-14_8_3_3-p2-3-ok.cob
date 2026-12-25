      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-3-ok
      *> rules: [2014-SR-14.8.2.2-p2, SR-14.8.3.3-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of SR-14_8_3_3-p2-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDYN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN.
           CALL "RETDYNS-C" AS NESTED RETURNING W
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDYNS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM RETDYNS-C.
       END PROGRAM RETDYN-C.
