      *>--- conformance-case
      *> id: SR-6_3_5-2
      *> rules: [SR-6.3.5-2, GR-6.3.5-p3, GR-6.2.2-T1.3, SR-6.3.5-p7,
      *>    SR-6.3.7.2-p1, SR-6.2.2-p1, SR-6.3.5-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 SR2 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(9) VALUE
                                                                 "ABC   
      * INTERVENING COMMENT LINE

      -    "DEF".
       PROCEDURE DIVISION.
           DISPLAY "[" WS-X "]".
           STOP RUN.
