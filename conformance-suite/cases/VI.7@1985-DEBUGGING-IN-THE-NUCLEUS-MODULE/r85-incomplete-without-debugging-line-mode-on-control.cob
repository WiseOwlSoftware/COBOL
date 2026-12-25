      *>--- conformance-case
      *> id: r85-incomplete-without-debugging-line-mode-on-control
      *> rules: [1985-SR-VI.7.3-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-incomplete-without-debugging-line-mode-on:
      *> the IF statement has another statement, in a line that is no
      *> debugging line. The mode is on, so the debugging line shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           IF X = "A"
      D    DISPLAY "DEBUGGING LINE"
           CONTINUE
           END-IF.
           DISPLAY "END".
           STOP RUN.
