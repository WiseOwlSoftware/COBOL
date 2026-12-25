      *>--- conformance-case
      *> id: merge-key-of-class-boolean
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge_key_beside_boolean_item
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR4 c): "Key data items shall not be of the
      *> class boolean, message-tag, object, or pointer."
      *> §2014:14.9.23.2 SR4 and §2002:14.8.23.2 SR4 name boolean,
      *> object and pointer. FS-B is a boolean item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeyb1.dat".
           SELECT F2 ASSIGN TO "mrgkeyb2.dat".
           SELECT FG ASSIGN TO "mrgkeybg.dat".
           SELECT FS ASSIGN TO "mrgkeybs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R PIC X(4).
       SD FS.
       01 FS-R.
          02 FS-K PIC X(3).
          02 FS-B PIC 1 USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
<<            ON ASCENDING KEY FS-B
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
