*>--- conformance-case
*> id: pb8154_address_of_where_a_pointer_may_be
*> rules: [SR-13.18.60.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB8154. The control of the pb8154-* refusals. §2002:13.16.58.2 SR8, §2014:13.18.60.2 SR9 and §2023:13.18.60.3 SR9: "A data-pointer data item may be referenced explicitly only
*> in a CALL statement, an INITIALIZE statement, an INVOKE statement, a SET statement, a relation condition, ...".
*> A SET statement and a relation condition are on the list.
*> EXPECTED: P holds the address of X, so P = ADDRESS OF X, and P is not NULL.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8154Z.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "abcd".
01 N PIC 9(4) VALUE 1.
01 P USAGE POINTER.
PROCEDURE DIVISION.
MAIN-PARA.
    SET P TO ADDRESS OF X
    IF P = ADDRESS OF X DISPLAY "SAME" END-IF
    IF ADDRESS OF X = NULL DISPLAY "NULL" ELSE DISPLAY "NOT NULL" END-IF
    STOP RUN.
