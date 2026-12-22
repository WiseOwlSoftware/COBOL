      *>--- conformance-case
      *> id: wo2002-mcs-scheduled-terminal-locked
      *> rules: [2002-GR-A.1.2.3-30]
      *> accept: [2002]
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *> files: [mcs.json]
      *> environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1}
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR30: in a program the MCS scheduled, the program
      *> shall not change data-name-3 of the INITIAL CD; if it does, a
      *> statement referencing the CD is unsuccessful and the status key says
      *> the source is unknown (21 for RECEIVE, Table A.1). mcs.json gives T1
      *> ALPHA then BETA and T2 OTHER. After ALPHA the program moves T2 to
      *> M-TERM: the RECEIVE answers 21 and delivers nothing. Restored to T1
      *> it returns BETA; that a restored name succeeds is WiseOwl's choice
      *> (docs/CONFORMANCE.md section 3.3), the text being silent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6MCS30.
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
