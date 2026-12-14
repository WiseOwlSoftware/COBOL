      *>--- conformance-case
      *> id: w85_pb7146_pin_mcs_unscheduled_control
      *> rules: [1985-GR-XIV.2.2.4-28]
      *> accept: [85]
      *> files: [mcs.json]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7146: NOT PORTABLE. The control of the two pins
      *> w85_pb7146_pin_mcs_scheduled_first_receive and
      *> w85_pb7146_pin_mcs_scheduled_terminal_locked: the program of
      *> the first, with no environment. Which program the MCS
      *> scheduled is the implementor's, and in WiseOwl's MCS none was
      *> (docs/CONFORMANCE.md section 3.3, the row "A program scheduled
      *> by the MCS": unset, the names are spaces); "In all other cases"
      *> data-name-3 of the INITIAL input-output CD is initialized to
      *> spaces (§1985:XIV.2.2.4 GR28). Both pins hold the variable of
      *> their header and no other test's, so this test fails when a
      *> variable of one test reaches another's run, and the pins fail
      *> when the runner does not set it.
      *> EXPECTED, DERIVED: data-name-3 is spaces. The RECEIVE
      *> referencing a terminal name of spaces is unsuccessful with
      *> status 21, "Symbolic source is unknown. No action taken."
      *> (§1985:XIV.2.2.5, the status table), delivers nothing, and
      *> the buffer stays spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7146C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       COMMUNICATION SECTION.
       CD  MAINCD FOR INITIAL I-O
           SYMBOLIC TERMINAL IS M-TERM
           STATUS KEY IS M-STAT.
       PROCEDURE DIVISION.
       P1.
           MOVE SPACES TO BUF.
           RECEIVE MAINCD MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY "FIRST " M-STAT " [" M-TERM "] [" BUF "]".
           STOP RUN.
