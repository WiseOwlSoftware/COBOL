      *>--- conformance-case
      *> id: pb7870-select-when-display-national
      *> rules: [2002-SR-13.16.49.2-4, 2014-SR-13.18.51.2-4,
      *>    SR-13.18.51.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7870-select-when-display-national-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> kb/Work PB7870. §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4,
      *> §2014:13.18.51.2 SR4): "For a given file description entry,
      *> all instances of condition-name-1 shall be associated with a
      *> conditional variable defined at the same position in the
      *> record, with the same usage, and with the same size." PIC XX
      *> of usage display and PIC N of usage national at the first
      *> byte. REFUSED: not the same usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7870h.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN IS-A.
           05  A-K PIC XX.
                   88  IS-A VALUE "AA".
           05  A-REST PIC X(8).
<<     01  F-B SELECT WHEN IS-B.
           05  B-K PIC N.
                   88  IS-B VALUE N"B".
           05  B-REST PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
