      *>--- conformance-case
      *> id: r85-picture-numeric-19-digits-control
      *> rules: [1985-GR-VI.5.9.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-numeric-19-digits: the item has 18
      *> digit positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85D19C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(18).
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO N.
           IF N = 5 DISPLAY "FIVE" ELSE DISPLAY "NOT FIVE".
           STOP RUN.
