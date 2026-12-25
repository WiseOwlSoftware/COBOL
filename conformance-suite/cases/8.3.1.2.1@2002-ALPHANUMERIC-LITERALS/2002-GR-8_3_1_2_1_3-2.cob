      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_1_3-2
      *> rules: [2002-GR-8.3.1.2.1.3-2, 2014-GR-8.3.1.2.1.3-2,
      *>    GR-8.3.3.2.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.1.3 GR2 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.3.3.2.4 GR2 has the same words. "7" is alphanumeric,
      *> so the integer is compared as the characters 007
      *> (§2023:8.8.4.2.5), which are not 7 and two spaces.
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
