      *>--- conformance-case
      *> id: 2002-RV-15_17-p2
      *> rules: [2002-RV-15.17-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.17 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC 9(8).
       01 WS-MD   PIC 9(4).
       01  WS-DATE-E PIC ZZZZZZZ9.
       01  WS-MD-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-DATE =
               FUNCTION DATE-TO-YYYYMMDD (851003 50 2002)
           MOVE WS-DATE TO WS-DATE-E
           DISPLAY WS-DATE-E
           COMPUTE WS-MD = FUNCTION MOD
               (FUNCTION DATE-TO-YYYYMMDD (851003 50 2002) 10000)
           MOVE WS-MD TO WS-MD-E
           DISPLAY WS-MD-E
           STOP RUN.
