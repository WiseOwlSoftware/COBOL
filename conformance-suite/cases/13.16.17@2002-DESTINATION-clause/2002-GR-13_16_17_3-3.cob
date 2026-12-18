      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-3
      *> rules: [2002-GR-13.16.17.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.3 GR3 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-FLAG PIC X.
          05 IN-AMT  PIC 9(3)
                     PRESENT WHEN IN-FLAG = "Y"
                     DEFAULT IS 123
                     DESTINATION IS OUT-AMT.
       01 OUT-AMT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO IN-FLAG
           MOVE 456 TO IN-AMT
           VALIDATE IN-REC
           DISPLAY OUT-AMT
           STOP RUN.
