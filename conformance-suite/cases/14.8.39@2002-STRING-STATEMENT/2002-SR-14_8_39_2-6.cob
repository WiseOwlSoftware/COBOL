      *>--- conformance-case
      *> id: 2002-SR-14_8_39_2-6
      *> rules: [2002-SR-14.8.39.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.2 SR6 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TARGET   PIC X(9) VALUE SPACES.
       01  WS-PTR      PIC 99 VALUE 1.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABCDE" "FGHI" DELIMITED BY SIZE
               INTO WS-TARGET WITH POINTER WS-PTR
           END-STRING
           DISPLAY WS-TARGET
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STOP RUN.
