*>--- conformance-case
*> id: pb6366-index-subscript-decimal-literal
*> rules: [FMT-8.4.2.3.2, SR-8.3.3.3.2-p2, 2014-SR-8.3.1.2.2.1-p2]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (IX + 1.0), an index-name plus a non-integer literal,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (IX + 1.0) TO R.
           STOP RUN.
