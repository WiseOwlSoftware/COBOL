      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-6-control
      *> rules: [2014-SR-12.4.4.6.2-6, SR-12.4.5.7.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_6_2-6:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C6DK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c6dK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS RK SOURCE IS K D
               COLLATING SEQUENCE OF RK IS ANAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
