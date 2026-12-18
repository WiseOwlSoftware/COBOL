      *>--- conformance-case
      *> id: 2002-GR-8_4_2_3_3-4
      *> rules: [2002-GR-8.4.2.3.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.3 GR4 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-LEAD  PIC S9(3) SIGN IS LEADING SEPARATE VALUE -123.
       01 N-TRAIL PIC S9(3) SIGN IS TRAILING SEPARATE VALUE +45.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY N-LEAD (1:1)
           DISPLAY N-LEAD (2:3)
           DISPLAY N-TRAIL (1:3)
           DISPLAY N-TRAIL (4:1)
           DISPLAY N-LEAD (1:2) N-TRAIL (3:2)
           STOP RUN.
