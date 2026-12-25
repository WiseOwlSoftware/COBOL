      *>--- conformance-case
      *> id: second-alternate-key-beyond-minimum
      *> rules: [SR-12.4.5.6.3-5, 2014-SR-12.4.4.5.2-5,
      *>    2002-SR-12.3.4.5.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    file control entry names the key, the file description entry
      *>    has the minimum record size, and the entry of FK ends
      *>    behind that minimum"}
      *> control: pb1025-alternate-key-beyond-minimum-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.3 SR5: "each data-name-1 and data-name-2 shall
      *> be contained within the first x bytes of the record, where x
      *> equals the minimum record size specified for the file". The
      *> same rule stands in §2014:12.4.4.5.2 and §2002:12.3.4.5.2.
      *> The minimum is 11. The first ALTERNATE RECORD KEY clause names
      *> bytes 6 and 7, within it, and the second one bytes 11 and 12.
      *> The control is the entry with one such key and the minimum 12.
      *> Fails if only the first clause is compared with the minimum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ALTKEY2.IDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FH
               ALTERNATE RECORD KEY IS FA
<<             ALTERNATE RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD F
<<         RECORD IS VARYING IN SIZE FROM 11 TO 50 CHARACTERS.
       01 FR.
          05 FH PIC X(5).
          05 FA PIC X(2).
          05 FILLER PIC X(3).
<<        05 FK PIC X(2).
          05 FT PIC X(38).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
