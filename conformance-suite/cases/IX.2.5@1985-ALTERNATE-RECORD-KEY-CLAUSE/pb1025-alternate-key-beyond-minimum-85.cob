      *>--- conformance-case
      *> id: pb1025-alternate-key-beyond-minimum-85
      *> rules: [1985-SR-IX.2.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb1025-alternate-key-beyond-minimum-85-control
      *> source-format: fixed
      *>---
      *> kb/Work PB1025 - §1985:IX.2.5.3 SR5: "each alternate record key
      *> must be contained within the first x character positions of the
      *> record", x the minimum record size. The minimum here is 11. The
      *> first ALTERNATE KEY, FA, occupies bytes 7-10 and keeps the
      *> rule; the second, FK, begins inside it in byte 11 and ends
      *> outside it in byte 12, so the entry is rejected. A compiler
      *> that compares only the first byte of the key with the minimum
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEG3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1025neg3.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FH
               ALTERNATE RECORD KEY IS FA
<<             ALTERNATE RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 11 TO 50 CHARACTERS.
       01 FR.
          05 FH PIC X(6).
          05 FA PIC X(4).
          05 FK PIC X(2).
          05 FT PIC X(38).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
