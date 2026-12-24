*>--- conformance-case
*> id: pb59-concat-alphabetic-to-boolean
*> rules: [AR-15.3-1, RV-15.18.1-T1.1, RV-15.18.4-3]
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.18.1: the type of CONCAT whose arguments are all alphabetic is
*> alphabetic. §2023:15.18.4 RV3 says so for arguments of usage display.
*> §2023:14.9.25.3 Table 16 allows no move of an alphabetic sending item
*> to a boolean item, and it allows that of an alphanumeric one: the class
*> of the value is the one mistake of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59NEGCAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A1 PIC A(2) VALUE "AB".
       01 WS-A2 PIC A(2) VALUE "CD".
       01 WS-B  PIC 1(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(WS-A1 WS-A2) TO WS-B
           STOP RUN.
