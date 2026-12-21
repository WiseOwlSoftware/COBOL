      *>--- conformance-case
      *> id: SR-8_8_4_4_3-7
      *> rules: [SR-8.8.4.4.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.3 SR7 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
           MOVE 1.5 TO F1
           IF F1 IS FLOAT-INFINITY
               DISPLAY "INF"
           ELSE
               DISPLAY "NOT INF"
           END-IF
           IF F1 IS FLOAT-NOT-A-NUMBER
               DISPLAY "NAN"
           ELSE
               DISPLAY "NOT NAN"
           END-IF
           IF F1 IS FLOAT-NOT-A-NUMBER-QUIET
               DISPLAY "QNAN"
           ELSE
               DISPLAY "NOT QNAN"
           END-IF
           IF F1 IS NOT FLOAT-NOT-A-NUMBER-SIGNALING
               DISPLAY "NOT SNAN"
           ELSE
               DISPLAY "SNAN"
           END-IF
           STOP RUN.
