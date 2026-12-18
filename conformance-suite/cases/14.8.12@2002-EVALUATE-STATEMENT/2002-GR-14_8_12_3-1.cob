      *>--- conformance-case
      *> id: 2002-GR-14_8_12_3-1
      *> rules: [2002-GR-14.8.12.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.12.3 GR1 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC XX VALUE "12".
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE WS-CODE
             WHEN 13
               DISPLAY "WRONG-13"
             WHEN 12
               DISPLAY "LITERAL"
             WHEN OTHER
               DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
