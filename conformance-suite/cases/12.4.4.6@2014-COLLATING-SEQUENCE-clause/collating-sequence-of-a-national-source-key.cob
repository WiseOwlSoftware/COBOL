      *>--- conformance-case
      *> id: collating-sequence-of-a-national-source-key
      *> rules: [2014-SR-12.4.4.6.2-7, 2002-SR-12.3.4.6.2-6,
      *>    SR-12.4.5.7.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: collating-sequence-of-a-national-source-key-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.3 SR7 (§2014:12.4.4.6.2 SR7 and §2002:12.3.4.6.2
      *> SR6 the same): "When the class of data-name-1 or
      *> record-key-name-1 is national, alphabet-name-3 shall
      *> reference an alphabet that defines a national collating
      *> sequence".
      *> The record key PK is a name for two national items and the
      *> alphabet ANAT is an alphanumeric one. Fails if a record-key-
      *> name is taken for alphanumeric whatever its items are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "CSNKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS K D
<<             COLLATING SEQUENCE OF PK IS ANAT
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
