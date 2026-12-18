      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-3
      *> rules: [2002-GR-14.8.46.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.3 GR3 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-A.
           05  A-NUM PIC 9(3) DESTINATION TARGET.
       01  IN-B.
           05  B-NUM PIC 9(3) DESTINATION TARGET.
       01  TARGET PIC 9(3) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "111" TO IN-A
           MOVE "222" TO IN-B
           VALIDATE IN-A IN-B
           DISPLAY TARGET
           VALIDATE IN-B IN-A
           DISPLAY TARGET
           STOP RUN.
