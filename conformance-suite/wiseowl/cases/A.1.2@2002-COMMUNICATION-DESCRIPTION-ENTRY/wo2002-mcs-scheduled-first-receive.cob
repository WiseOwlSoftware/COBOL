      *>--- conformance-case
      *> id: wo2002-mcs-scheduled-first-receive
      *> rules: [2002-GR-A.1.2.3-25, 2002-GR-A.1.2.3-28,
      *>    2002-GR-A.1.2.3-23]
      *> accept: [2002]
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *> files: [mcs.json]
      *> environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1}
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR25: when a program is scheduled by the MCS to
      *> process a message, the first RECEIVE on the CD with INITIAL returns
      *> the message that caused the scheduling. GR28: the symbolic name of
      *> the source terminal is placed in data-name-3 of that CD. Which
      *> program the MCS schedules is the implementor's: WiseOwl's MCS names
      *> the terminal in WISEOWL_COBOL_MCS_SCHEDULED (docs/CONFORMANCE.md
      *> section 3.3). mcs.json gives T1 ALPHA then BETA and T2 OTHER, so the
      *> first RECEIVE returns ALPHA with T1 in M-TERM and the second BETA.
      *> A program not scheduled shows spaces and status 21.
      *> §2002:A.1.2.3 GR23: "This information does not come from the
      *> terminal as part of the message." The name of the terminal is in
      *> the CD, and the area holds the message alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6MCS25.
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
