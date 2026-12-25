      *>--- conformance-case
      *> id: pb1025-indexed-key-beyond-minimum
      *> rules: [SR-12.4.5.12.3-4, 2014-SR-12.4.4.11.2-4,
      *>    2002-SR-12.3.4.12.2-4]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    file control entry names the key, the file description entry
      *>    has the minimum record size, and the entry of FK ends
      *>    behind that minimum"}
      *> control: pb1025-indexed-key-beyond-minimum-control
      *> source-format: fixed
      *>---
      *> kb/Work PB1025 - ISO 12.4.5.12.3 SR4: "If the indexed file
      *> contains variable-length records, data-name-1 and each
      *> data-name-2 shall be contained within the first n bytes of the
      *> record, where n equals the minimum record size specified for
      *> the file." The minimum here is 11 and the RECORD KEY occupies
      *> bytes 11-12: it begins inside the minimum and its last byte is
      *> outside, so the entry is rejected. A compiler that compares
      *> only the first byte of the key with the minimum accepts it.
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
<<         RECORD IS VARYING IN SIZE FROM 11 TO 50 CHARACTERS.
       01 FR.
          05 FH PIC X(10).
<<        05 FK PIC X(2).
          05 FT PIC X(38).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
