      *>--- conformance-case
      *> id: 2002-GR-14_8_39_3-1
      *> rules: [2002-GR-14.8.39.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.3 GR1 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC1 PIC X(6) VALUE "AB,CDE".
       01 SRC2 PIC X(5) VALUE "12-34".
       01 DLM PIC X VALUE ",".
       01 DST PIC X(14) VALUE SPACES.
       PROCEDURE DIVISION.
           STRING SRC1 DELIMITED BY DLM
                  "XY" DELIMITED BY SIZE
                  SRC1 DELIMITED BY SIZE
                  SRC2 DELIMITED BY "-"
                  INTO DST
           END-STRING
           DISPLAY "[" DST "]"
           STOP RUN.
