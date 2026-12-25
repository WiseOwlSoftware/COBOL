      *>--- conformance-case
      *> id: validation-entry-of-a-group-of-a-strong-type-ok
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validation-entry-of-a-group-of-a-strong-type:
      *> the type declaration has no STRONG phrase. The entry of
      *> format 4 is an obsolete element from 2014 on, so its place
      *> is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VESTGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF.
           05  G.
<<         88  VALUE "AB" IS INVALID.
               10  F1 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
