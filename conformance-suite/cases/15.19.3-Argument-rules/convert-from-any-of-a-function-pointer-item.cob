*>--- conformance-case
*> id: convert-from-any-of-a-function-pointer-item
*> rules: [AR-15.19.3-7]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: convert_from_any_beside_references_control
*> source-format: free
*>---
*> §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be
*> of any usage, except index, message-tag, object reference, pointer,
*> function-pointer or program-pointer." FP is of usage function-pointer.
IDENTIFICATION DIVISION.
FUNCTION-ID. CNVONE.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION RETURNING R.
MAIN-P.
    MOVE "F" TO R
    GOBACK.
END FUNCTION CNVONE.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNVANYRF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION CNVONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE "AB".
01 OB USAGE OBJECT REFERENCE.
01 PT USAGE POINTER.
01 FP USAGE FUNCTION-POINTER TO CNVONE.
01 PP USAGE PROGRAM-POINTER.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION MOD(FUNCTION LENGTH(FUNCTION CONVERT(FP ANY ANUM HEX)) 2) *> <<
    DISPLAY "ODD DIGITS " E
    STOP RUN.
END PROGRAM CNVANYRF.
