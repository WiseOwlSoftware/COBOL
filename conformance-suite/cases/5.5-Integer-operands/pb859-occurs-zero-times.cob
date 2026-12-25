      *>--- conformance-case
      *> id: pb859-occurs-zero-times
      *> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1,
      *>    1985-SR-III.2-p142]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: integers_in_occurs_and_perform
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR1: integer-n "refers to a fixed-point integer
      *> literal that shall be unsigned and nonzero unless otherwise
      *> specified in the associated rules". The rules of the OCCURS
      *> clause of a fixed table do not allow zero. The literal on the
      *> marked line is zero.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTEGERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
<<        05 E PIC X OCCURS 0 TIMES.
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
