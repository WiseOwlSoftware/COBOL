*>--- conformance-case
*> id: literal_characters_at_run_time
*> rules: [GR-8.1.2-p17, GR-8.5.1.1-p2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.1.2 p17: "the content of alphanumeric and national literals shall be converted, prior to use at runtime, to the
*> computer's runtime alphanumeric or national coded character set as appropriate for the class of the literal, except that the
*> hexadecimal-alphanumeric format and the hexadecimal-national format literals shall not be converted."
*> Whether the two sets differ is the implementor's; what a program shows is the same either way.
*>  CONVERTED  STANDARD-1 is the order of ISO/IEC 646, where A, a, 0 and the space are characters 66, 98, 49 and 33. A literal
*>             that kept the codes of another compile-time set would be other characters of the runtime set, at other places.
*>             The national literal N"Aa0 " is the national form of the alphanumeric one.
*>  HEX        the hexadecimal digits of the storage of X"4A4B4C4D" and NX"004A004B" are the ones written: CONVERT from ANY to
*>             ANUM HEX gives "a string of hexadecimal digits in display format that represent the value expressed in
*>             argument-1" (§2023:15.19.4 RV2).
*> Fails if a literal's characters are not those of the runtime set, or if the digits of a hexadecimal literal are converted.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LIT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(4) VALUE "Aa0 ".
01 N PIC N(4) VALUE N"Aa0 ".
01 H PIC X(8).
01 E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION ORD("A") TO E
    DISPLAY "A " E
    MOVE FUNCTION ORD("a") TO E
    DISPLAY "a " E
    MOVE FUNCTION ORD(T(3:1)) TO E
    DISPLAY "0 " E
    MOVE FUNCTION ORD(T(4:1)) TO E
    DISPLAY "SPACE " E
    IF N = FUNCTION NATIONAL-OF("Aa0 ") DISPLAY "NATIONAL THE SAME" ELSE DISPLAY "NATIONAL DIFFERS" END-IF
    MOVE FUNCTION CONVERT(X"4A4B4C4D" ANY ANUM HEX) TO H
    IF FUNCTION UPPER-CASE(H) = "4A4B4C4D" DISPLAY "HEX KEPT" ELSE DISPLAY "HEX CONVERTED" END-IF
    MOVE FUNCTION CONVERT(NX"004A004B" ANY ANUM HEX) TO H
    IF FUNCTION UPPER-CASE(H) = "004A004B" DISPLAY "NATIONAL HEX KEPT" ELSE DISPLAY "NATIONAL HEX CONVERTED" END-IF
    STOP RUN.
