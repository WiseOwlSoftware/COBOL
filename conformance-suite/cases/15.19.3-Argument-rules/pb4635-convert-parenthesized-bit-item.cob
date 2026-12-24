*>--- conformance-case
*> id: pb4635-convert-parenthesized-bit-item
*> rules: [AR-15.19.3-5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.19.3 AR5: "When the source-format is ANUM, argument-1 shall be
*> a valid string of characters from the program's alphanumeric coded
*> character set." BT is of usage bit, so it holds bits and no
*> characters. The parentheses make an expression of it and leave its
*> representation as it is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONVPARENBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT    PIC 1(4) USAGE BIT VALUE B"1010".
       01 T     PIC N(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT((BT) ANUM NAT) TO T.
           STOP RUN.
