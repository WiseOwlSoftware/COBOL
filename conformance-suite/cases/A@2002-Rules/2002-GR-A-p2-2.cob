      *>--- conformance-case
      *> id: 2002-GR-A-p2-2
      *> rules: [2002-GR-A-p2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p2: the communications facility "is an obsolete element".
      *> An obsolete element is supported and its use warned (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOBS.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT.
       01  CIN-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
