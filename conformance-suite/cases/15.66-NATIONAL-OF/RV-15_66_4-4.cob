      *>--- conformance-case
      *> id: RV-15_66_4-4
      *> rules: [RV-15.66.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:15.66.4 RV4 (NATIONAL-OF function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(5) VALUE "HELLO".
       01 WS-LEN PIC 9(3).
       01  WS-LEN-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(
                FUNCTION NATIONAL-OF(WS-SRC))
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE FUNCTION LENGTH(
                FUNCTION NATIONAL-OF("AB"))
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
