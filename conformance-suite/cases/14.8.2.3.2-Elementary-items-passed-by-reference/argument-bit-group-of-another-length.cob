*>--- conformance-case
*> id: argument-bit-group-of-another-length
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
*>    2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of
*>    the argument and the formal parameter are in the text"}
*> control: argument-group-of-the-same-number-of-positions-control
*> source-format: free
*>---
*> §2014:14.8.1.2.1, "Additionally" b): "A bit group item matches an
*> elementary bit data item described with the same number of boolean
*> positions." BG has 4 + 3 and the formal parameter 8.
*> Fails if a compiler takes a bit group of any length for the item.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPBIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BG GROUP-USAGE BIT.
   05 B1 PIC 1(4) VALUE B"1010".
   05 B2 PIC 1(3) VALUE B"001".
01 NG GROUP-USAGE NATIONAL.
   05 N1 PIC N(2) VALUE N"ab".
   05 N2 PIC N(2) VALUE N"cd".
PROCEDURE DIVISION.
MAIN-P.
    CALL "GRPBITB" AS NESTED USING BG *> <<
    CALL "GRPBITN" AS NESTED USING NG
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPBITB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(8) USAGE BIT.
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = B"10100011" DISPLAY "BIT OK" ELSE DISPLAY "BIT BAD".
    GOBACK.
END PROGRAM GRPBITB.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPBITN.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N(4).
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = N"abcd" DISPLAY "NATIONAL OK" ELSE DISPLAY "NATIONAL BAD".
    GOBACK.
END PROGRAM GRPBITN.
END PROGRAM GRPBIT.
