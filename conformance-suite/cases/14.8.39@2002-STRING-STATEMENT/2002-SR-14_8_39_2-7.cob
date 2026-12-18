      *>--- conformance-case
      *> id: 2002-SR-14_8_39_2-7
      *> rules: [2002-SR-14.8.39.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.2 SR7 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC 9(3) VALUE 42.
       01  N2 PIC 9(4) VALUE 1203.
       01  D1 PIC 9 VALUE 0.
       01  R  PIC X(10) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING N1 DELIMITED BY SIZE
                  N2 DELIMITED BY D1
                  "X" DELIMITED BY SIZE
                  INTO R
           END-STRING
           DISPLAY "[" R "]"
           STOP RUN.
