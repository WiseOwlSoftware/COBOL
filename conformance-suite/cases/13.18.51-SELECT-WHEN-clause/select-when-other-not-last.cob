      *>--- conformance-case
      *> id: select-when-other-not-last
      *> rules: [2002-SR-13.16.49.2-6, 2014-SR-13.18.51.2-6,
      *>    SR-13.18.51.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select-when-other-not-last-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR6 (§2002:13.16.49.2 SR6):
      *> the OTHER phrase may be specified only in the last record description
      *> entry of the file.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWOTH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "swoth.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
<<     01  F-A SELECT WHEN OTHER.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
