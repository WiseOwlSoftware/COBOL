*>--- conformance-case
*> id: pb7702-address-of-restricted-pointer-to-null
*> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
*>    2002-SR-14.8.35.2-19]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb7702-address-of-restricted-pointer-to-null-control
*> source-format: free
*>---
*> SR19 of the SET statement (§2023:14.9.39.3, §2014:14.9.35.2,
*> §2002:14.8.35.2): "If data-name-1 is a strongly-typed group item or a
*> restricted pointer, identifier-6 shall reference a data-pointer restricted to
*> the type of data-name-1." The sentence before it admits NULL for
*> identifier-5; this one, of ADDRESS OF data-name-1, does not, and NULL is a
*> data-pointer restricted to no type.
*> V is a pointer restricted to TS.
*> Fails if NULL is admitted there as it is for identifier-5.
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
    SET ADDRESS OF V TO NULL  *> <<
    SET P TO ADDRESS OF V
    IF P = NULL DISPLAY "V HAS NO ADDRESS" END-IF
    STOP RUN.
