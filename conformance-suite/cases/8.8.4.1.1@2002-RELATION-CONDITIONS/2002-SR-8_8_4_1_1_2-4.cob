      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_2-4
      *> rules: [2002-SR-8.8.4.1.1.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.2 SR4 (Relation conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 FLAG PIC 1.
          05 NUM  PIC 9.
       01 A-REC TYPE REC-T.
       01 B-REC TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"1" TO FLAG OF A-REC
           MOVE 5 TO NUM OF A-REC
           MOVE B"1" TO FLAG OF B-REC
           MOVE 5 TO NUM OF B-REC
           IF A-REC = B-REC
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           MOVE B"0" TO FLAG OF B-REC
           IF A-REC NOT = B-REC
               DISPLAY "NOT EQUAL"
           ELSE
               DISPLAY "SAME"
           END-IF
           STOP RUN.
