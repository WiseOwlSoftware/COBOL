      *>--- conformance-case
      *> id: 2002-GR-15_5-p6
      *> rules: [2002-GR-15.5-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 p6 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNSYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(3) VALUE "abc".
       01 WS-LEN  PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(WS-TEXT) TO WS-LEN
           DISPLAY WS-LEN
           DISPLAY FUNCTION UPPER-CASE(WS-TEXT)
           STOP RUN.
