      *>--- conformance-case
      *> id: 2002-GR-15_1-3
      *> rules: [2002-GR-15.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF("ABC"))
               TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           IF FUNCTION NATIONAL-OF("ABC") = N"ABC"
               DISPLAY "NATIONAL"
           END-IF
           STOP RUN.
