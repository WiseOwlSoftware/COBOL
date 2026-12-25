      *>--- conformance-case
      *> id: select-when-below-level-01
      *> rules: [2002-SR-13.16.49.2-1, 2014-SR-13.18.51.2-1,
      *>    SR-13.18.51.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select-when-below-level-01-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR1 (§2002:13.16.49.2 SR1):
      *> a SELECT WHEN clause may be specified only at the 01 level.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWLV05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "swlv05.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A.
           05  F-K PIC X.
               88  F-IS-A VALUE "A".
<<         05  F-G PIC X SELECT WHEN F-IS-A.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
