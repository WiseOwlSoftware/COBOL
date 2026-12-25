      *>--- conformance-case
      *> id: linage-footing-operand-not-unsigned-integer-control
      *> rules: [SR-13.18.34.3-2, 2014-SR-13.18.34.2-2,
      *>    2002-SR-13.16.32.2-1, 1985-SR-VII.3.7.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.34.3 SR2: "Data-name-1, data-name-2, data-name-3,
      *> and data-name-4 shall reference elementary unsigned numeric
      *> integer data items." (§1985:VII.3.7.3 SR1, §2002:13.16.32.2 SR1
      *> and §2014:13.18.34.2 SR2 require the same.)
      *> The control of linage-footing-operand-not-unsigned-integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DFTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "S7DFTC.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 7 LINES WITH FOOTING AT FT-LINE.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FT-LINE PIC 9(3) VALUE 6.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           DISPLAY "PRINT FILE CLOSED".
           STOP RUN.
