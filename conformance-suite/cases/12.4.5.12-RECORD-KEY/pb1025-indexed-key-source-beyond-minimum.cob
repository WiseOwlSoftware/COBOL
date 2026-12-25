      *>--- conformance-case
      *> id: pb1025-indexed-key-source-beyond-minimum
      *> rules: [SR-12.4.5.12.3-4, 2014-SR-12.4.4.11.2-4,
      *>    2002-SR-12.3.4.12.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1025-indexed-key-source-beyond-minimum-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.12.3 SR4 - "data-name-1 and each data-name-2 shall
      *> be contained within the first n bytes of the record": the
      *> minimum record size is 11, and FK, an item of the SOURCE
      *> phrase, is bytes 11 and 12, so its last byte is outside.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEGB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1025NEGB.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
<<             RECORD KEY IS PK SOURCE IS FH FK.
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
