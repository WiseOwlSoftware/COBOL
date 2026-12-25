*>--- conformance-case
*> id: argument-bit-group-for-a-display-boolean
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of the argument and the formal parameter are in the text"}
*> control: argument-group-of-the-same-number-of-positions-control
*> source-format: free
*>---
*> §2023:14.8.2.3.2, "Additionally" b) (§2014:14.8.1.2.1, §2002:14.7.1.2.1): "A bit group item matches an elementary bit data
*> item described with the same number of boolean positions." BG has 8 boolean positions and so has the formal parameter,
*> which is of usage display and no bit data item. The control differs in USAGE BIT. Fails if a compiler compares the numbers
*> of positions alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPBDS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BG GROUP-USAGE BIT.
   05 B1 PIC 1(4) VALUE B"1010".
   05 B2 PIC 1(4) VALUE B"0011".
01 NG GROUP-USAGE NATIONAL.
   05 N1 PIC N(2) VALUE N"ab".
   05 N2 PIC N(2) VALUE N"cd".
PROCEDURE DIVISION.
MAIN-P.
    CALL "GRPBDSB" AS NESTED USING BG *> <<
    CALL "GRPBDSN" AS NESTED USING NG
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPBDSB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(8) USAGE DISPLAY.
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = B"10100011" DISPLAY "BIT OK" ELSE DISPLAY "BIT BAD".
    GOBACK.
END PROGRAM GRPBDSB.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPBDSN.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N(4).
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = N"abcd" DISPLAY "NATIONAL OK" ELSE DISPLAY "NATIONAL BAD".
    GOBACK.
END PROGRAM GRPBDSN.
END PROGRAM GRPBDS.
