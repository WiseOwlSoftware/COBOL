      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_1_3-2
      *> rules: [2002-GR-8.3.1.2.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.1.3 GR2 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALITCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           IF "7" = N3
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
