      *>--- conformance-case
      *> id: 2002-GR-8_5_2_5-p1
      *> rules: [2002-GR-8.5.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.5 p1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC X(4) VALUE "ABCD".
       01  P0      USAGE POINTER.
       01  GRP     USAGE POINTER.
           05  P1.
           05  P2.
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
