      *>--- conformance-case
      *> id: RV-15_51_4-6
      *> rules: [RV-15.51.4-6, 2014-RV-15.47.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.51.4 RV6 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4).
       01  WS-LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(
                FUNCTION LOCALE-COMPARE("ABC" "ABC"))
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY "["
                   FUNCTION LOCALE-COMPARE("ABC" "ABC")
                   "]"
           STOP RUN.
