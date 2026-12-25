      *>--- conformance-case
      *> id: r85-set-integer-item-to-integer-item
      *> rules: [1985-GR-VI.6.23.4-3, 1985-GR-VI.6.23.4-5]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-set-integer-item-to-integer-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.4 GR3c: "If identifier-1 does not reference an
      *> index data item, it may be set only to an occurrence number
      *> that corresponds to the value of index-name-2. Neither
      *> identifier-2 nor integer-1 can be used in this case." GR5,
      *> table 1, says No.
      *> The integer item K is set to the integer item M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STKM.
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
<<         SET K TO M.
           SET IX TO 1.
           DISPLAY G.
           STOP RUN.
