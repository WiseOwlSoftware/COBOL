      *>--- conformance-case
      *> id: pb7870-select-when-bit-position
      *> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4,
      *>     2014-SR-13.18.51.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7870. §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4,
      *> §2014:13.18.51.2 SR4): "For a given file description entry,
      *> all instances of condition-name-1 shall be associated with a
      *> conditional variable defined at the same position in the
      *> record, with the same usage, and with the same size." Two
      *> one-bit items of usage bit, one at the first bit of the record
      *> and one at the fourth: a bit item after a bit item of the same
      *> level begins at the next bit position (§2023:8.5.1.6.3), so
      *> one byte holds both and they are at different positions.
      *> REFUSED. Fails if positions are compared in whole bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7870d.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC 1 USAGE BIT.
               88  F-IS-A VALUE B"1".
           05  F-A-REST PIC 1(7) USAGE BIT.
           05  F-A-TXT PIC X(3).
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-PAD PIC 1(3) USAGE BIT.
           05  F-B-KEY PIC 1 USAGE BIT.
               88  F-IS-B VALUE B"1".
           05  F-B-REST PIC 1(4) USAGE BIT.
           05  F-B-TXT PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
