*>--- conformance-case
*> id: pb7702-address-of-restricted-pointer-to-null-control
*> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
*>    2002-SR-14.8.35.2-19]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb7702-address-of-restricted-pointer-to-null: the null address comes
*> from P, which is restricted to TV, the type of V.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7702B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TS TYPEDEF.
   05 F PIC 9(4).
01 TV TYPEDEF USAGE POINTER TO TS.
01 TP TYPEDEF USAGE POINTER TO TV.
01 V TYPE TV BASED.
01 P TYPE TP.
PROCEDURE DIVISION.
MAIN-PARA.
    SET P TO NULL
    SET ADDRESS OF V TO P
    SET P TO ADDRESS OF V
    IF P = NULL DISPLAY "V HAS NO ADDRESS" END-IF
    STOP RUN.
