      *>--- conformance-case
      *> id: g2_write_from_valid_move_sender-ws
      *> rules: [2002-SR-14.8.47.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Derived from g2_write_from_valid_move_sender: its entries and
      *> statements, its record in WORKING-STORAGE in place of a
      *> COMMUNICATION SECTION. The rules it names are the clauses' own
      *> and the record's section is incidental to them; the
      *> communications facility is an optional element (§2002:A), so
      *> this twin is the portable test. Where the notes below speak of
      *> the CD entry, read the record in WORKING-STORAGE.
      *> §2002:14.8.47.2 SR6 - "If record-name-1 is specified,
      *> identifier-1 or literal-1 shall be valid as a sending operand
      *> in a MOVE statement specifying record-name-1 as the receiving
      *> operand." The 2002 MOVE rules decide validity: §2002:14.8.24.2
      *> SR5 bars only the figurative constant SPACE from a numeric
      *> receiver, and §2002:8.3.1.2.5.2 SR3 bars ALL literal-1 only
      *> when literal-1 is longer than one character. So ALL "7" is a
      *> valid sender to the numeric record R1; §2002:14.8.47.3 GR3
      *> makes the WRITE a MOVE then a WRITE, and §2002:8.3.1.2.5.3
      *> GR2b repeats the "7" to the three digit positions: 777.
      *> A numeric item of a CD record (a COMMUNICATION SECTION entry,
      *> a 2002 element; obsolete, COBOL0903 warns) is a numeric
      *> integer sender, valid per Table 17 (§2002:14.8.24.2 SR8): 456.
      *> Each leg fails if the compiler refuses the sender (the 2023
      *> MOVE rules refuse ALL "7" to a numeric item) or moves the
      *> wrong value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR01W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G2WR01W.tmp" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 PIC 9(3).
       WORKING-STORAGE SECTION.
       01 CREC.
          05 CA PIC A(3).
          05 CN PIC 9(3).
       01  R1-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 456 TO CN
           OPEN OUTPUT F
           WRITE R1 FROM ALL "7"
           WRITE R1 FROM CN
           CLOSE F
           OPEN INPUT F
           READ F
           MOVE R1 TO R1-E
           DISPLAY "ALL-7=" R1-E
           READ F
           MOVE R1 TO R1-E
           DISPLAY "CD-CN=" R1-E
           CLOSE F
           STOP RUN.
