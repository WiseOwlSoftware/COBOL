      *>--- conformance-case
      *> id: 1985-GR-IV_4_3_4-p3-control
      *> rules: [1985-GR-IV.4.3.4-p3]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [intrinsic-function-module]
      *>---
      *> The control of 1985-GR-IV_4_3_4-p3: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTMOV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC               PIC X(5) VALUE "abcde".
       01  N                 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N = FUNCTION LENGTH(SRC).
           IF N = 5 DISPLAY "OK".
           STOP RUN.
