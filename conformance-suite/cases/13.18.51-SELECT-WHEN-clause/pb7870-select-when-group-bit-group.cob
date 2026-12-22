      *>--- conformance-case
      *> id: pb7870-select-when-group-bit-group
      *> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4,
      *>     2014-SR-13.18.51.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7870. §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4,
      *> §2014:13.18.51.2 SR4): "For a given file description entry,
      *> all instances of condition-name-1 shall be associated with a
      *> conditional variable defined at the same position in the
      *> record, with the same usage, and with the same size." An
      *> alphanumeric group of one character has usage display
      *> (§2023:8.5.2.1) and a bit group of eight bits usage bit
      *> (§2023:13.18.29.4 GR1b). REFUSED: one byte position, but not
      *> the same usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7870g.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN IS-A.
           05  A-K.
                   88  IS-A VALUE "A".
               10  A-K1 PIC X.
           05  A-REST PIC X(8).
       01  F-B SELECT WHEN IS-B.
           05  B-K GROUP-USAGE BIT.
                   88  IS-B VALUE B"11111111".
               10  B-K1 PIC 1(8) USAGE BIT.
           05  B-REST PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
