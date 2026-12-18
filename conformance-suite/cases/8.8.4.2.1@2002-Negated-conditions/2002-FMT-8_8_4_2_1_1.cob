      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_2_1_1
      *> rules: [2002-FMT-8.8.4.2.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.1.1 (Negated conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       01 F PIC X VALUE "Y".
          88 F-YES VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NOT (A > B)
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF NOT F-YES
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           IF NOT (A < B)
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           IF NOT (F NUMERIC)
               DISPLAY "T4"
           ELSE
               DISPLAY "F4"
           END-IF
           STOP RUN.
