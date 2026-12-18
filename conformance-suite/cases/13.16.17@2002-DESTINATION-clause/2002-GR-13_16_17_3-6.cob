      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-6
      *> rules: [2002-GR-13.16.17.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.3 GR6 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-A PIC 9(5).
       01 OUT-B PIC ZZ9.99.
       01 OUT-C PIC X(5).
       01 IN-REC.
          05 IN-NUM PIC 9(3)
             DESTINATION IS OUT-A OUT-B OUT-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO OUT-A
           MOVE ZERO TO OUT-B
           MOVE SPACES TO OUT-C
           MOVE 123 TO IN-NUM
           VALIDATE IN-REC
           DISPLAY "[" OUT-A "]"
           DISPLAY "[" OUT-B "]"
           DISPLAY "[" OUT-C "]"
           STOP RUN.
