      *>--- conformance-case
      *> id: call-85-using-by-reference-function-ok
      *> rules: [1985-SR-X.5.2.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of call-85-using-by-reference-function:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALFR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CALFRS-C" USING W.
           STOP RUN.
       END PROGRAM CALFR-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALFRS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALFRS-C.
