      *>--- conformance-case
      *> id: 2002-SR-14_8_40_2-4
      *> rules: [2002-SR-14.8.40.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.2 SR4 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBGIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A     PIC 99V9 VALUE 1.5.
       01  WS-B     PIC 99   VALUE 10.
       01  WS-ED1   PIC 99.9.
       01  WS-ED2   PIC -9.9.
       01  WS-NUM   PIC 99.
       01  WS-NUM-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT WS-A FROM WS-B GIVING WS-ED1
           DISPLAY WS-ED1
           SUBTRACT 10 FROM 2.5 GIVING WS-ED2
           DISPLAY WS-ED2
           SUBTRACT 3 FROM WS-B GIVING WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           STOP RUN.
