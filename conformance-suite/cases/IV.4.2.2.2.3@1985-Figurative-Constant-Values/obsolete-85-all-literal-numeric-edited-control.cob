      *>--- conformance-case
      *> id: obsolete-85-all-literal-numeric-edited-control
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-all-literal-numeric-edited. The
      *> literal of the marked statement has one character, so its ALL
      *> literal is no obsolete element.
      *> Fails if each ALL literal beside a numeric or numeric edited
      *> item is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC ZZ99.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL "1" TO N.
           DISPLAY R.
           STOP RUN.
