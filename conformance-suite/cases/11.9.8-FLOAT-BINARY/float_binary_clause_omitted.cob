*>--- conformance-case
*> id: float_binary_clause_omitted
*> rules: [SR-11.9.8.3-1, 2014-SR-11.9.7.2-1]
*> accept: {from: 2014}
*> requires: [A.3-9, A.3-17]
*> source-format: free
*>---
*> §2014:11.9.7.2 SR1: "When the FLOAT-BINARY clause is not specified, the implementor shall specify whether the
*> HIGH-ORDER-LEFT phrase or the HIGH-ORDER-RIGHT phrase is implied for the data description entry of any data item described
*> with a standard binary floating-point usage in which an endianness-phrase is not specified."
*> So the clause may be omitted, with and without an OPTIONS paragraph, and one phrase is implied for every such item of the
*> source unit. The order is the implementor's and is not shown; what is shown is that it is one order: the bytes of G1,
*> copied by a group MOVE to G2, whose items are described the same way, have the same values there. The contained program,
*> which has no OPTIONS paragraph, does the same with G3 and G4.
IDENTIFICATION DIVISION.
PROGRAM-ID. FBNONE.
OPTIONS.
    DEFAULT ROUNDED MODE IS TRUNCATION.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 A1 USAGE FLOAT-BINARY-64.
   05 B1 USAGE FLOAT-BINARY-32.
01 G2.
   05 A2 USAGE FLOAT-BINARY-64.
   05 B2 USAGE FLOAT-BINARY-32.
01 E PIC -9.99.
PROCEDURE DIVISION.
M1.
    MOVE 1.5 TO A1
    MOVE -2.25 TO B1
    MOVE G1 TO G2
    MOVE A2 TO E
    DISPLAY E
    MOVE B2 TO E
    DISPLAY E
    CALL "FBNONE2"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. FBNONE2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G3.
   05 A3 USAGE FLOAT-BINARY-64.
   05 B3 USAGE FLOAT-BINARY-32.
01 G4.
   05 A4 USAGE FLOAT-BINARY-64.
   05 B4 USAGE FLOAT-BINARY-32.
01 F PIC -9.99.
PROCEDURE DIVISION.
M2.
    MOVE 3.75 TO A3
    MOVE -4.5 TO B3
    MOVE G3 TO G4
    MOVE A4 TO F
    DISPLAY F
    MOVE B4 TO F
    DISPLAY F
    EXIT PROGRAM.
END PROGRAM FBNONE2.
END PROGRAM FBNONE.
