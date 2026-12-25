      *>--- conformance-case
      *> id: r85-index-name-compared-with-alphanumeric-control
      *> rules: [1985-SR-VI.6.3.1.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.3: "Relation tests may be made only between:"
      *> with an index-name, "Two index-names", "An index-name and a
      *> numeric data item or numeric literal" and "An index data item
      *> and an index-name".
      *> The control of
      *> r85-index-name-compared-with-alphanumeric: the item is
      *> numeric. The occurrence number 3 is equal to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11IXAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       01  X PIC X VALUE "3".
       01  N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           IF IX = N DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
