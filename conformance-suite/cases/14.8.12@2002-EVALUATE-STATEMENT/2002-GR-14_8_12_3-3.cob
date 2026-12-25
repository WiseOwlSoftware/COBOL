      *>--- conformance-case
      *> id: 2002-GR-14_8_12_3-3
      *> rules: [2002-GR-14.8.12.3-3, 2014-GR-14.9.12.3-3,
      *>    2014-GR-14.9.12.3-4, 2014-FMT-14.9.12.1, 2002-FMT-14.8.12.1,
      *>    FMT-14.9.13.2, GR-14.9.13.4-3, GR-14.9.13.4-4,
      *>    2002-GR-14.8.12.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.12.3 GR3 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALSUBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 4.
       PROCEDURE DIVISION.
           EVALUATE A + B ALSO TRUE ALSO A > B ALSO FALSE
             WHEN 7 ALSO A = 3 ALSO FALSE ALSO B = 9
               DISPLAY "MATCH"
             WHEN OTHER
               DISPLAY "NO MATCH"
           END-EVALUATE
           EVALUATE A
             WHEN 1 THRU 3
               DISPLAY "LOW"
             WHEN OTHER
               DISPLAY "HIGH"
           END-EVALUATE
           EVALUATE 3
             WHEN A
               DISPLAY "LIT"
             WHEN OTHER
               DISPLAY "NOLIT"
           END-EVALUATE
           STOP RUN.
