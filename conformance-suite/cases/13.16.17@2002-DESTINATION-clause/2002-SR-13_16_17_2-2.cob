      *>--- conformance-case
      *> id: 2002-SR-13_16_17_2-2
      *> rules: [2002-SR-13.16.17.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.2 SR2 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-NUM PIC 9(3) DESTINATION OUT-NUM.
          05 IN-TXT PIC X(3) DESTINATION OUT-GRP.
       01 OUT-NUM PIC 9(3) VALUE 0.
       01 OUT-GRP.
          05 OUT-TXT PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
           MOVE "123ABC" TO IN-REC
           VALIDATE IN-REC
           DISPLAY OUT-NUM
           DISPLAY OUT-GRP
           STOP RUN.
