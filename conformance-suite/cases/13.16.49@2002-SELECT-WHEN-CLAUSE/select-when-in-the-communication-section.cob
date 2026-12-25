      *>--- conformance-case
      *> id: select-when-in-the-communication-section
      *> rules: [2002-SR-13.16.49.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: select-when-in-the-communication-section-ok
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.49.2 SR1: a SELECT WHEN clause is specified only in the
      *> file, linkage, local-storage or working-storage section, not in the
      *> communication section (kb/Work PB9310).
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWCOMSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC X VALUE "A".
           88  C-A VALUE "A".
       COMMUNICATION SECTION.
       CD  CDO FOR OUTPUT.
<<     01  CDR SELECT WHEN C-A.
           05  CDR-X PIC X(23).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
