      *>--- conformance-case
      *> id: cond-name-without-value-in-ws-85-control
      *> rules: [1985-GR-VI.5.15.6-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of cond-name-without-value-in-ws-85:
      *> The condition-name entry has its VALUE clause, and W-A is
      *> true for the initial value of W and false for another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V88WSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "A".
           88  W-A VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           IF W-A DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           MOVE "B" TO W.
           IF W-A DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           STOP RUN.
