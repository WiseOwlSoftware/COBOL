      *>--- conformance-case
      *> id: pb88-string-into-strong-group
      *> rules: [SR-14.9.43.3-6, 2014-SR-14.9.39.2-6,
      *>    2002-SR-14.8.39.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb88-string-into-strong-group-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.43.3 SR6: "Identifier-3 shall not reference a strongly-typed group item." kb/Work PB88: this rule
      *> was not checked at all; COBOL1651 at bind now (the same Reject site as SR4/SR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRSTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 SA PIC X(4).
          05 SB PIC X(4).
       01 ST TYPE ST-T.
       PROCEDURE DIVISION.
<<         STRING "AB" DELIMITED SIZE INTO ST.
           DISPLAY "DONE".
           STOP RUN.
