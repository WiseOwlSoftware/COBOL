      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-28-2-control
      *> rules: [2014-SR-14.9.35.2-28, 2002-SR-14.8.35.2-27,
      *>    SR-14.9.39.3-28]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_35_2-28-2: the receiver is of
      *> category data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR28PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 DP USAGE POINTER.
       PROCEDURE DIVISION.
           SET PP TO NULL
           SET DP TO NULL
           SET DP TO LOCALE LC_ALL
           IF DP NOT = NULL AND PP = NULL
               DISPLAY "LOCALE SAVED"
           END-IF
           STOP RUN.
