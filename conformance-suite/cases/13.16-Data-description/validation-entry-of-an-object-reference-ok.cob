      *>--- conformance-case
      *> id: validation-entry-of-an-object-reference-ok
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validation-entry-of-an-object-reference: O is
      *> a numeric item. The entry of format 4 is an obsolete element
      *> from 2014 on, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEOBJC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O PIC 9.
<<         88  VALUE 0 IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
