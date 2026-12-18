      *>--- conformance-case
      *> id: 2002-SR-13_16_29_2-1
      *> rules: [2002-SR-13.16.29.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.29.2 SR1 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-CODE PIC X VALUE "A" INVALID WHEN "Z".
          05 WS-NUM  PIC 9(2) VALUE 42 INVALID WHEN 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-CODE
           DISPLAY WS-NUM
           MOVE "B" TO WS-CODE
           DISPLAY WS-CODE
           STOP RUN.
