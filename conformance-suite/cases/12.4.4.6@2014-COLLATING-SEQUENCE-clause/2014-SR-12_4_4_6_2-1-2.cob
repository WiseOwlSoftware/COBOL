      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-1-2
      *> rules: [2014-SR-12.4.4.6.2-1, SR-12.4.5.7.3-1,
      *>    2002-SR-12.3.4.6.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_6_2-1-2-control
      *>---
      *> §2014:12.4.4.6.2 SR1 (§2023:12.4.5.7.3 SR1, §2002:12.3.4.6.2
      *> SR1): "Alphabet-name-1 shall reference an alphabet that defines
      *> an alphanumeric collating sequence." The alphabet of the phrase
      *> FOR ALPHANUMERIC is alphabet-name-1, and NNAT is national.
      *> Fails if a compiler checks the names without the FOR phrase
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c1f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             COLLATING SEQUENCE FOR ALPHANUMERIC IS NNAT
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
