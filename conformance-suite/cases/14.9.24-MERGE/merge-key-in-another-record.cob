      *>--- conformance-case
      *> id: merge-key-in-another-record
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge_key_in_its_record
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR4 a) (§2014:14.9.23.2 SR4, §2002:14.8.23.2
      *> SR4): "The data items identified by key data-names shall be
      *> described in records associated with file-name-1." WK is an
      *> item of the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeyw1.dat".
           SELECT F2 ASSIGN TO "mrgkeyw2.dat".
           SELECT FG ASSIGN TO "mrgkeywg.dat".
           SELECT FS ASSIGN TO "mrgkeyws.tmp".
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
          02 FS-K PIC X(2).
          02 FS-V PIC X(2).
       WORKING-STORAGE SECTION.
       01 WK PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
<<            ON ASCENDING KEY WK
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
