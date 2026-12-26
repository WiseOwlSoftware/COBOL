      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-2-control
      *> rules: [2014-SR-12.4.4.6.2-2, SR-12.4.5.7.3-2,
      *>    2002-SR-12.3.4.6.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_6_2-2: the second alphabet
      *> defines a national collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108CP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m108cp.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               COLLATING SEQUENCE IS ANAT NNAT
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
