      *>--- conformance-case
      *> id: SR-8_4_4_3-1
      *> rules: [SR-8.4.4.3-1, GR-8.4.4.1-p3, 2014-SR-8.4.3.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.4.3 SR1 (Condition-name). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWCOND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW1 TO ON
           IF SW1-ON
               DISPLAY "SW1 ON"
           ELSE
               DISPLAY "SW1 NOT ON"
           END-IF
           IF SW1-OFF
               DISPLAY "SW1 OFF"
           ELSE
               DISPLAY "SW1 NOT OFF"
           END-IF
           SET SW1 TO OFF
           IF SW1-OFF
               DISPLAY "SW1 OFF"
           ELSE
               DISPLAY "SW1 NOT OFF"
           END-IF
           IF SW1-ON
               DISPLAY "SW1 ON"
           ELSE
               DISPLAY "SW1 NOT ON"
           END-IF
           STOP RUN.
