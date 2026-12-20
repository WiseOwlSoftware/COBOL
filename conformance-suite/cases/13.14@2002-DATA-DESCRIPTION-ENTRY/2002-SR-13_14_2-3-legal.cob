      *>--- conformance-case
      *> id: 2002-SR-13_14_2-3-legal
      *> rules: [2002-SR-13.14.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR3 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF.
          05 T-A PIC X(2).
          05 T-B PIC X(2).
       01 MY-REC TYPE T-REC.
       01 MY-ALT REDEFINES MY-REC PIC X(4).
       01 WS-NUM PIC 9(4) VALUE 1234.
       01 WS-ALPHA REDEFINES WS-NUM PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCD" TO MY-ALT
           DISPLAY MY-REC
           DISPLAY WS-ALPHA
           STOP RUN.
