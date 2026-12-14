      *>--- conformance-case
      *> id: w85_pb7146_pin_mcs_scheduled_terminal_locked
      *> rules: [1985-GR-XIV.2.2.4-30]
      *> accept: [85]
      *> files: [mcs.json]
      *> environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7146: NOT PORTABLE. The row is implementor-only
      *> (kb/Work PB7024's refuter upheld it): "When the INITIAL clause
      *> is specified for an input-output CD and the program is
      *> scheduled by the MCS, the content of the data item referenced
      *> by data-name-3 must not be changed by the program. If this
      *> content is changed, the execution of any statement referencing
      *> cd-name-1 is unsuccessful, and the data item referenced by
      *> data-name-6 is set to indicate unknown source or destination"
      *> (§1985:XIV.2.2.4 GR30). The condition is that the MCS scheduled
      *> the program, which is the MCS's act and no COBOL statement's,
      *> so a program started otherwise never meets it. This test pins
      *> WiseOwl's own MCS (docs/CONFORMANCE.md section 3.3, the row "A
      *> program scheduled by the MCS"): WISEOWL_COBOL_MCS_SCHEDULED
      *> (the header's environment) names the terminal T1, the run
      *> unit's main program is the scheduled program, and the terminal
      *> is fixed from the first statement. mcs.json, in the run
      *> directory that is the MCS directory, gives T1 the messages
      *> ALPHA then BETA and T2 the message OTHER.
      *> EXPECTED, DERIVED: the first RECEIVE returns ALPHA (status 00).
      *> The program then moves T2 to data-name-3: the next RECEIVE is
      *> unsuccessful with status 21, "Symbolic source is unknown. No
      *> action taken." (§1985:XIV.2.2.5, the status table), and
      *> delivers nothing, so the buffer stays spaces and T2's OTHER is
      *> not returned. Restoring T1 makes the statement succeed again
      *> and it returns BETA, the next message of T1: the unsuccessful
      *> statement took none. Each leg can fail: a changed terminal
      *> accepted gives status 00 and OTHER; one that is unsuccessful
      *> but takes T1's next message ends in NO DATA on the last line;
      *> one that never recovers prints 21 on the last line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7146B.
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
           DISPLAY "FIRST " M-STAT " [" BUF "]".
           MOVE "T2" TO M-TERM.
           MOVE SPACES TO BUF.
           RECEIVE MAINCD MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY "CHANGED " M-STAT " [" BUF "]".
           MOVE "T1" TO M-TERM.
           MOVE SPACES TO BUF.
           RECEIVE MAINCD MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY "RESTORED " M-STAT " [" BUF "]".
           STOP RUN.
