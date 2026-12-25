      *>--- conformance-case
      *> id: pb88-string-into-edited
      *> rules: [SR-14.9.43.3-5, 2002-SR-14.8.39.2-4,
      *>    2014-SR-14.9.39.2-5, 1985-SR-VI.6.25.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb88-string-into-edited-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.43.3 SR5: "Identifier-3 shall not reference an edited data item and shall not be described with
      *> the JUSTIFIED clause." Both halves: a numeric-edited receiver, and a JUSTIFIED one (the second was not
      *> checked at all). kb/Work PB88: COBOL1651 at bind (a run-time stage before).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING "1" DELIMITED SIZE INTO E.
           DISPLAY "DONE".
           STOP RUN.
