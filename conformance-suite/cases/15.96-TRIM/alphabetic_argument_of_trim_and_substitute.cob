*>--- conformance-case
*> id: alphabetic_argument_of_trim_and_substitute
*> rules: [AR-15.96.3-2, AR-15.87.3-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of substitute-national-arguments-of-alphabetic-item and of
*> trim-national-character-of-alphabetic-item: argument-1 is alphabetic and
*> the others are alphanumeric literals, which §2023:15.87.3 AR2 and
*> §2023:15.96.3 AR2 allow.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALPTRSUK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A3 PIC A(3) VALUE "ABC".
01 E PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION SUBSTITUTE (A3 "A" "Z") TO E
    DISPLAY "SUBSTITUTE " E
    MOVE FUNCTION TRIM (A3 "A") TO E
    DISPLAY "TRIM " E
    STOP RUN.
