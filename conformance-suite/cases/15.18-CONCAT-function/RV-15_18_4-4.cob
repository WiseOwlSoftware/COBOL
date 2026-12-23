      *>--- conformance-case
      *> id: RV-15_18_4-4
      *> rules: [RV-15.18.4-4, RV-15.6-T21.12, RV-15.18.1-T1.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.18.4 RV4 (CONCAT function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(3) VALUE "ABC".
       01 WS-B    PIC X(2) VALUE "DE".
       01 WS-C    PIC X(4) VALUE "FGHI".
       01 WS-R    PIC X(20).
       01 WS-LEN  PIC 99.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION CONCAT(WS-A WS-B WS-C)
           DISPLAY FUNCTION CONCAT(WS-C WS-B WS-A)
           DISPLAY FUNCTION CONCAT("<" WS-A "-" WS-B ">")
           MOVE FUNCTION LENGTH(FUNCTION CONCAT(WS-A WS-B WS-C))
             TO WS-LEN
           DISPLAY WS-LEN
           MOVE ALL "*" TO WS-R
           MOVE FUNCTION CONCAT(WS-B WS-B WS-B) TO WS-R(1:6)
           DISPLAY WS-R
           STOP RUN.
