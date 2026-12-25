      *>--- conformance-case
      *> id: numeric-item-compared-with-index-data-item-85-control
      *> rules: [1985-SR-VI.6.3.1.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of numeric-item-compared-with-index-data-item-85:
      *> the subject is an index-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NIXDIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       01  XD USAGE INDEX.
       01  N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           SET XD TO IX.
           IF IX = XD DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
