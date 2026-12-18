      *>--- conformance-case
      *> id: 2002-SR-13_16_16_2-1
      *> rules: [2002-SR-13.16.16.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.16.2 SR1 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-A    PIC X(5) VALUE "HELLO" DEFAULT IS "XXXXX".
           05  WS-N    PIC 9(3) VALUE 42 DEFAULT IS 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           DISPLAY WS-N
           INITIALIZE WS-REC TO DEFAULT
           DISPLAY WS-A
           DISPLAY WS-N
           STOP RUN.
