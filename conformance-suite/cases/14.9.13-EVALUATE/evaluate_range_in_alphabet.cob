*>--- conformance-case
*> id: evaluate_range_in_alphabet
*> rules: [SR-14.9.13.3-3, 2014-SR-14.9.12.2-3, 2002-SR-14.8.12.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.13.3 SR3: "Alphabet-name-1 may be specified only when the literals or identifiers specified in the THROUGH phrase are
*> of class alphabetic, alphanumeric, or national. If literal-3 or identifier-3 is of class national, alphabet-name-1 shall
*> reference an alphabet that defines a national collating sequence; otherwise, alphabet-name-1 shall reference an alphabet that
*> defines an alphanumeric collating sequence."
*> Each alphabet runs C, B, A, so B is in the range C to A by the alphabet alone; without it the range is empty.
*> Fails if the compiler refuses an alphabet with one of the three, or takes the range by another sequence.
IDENTIFICATION DIVISION.
PROGRAM-ID. EVNAT23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET REV-N FOR NATIONAL IS N"C" N"B" N"A"
    ALPHABET REV-A IS "C" "B" "A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC N VALUE N"B".
01 A PIC A VALUE "B".
01 LO PIC N VALUE N"C".
01 HI PIC N VALUE N"A".
PROCEDURE DIVISION.
MAIN-P.
    EVALUATE N
        WHEN N"C" THRU N"A" IN REV-N DISPLAY "NATIONAL LITERALS"
        WHEN OTHER DISPLAY "NOT IN RANGE"
    END-EVALUATE
    EVALUATE N
        WHEN LO THRU HI IN REV-N DISPLAY "NATIONAL ITEMS"
        WHEN OTHER DISPLAY "NOT IN RANGE"
    END-EVALUATE
    EVALUATE A
        WHEN "C" THRU "A" IN REV-A DISPLAY "ALPHABETIC"
        WHEN OTHER DISPLAY "NOT IN RANGE"
    END-EVALUATE
    STOP RUN.
