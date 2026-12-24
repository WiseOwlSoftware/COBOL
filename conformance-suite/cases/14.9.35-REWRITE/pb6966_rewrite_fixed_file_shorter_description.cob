      *>--- conformance-case
      *> id: pb6966_rewrite_fixed_file_shorter_description
      *> rules: [GR-14.9.35.4-16, 1985-GR-VII.4.5.4-10,
      *>    1985-GR-VII.3.8.4-3]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6966, PB8561 - a sequential REWRITE through a record
      *> description shorter than integer-1 of a Format 1 RECORD clause
      *> is unsuccessful at every edition.
      *> §2002:14.8.33.3 GR16 and §2023:14.9.35.4 GR16 (cite.py: OK):
      *> "the record referenced by record-name-1 is not equal to the
      *> number of bytes in the record being replaced", a description's
      *> own size being the sum of its items (§2023:13.18.43.4 GR3).
      *> §1985:VII.4.5.4 GR10 (cite.py: OK): "If the number of character
      *> positions specified in the record referenced by record-name-1
      *> is not equal to the number of character positions in the record
      *> being replaced, the execution of the REWRITE statement is
      *> unsuccessful, the updating operation does not take place". A
      *> record description SPECIFIES a number, which may be below
      *> integer-1 (§1985:VII.3.8.3 SR1), and the record replaced has
      *> integer-1 (§1985:VII.3.8.4 GR3). That is WiseOwl COBOL's
      *> reading of a 1985 text that can be argued the other way
      *> (docs/conformance/3/D-FIXED-REWRITE-SIZE.md).
      *> DERIVATION: W1, W2 00, two 10-position records written through
      *> the 10-position description, so every position has a value. R1
      *> 00; B1 specifies 7, not 10: RW1 44 (§1985:VII.1.3.5: "the
      *> record is not the same size as the record being replaced"). R2
      *> 00; A1 specifies 4: RW2 44. No updating took place: the file
      *> reads back as written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6966R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB6966R2.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 10 CHARACTERS.
       01  A1 PIC X(4).
       01  B1 PIC X(7).
       01  C1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "AAAA" TO C1
           WRITE C1
           DISPLAY "W1 " ST
           MOVE "BBBBBBB" TO C1
           WRITE C1
           DISPLAY "W2 " ST
           CLOSE F1
           OPEN I-O F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "R1 " ST
           MOVE "XYZ" TO B1
           REWRITE B1
           DISPLAY "RW1 " ST
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "R2 " ST
           MOVE "QQQQ" TO A1
           REWRITE A1
           DISPLAY "RW2 " ST
           CLOSE F1
           OPEN INPUT F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "[" C1 "]"
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "[" C1 "]"
           CLOSE F1
           STOP RUN.
