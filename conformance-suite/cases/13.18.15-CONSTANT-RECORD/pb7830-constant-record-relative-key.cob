      *>--- conformance-case
      *> id: pb7830-constant-record-relative-key
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2,
      *>    GR-13.18.15.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.15.3 SR2 (§2014:13.18.15.2): neither the subject
      *> of a CONSTANT RECORD clause nor an item subordinate to it
      *> "shall be specified as a receiving data item". A sequential
      *> WRITE moves the relative record number to the RELATIVE KEY
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M24.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "crrk.dat"
             ORGANIZATION RELATIVE ACCESS SEQUENTIAL
             RELATIVE KEY IS CN.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(5).
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CX PIC X(2) VALUE "AB".
          05 CN PIC 9(2) VALUE 7.
       01 OX PIC X(2) VALUE "AB".
       01 OY PIC 9(2) VALUE 7.
       01 OZ PIC 9(2) VALUE 7.
       01 OE PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCDE" TO FR
           WRITE FR
           CLOSE F
           MOVE CN TO OE
           DISPLAY OE
           STOP RUN.
