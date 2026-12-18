      *>--- conformance-case
      *> id: 2002-SR-14_8_39_2-4
      *> rules: [2002-SR-14.8.39.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.2 SR4 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-J PIC X(3) JUSTIFIED RIGHT VALUE "***".
          05 WS-E PIC XBX VALUE "*-*".
       PROCEDURE DIVISION.
           STRING "ABCD" DELIMITED BY SIZE INTO WS-GRP
           END-STRING
           DISPLAY WS-GRP
           STOP RUN.
