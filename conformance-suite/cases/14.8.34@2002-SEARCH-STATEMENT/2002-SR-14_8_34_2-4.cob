      *>--- conformance-case
      *> id: 2002-SR-14_8_34_2-4
      *> rules: [2002-SR-14.8.34.2-4, SR-14.9.37.3-6,
      *>    2014-SR-14.9.34.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.34.2 SR4: "Condition-1 may be any conditional
      *> expression evaluated as specified in 8.8.4, Conditional
      *> expressions." The table is, element by element, AA 3 B, BB 0
      *> B, 12 -4 B, CC 5 G, 34 7 B, DD 9 G. A relation, a class, a
      *> sign, a condition-name, a negated, two combined and an
      *> abbreviated condition, each false for the first elements:
      *> the index at the first element for which it is true is
      *> worked out from the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHCOND.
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
               AT END DISPLAY "RELATION NONE"
               WHEN K (IX) = "CC"
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "RELATION " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "CLASS NONE"
               WHEN K (IX) IS NUMERIC
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "CLASS " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "SIGN NONE"
               WHEN V (IX) IS ZERO
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "SIGN " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "NEGATIVE NONE"
               WHEN V (IX) IS NEGATIVE
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "NEGATIVE " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "CONDITION-NAME NONE"
               WHEN GOOD (IX)
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "CONDITION-NAME " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "NOT NONE"
               WHEN NOT V (IX) > 0
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "NOT " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "AND NONE"
               WHEN S (IX) = "G" AND V (IX) > 6
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "AND " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "OR NONE"
               WHEN K (IX) = "34" OR V (IX) = 9
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "OR " I-X
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "ABBREVIATED NONE"
               WHEN V (IX) > 4 AND < 8
                   SET I-E TO IX
                   MOVE I-E TO I-X
                   DISPLAY "ABBREVIATED " I-X
           END-SEARCH
           STOP RUN.
