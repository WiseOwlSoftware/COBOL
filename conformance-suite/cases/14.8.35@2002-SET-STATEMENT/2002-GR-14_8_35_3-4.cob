      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-4
      *> rules: [2002-GR-14.8.35.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR4 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS MY-SW
               ON STATUS IS SW-ON
               OFF STATUS IS SW-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET MY-SW TO ON
           IF SW-ON
               DISPLAY "A ON TRUE"
           ELSE
               DISPLAY "A ON FALSE"
           END-IF
           IF SW-OFF
               DISPLAY "A OFF TRUE"
           ELSE
               DISPLAY "A OFF FALSE"
           END-IF
           SET MY-SW TO OFF
           IF SW-ON
               DISPLAY "B ON TRUE"
           ELSE
               DISPLAY "B ON FALSE"
           END-IF
           IF SW-OFF
               DISPLAY "B OFF TRUE"
           ELSE
               DISPLAY "B OFF FALSE"
           END-IF
           STOP RUN.
