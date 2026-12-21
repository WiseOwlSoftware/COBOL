      *>--- conformance-case
      *> id: RV-15_26_4-4
      *> rules: [RV-15.26.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.26.4 RV4 (DISPLAY-OF function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOFLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N3 PIC N(3) VALUE N"ABC".
       01 WS-N5 PIC N(5) VALUE N"ABCDE".
       01 WS-LEN PIC 9(3).
       01  WS-LEN-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(WS-N3)) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY FUNCTION DISPLAY-OF(WS-N3)
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(WS-N5)) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY FUNCTION DISPLAY-OF(WS-N5)
           STOP RUN.
