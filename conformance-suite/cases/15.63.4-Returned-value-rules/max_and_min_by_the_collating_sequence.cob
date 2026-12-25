*>--- conformance-case
*> id: max_and_min_by_the_collating_sequence
*> rules: [RV-15.59.4-1, RV-15.59.4-3, RV-15.63.4-1, RV-15.63.4-3, 2014-RV-15.55.3-1,
*>    2014-RV-15.55.3-3, 2014-RV-15.59.3-1, 2014-RV-15.59.3-3, 2002-RV-15.47.3-1,
*>    2002-RV-15.47.3-3, 2002-RV-15.51.3-1, 2002-RV-15.51.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> MAX and MIN: "The comparisons used to determine the greatest value are
*> made according to the rules for simple conditions" (RV1; the least value
*> for MIN), so the program collating sequence decides: B comes before A
*> here. RV3: "the size of the returned value is the same as the size of the
*> selected argument-1", for an alphanumeric and for a national value, be it
*> the longer argument or the shorter one; the
*> national sequence has B before A too.
*> Fails if the native order decides, or if a value has the size of the
*> longest argument.
IDENTIFICATION DIVISION.
PROGRAM-ID. MAXCOLL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS BACKWARD NBACKWARD.
SPECIAL-NAMES.
    ALPHABET BACKWARD IS "B" "A"
    ALPHABET NBACKWARD FOR NATIONAL IS N"B" N"A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AX PIC X VALUE "A".
01 BX PIC X(3) VALUE "B".
01 AN PIC N VALUE N"A".
01 BN PIC N(4) VALUE N"BBBB".
01 AAN PIC N(4) VALUE N"AAAA".
01 SBN PIC N VALUE N"B".
01 E PIC 9.
01 L REDEFINES E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MAX [" FUNCTION MAX(BX AX) "]"
    DISPLAY "MIN [" FUNCTION MIN(AX BX) "]"
    COMPUTE E = FUNCTION LENGTH(FUNCTION MAX(BX AX))
    DISPLAY "SIZE OF MAX " L
    COMPUTE E = FUNCTION LENGTH(FUNCTION MIN(AX BX))
    DISPLAY "SIZE OF MIN " L
    COMPUTE E = FUNCTION LENGTH(FUNCTION MAX(BN AN))
    DISPLAY "SIZE OF NATIONAL MAX " L
    COMPUTE E = FUNCTION LENGTH(FUNCTION MIN(AN BN))
    DISPLAY "SIZE OF NATIONAL MIN " L
    COMPUTE E = FUNCTION LENGTH(FUNCTION MIN(AAN SBN))
    DISPLAY "SIZE OF SHORT NATIONAL MIN " L
    COMPUTE E = FUNCTION LENGTH(FUNCTION MAX(AAN SBN))
    DISPLAY "SIZE OF LONG NATIONAL MAX " L
    STOP RUN.
