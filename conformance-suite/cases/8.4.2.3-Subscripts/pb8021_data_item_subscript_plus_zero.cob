*>--- conformance-case
*> id: pb8021_data_item_subscript_plus_zero
*> rules: [FMT-8.4.2.3.2, 2002-FMT-8.4.1.2.1, 2014-FMT-8.4.1.2.1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> The second form of a subscript is arithmetic-expression-1 (§2023:8.4.2.3.2; §2014:8.4.1.2.1; §2002:8.4.1.2.1),
*> whose operands may be zero: T (N + 0) and T (N + K0) over a data item N of value 2 select occurrence 2. The
*> index-name form's integer-1 is the one that shall be nonzero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8021E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K0 CONSTANT AS 0.
       01 N PIC 9 VALUE 2.
       01 TB VALUE "ABC".
          05 T PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
           DISPLAY T (N + 0) T (N + K0)
           STOP RUN.
