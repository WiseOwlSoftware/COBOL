      *>--- conformance-case
      *> id: 2002-SR-8_4_3_2-1
      *> rules: [2002-SR-8.4.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.3.2 SR1 (Condition-name). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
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
           IF SW1-ON OR SW1-OFF
               DISPLAY "ONE STATUS TRUE"
           ELSE
               DISPLAY "NEITHER"
           END-IF
           IF SW1-ON AND SW1-OFF
               DISPLAY "BOTH"
           ELSE
               DISPLAY "NOT BOTH"
           END-IF
           IF (SW1-ON AND NOT SW1-OFF) OR (SW1-OFF AND NOT SW1-ON)
               DISPLAY "CONSISTENT"
           ELSE
               DISPLAY "INCONSISTENT"
           END-IF
           STOP RUN.
