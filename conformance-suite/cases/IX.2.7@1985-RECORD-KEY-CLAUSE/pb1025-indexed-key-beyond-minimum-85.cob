      *>--- conformance-case
      *> id: pb1025-indexed-key-beyond-minimum-85
      *> rules: [1985-SR-IX.2.7.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb1025-indexed-key-beyond-minimum-85-control
      *> source-format: fixed
      *>---
      *> kb/Work PB1025 - §1985:IX.2.7.3 SR4: "the prime record key must
      *> be contained within the first x character positions of the
      *> record", x the minimum record size. The minimum here is 11 and
      *> the RECORD KEY occupies bytes 11-12: it begins inside the
      *> minimum and its last byte is outside, so the entry is rejected.
      *> A compiler that compares only the first byte of the key with
      *> the minimum accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1025neg.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
<<             RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 11 TO 50 CHARACTERS.
       01 FR.
          05 FH PIC X(10).
          05 FK PIC X(2).
          05 FT PIC X(38).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
