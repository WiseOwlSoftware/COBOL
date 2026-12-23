      *>--- conformance-case
      *> id: pb8332-national-element-opposite-one-byte
      *> rules: [GR-8.5.1.12.3-p2, GR-8.5.1.12.1-p4,
      *>    2014-GR-8.5.1.9.2-p2, 2014-GR-8.5.1.9-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8332: the lengths of table elements are compared in
      *> bytes.
      *>
      *> ISO 8.5.1.12.3: corresponding tables match "when the byte
      *> length of their elements is equal and their elements are
      *> compatible". Both tables start at byte 3. An element of PIC N
      *> is two bytes and one of PIC X is one byte, though each is one
      *> character position, so the tables do not match and the MOVE is
      *> refused (14.9.25.3 SR9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8332R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 VP PIC X(3).
          05 VT PIC N USAGE NATIONAL OCCURS DYNAMIC
             CAPACITY IN VC FROM 1 TO 6.
       01 R.
          05 RP PIC X(3).
          05 RT PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE V TO R.
           STOP RUN.
