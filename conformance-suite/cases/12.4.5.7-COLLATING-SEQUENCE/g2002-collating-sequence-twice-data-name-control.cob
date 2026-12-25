      *>--- conformance-case
      *> id: g2002-collating-sequence-twice-data-name-control
      *> rules: [SR-12.4.5.7.3-8, 2014-SR-12.4.4.6.2-8,
      *>    2002-SR-12.3.4.6.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-collating-sequence-twice-data-name:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8DBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C8DBK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               COLLATING SEQUENCE OF K IS ANAT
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
