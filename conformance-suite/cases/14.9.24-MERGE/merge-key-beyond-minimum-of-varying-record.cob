      *>--- conformance-case
      *> id: merge-key-beyond-minimum-of-varying-record
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge_key_in_minimum_of_varying_record
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR4 g) (§2014:14.9.23.2 SR4, §2002:14.8.23.2
      *> SR4): "If the file referenced by file-name-1 contains
      *> variable-length records, all the data items identified by
      *> key data-names shall be contained within the first x bytes
      *> of the record, where x equals the minimum record size
      *> specified for the file referenced by file-name-1." The
      *> minimum of FS is 2. The first key, FS-K, is in character 1;
      *> the second, FS-V, is in the characters 3 and 4. A compiler
      *> that looks at the first key data-name alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeym1.dat".
           SELECT F2 ASSIGN TO "mrgkeym2.dat".
           SELECT FG ASSIGN TO "mrgkeymg.dat".
           SELECT FS ASSIGN TO "mrgkeyms.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R PIC X(4).
       SD FS RECORD IS VARYING IN SIZE FROM 2 TO 4 CHARACTERS.
       01 FS-R.
          02 FS-K PIC 9.
          02 FS-J PIC 9.
          02 FS-V PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
<<       MERGE FS ON ASCENDING KEY FS-K DESCENDING KEY FS-V
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
