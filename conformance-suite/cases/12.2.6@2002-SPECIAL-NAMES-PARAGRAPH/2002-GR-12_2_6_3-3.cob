      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-3
      *> rules: [2002-GR-12.2.6.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR3 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Does the implementation define SWITCH-1 as an
      *> external switch, and does it permit that switch's mnemonic-name
      *> as the operand of SET ... TO ON/OFF? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSET.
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
