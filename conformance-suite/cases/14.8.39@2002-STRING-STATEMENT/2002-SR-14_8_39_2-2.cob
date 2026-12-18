      *>--- conformance-case
      *> id: 2002-SR-14_8_39_2-2
      *> rules: [2002-SR-14.8.39.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.2 SR2 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT  PIC X(10) VALUE "**********".
       01 WS-SRC  PIC X(4)  VALUE "XY Z".
       01 WS-OUT2 PIC X(8)  VALUE "--------".
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED BY SIZE
                  ZERO DELIMITED BY SIZE
                  "CD" DELIMITED BY SIZE
                  INTO WS-OUT
           END-STRING
           DISPLAY WS-OUT
           STRING WS-SRC DELIMITED BY SPACE
                  SPACE DELIMITED BY SIZE
                  "Q" DELIMITED BY SIZE
                  INTO WS-OUT2
           END-STRING
           DISPLAY WS-OUT2
           STOP RUN.
