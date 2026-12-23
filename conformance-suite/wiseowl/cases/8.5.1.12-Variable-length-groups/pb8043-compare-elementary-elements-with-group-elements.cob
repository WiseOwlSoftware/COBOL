*>--- conformance-case
*> id: pb8043-compare-elementary-elements-with-group-elements
*> rules: [GR-8.5.1.12.3-p2, 2014-GR-8.5.1.9.2-p2]
*> source-format: free
*>---
      *> kb/Work PB8043; determination D-DYNELEM. Variable-length groups used together must be compatible (8.5.1.12;
      *> 2014:8.5.1.9). The tables correspond, their elements have one length, but the element of A is an elementary item
      *> and the element of B a group. The elements of corresponding tables are compared as groups are when both are
      *> groups and by length when both are elementary; the text gives no rule for the mixed pair, and it is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8043C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A.
   02 AE PIC X(3) OCCURS DYNAMIC CAPACITY IN AC.
01 B.
   02 BE OCCURS DYNAMIC CAPACITY IN BC.
      03 B1 PIC X.
      03 B2 PIC XX.
PROCEDURE DIVISION.
    MOVE "abc" TO AE (2)
    IF A = B DISPLAY "EQ" END-IF
    STOP RUN.
