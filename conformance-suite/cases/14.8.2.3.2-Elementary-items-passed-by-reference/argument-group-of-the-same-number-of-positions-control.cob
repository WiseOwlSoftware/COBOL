*>--- conformance-case
*> id: argument-group-of-the-same-number-of-positions-control
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
*>    2002-SR-14.7.1.2.1-L2.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2014:14.8.1.2.1, "Additionally" b): "A bit group item matches an
*> elementary bit data item described with the same number of boolean
*> positions"; c): "A national group item matches an elementary data
*> item of usage national described with the same number of national
*> character positions." The NESTED phrase is specified, so item 2
*> applies. BG has 4 + 4 boolean positions and L of the first program
*> 8; NG has 2 + 2 national positions and L of the second 4.
*> The control of argument-bit-group-of-another-length and
*> argument-national-group-of-another-length.
*> Fails if a group is refused because it has no PICTURE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPSAME.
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
    CALL "GRPSAMEB" AS NESTED USING BG
    CALL "GRPSAMEN" AS NESTED USING NG
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPSAMEB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(8) USAGE BIT.
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = B"10100011" DISPLAY "BIT OK" ELSE DISPLAY "BIT BAD".
    GOBACK.
END PROGRAM GRPSAMEB.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPSAMEN.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N(4).
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = N"abcd" DISPLAY "NATIONAL OK" ELSE DISPLAY "NATIONAL BAD".
    GOBACK.
END PROGRAM GRPSAMEN.
END PROGRAM GRPSAME.
