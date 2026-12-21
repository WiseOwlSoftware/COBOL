      *>--- conformance-case
      *> id: FMT-8_8_4_7_2
      *> rules: [FMT-8.8.4.7.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.7.2 (Simple sign condition). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE 5.
       01 B PIC S9(3) VALUE 8.
       PROCEDURE DIVISION.
           IF A - B IS NEGATIVE
               DISPLAY "T1 NEGATIVE"
           ELSE
               DISPLAY "T1 NOT NEGATIVE"
           END-IF
           IF B - A IS POSITIVE
               DISPLAY "T2 POSITIVE"
           ELSE
               DISPLAY "T2 NOT POSITIVE"
           END-IF
           IF A - 5 IS ZERO
               DISPLAY "T3 ZERO"
           ELSE
               DISPLAY "T3 NOT ZERO"
           END-IF
           IF A - 5 IS NOT POSITIVE
               DISPLAY "T4 NOT POSITIVE"
           ELSE
               DISPLAY "T4 POSITIVE"
           END-IF
           IF A * 2 IS NOT ZERO
               DISPLAY "T5 NOT ZERO"
           ELSE
               DISPLAY "T5 ZERO"
           END-IF
           IF (A - B) * -1 IS NEGATIVE
               DISPLAY "T6 NEGATIVE"
           ELSE
               DISPLAY "T6 NOT NEGATIVE"
           END-IF
           STOP RUN.
