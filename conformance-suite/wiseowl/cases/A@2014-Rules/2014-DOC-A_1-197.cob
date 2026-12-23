      *>--- conformance-case
      *> id: 2014-DOC-A_1-197
      *> rules: [2014-DOC-A.1-197]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.3 GR10: "Each implementor specifies the precise effect
      *> of the USAGE PACKED-DECIMAL clause upon the alignment and
      *> representation of the data item in the storage of the computer,
      *> including the representation of any algebraic sign." The
      *> determination (A.1 item 215 of 2023, shared by 2014-DOC-A.1-197):
      *> two digits a byte, a trailing sign nibble C, D or F, digits / 2 + 1
      *> bytes, a leading zero nibble for an even digit count, no alignment.
      *>  A 1 byte, B 3 / 2 + 1 = 2, C 5 / 2 + 1 = 3, D 2 / 2 + 1 = 2 and
      *>  S, SYNCHRONIZED, 4 / 2 + 1 = 3, each at the next byte: 11 bytes.
      *>  +123 is 12 3C, -123.45 is 12 34 5D (the point occupies nothing),
      *>  unsigned 12 is 01 2F, and -7 in four digits is 00 00 7D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1197.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 A PIC X VALUE "A".
           05 B PIC S9(3) USAGE PACKED-DECIMAL VALUE 123.
           05 C PIC S9(3)V99 USAGE PACKED-DECIMAL VALUE -123.45.
           05 D PIC 99 USAGE PACKED-DECIMAL VALUE 12.
           05 S PIC S9(4) USAGE PACKED-DECIMAL SYNCHRONIZED VALUE -7.
       01 V REDEFINES G.
           05 X PIC X(11).
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH(G) TO N
           DISPLAY "LEN=" N
           IF X(1:1) = "A" DISPLAY "A" END-IF
           IF X(2:2) = X"123C" DISPLAY "+123" END-IF
           IF X(4:3) = X"12345D" DISPLAY "-123.45" END-IF
           IF X(7:2) = X"012F" DISPLAY "12" END-IF
           IF X(9:3) = X"00007D" DISPLAY "-7" END-IF
           STOP RUN.
