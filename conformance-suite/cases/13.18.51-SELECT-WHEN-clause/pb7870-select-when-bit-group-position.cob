      *>--- conformance-case
      *> id: pb7870-select-when-bit-group-position
      *> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4,
      *>     2014-SR-13.18.51.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7870. §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4,
      *> §2014:13.18.51.2 SR4): "For a given file description entry,
      *> all instances of condition-name-1 shall be associated with a
      *> conditional variable defined at the same position in the
      *> record, with the same usage, and with the same size." Two bit
      *> groups of two bits, one at the first bit of the record and one
      *> at the second (a bit group is an item of usage bit,
      *> §2023:13.18.29.4 GR1b, and shares the byte of the bit item
      *> before it, §2023:8.5.1.6.3). REFUSED: not the same position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7870e.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN IS-A.
           05  A-K GROUP-USAGE BIT.
                   88  IS-A VALUE B"10".
               10  A-K1 PIC 1(2) USAGE BIT.
           05  A-REST PIC X(8).
       01  F-B SELECT WHEN IS-B.
           05  B-P PIC 1 USAGE BIT.
           05  B-K GROUP-USAGE BIT.
                   88  IS-B VALUE B"11".
               10  B-K1 PIC 1(2) USAGE BIT.
           05  B-REST PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
