      *>--- conformance-case
      *> id: pb5924-identifier-subscript-unqualified-85
      *> rules: [1985-SR-IV.4.3.8.5.1-p2, 1985-GR-IV.6.4.1.2-p5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows that the name is not unique"}
      *> control: pb5924-identifier-subscript-unqualified-85-control
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.8.5.1 (cite.py: OK): "must be followed by a syntactically correct combination of qualifiers, subscripts, or reference modifiers"
      *> T is not unique; T (2) carries a subscript but no qualifier, so it is not an identifier: refused.
      *> §1985:IV.6.4.1.2: "The term 'identifier' is defined as the word
      *> or words necessary to make unique reference to a data item." T
      *> alone does not make the reference unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T  PIC X(3) OCCURS 3 TIMES.
       01  G2.
           05  T  PIC X(3) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
<<         MOVE "ABC" TO T (2).
           DISPLAY T OF G1 (2).
           STOP RUN.
