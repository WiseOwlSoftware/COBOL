      *>--- conformance-case
      *> id: 2002-SR-14_8_39_2-9
      *> rules: [2002-SR-14.8.39.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.2 SR9 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRSR9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABC  ".
       01 WS-R PIC X(10) VALUE ALL "*".
       PROCEDURE DIVISION.
           STRING WS-A DELIMITED BY SPACE
                  "-XY" DELIMITED BY SIZE
                  INTO WS-R
           END-STRING
           DISPLAY WS-R
           DISPLAY "[" WS-A "]"
           STOP RUN.
