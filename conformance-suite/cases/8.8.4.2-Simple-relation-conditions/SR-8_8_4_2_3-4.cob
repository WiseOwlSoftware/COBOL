      *>--- conformance-case
      *> id: SR-8_8_4_2_3-4
      *> rules: [SR-8.8.4.2.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.3 SR4 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRGRPEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT TYPEDEF STRONG.
          05 P USAGE POINTER.
          05 N PIC 9.
       01 A TYPE PT.
       01 B TYPE PT.
       01 W PIC X(5) VALUE 'HELLO'.
       PROCEDURE DIVISION.
           SET P OF A TO NULL
           SET P OF B TO NULL
           MOVE 1 TO N OF A
           MOVE 1 TO N OF B
           IF A = B
              DISPLAY 'EQUAL 1'
           ELSE
              DISPLAY 'NOT EQUAL 1'
           END-IF
           MOVE 2 TO N OF B
           IF A NOT = B
              DISPLAY 'NOT EQUAL 2'
           ELSE
              DISPLAY 'EQUAL 2'
           END-IF
           SET P OF A TO ADDRESS OF W
           SET P OF B TO ADDRESS OF W
           MOVE 2 TO N OF A
           IF A = B
              DISPLAY 'EQUAL 3'
           ELSE
              DISPLAY 'NOT EQUAL 3'
           END-IF
           STOP RUN.
