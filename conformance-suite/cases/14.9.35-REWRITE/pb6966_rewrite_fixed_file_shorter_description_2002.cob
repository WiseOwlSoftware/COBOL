      *>--- conformance-case
      *> id: pb6966_rewrite_fixed_file_shorter_description_2002
      *> rules: [GR-14.9.35.4-16]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6966 - a sequential REWRITE through a record
      *> description shorter than integer-1 of a Format 1 RECORD clause.
      *> §1985:VII.3.8.4 GR3 (cite.py: OK): "Integer-1 specifies the
      *> number of character positions contained in each record in the
      *> file", and §1985:II.2.1.4.1 (cite.py: OK): "All input-output
      *> operations on the file can process only this one record size".
      *> So at 85 the record REWRITE B1 releases is 10 positions, equal
      *> to the record replaced, and §1985:VII.4.5.4 GR10's size test
      *> (cite.py: OK) is met.
      *> §2002:14.8.33.3 GR16 (cite.py: OK; §2023:14.9.35.4 GR16 the
      *> same) counts the bytes of "the record referenced by
      *> record-name-1", the description's own size (kb/Work PB1168): a
      *> 7 or 4 byte description is not the 10 bytes replaced, '44'.
      *> Derivation, 85: W1, W2 00 (two 10-position records).  R1 00
      *> reads "AAAA      "; B1 = "XYZ" pads to "XYZ    ", the area
      *> "XYZ       "; RW1 00.  R2 00 reads "BBBBBBB   "; A1 = "QQQQ"
      *> leaves bytes 5-10 "BBB   ": RW2 00, area "QQQQBBB   ".  The
      *> final reads show both rewritten records.
      *> Derivation, 2002 and later: RW1 and RW2 are 44, the updating
      *> operation does not take place, the records read back as written.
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
