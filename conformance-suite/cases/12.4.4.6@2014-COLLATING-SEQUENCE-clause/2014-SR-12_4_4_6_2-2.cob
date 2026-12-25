      *>--- conformance-case
      *> id: 2014-SR-12_4_4_6_2-2
      *> rules: [2014-SR-12.4.4.6.2-2, SR-12.4.5.7.3-2,
      *>    2002-SR-12.3.4.6.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_6_2-2-control
      *>---
      *> §2014:12.4.4.6.2 SR2 (§2023:12.4.5.7.3 SR2, §2002:12.3.4.6.2
      *> SR2): "Alphabet-name-2 shall reference an alphabet that defines
      *> a national collating sequence." The second name is
      *> alphabet-name-2, and ANAT is alphanumeric.
      *> Fails if a compiler checks the phrase FOR NATIONAL only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2POS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NNAT FOR NATIONAL IS NATIVE
           ALPHABET ANAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c2pos.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             COLLATING SEQUENCE IS ANAT ANAT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
