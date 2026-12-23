*>--- conformance-case
*> id: pb8154-address-of-in-go-to-depending
*> rules: [SR-13.18.60.3-9]
*> source-format: free
*>---
*> kb/Work PB8154. §2002:13.16.58.2 SR8, §2014:13.18.60.2 SR9 and §2023:13.18.60.3 SR9: "A data-pointer data item may be referenced explicitly only
*> in a CALL statement, an INITIALIZE statement, an INVOKE statement, a SET statement, a relation condition, ...".
*> GO TO is not on the list, so the statement is refused. ADDRESS OF X is a well-formed data-address-identifier,
*> "a unique data item of class pointer and category data-pointer" (§2023:8.4.3.11.4 GR1), and ADDRESS is its keyword, so the refusal
*> is of the operand's class, by the statement's own rule for identifier-1 (COBOL2324), and not of a reserved word used as a name. The control is pb8154_address_of_where_a_pointer_may_be.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8154B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "abcd".
01 N PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-PARA.
    GO TO MAIN-PARA DEPENDING ON ADDRESS OF X
    STOP RUN.
