      *>--- conformance-case
      *> id: SR-12_3_7_3-5
      *> rules: [SR-12.3.7.3-5, 2014-SR-12.3.6.2-5, 2014-FMT-12.3.6.1,
      *>    2014-FMT-13.2.1, 2014-FMT-13.5.1, 2014-FMT-14.9.35.1,
      *>    2014-GR-12.3.6.3-2, 2014-GR-12.3.6.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR5 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW1 TO ON
           IF SW1-ON
               DISPLAY "SWITCH ON"
           ELSE
               DISPLAY "SWITCH NOT ON"
           END-IF
           SET SW1 TO OFF
           IF SW1-OFF
               DISPLAY "SWITCH OFF"
           ELSE
               DISPLAY "SWITCH NOT OFF"
           END-IF
           STOP RUN.
