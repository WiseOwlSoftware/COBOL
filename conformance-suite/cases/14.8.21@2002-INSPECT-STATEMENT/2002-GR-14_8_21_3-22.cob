      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-22
      *> rules: [2002-GR-14.8.21.3-22]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR22 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(6) VALUE "ABCABA".
       PROCEDURE DIVISION.
           INSPECT WS-DATA CONVERTING "AAB" TO "XYZ"
           DISPLAY WS-DATA
           STOP RUN.
