*>--- conformance-case
*> id: pb8113_bit_national_group_into_any_length
*> rules: [2002-SR-14.7.1.2.1-L2.2, 2014-SR-14.8.1.2.1-L2.2, GR-14.8.2.3.2-L2.2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8113. "A bit group item matches an elementary bit data item described with the same number of boolean positions", "A
*> national group item matches an elementary data item of usage national described with the same number of national character
*> positions", and "If the formal parameter is described with the ANY LENGTH clause, its length is considered to match the length
*> of the corresponding argument" (§2002:14.7.1.2.1, §2014:14.8.1.2.1, §2023:14.8.2.3.2, "Additionally" b), c) and d)). So a bit group of 8
*> positions and a national group of 4 conform to a formal of PIC 1 and PIC N ANY LENGTH, passed BY REFERENCE to a contained
*> program called AS NESTED (P), a function (F) and a method (M). The formal has the length of the argument (R the function's answer), and what
*> the program and the method store in it is stored in the group.
IDENTIFICATION DIVISION.
FUNCTION-ID. F8113.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N ANY LENGTH.
01 R PIC 9.
PROCEDURE DIVISION USING L RETURNING R.
    DISPLAY "F " L.
    MOVE FUNCTION LENGTH(L) TO R.
    GOBACK.
END FUNCTION F8113.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8113.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8113
    FUNCTION F8113.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE C8113.
01 BG GROUP-USAGE BIT.
   05 B1 PIC 1(4) VALUE B"1010".
   05 B2 PIC 1(4) VALUE B"0011".
01 NG GROUP-USAGE NATIONAL.
   05 N1 PIC N(2) VALUE N"ab".
   05 N2 PIC N(2) VALUE N"cd".
PROCEDURE DIVISION.
    CALL "PB" AS NESTED USING BG.
    DISPLAY "BG=" B1 " " B2.
    CALL "PN" AS NESTED USING NG.
    DISPLAY "NG=" N1 " " N2.
    DISPLAY "R=" FUNCTION F8113(NG).
    INVOKE C8113 "NEW" RETURNING O.
    INVOKE O "MB" USING BG.
    DISPLAY "BG=" B1 " " B2.
    INVOKE O "MN" USING NG.
    DISPLAY "NG=" N1 " " N2.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1 ANY LENGTH USAGE BIT.
PROCEDURE DIVISION USING L.
    DISPLAY "P " L.
    MOVE B"01011100" TO L.
END PROGRAM PB.
IDENTIFICATION DIVISION.
PROGRAM-ID. PN.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N ANY LENGTH.
PROCEDURE DIVISION USING L.
    DISPLAY "P " L.
    MOVE N"efgh" TO L.
END PROGRAM PN.
END PROGRAM P8113.
IDENTIFICATION DIVISION.
CLASS-ID. C8113 INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 1 ANY LENGTH USAGE BIT.
PROCEDURE DIVISION USING L.
    DISPLAY "M " L.
    MOVE B"11110001" TO L.
END METHOD MB.
METHOD-ID. MN.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N ANY LENGTH.
PROCEDURE DIVISION USING L.
    DISPLAY "M " L.
    MOVE N"wxyz" TO L.
END METHOD MN.
END OBJECT.
END CLASS C8113.
