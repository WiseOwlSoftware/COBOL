      *>--- conformance-case
      *> id: write_file_from_a_binary_item_and_a_national_literal
      *> rules: [GR-14.9.51.4-8, 2014-GR-14.9.47.3-6,
      *>    2002-GR-14.8.47.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR8 (§2014:14.9.47.3 GR6 and §2002:14.8.47.3
      *> GR5 likewise): with the FILE phrase the record written is
      *> implicit-record-1, "having the same description as
      *> identifier-1" for a data item and "having the same class,
      *> category, usage, and length as literal-1" for a literal.
      *> B is a binary item. The record of BF has the same description,
      *> and read back it equals the item, -1234. A compiler that moves
      *> the item to an alphanumeric record writes its digits. The
      *> record of NF, four national characters, equals the national
      *> literal; a compiler that takes the literal as alphanumeric
      *> writes four alphanumeric characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFBINNL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BF ASSIGN TO "wfbinnl1.dat".
           SELECT NF ASSIGN TO "wfbinnl2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  BF.
       01  B-REC PIC S9(4) USAGE BINARY.
       FD  NF.
       01  N-REC PIC N(4).
       WORKING-STORAGE SECTION.
       01  B PIC S9(4) USAGE BINARY VALUE -1234.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT BF
           WRITE FILE BF FROM B
           CLOSE BF
           OPEN INPUT BF
           READ BF AT END DISPLAY "NO RECORD" END-READ
           IF B-REC = -1234
               DISPLAY "BINARY"
           ELSE
               DISPLAY "OTHER THAN THE BINARY ITEM"
           END-IF
           CLOSE BF
           OPEN OUTPUT NF
           WRITE FILE NF FROM N"ABCD"
           CLOSE NF
           OPEN INPUT NF
           READ NF AT END DISPLAY "NO RECORD" END-READ
           IF N-REC = N"ABCD"
               DISPLAY "NATIONAL"
           ELSE
               DISPLAY "OTHER THAN THE NATIONAL LITERAL"
           END-IF
           CLOSE NF
           STOP RUN.
