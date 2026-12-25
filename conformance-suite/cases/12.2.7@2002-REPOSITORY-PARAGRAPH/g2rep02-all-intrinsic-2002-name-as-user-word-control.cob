      *>--- conformance-case
      *> id: g2rep02-all-intrinsic-2002-name-as-user-word-control
      *> rules: [2002-SR-12.2.7.2-13, 2014-SR-12.3.7.2-13,
      *>    SR-12.3.8.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2rep02-all-intrinsic-2002-name-as-user-word:
      *> the same program without the violation: the item's name is
      *> the name of no intrinsic function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REP02K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SQROOT PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
