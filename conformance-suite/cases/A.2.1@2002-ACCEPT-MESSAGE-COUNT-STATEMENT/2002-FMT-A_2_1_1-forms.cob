      *>--- conformance-case
      *> id: 2002-FMT-A_2_1_1-forms
      *> rules: [2002-FMT-A.2.1.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.1.1: ACCEPT cd-name-1 MESSAGE COUNT, the word MESSAGE
      *> optional. Both spellings are compiled against an input CD and
      *> never executed: what the statement sets depends on queues
      *> "previously defined to the message control system"
      *> (§2002:A.1.2.3 GR4), so the run shows only that the program
      *> translated and ran (2002-FMT-A_2_1_1 runs both on WiseOwl).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2AMC04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DO-IT PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF DO-IT = "Y"
               ACCEPT CIN MESSAGE COUNT
               ACCEPT CIN COUNT
           END-IF.
           DISPLAY "ACCEPT MESSAGE COUNT FORMS COMPILED".
           STOP RUN.
