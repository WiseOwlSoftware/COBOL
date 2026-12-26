      *>--- conformance-case
      *> id: pb88-string-into-refmod
      *> rules: [SR-14.9.43.3-4, 2014-SR-14.9.39.2-4,
      *>    2002-SR-14.8.39.2-3, 1985-SR-VI.6.25.3-3,
      *>    1985-SR-IV.4.3.8.4.3-3, 2002-SR-8.4.2.3.2-5,
      *>    2014-SR-8.4.2.3.2-5, SR-8.4.3.3.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb88-string-into-refmod-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.43.3 SR4: "Identifier-3 shall not be reference-modified." kb/Work PB88: this compiled clean and
      *> died at run time (a BoundUnsupported stage on illegal source); COBOL1651 at bind now.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO R
<<         STRING "AB" DELIMITED SIZE INTO R(2:4).
           DISPLAY R.
           STOP RUN.
