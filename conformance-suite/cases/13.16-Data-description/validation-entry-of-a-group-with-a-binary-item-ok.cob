      *>--- conformance-case
      *> id: validation-entry-of-a-group-with-a-binary-item-ok
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.4.14]
      *> source-format: fixed
      *>---
      *> The control of
      *> validation-entry-of-a-group-with-a-binary-item: the usage of
      *> X is DISPLAY. The entry of format 4 is an obsolete element
      *> from 2014 on, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEBINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         88  VALUE "AB" IS INVALID.
           05  X PIC 9(4) USAGE DISPLAY VALUE 1.
           05  Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
