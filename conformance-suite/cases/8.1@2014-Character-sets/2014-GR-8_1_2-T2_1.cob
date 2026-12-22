      *>--- conformance-case
      *> id: 2014-GR-8_1_2-T2_1
      *> rules: [2014-GR-8.1.2-T2.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.1.2 Table 2 row 1 (Character sets). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LETTERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 abcdefghijklmnopqrstuvwxyz PIC X(4) VALUE "LOW1".
       01 X-ZYXWVUTSRQPONMLKJIHGFEDCBA PIC X(4) VALUE "UPP1".
       PROCEDURE DIVISION.
           DISPLAY ABCDEFGHIJKLMNOPQRSTUVWXYZ
           DISPLAY x-zyxwvutsrqponmlkjihgfedcba
           STOP RUN.
