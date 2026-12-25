      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-4-legal-2
      *> rules: [2014-SR-8.8.4.1.1.2-4, 2002-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.2 SR4 (Relation conditions). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D04BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-G TYPEDEF STRONG.
           05  OB USAGE OBJECT REFERENCE.
           05  N PIC 9.
       01  A TYPE T-G.
       01  B TYPE T-G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET OB OF A TO NULL
           SET OB OF B TO NULL
           MOVE 1 TO N OF A N OF B
           IF A = B
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           MOVE 2 TO N OF B
           IF A NOT = B
               DISPLAY "NE T"
           ELSE
               DISPLAY "NE F"
           END-IF
           GOBACK.
       END PROGRAM D04BC.
