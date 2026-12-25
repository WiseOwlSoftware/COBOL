      *>--- conformance-case
      *> id: function-the-repository-does-not-name-control
      *> rules: [SR-8.4.3.2.3-2, 2014-SR-8.4.2.2.2-2,
      *>    2002-SR-8.4.2.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of function-the-repository-does-not-name: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNONAMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE UPPER-CASE ("ab") TO W.
           DISPLAY W.
           MOVE FUNCTION LOWER-CASE ("CD") TO W.
           DISPLAY W.
           STOP RUN.
