      *>--- conformance-case
      *> id: occurs-signed-second-integer
      *> rules: [SR-5.5-1, 2014-SR-5.5-1, 1985-SR-III.2-p142,
      *>    2002-SR-5.4-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-signed-second-integer-control
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR1: "When the term 'integer-n' (n = 1, 2, ...) is
      *> used in a general format and associated rules, it refers to a
      *> fixed-point integer literal that shall be unsigned".
      *> On the marked line integer-1 of the OCCURS clause is unsigned
      *> and integer-2 has a sign.
      *> Fails if only the first integer of the clause is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 T.
<<         05 E PIC X OCCURS 1 TO +3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1).
           MOVE "B" TO E (2).
           DISPLAY T.
           STOP RUN.
