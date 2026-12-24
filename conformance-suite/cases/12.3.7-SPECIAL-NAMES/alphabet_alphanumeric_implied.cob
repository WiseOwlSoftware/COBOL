*>--- conformance-case
*> id: alphabet_alphanumeric_implied
*> rules: [SR-12.3.7.3-13, 2014-SR-12.3.6.2-13, 2002-SR-12.2.6.2-13]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2014:12.3.6.2 SR13: "When the ALPHABET clause is specified with neither the ALPHANUMERIC phrase nor the NATIONAL phrase,
*> the ALPHANUMERIC phrase is implied."
*> AL has neither phrase and is named where only an alphabet of alphanumeric characters may be: in the FOR ALPHANUMERIC
*> phrase of the PROGRAM COLLATING SEQUENCE clause (§2014:12.3.5.2 SR1). The literals of AL give C the first place, B the
*> second and A the third, so "C" is less than "B" and "B" less than "A": AL is the sequence of the alphanumeric
*> comparisons. No alphabet is named for national, and none is needed.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALIMPLY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL.
SPECIAL-NAMES.
    ALPHABET AL IS "C" "B" "A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X VALUE "A".
01 B PIC X VALUE "B".
01 C PIC X VALUE "C".
PROCEDURE DIVISION.
M1.
    IF C < A
        DISPLAY "C BEFORE A"
    ELSE
        DISPLAY "A BEFORE C"
    END-IF
    IF C < B AND B < A
        DISPLAY "B BETWEEN"
    ELSE
        DISPLAY "B OUTSIDE"
    END-IF
    STOP RUN.
