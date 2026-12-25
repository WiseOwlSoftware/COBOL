      *>--- conformance-case
      *> id: obsolete-85-all-literal-numeric-not-alphanumeric-control
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> obsolete-85-all-literal-numeric-not-alphanumeric: the receiving
      *> item is alphanumeric, so the marked statement has no obsolete
      *> element (§1985:IV.4.2.2.2.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609OBSX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4) VALUE 7.
           05  X PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL "12" TO X.
           DISPLAY R.
           STOP RUN.
