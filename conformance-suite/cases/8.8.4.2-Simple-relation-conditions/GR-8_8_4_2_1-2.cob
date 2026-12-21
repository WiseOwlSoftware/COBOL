      *>--- conformance-case
      *> id: GR-8_8_4_2_1-2
      *> rules: [GR-8.8.4.2.1-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.1 GR2 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELALPHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(5) VALUE "ABC".
       01 A3 PIC A(3) VALUE "ABD".
       PROCEDURE DIVISION.
           IF A1 = A2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF A1 NOT = A3
               DISPLAY "DIFFERENT"
           ELSE
               DISPLAY "SAME"
           END-IF
           STOP RUN.
