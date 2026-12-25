      *>--- conformance-case
      *> id: GR-14_9_30_4-4-varying-numeric-record
      *> rules: [GR-14.9.30.4-4, 2014-GR-14.9.29.3-4,
      *>    2002-GR-14.8.29.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR4 b) (READ statement, INTO phrase): "If the
      *> file description entry contains a RECORD IS VARYING clause, the
      *> implied move is an alphanumeric group move" of the current
      *> record, whose size the RECORD clause determines (the same rule
      *> is §2002:14.8.29.3 GR4b and §1985:VII.4.4.4 GR8b, "a group
      *> move"). The record area is filled with the bytes of the record
      *> read, as they are, even when the one record description is an
      *> elementary numeric item.
      *> DERIVATION. Two records are written through 01 R PIC 9(5):
      *> 12345 with L = 5 and 67890 with L = 3, so the second record is
      *> the three characters 678. READ F INTO W (W PIC 9(7), shown
      *> through its alphanumeric redefinition WX) moves the current
      *> record by an alphanumeric group move, left-justified and
      *> space-filled: [12345  ] with L = 5, then [678    ] with L = 3.
      *> WHY IT CAN FAIL. A numeric move of R into W gives [0012345]. A
      *> record area that holds the three characters as the number
      *> 00678 gives [006    ] for the second record (kb/Work PB7603).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDVARNUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDVARNUM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS
               DEPENDING ON L.
       01 R PIC 9(5).
       WORKING-STORAGE SECTION.
       01 L PIC 99.
       01 LE PIC Z9.
       01 W PIC 9(7).
       01 WX REDEFINES W PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE 12345 TO R
           MOVE 5 TO L
           WRITE R
           MOVE 67890 TO R
           MOVE 3 TO L
           WRITE R
           CLOSE F
           OPEN INPUT F
           READ F INTO W
               AT END DISPLAY "EOF1"
           END-READ
           MOVE L TO LE
           DISPLAY "[" WX "] " LE
           READ F INTO W
               AT END DISPLAY "EOF2"
           END-READ
           MOVE L TO LE
           DISPLAY "[" WX "] " LE
           CLOSE F
           STOP RUN.
