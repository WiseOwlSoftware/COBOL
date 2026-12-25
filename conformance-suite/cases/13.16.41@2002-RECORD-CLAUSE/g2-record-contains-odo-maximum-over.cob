      *>--- conformance-case
      *> id: g2-record-contains-odo-maximum-over
      *> rules: [2002-SR-13.16.41.2-2, 2002-GR-13.16.41.3-3,
      *>    2014-SR-13.18.43.2-2, SR-13.18.43.3-3]
      *> flag: {kind: syntax, at: {from: 2002}, why:
      *>    "both sizes are written in the program", conflict: "the FD
      *>    entry gives a size, the record description entry FR a
      *>    greater one"}
      *> control: g2-record-contains-odo-maximum-over-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.41.2 SR2: "No record description entry for the
      *> file may specify a number of bytes greater than integer-1"
      *> (§2014:13.18.43.2 SR2 and §2023:13.18.43.3 SR3 likewise). The
      *> size of FR is 2 for C "plus the sum of the maximum number of
      *> bytes in any variable-length data item subordinate to the
      *> record" (§2002:13.16.41.3 GR3), 10 for T: 12 bytes, and
      *> integer-1 is 11. FR2, before it, complies. Fails if the
      *> program is accepted with no diagnostic at a marked entry, as
      *> by a compiler that takes the smallest size of T or looks at
      *> the first record description entry alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECODOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECODOF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F RECORD CONTAINS 11 CHARACTERS.
       01  FR2 PIC X(5).
<<     01  FR.
           05 C  PIC 99.
           05 T  PIC X OCCURS 1 TO 10 DEPENDING ON C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
