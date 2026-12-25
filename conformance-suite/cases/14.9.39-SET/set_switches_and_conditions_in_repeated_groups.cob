      *>--- conformance-case
      *> id: set_switches_and_conditions_in_repeated_groups
      *> rules: [2014-FMT-14.9.35.1, FMT-14.9.39.2, 2002-FMT-14.8.35.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.1 (§2023:14.9.39.2), the formats 3 and 4 of the
      *> SET statement: the name before TO is repeated, and so is the
      *> whole phrase, name TO setting.
      *> SW is the mnemonic-name of a switch. SW SW TO OFF names it
      *> twice in one phrase; SW TO OFF SW TO ON has two phrases, set in
      *> the order written, so the switch is on; the reverse leaves it
      *> off.
      *> A1 and B1 are condition-names of two items, set by one phrase,
      *> and then by two.
      *> Fails if a repetition is refused, or if only the first name or
      *> phrase has an effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETREP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW ON STATUS IS SW-ON
                              OFF STATUS IS SW-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "-".
          88 A1 VALUE "1".
          88 A2 VALUE "2".
       01 B PIC X VALUE "-".
          88 B1 VALUE "1".
          88 B2 VALUE "2".
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW TO ON
           PERFORM SHOW-SWITCH
           SET SW SW TO OFF
           PERFORM SHOW-SWITCH
           SET SW TO OFF SW TO ON
           PERFORM SHOW-SWITCH
           SET SW TO ON SW TO OFF
           PERFORM SHOW-SWITCH
           SET A1 B1 TO TRUE
           DISPLAY "CONDITIONS " A B
           SET A2 TO TRUE B2 TO TRUE
           DISPLAY "CONDITIONS " A B
           STOP RUN.
       SHOW-SWITCH.
           IF SW-ON DISPLAY "ON" END-IF
           IF SW-OFF DISPLAY "OFF" END-IF.
