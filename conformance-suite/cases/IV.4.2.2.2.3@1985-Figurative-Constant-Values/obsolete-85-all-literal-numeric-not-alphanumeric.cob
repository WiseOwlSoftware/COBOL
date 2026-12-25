      *>--- conformance-case
      *> id: obsolete-85-all-literal-numeric-not-alphanumeric
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control:
      *>    obsolete-85-all-literal-numeric-not-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3: ALL literal, its literal longer than one
      *> character, is an obsolete feature "with a data item that is
      *> numeric or numeric edited". The control moves the same ALL
      *> literal to the alphanumeric item X and marks that statement: it
      *> has no obsolete element. A compiler that calls every ALL
      *> literal of more than one character obsolete reports both alike
      *> and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609OBSN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4) VALUE 7.
           05  X PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL "12" TO N.
           DISPLAY R.
           STOP RUN.
