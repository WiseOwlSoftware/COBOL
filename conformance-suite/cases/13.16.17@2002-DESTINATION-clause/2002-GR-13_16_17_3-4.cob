      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-4
      *> rules: [2002-GR-13.16.17.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.3 GR4 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-NUM PIC 9(3) VALUE 123.
       01 IN-REC.
          05 IN-NUM PIC 9(3) DESTINATION OUT-NUM DEFAULT NONE.
       PROCEDURE DIVISION.
           MOVE "ABC" TO IN-REC
           VALIDATE IN-REC
           DISPLAY OUT-NUM
           MOVE "456" TO IN-REC
           VALIDATE IN-REC
           DISPLAY OUT-NUM
           STOP RUN.
