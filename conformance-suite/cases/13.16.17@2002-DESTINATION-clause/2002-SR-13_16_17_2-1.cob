      *>--- conformance-case
      *> id: 2002-SR-13_16_17_2-1
      *> rules: [2002-SR-13.16.17.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.2 SR1 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTMOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-NUM          PIC 9(5).
       01 OUT-NAME         PIC X(8).
       01 IN-REC.
          05 IN-NUM        PIC 9(3) DESTINATION IS OUT-NUM.
          05 IN-NAME       PIC X(5) DESTINATION IS OUT-NAME.
       PROCEDURE DIVISION.
           MOVE ZERO TO OUT-NUM
           MOVE ALL "*" TO OUT-NAME
           MOVE "042ABCDE" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "[" OUT-NUM "]"
           DISPLAY "[" OUT-NAME "]"
           STOP RUN.
