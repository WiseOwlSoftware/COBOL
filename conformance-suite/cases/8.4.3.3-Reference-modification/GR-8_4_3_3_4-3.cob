      *>--- conformance-case
      *> id: GR-8_4_3_3_4-3
      *> rules: [GR-8.4.3.3.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.3.4 GR3 (Reference-modification). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-NUM PIC 9(5) USAGE NATIONAL VALUE 12345.
       01 N-LEN PIC 9(3) VALUE 0.
       01  N-LEN-E PIC ZZ9.
       PROCEDURE DIVISION.
           IF N-NUM (2:3) = N"234"
               DISPLAY "MID EQUAL"
           ELSE
               DISPLAY "MID NOT EQUAL"
           END-IF
           IF N-NUM (5:1) = N"5"
               DISPLAY "LAST EQUAL"
           ELSE
               DISPLAY "LAST NOT EQUAL"
           END-IF
           MOVE FUNCTION LENGTH (N-NUM (2:3)) TO N-LEN
           MOVE N-LEN TO N-LEN-E
           DISPLAY "LEN " N-LEN-E
           STOP RUN.
