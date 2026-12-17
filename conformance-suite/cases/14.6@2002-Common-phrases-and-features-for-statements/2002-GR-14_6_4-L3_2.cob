      *>--- conformance-case
      *> id: 2002-GR-14_6_4-L3_2
      *> rules: [2002-GR-14.6.4-L3.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.4 GRL3.2 (Common phrases and features for
      *> statements). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZDIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DIVIDE A BY B GIVING C
               ON SIZE ERROR DISPLAY "ZERO DIVIDE"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-DIVIDE
           STOP RUN.
