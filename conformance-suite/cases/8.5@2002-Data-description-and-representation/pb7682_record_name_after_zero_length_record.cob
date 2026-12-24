      *>--- conformance-case
      *> id: pb7682_record_name_after_zero_length_record
      *> rules: [2002-GR-8.5.4-4]
      *> accept: [2002]
      *> requires: [2002-B.3-30]
      *> source-format: fixed
      *>---
      *> kb/Work PB7682, docs/conformance/3/D-ZERO-RECORD-NAME.
      *> §2002:8.5.4: "A zero-length item is a data item whose minimum
      *> length is zero and whose length at execution time is zero."
      *> The record description R is PIC X(5), five positions always,
      *> so it is no zero-length item after a READ of a record of
      *> zero bytes: its length is 5. The zero-length item is the
      *> current record that READ INTO sends (§2002:13.16.41.3
      *> GR16), and its move is as if SPACE were sent
      *> (§2002:14.8.24.3 GR1), so W becomes spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7682.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7682.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 0 TO 5 CHARACTERS
           DEPENDING ON L.
       01 R PIC X(5).
       WORKING-STORAGE SECTION.
       01 LX PIC X VALUE "0".
       01 L REDEFINES LX PIC 9.
       01 EX PIC X.
       01 LE REDEFINES EX PIC 9.
       01 W  PIC X(5) VALUE "-----".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           MOVE "ABCDE" TO R
           WRITE R
           CLOSE F
           MOVE 9 TO L
           OPEN INPUT F
           READ F INTO W
           END-READ
           DISPLAY LX
           MOVE FUNCTION LENGTH (R) TO LE
           DISPLAY EX
           DISPLAY "[" W "]"
           CLOSE F
           STOP RUN.
