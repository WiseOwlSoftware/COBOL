      *>--- conformance-case
      *> id: g2002-collating-sequence-twice-data-name
      *> rules: [SR-12.4.5.7.3-8, 2014-SR-12.4.4.6.2-8,
      *>    2002-SR-12.3.4.6.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-collating-sequence-twice-data-name-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.3 SR8 - "Neither data-name-1 nor
      *> record-key-name-1 shall be specified in more than one COLLATING
      *> SEQUENCE clause": the marked clause is the second that
      *> specifies the key K, a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8DB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C8DB.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               COLLATING SEQUENCE OF K IS ANAT
<<             COLLATING SEQUENCE OF K IS ANAT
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
