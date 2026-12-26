      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-2
      *> rules: [2002-SR-13.16.20.2-2, 2014-SR-13.18.22.2-2,
      *>    SR-13.18.22.3-2]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "F and H,
      *>    each external with the externalized name ONE"}
      *> control: 2014-SR-13_18_22_2-2-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR2 (§2014:13.18.22.2 SR2, §2002:13.16.20.2
      *> SR2): "the externalized name of the subject of the entry that
      *> includes the EXTERNAL clause shall not be the same as the
      *> externalized name of any other entry that includes the
      *> EXTERNAL clause." Both entries are file description entries
      *> here. A compiler that compares the names of records only
      *> accepts the program and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UQFDFD2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a.dat".
           SELECT H ASSIGN TO "a.dat".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F IS EXTERNAL AS "ONE".
       01  FR PIC X.
<<     FD  H IS EXTERNAL AS "ONE".
       01  HR PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
