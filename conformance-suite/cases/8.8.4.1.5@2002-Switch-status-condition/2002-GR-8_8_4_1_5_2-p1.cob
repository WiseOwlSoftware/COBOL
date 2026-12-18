      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_5_2-p1
      *> rules: [2002-GR-8.8.4.1.5.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.5.2 p1 (Switch-status condition). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWTEST.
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
               DISPLAY "ON-TRUE"
           ELSE
               DISPLAY "ON-FALSE"
           END-IF
           IF SW1-OFF
               DISPLAY "OFF-TRUE"
           ELSE
               DISPLAY "OFF-FALSE"
           END-IF
           SET SW1 TO OFF
           IF SW1-ON
               DISPLAY "ON-TRUE"
           ELSE
               DISPLAY "ON-FALSE"
           END-IF
           IF SW1-OFF
               DISPLAY "OFF-TRUE"
           ELSE
               DISPLAY "OFF-FALSE"
           END-IF
           STOP RUN.
