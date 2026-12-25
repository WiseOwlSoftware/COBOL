      *>--- conformance-case
      *> id: string-delimited-by-a-computational-item
      *> rules: [1985-SR-VI.6.25.3-2, 2002-SR-14.8.39.2-1,
      *>    2014-SR-14.9.39.2-1, SR-14.9.43.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: string-delimited-by-a-computational-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.3 SR2: "All literals must be described as
      *> nonnumeric literals, and all identifiers, except identifier-4,
      *> must be described implicitly or explicitly as USAGE IS
      *> DISPLAY."
      *> Identifier-2 is described as USAGE IS COMPUTATIONAL. In the
      *> control it is of usage DISPLAY, and the 1 before the 2 is
      *> transferred.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRDCO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5) VALUE SPACES.
       01  D PIC 9 COMPUTATIONAL VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         STRING "123" DELIMITED BY D INTO R.
           DISPLAY R.
           STOP RUN.
