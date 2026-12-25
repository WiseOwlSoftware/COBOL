*>--- conformance-case
*> id: argument-national-group-of-another-length
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
*>    2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of
*>    the argument and the formal parameter are in the text"}
*> control: argument-group-of-the-same-number-of-positions-control
*> source-format: free
*>---
*> §2014:14.8.1.2.1, "Additionally" c): "A national group item matches
*> an elementary data item of usage national described with the same
*> number of national character positions." NG has 2 + 1 and the formal
*> parameter 4.
*> Fails if a compiler takes a national group of any length for the
*> item.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPNAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BG GROUP-USAGE BIT.
   05 B1 PIC 1(4) VALUE B"1010".
   05 B2 PIC 1(4) VALUE B"0011".
01 NG GROUP-USAGE NATIONAL.
   05 N1 PIC N(2) VALUE N"ab".
   05 N2 PIC N(1) VALUE N"c".
PROCEDURE DIVISION.
MAIN-P.
    CALL "GRPNATB" AS NESTED USING BG
    CALL "GRPNATN" AS NESTED USING NG *> <<
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPNATB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(8) USAGE BIT.
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = B"10100011" DISPLAY "BIT OK" ELSE DISPLAY "BIT BAD".
    GOBACK.
END PROGRAM GRPNATB.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPNATN.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N(4).
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = N"abcd" DISPLAY "NATIONAL OK" ELSE DISPLAY "NATIONAL BAD".
    GOBACK.
END PROGRAM GRPNATN.
END PROGRAM GRPNAT.
