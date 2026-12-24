      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-2
      *> rules: [2002-GR-14.8.34.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.3 GR2: "The comparison associated with each
      *> WHEN phrase is executed in accordance with the rules
      *> specified for conditional expressions." The table is,
      *> element by element, AA 3 B, BB 0 B, 12 -4 B, CC 5 G, 34 7 B,
      *> DD 9 G. A condition that is false for the first elements
      *> lets the search go on, and the first element for which it is
      *> true ends it: V > LIM (5) at 5, V < 0 at 3, V = LIM at 4. V
      *> > 50 is true of none, so the AT END phrase is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHWHEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I-E PIC 9.
       01 I-X PIC X.
       01 TAB.
          05 ENT OCCURS 6 TIMES INDEXED BY IX.
             10 K PIC X(2).
             10 V PIC S9(2).
             10 S PIC X.
                88 GOOD VALUE "G".
       01 LIM PIC S9(2) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AA" TO K (1)
           MOVE 3 TO V (1)
           MOVE "B" TO S (1)
           MOVE "BB" TO K (2)
           MOVE 0 TO V (2)
           MOVE "B" TO S (2)
           MOVE "12" TO K (3)
           MOVE -4 TO V (3)
           MOVE "B" TO S (3)
           MOVE "CC" TO K (4)
           MOVE 5 TO V (4)
           MOVE "G" TO S (4)
           MOVE "34" TO K (5)
           MOVE 7 TO V (5)
           MOVE "B" TO S (5)
           MOVE "DD" TO K (6)
           MOVE 9 TO V (6)
           MOVE "G" TO S (6)
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "GREATER NONE"
               WHEN V (IX) > LIM
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "GREATER " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "LESS NONE"
               WHEN V (IX) < 0
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "LESS " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "EQUAL NONE"
               WHEN V (IX) = LIM
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "EQUAL " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "NEVER NONE"
               WHEN V (IX) > 50
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "NEVER " I-X
           END-SEARCH
           STOP RUN.
