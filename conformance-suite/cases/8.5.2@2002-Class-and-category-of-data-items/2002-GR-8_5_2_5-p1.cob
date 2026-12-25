      *>--- conformance-case
      *> id: 2002-GR-8_5_2_5-p1
      *> rules: [2002-GR-8.5.2.5-p1, GR-8.5.2.6-p1, 2014-GR-8.5.2.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.5 p1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 13.16.58.2 SR13: POINTER
      *> phrase 'may be specified only for an elementary data item with
      *> level 1'; group GRP USAGE POINTER with level-05 P1, P2 is
      *> invalid; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC X(4) VALUE "ABCD".
       01  P0      USAGE POINTER.
       01  P1      USAGE POINTER.
       01  P2      USAGE POINTER.
       01  B       PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P0 TO NULL
           IF P0 = NULL
               DISPLAY "P0 NULL"
           ELSE
               DISPLAY "P0 NOT NULL"
           END-IF
           SET P1 TO ADDRESS OF X
           SET P2 TO P1
           IF P1 = P2
               DISPLAY "P1 EQ P2"
           ELSE
               DISPLAY "P1 NE P2"
           END-IF
           IF P2 NOT = NULL
               DISPLAY "P2 NOT NULL"
           ELSE
               DISPLAY "P2 NULL"
           END-IF
           SET ADDRESS OF B TO P2
           DISPLAY B
           STOP RUN.
