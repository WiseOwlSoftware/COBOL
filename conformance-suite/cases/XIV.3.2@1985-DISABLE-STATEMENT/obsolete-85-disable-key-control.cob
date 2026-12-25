      *>--- conformance-case
      *> id: obsolete-85-disable-key-control
      *> rules: [1985-GR-XIV.3.2.1-p1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-disable-key: the program without
      *> the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT.
       01  CIN-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         DISABLE INPUT CIN.
