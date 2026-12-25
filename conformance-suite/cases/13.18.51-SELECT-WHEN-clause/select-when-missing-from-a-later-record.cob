      *>--- conformance-case
      *> id: select-when-missing-from-a-later-record
      *> rules: [SR-13.18.51.3-2, 2014-SR-13.18.51.2-2,
      *>    2002-SR-13.16.49.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_51_2-2-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR2 (§2014:13.18.51.2 SR2, §2002:13.16.49.2
      *> SR2): "a SELECT WHEN clause shall be specified for all record
      *> description entries associated with that file-name." The first
      *> record has the clause and the second has none. A compiler that
      *> looks only at the entries before the clause accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51S2L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d51s2l.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
<<     01  F-B.
           05  F-B-KEY PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
