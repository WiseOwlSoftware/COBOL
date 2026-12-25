      *>--- conformance-case
      *> id: pb5978-set-integer-item-cites-gr3c-85
      *> rules: [1985-GR-VI.6.23.4-3, 1985-GR-VI.6.23.4-5]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: pb5978-set-integer-item-cites-gr3c-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.4 GR3c: "If identifier-1 does not reference an
      *> index data item, it may be set only to an occurrence number
      *> that corresponds to the value of index-name-2. Neither
      *> identifier-2 nor integer-1 can be used in this case." GR5,
      *> table 1, says No.
      *> The integer item K is set to an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5978S1.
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
<<         SET K TO 3.
           SET IX TO 1.
           DISPLAY G.
           STOP RUN.
