      *>--- conformance-case
      *> id: r85-set-index-data-item-to-integer-item-control
      *> rules: [1985-GR-VI.6.23.4-3, 1985-GR-VI.6.23.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-set-index-data-item-to-integer-item: the
      *> item is set to an index-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STXMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  XD USAGE IS INDEX.
       01  XE USAGE IS INDEX.
       01  M PIC 9 VALUE 3.
       01  G.
           05  K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           SET XE TO IX.
           SET XD TO IX.
           SET IX TO 1.
           SET IX TO XD.
           SET K TO IX.
           DISPLAY G.
           STOP RUN.
