      *>--- conformance-case
      *> id: 2002-GR-15_4-p3
      *> rules: [2002-GR-15.4-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.4 p3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DATEFORM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC 9(8).
       01 WS-PARTS REDEFINES WS-DATE.
          05 WS-YYYY PIC 9(4).
          05 WS-MM   PIC 99.
          05 WS-DD   PIC 99.
       PROCEDURE DIVISION.
           COMPUTE WS-DATE = FUNCTION DATE-OF-INTEGER
               (FUNCTION INTEGER-OF-DATE (20240229) + 1)
           DISPLAY WS-DATE
           DISPLAY WS-YYYY " " WS-MM " " WS-DD
           COMPUTE WS-DATE = FUNCTION DATE-OF-INTEGER (1)
           DISPLAY WS-DATE
           COMPUTE WS-DATE = FUNCTION DATE-OF-INTEGER
               (FUNCTION INTEGER-OF-DATE (19991231) + 1)
           DISPLAY WS-YYYY " " WS-MM " " WS-DD
           STOP RUN.
