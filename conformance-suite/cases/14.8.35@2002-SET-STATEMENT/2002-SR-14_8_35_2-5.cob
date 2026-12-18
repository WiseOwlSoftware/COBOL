      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-5
      *> rules: [2002-SR-14.8.35.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR5 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which implementor-names denote external switches, and
      *> which of those switches may be referenced by SET mnemonic-name
      *> TO ON/OFF? Is SWITCH-1 one of them? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS MY-SWITCH
               ON STATUS IS SW-ON
               OFF STATUS IS SW-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET MY-SWITCH TO ON
           IF SW-ON
               DISPLAY "SWITCH ON"
           ELSE
               DISPLAY "SWITCH NOT ON"
           END-IF
           SET MY-SWITCH TO OFF
           IF SW-OFF
               DISPLAY "SWITCH OFF"
           ELSE
               DISPLAY "SWITCH NOT OFF"
           END-IF
           STOP RUN.
