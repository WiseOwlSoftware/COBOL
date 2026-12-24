      *>--- conformance-case
      *> id: 2002-GR-A-p2-2
      *> rules: [2002-GR-A-p2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p2: "it is an obsolete element and is to be deleted
      *> from the next revision of standard COBOL" An implementation
      *> that provides the facility supports it as an obsolete element:
      *> the program is accepted and runs. A compiler that refuses it
      *> because it is obsolete fails. The warning that §2002:3.1.11
      *> asks for, "to indicate use of an obsolete element in a
      *> compilation group", is recorded for WiseOwl in
      *> conformance-suite/wiseowl/diagnostics.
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
