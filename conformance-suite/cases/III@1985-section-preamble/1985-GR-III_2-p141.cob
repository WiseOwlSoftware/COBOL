      *>--- conformance-case
      *> id: 1985-GR-III_2-p141
      *> rules: [1985-GR-III.2-p141, 2014-SR-8.3.1.2.2.1-p2, SR-5.5-1,
      *>    2014-SR-5.5-1, 2002-SR-5.4-1, 1985-SR-IV.4.2.2.2.2-3]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the literal is in the source text"}
      *> control: integers_in_occurs_and_perform
      *> source-format: fixed
      *>---
      *> §1985:III.2 p141: an integer is "A numeric literal that does
      *> not include any digit positions to the right of the decimal
      *> point." §2002:8.3.1.2.2.1: "An integer literal is a fixed-point
      *> numeric literal that contains no decimal point." The literal
      *> of the OCCURS clause on the marked line has the value 2, and a
      *> decimal point with a zero after it, so it is no integer
      *> literal. The control has the literal 2 there.
      *> Fails if the value of the literal is tested and not its form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P141R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
<<        05 E PIC X OCCURS 2.0 TIMES.
       01 X PIC 9V9 VALUE 1.2.
       01 Y PIC 9 VALUE 3.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1).
           MOVE "B" TO E (2).
           PERFORM COUNT-IT Y TIMES.
           DISPLAY T.
           IF CNT = 3 DISPLAY "THREE".
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
