      *>--- conformance-case
      *> id: r85-program-incomplete-without-debugging-line-control
      *> rules: [1985-SR-VI.7.3-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-program-incomplete-without-debugging-line:
      *> the IF statement has another statement, in a line that is no
      *> debugging line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBIFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           IF X = "A"
           DISPLAY "A"
      D    DISPLAY "DEBUGGING LINE"
           END-IF.
           DISPLAY "END".
           STOP RUN.
