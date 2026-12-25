      *>--- conformance-case
      *> id: multiply-composite-over-18-digits-control
      *> rules: [1985-SR-VI.6.20.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> multiply-composite-over-18-digits:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC 9(18) VALUE 1.
       01 B1 PIC V9(5) VALUE 0.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY 2 BY A1.
           DISPLAY "DONE".
           STOP RUN.
