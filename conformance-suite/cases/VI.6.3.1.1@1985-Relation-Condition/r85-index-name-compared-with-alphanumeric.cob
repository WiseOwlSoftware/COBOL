      *>--- conformance-case
      *> id: r85-index-name-compared-with-alphanumeric
      *> rules: [1985-SR-VI.6.3.1.1.3-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-index-name-compared-with-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.3: "Relation tests may be made only between:"
      *> with an index-name, "Two index-names", "An index-name and a
      *> numeric data item or numeric literal" and "An index data item
      *> and an index-name".
      *> The index-name is compared with an alphanumeric item. Fails if
      *> any data item is let stand beside an index-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11IXA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       01  X PIC X VALUE "3".
       01  N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
<<         IF IX = X DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
