      *>--- conformance-case
      *> id: 2002-SR-13_16_16_2-2
      *> rules: [2002-SR-13.16.16.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.16.2 SR2 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC         PIC X(4) VALUE "ABCD".
       01 WS-REC.
          05 WS-NUM      PIC 9(3) VALUE 7 DEFAULT 42.
          05 WS-TXT      PIC X(4) VALUE "WXYZ" DEFAULT WS-SRC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NUM
           DISPLAY WS-TXT
           INITIALIZE WS-NUM WS-TXT TO DEFAULT
           DISPLAY WS-NUM
           DISPLAY WS-TXT
           STOP RUN.
