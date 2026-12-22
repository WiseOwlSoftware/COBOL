      *>--- conformance-case
      *> id: pb7870-select-when-size-in-bits
      *> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4,
      *>     2014-SR-13.18.51.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7870. §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4,
      *> §2014:13.18.51.2 SR4): "For a given file description entry,
      *> all instances of condition-name-1 shall be associated with a
      *> conditional variable defined at the same position in the
      *> record, with the same usage, and with the same size." PIC 1(3)
      *> and PIC 1(4) of usage bit each end inside the first byte of
      *> the record: three bits and four are not the same size.
      *> REFUSED. Fails if sizes are compared in whole bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7870c.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN IS-A.
           05  A-K PIC 1(3) USAGE BIT.
                   88  IS-A VALUE B"101".
           05  A-REST PIC X(8).
       01  F-B SELECT WHEN IS-B.
           05  B-K PIC 1(4) USAGE BIT.
                   88  IS-B VALUE B"1111".
           05  B-REST PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
