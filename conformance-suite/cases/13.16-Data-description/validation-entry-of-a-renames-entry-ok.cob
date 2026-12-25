      *>--- conformance-case
      *> id: validation-entry-of-a-renames-entry-ok
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validation-entry-of-a-renames-entry: the
      *> RENAMES entry is not there, so the entry follows B. The
      *> entry of format 4 is an obsolete element from 2014 on, so
      *> its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VERENC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
<<         88  VALUE "CD" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
