      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-29
      *> rules: [SR-13.18.63.3-39, 2002-SR-13.16.61.2-29]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR29 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.3 SR39 keeps the rule. Fails if IS after VALUE
      *> or ARE after VALUES is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(3) VALUE IS "ABC".
       01  WS-B        PIC X VALUE "B".
           88  B-OK    VALUES ARE "A" "B".
           88  B-NO    VALUE IS "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           IF B-OK
               DISPLAY "OK"
           ELSE
               DISPLAY "NOT OK"
           END-IF
           IF B-NO
               DISPLAY "Z"
           ELSE
               DISPLAY "NOT Z"
           END-IF
           STOP RUN.
