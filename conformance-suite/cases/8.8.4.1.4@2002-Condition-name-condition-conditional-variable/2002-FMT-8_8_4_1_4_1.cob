      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_4_1
      *> rules: [2002-FMT-8.8.4.1.4.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.4.1 (Condition-name condition (conditional
      *> variable)). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC 9 VALUE 2.
           88 CODE-OK VALUE 1 THRU 3.
           88 CODE-BAD VALUE 9.
       PROCEDURE DIVISION.
           IF CODE-OK
               DISPLAY "OK"
           ELSE
               DISPLAY "NOT OK"
           END-IF
           IF CODE-BAD
               DISPLAY "BAD"
           ELSE
               DISPLAY "NOT BAD"
           END-IF
           STOP RUN.
