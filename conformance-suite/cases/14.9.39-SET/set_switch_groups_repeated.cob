      *>--- conformance-case
      *> id: set_switch_groups_repeated
      *> rules: [FMT-14.9.39.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.2 format 3: mnemonic-name-1 repeats, and so does
      *> the whole group with TO ON or TO OFF. The names are all of one
      *> switch and get one status in a statement, so the result does not
      *> depend on an order. Fails if either repetition is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSWREP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW1 TO OFF
           SET SW1 SW1 TO ON
           IF SW1-ON DISPLAY "ON" END-IF
           SET SW1 TO OFF SW1 TO OFF
           IF SW1-OFF DISPLAY "OFF" END-IF
           SET SW1 TO ON SW1 SW1 TO ON
           IF SW1-ON DISPLAY "ON AGAIN" END-IF
           STOP RUN.
