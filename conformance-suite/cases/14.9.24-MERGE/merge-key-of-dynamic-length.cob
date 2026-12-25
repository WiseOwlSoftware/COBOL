      *>--- conformance-case
      *> id: merge-key-of-dynamic-length
      *> rules: [2014-SR-14.9.23.2-4, SR-14.9.24.3-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: merge_key_before_dynamic_length
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR4 d) and §2014:14.9.23.2 SR4 d): "A key
      *> data item shall not be a variable-length group, an
      *> occurs-depending-on data item, a dynamic-length elementary
      *> item, or an item subordinate to a dynamic-capacity table."
      *> FS-D is a dynamic-length elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEYD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkeyd1.dat".
           SELECT F2 ASSIGN TO "mrgkeyd2.dat".
           SELECT FG ASSIGN TO "mrgkeydg.dat".
           SELECT FS ASSIGN TO "mrgkeyds.tmp".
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
          02 FS-D PIC X DYNAMIC LENGTH LIMIT 2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE FS
<<            ON ASCENDING KEY FS-D
               USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           STOP RUN.
