      *>--- conformance-case
      *> id: validation-entry-of-a-group-with-a-justified-item-ok
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of
      *> validation-entry-of-a-group-with-a-justified-item: no item
      *> of the group is JUSTIFIED. The entry of format 4 is an
      *> obsolete element from 2014 on, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEJUSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         88  VALUE "ABCD" IS INVALID.
           05  X PIC X(2).
           05  Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
