      *>--- conformance-case
      *> id: 2002-GR-13_16_16_3-2
      *> rules: [2002-GR-13.16.16.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.16.3 GR2 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT1 PIC 9(3) VALUE 0.
       01 WS-OUT2 PIC 9(3) VALUE 0.
       01 WS-DEF  PIC 9(3) VALUE 555.
       01 IN-REC.
          05 IN-A PIC 9(3) DESTINATION WS-OUT1 DEFAULT 999.
          05 IN-B PIC 9(3) DESTINATION WS-OUT2 DEFAULT WS-DEF.
       PROCEDURE DIVISION.
           MOVE "ABC777" TO IN-REC
           VALIDATE IN-REC
           DISPLAY WS-OUT1
           DISPLAY WS-OUT2
           MOVE "888XYZ" TO IN-REC
           VALIDATE IN-REC
           DISPLAY WS-OUT1
           DISPLAY WS-OUT2
           STOP RUN.
