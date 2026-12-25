      *>--- conformance-case
      *> id: select-when-conditional-variable-position
      *> rules: [2002-SR-13.16.49.2-4, 2014-SR-13.18.51.2-4,
      *>    SR-13.18.51.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select-when-conditional-variable-position-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4):
      *> the conditional variables of a file are at the same position, with the
      *> same usage and size. Here the second is at another position.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "swpos.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-TXT PIC X(3).
<<     01  F-B SELECT WHEN F-IS-B.
           05  F-B-PAD PIC X.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
           05  F-B-TXT PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
