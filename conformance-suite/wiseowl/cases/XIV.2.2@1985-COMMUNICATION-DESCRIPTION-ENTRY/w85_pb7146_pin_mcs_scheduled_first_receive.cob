      *>--- conformance-case
      *> id: w85_pb7146_pin_mcs_scheduled_first_receive
      *> rules: [1985-GR-XIV.2.2.4-25]
      *> accept: [85]
      *> files: [mcs.json]
      *> environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7146: NOT PORTABLE. The row is implementor-only
      *> (kb/Work PB7024's refuter upheld it): "When a program is
      *> scheduled by the MCS to process a message, the first RECEIVE
      *> statement referencing the input-output CD with the INITIAL
      *> clause returns the actual message that caused the program to
      *> be scheduled." (§1985:XIV.2.2.4 GR25). Only the message control
      *> system schedules a program, and no COBOL statement does, so a
      *> program started otherwise never meets the condition; which
      *> program the MCS scheduled, and so which message, is the
      *> implementor's. This test pins WiseOwl's own MCS
      *> (docs/CONFORMANCE.md section 3.3, the row "A program scheduled
      *> by the MCS"): a process acting for the MCS names the terminal
      *> in WISEOWL_COBOL_MCS_SCHEDULED (the header's environment), and
      *> the message that caused the scheduling is the head message of
      *> that terminal when the program runs. mcs.json, in the run
      *> directory that is the MCS directory, gives T1 the messages
      *> ALPHA then BETA and T2 the message OTHER.
      *> EXPECTED, DERIVED: the first RECEIVE returns ALPHA with status
      *> 00, and data-name-3 (12 characters, §1985:XIV.2.2.4 GR24c)
      *> holds T1, the source terminal the MCS placed there for the
      *> scheduled program (§1985:XIV.2.2.4 GR28); it returns nothing of
      *> T2's OTHER. The second RECEIVE
      *> returns BETA, so the scheduling message was taken from T1's
      *> queue once. Each leg can fail: a program not scheduled has
      *> spaces in data-name-3 (the control
      *> w85_pb7146_pin_mcs_unscheduled_control); a scheduler that
      *> names no terminal's message, or T2's, prints another buffer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7146A.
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
           MOVE SPACES TO BUF.
           RECEIVE MAINCD MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY "SECOND " M-STAT " [" M-TERM "] [" BUF "]".
           STOP RUN.
