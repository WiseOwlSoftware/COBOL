*>--- conformance-case
*> id: convert_from_any_beside_references_control
*> rules: [AR-15.19.3-7]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be
*> of any usage, except index, message-tag, object reference, pointer,
*> function-pointer or program-pointer." AN is of usage display, so it is
*> taken as stored; how many bytes that is, is the implementor's, but each
*> gives two hexadecimal digits. The control of the convert-from-any- tests
*> that name it, each of which writes one of the four other items in the
*> place of AN.
*> Fails if AN is refused.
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
    COMPUTE E = FUNCTION MOD(FUNCTION LENGTH(FUNCTION CONVERT(AN ANY ANUM HEX)) 2)
    DISPLAY "ODD DIGITS " E
    STOP RUN.
END PROGRAM CNVANYRF.
