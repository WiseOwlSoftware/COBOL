      *>--- conformance-case
      *> id: 1985-SR-VI_6_3_1_1_3-p1-control
      *> rules: [1985-SR-VI.6.3.1.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-VI_6_3_1_1_3-p1: an index-name stands
      *> in the place of the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       01  XD USAGE INDEX.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           SET XD TO IX.
           IF XD = IX DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
