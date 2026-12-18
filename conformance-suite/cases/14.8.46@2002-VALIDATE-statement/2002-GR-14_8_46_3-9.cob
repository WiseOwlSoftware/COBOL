      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-9
      *> rules: [2002-GR-14.8.46.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.3 GR9 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALDEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-NUM PIC 9(3) DESTINATION OUT-NUM.
       01 OUT-NUM PIC 9(5) VALUE ZERO.
       PROCEDURE DIVISION.
           MOVE "042" TO IN-REC
           DISPLAY OUT-NUM
           VALIDATE IN-REC
           DISPLAY OUT-NUM
           STOP RUN.
