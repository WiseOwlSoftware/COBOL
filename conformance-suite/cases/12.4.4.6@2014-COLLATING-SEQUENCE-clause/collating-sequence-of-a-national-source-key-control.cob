      *>--- conformance-case
      *> id: collating-sequence-of-a-national-source-key-control
      *> rules: [2014-SR-12.4.4.6.2-7, 2002-SR-12.3.4.6.2-6,
      *>    SR-12.4.5.7.3-7]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of collating-sequence-of-a-national-source-key: the
      *> same program, and the alphabet of the national key is a
      *> national one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNKEYC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "CSNKEYC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS K D
               COLLATING SEQUENCE OF PK IS NNAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC N(3).
          05 D PIC N(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
