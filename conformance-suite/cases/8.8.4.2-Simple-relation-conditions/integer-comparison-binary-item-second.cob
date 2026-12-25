      *>--- conformance-case
      *> id: integer-comparison-binary-item-second
      *> rules: [2002-SR-8.8.4.1.1.4-p1, 2014-SR-8.8.4.1.1.4-p1,
      *>    SR-8.8.4.2.5-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: integer-comparison-binary-item-second-control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.5 (§2002:8.8.4.1.1.4, §2014:8.8.4.1.1.4): "The
      *> numeric integer operand shall be an integer literal or an
      *> integer numeric data item of usage display or national." The
      *> numeric operand of the marked relation is the second one, an
      *> integer item of usage BINARY; the first is alphanumeric.
      *> Fails if only a numeric first operand is held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTBIN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X3 PIC X(3) VALUE "005".
       01  C3 PIC 9(3) USAGE BINARY VALUE 5.
       01  D3 PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF X3 = C3
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           ADD C3 TO D3
           IF D3 = 10
               DISPLAY "SUM 10"
           END-IF
           STOP RUN.
