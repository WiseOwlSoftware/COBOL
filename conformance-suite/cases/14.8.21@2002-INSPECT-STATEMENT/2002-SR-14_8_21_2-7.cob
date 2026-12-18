      *>--- conformance-case
      *> id: 2002-SR-14_8_21_2-7
      *> rules: [2002-SR-14.8.21.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR7 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(6) VALUE "ABCDEF".
       01  WS-B        PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-A REPLACING CHARACTERS BY "*"
               AFTER INITIAL "C".
           DISPLAY WS-A.
           INSPECT WS-B REPLACING CHARACTERS BY "#".
           DISPLAY WS-B.
           STOP RUN.
