      *>--- conformance-case
      *> id: integers_in_occurs_and_perform
      *> rules: [SR-5.5-1, 2014-SR-5.5-1, SR-5.5-2, SR-14.9.28.3-2,
      *>    2014-SR-5.5-2, 2014-SR-14.9.27.2-2, 2002-FMT-14.8.27.1,
      *>    FMT-14.9.28.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:5.5 (§2014:5.5): SR1 makes an integer-n of a general
      *> format an unsigned, nonzero literal; SR2 b) 2 asks an item
      *> without digits to the right of the radix point where an integer
      *> is required.
      *> The control of pb859-occurs-zero-times, occurs-signed-integer,
      *> pb86-perform-times-non-integer-item.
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
           PERFORM COUNT-IT Y TIMES.
           DISPLAY T.
           IF CNT = 3 DISPLAY "THREE".
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
