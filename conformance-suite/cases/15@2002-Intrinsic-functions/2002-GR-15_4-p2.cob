      *>--- conformance-case
      *> id: 2002-GR-15_4-p2
      *> rules: [2002-GR-15.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.4 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-INT  PIC 9(6).
       01 WS-DOW  PIC 9.
       01 WS-DATE PIC 9(8).
       01  WS-INT-E PIC ZZZZZ9.
       01  WS-DOW-E PIC X.
       01  WS-DATE-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-INT = FUNCTION INTEGER-OF-DATE(16010101)
           COMPUTE WS-DOW = FUNCTION MOD(WS-INT - 1, 7) + 1
           MOVE WS-INT TO WS-INT-E
           DISPLAY "INT " WS-INT-E
           MOVE WS-DOW TO WS-DOW-E
           DISPLAY "DOW " WS-DOW-E
           COMPUTE WS-INT = FUNCTION INTEGER-OF-DATE(20000101)
           COMPUTE WS-DOW = FUNCTION MOD(WS-INT - 1, 7) + 1
           MOVE WS-INT TO WS-INT-E
           DISPLAY "INT " WS-INT-E
           MOVE WS-DOW TO WS-DOW-E
           DISPLAY "DOW " WS-DOW-E
           COMPUTE WS-DATE = FUNCTION DATE-OF-INTEGER(1)
           MOVE WS-DATE TO WS-DATE-E
           DISPLAY "DATE " WS-DATE-E
           STOP RUN.
