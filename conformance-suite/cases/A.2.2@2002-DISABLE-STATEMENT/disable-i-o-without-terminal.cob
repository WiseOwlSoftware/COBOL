      *>--- conformance-case
      *> id: disable-i-o-without-terminal
      *> rules: [2002-FMT-A.2.2.1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-FMT-A_2_2_1-forms
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.2.1: after I-O the format prints TERMINAL without
      *> brackets, as it prints it in brackets after INPUT. The
      *> marked statement leaves the word out.
      *> Fails if a compiler takes the word for optional after I-O too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISIOWT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  CD-IO FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
<<             DISABLE I-O CD-IO
           END-IF
           DISPLAY "DONE"
           STOP RUN.
