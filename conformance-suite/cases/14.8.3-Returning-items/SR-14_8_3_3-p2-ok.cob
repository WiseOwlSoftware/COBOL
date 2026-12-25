      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-ok
      *> rules: [SR-14.8.3.3-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of SR-14_8_3_3-p2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETALIGN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "RETALIGNS-C" AS NESTED RETURNING W
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETALIGNS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM RETALIGNS-C.
       END PROGRAM RETALIGN-C.
