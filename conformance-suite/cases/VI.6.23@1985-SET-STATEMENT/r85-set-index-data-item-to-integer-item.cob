      *>--- conformance-case
      *> id: r85-set-index-data-item-to-integer-item
      *> rules: [1985-GR-VI.6.23.4-3, 1985-GR-VI.6.23.4-5]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-set-index-data-item-to-integer-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.4 GR3b: "If identifier-1 references an index
      *> data item, it may be set equal to either the content of
      *> index-name-2 or identifier-2 where identifier-2 also
      *> references an index data item". GR5, table 1, says No.
      *> The index data item XD is set to the integer item M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STXM.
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
<<         SET XD TO M.
           SET IX TO 1.
           SET IX TO XD.
           SET K TO IX.
           DISPLAY G.
           STOP RUN.
