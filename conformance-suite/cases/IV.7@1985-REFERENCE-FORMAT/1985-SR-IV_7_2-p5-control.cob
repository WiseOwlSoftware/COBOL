      *>--- conformance-case
      *> id: 1985-SR-IV_7_2-p5-control
      *> rules: [1985-SR-IV.7.2-p5, 1985-SR-IV.7.2-p10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_7_2-p5: the statement begins in
      *> character position 12, the first of area B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09AR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "1 " A.
           STOP RUN.
