      *>--- conformance-case
      *> id: 2002-SR-14_8_21_2-9
      *> rules: [2002-SR-14.8.21.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR9 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCNV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(6) VALUE "ABCABD".
       PROCEDURE DIVISION.
           INSPECT WS-TEXT CONVERTING "ABC" TO "XYZ"
           DISPLAY "[" WS-TEXT "]"
           INSPECT WS-TEXT CONVERTING "XY" TO ZERO
           DISPLAY "[" WS-TEXT "]"
           STOP RUN.
