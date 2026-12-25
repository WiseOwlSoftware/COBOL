      *>--- conformance-case
      *> id: pb86-perform-times-non-integer-item
      *> rules: [SR-5.5-2, SR-14.9.28.3-2, 2014-SR-5.5-2,
      *>    2014-SR-14.9.27.2-2, 2002-SR-5.4-2, 2002-SR-14.8.27.2-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: integers_in_occurs_and_perform
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 b) 2: where an integer is required, a data item
      *> is one "whose description does not include any digit positions
      *> to the right of the radix point". §2023:14.9.28.3 SR2 asks an
      *> integer item of the TIMES phrase. X has a digit there.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTEGERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 2 TIMES.
       01 X PIC 9V9 VALUE 1.2.
       01 Y PIC 9 VALUE 3.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1).
           MOVE "B" TO E (2).
<<         PERFORM COUNT-IT X TIMES.
           DISPLAY T.
           IF CNT = 3 DISPLAY "THREE".
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
