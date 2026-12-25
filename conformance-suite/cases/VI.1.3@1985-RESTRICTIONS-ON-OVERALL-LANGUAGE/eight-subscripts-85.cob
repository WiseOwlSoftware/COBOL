      *>--- conformance-case
      *> id: eight-subscripts-85
      *> rules: [1985-SR-VI.1.3.4-p1]
      *> flag: {kind: syntax, at: [85], why: "the number of subscripts
      *>    is in the text of the reference", conflict: "the entry of A8,
      *>    which needs eight subscripts, and the reference that has
      *>    them"}
      *> control: eight-subscripts-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.1.3.4: "One through seven subscripts are permitted in
      *> level 2." The reference to A8 has eight. The marks stand at
      *> the entry that asks for eight subscripts and at the reference.
      *> Fails when a compiler sets no limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBS8F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
        02 A1 OCCURS 2.
         03 A2 OCCURS 2.
          04 A3 OCCURS 2.
           05 A4 OCCURS 2.
            06 A5 OCCURS 2.
             07 A6 OCCURS 2.
              08 A7 OCCURS 2.
<<              09 A8 PIC X OCCURS 2.
       01  W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "Z" TO T.
<<         MOVE A8 (1 2 1 2 1 2 1 2) TO W.
           DISPLAY W.
           STOP RUN.
