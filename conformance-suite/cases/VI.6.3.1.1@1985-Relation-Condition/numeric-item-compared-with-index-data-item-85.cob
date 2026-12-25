      *>--- conformance-case
      *> id: numeric-item-compared-with-index-data-item-85
      *> rules: [1985-SR-VI.6.3.1.1.3-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: numeric-item-compared-with-index-data-item-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.3: "Relation tests may be made only between:"
      *> two index-names, an index-name and a numeric data item or
      *> literal, and "An index data item and an index-name or another
      *> index data item." The subject is a numeric data item and the
      *> object an index data item. Fails if only the subject is
      *> examined, or if only a literal is refused beside an index data
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NIXDI.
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
<<         IF N = XD DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
