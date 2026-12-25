      *>--- conformance-case
      *> id: merge-key-group-of-occurs-depending
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge_key_before_occurs_depending
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.2 SR4 d): "The data items identified by key
      *> data-name shall not be variable-length data items."
      *> §2014:14.9.23.2 SR4 and §2023:14.9.24.3 SR4 d) exclude "a
      *> variable-length group, an occurs-depending-on data item".
      *> The length of FS-G depends on N, and it lies beyond the
      *> minimum record size of 3 (SR4 g).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeyg1.dat".
           SELECT F2 ASSIGN TO "mrgkeyg2.dat".
           SELECT FG ASSIGN TO "mrgkeygg.dat".
           SELECT FS ASSIGN TO "mrgkeygs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R PIC X(4).
       SD FS RECORD IS VARYING IN SIZE FROM 3 TO 4 CHARACTERS.
       01 FS-R.
          02 FS-K PIC 9(2).
          02 FS-G.
             03 FS-E PIC X OCCURS 1 TO 2 TIMES DEPENDING ON N.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
<<            ON ASCENDING KEY FS-G
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
