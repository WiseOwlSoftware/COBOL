      *>--- conformance-case
      *> id: pb7830_constant_record_record_varying_control
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.15.3 SR2 (§2014:13.18.15.2): neither the subject
      *> of a CONSTANT RECORD clause nor an item subordinate to it
      *> "shall be specified as a receiving data item". READ places the
      *> size of the record in the DEPENDING ON item of RECORD VARYING.
      *> This program names an ordinary item in that place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M27.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "crvd.dat".
           SELECT G ASSIGN TO "crvd.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD VARYING 1 TO 9 DEPENDING ON OY.
       01 FR PIC X(9).
       FD G RECORD VARYING 1 TO 9 DEPENDING ON OZ.
       01 GR PIC X(9).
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
           MOVE 3 TO OY
           MOVE "ABCDE" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT G
           READ G AT END CONTINUE END-READ
           CLOSE G
           MOVE OZ TO OE
           DISPLAY OE
           STOP RUN.
