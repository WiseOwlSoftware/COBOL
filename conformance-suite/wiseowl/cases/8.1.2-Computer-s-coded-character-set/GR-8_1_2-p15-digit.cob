      *>--- conformance-case
      *> id: GR-8_1_2-p15-digit
      *> rules: [GR-8.1.2-p15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.1.2: ZERO and the numeric digit 0 have one national
      *> value (WiseOwl: U+0030, DOC-A.1-32; ORD = code unit + 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G812P15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N9 PIC 9(3) USAGE NATIONAL VALUE 100.
       01 X9 REDEFINES N9 PIC N(3).
       01 D  PIC ZZ9.
       01 Z1 PIC N.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD(X9(3:1)) TO D
           DISPLAY "DIGIT0=" D
           MOVE ZERO TO Z1
           MOVE FUNCTION ORD(Z1) TO D
           DISPLAY "ZERO  =" D
           IF X9(2:2) = ZERO
              DISPLAY "EQUAL"
           END-IF
           STOP RUN.
