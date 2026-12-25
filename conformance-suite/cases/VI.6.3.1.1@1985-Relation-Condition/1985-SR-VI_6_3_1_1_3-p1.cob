      *>--- conformance-case
      *> id: 1985-SR-VI_6_3_1_1_3-p1
      *> rules: [1985-SR-VI.6.3.1.1.3-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_3_1_1_3-p1-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.3: "Relation tests may be made only between"
      *> two index-names, an index-name and a numeric data item or
      *> literal, and "An index data item and an index-name or another
      *> index data item."
      *> An index data item is compared with a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       01  XD USAGE INDEX.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           SET XD TO IX.
<<         IF XD = 3 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
