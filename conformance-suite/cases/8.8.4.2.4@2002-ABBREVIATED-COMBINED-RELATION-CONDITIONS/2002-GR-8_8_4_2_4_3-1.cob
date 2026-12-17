      *>--- conformance-case
      *> id: 2002-GR-8_8_4_2_4_3-1
      *> rules: [2002-GR-8.8.4.2.4.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4.3 GR1 (Abbreviated combined relation
      *> conditions). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBREV1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 1 OR 3
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF A > 1 AND < 5
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           IF A = 9 OR B = 5 OR 7
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           IF A = 9 OR B = 5 OR 3
               DISPLAY "T4"
           ELSE
               DISPLAY "F4"
           END-IF
           IF B > 1 AND 9
               DISPLAY "T5"
           ELSE
               DISPLAY "F5"
           END-IF
           STOP RUN.
