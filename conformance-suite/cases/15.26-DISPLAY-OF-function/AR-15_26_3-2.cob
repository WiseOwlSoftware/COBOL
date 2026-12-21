      *>--- conformance-case
      *> id: AR-15_26_3-2
      *> rules: [AR-15.26.3-2]
      *> accept: [2002, 2023]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.26.3 AR2 (DISPLAY-OF function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT  PIC N(3) VALUE N"ABC".
       01 WS-SUBX PIC X    VALUE "?".
       01 WS-SUBA PIC A    VALUE "Q".
       01 WS-OUT  PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(WS-NAT WS-SUBX) TO WS-OUT
           DISPLAY WS-OUT
           MOVE FUNCTION DISPLAY-OF(N"XYZ" WS-SUBA) TO WS-OUT
           DISPLAY WS-OUT
           DISPLAY FUNCTION DISPLAY-OF(N"DEF" "*")
           STOP RUN.
