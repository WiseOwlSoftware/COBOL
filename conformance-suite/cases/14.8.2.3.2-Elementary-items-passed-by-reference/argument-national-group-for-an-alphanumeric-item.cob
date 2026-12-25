*>--- conformance-case
*> id: argument-national-group-for-an-alphanumeric-item
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of the argument and the formal parameter are in the text"}
*> control: argument-group-of-the-same-number-of-positions-control
*> source-format: free
*>---
*> §2023:14.8.2.3.2, "Additionally" c) (§2014:14.8.1.2.1, §2002:14.7.1.2.1): "A national group item matches an elementary data
*> item of usage national described with the same number of national character positions." NG has 4 national character
*> positions and the formal parameter 4 character positions of usage display. The control differs in PIC N(4). Fails if a
*> compiler compares the numbers of positions alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPNAX.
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
    CALL "GRPNAXB" AS NESTED USING BG
    CALL "GRPNAXN" AS NESTED USING NG *> <<
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPNAXB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1(8) USAGE BIT.
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = B"10100011" DISPLAY "BIT OK" ELSE DISPLAY "BIT BAD".
    GOBACK.
END PROGRAM GRPNAXB.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPNAXN.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(4).
PROCEDURE DIVISION USING L.
MAIN-P.
    IF L = "abcd" DISPLAY "NATIONAL OK" ELSE DISPLAY "NATIONAL BAD".
    GOBACK.
END PROGRAM GRPNAXN.
END PROGRAM GRPNAX.
