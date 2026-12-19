      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-4
      *> rules: [2002-GR-14.8.19.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.3 GR4 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR4/GR6c: pointer gets SET TO NULL, alphanumeric gets SPACES,
      *> numeric gets ZEROES; but DISPLAY G-NUM shows an unedited
      *> numeric item, which the suite's portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TARGET-ITEM PIC X(4) VALUE "ABCD".
       01 E-NUM PIC -(3)9.
       01 GRP.
          05 G-ALPHA PIC X(3).
          05 G-NUM PIC 9(3).
          05 G-PTR USAGE POINTER.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO G-ALPHA
           MOVE 123 TO G-NUM
           SET G-PTR TO ADDRESS OF TARGET-ITEM
           INITIALIZE GRP
           IF G-PTR = NULL
               DISPLAY "PTR NULL"
           ELSE
               DISPLAY "PTR NOT NULL"
           END-IF
           DISPLAY "[" G-ALPHA "]"
           MOVE G-NUM TO E-NUM
           DISPLAY "[" E-NUM "]"
           STOP RUN.
