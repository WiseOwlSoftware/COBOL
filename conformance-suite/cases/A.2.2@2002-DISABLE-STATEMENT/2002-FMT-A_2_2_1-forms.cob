      *>--- conformance-case
      *> id: 2002-FMT-A_2_2_1-forms
      *> rules: [2002-FMT-A.2.2.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.2.1: DISABLE INPUT [TERMINAL], I-O TERMINAL or OUTPUT
      *> cd-name-1, each against the CD its syntax rules ask for, compiled
      *> and never executed: what the statement does depends on queues,
      *> sources, terminals and destinations "previously defined to the
      *> message control system" (§2002:A.1.2.3 GR4), so the run shows
      *> only that the program translated and ran (2002-FMT-A_2_2_1 runs
      *> every form on WiseOwl).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIS07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DO-IT PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD  CINQ FOR INPUT
           SYMBOLIC QUEUE IS Q-Q
           STATUS KEY IS Q-STAT.
       CD  CIO FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM
           STATUS KEY IS IO-STAT.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS O-CNT
           STATUS KEY IS O-STAT
           ERROR KEY IS O-ERR
           SYMBOLIC DESTINATION IS O-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF DO-IT = "Y"
               DISABLE INPUT CINQ
               DISABLE INPUT TERMINAL CINQ
               DISABLE I-O TERMINAL CIO
               DISABLE OUTPUT COUT
           END-IF.
           DISPLAY "DISABLE FORMS COMPILED".
           STOP RUN.
