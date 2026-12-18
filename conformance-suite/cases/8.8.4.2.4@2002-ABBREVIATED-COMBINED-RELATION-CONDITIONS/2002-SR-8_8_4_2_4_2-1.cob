      *>--- conformance-case
      *> id: 2002-SR-8_8_4_2_4_2-1
      *> rules: [2002-SR-8.8.4.2.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4.2 SR1 (Abbreviated combined relation
      *> conditions). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBRREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 7.
       01 B PIC X VALUE "Y".
       PROCEDURE DIVISION.
           IF A = 5 OR 7
               DISPLAY "EQ 5 OR 7"
           ELSE
               DISPLAY "NOT 5 OR 7"
           END-IF
           IF A > 1 AND < 5
               DISPLAY "IN 2-4"
           ELSE
               DISPLAY "OUT 2-4"
           END-IF
           IF A NOT = 7 AND 8
               DISPLAY "TRUE3"
           ELSE
               DISPLAY "FALSE3"
           END-IF
           IF B = "X" OR "Y"
               DISPLAY "B IS X OR Y"
           ELSE
               DISPLAY "B OTHER"
           END-IF
           STOP RUN.
