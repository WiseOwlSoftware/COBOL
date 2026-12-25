*>--- conformance-case
*> id: pb7275_baseconvert_unsigned_integer_below_base_11
*> rules: [AR-15.12.3-1, RV-15.12.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> PB7275 - ISO §2023:15.12.3 AR1: below base 11 argument-1 "shall also be an unsigned integer data item or literal"; at
      *> base 11 and above any usage display or national data item or literal. Each leg is legal, and its value is
      *> §2023:15.12.4 RV1's: "an integer value expressed in the base specified by argument-3 that is equal to the value of the
      *> integer represented by the digits in argument-1 that are expressed in the base specified by argument-2".
      *>   INT  the unsigned integer literal 17 in base 8 is 1*8+7 = 15 in base 10.
      *>   ITEM the unsigned integer item U (PIC 9(3), digits 017) in base 8 is 15.
      *>   NAT  the unsigned integer item of usage national NU (digits 17) in base 8 is 15 = F in base 16; the result is
      *>        national (§2023:15.12.1, the type follows argument-1's usage).
      *>   B11  at base 11 the alphanumeric literal "1A" is legal: 1*11+10 = 21.
      *>   DYN  under a data-item base of 8 the unsigned integer item U is legal at run time: 15.
      *>   ZERO the value 0 has the digit 0 in every base: a loop that divides until nothing is left returns no digit.
      *> A compiler that refuses an integer argument-1, or reads its digits as decimal, fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7275OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U     PIC 9(3) VALUE 17.
       01 NU    PIC 9(2) USAGE NATIONAL VALUE 17.
       01 B8    PIC 99 VALUE 8.
       01 R     PIC X(8).
       01 RN    PIC N(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(17 8 10) TO R
           DISPLAY "INT=" R
           MOVE FUNCTION BASECONVERT(U 8 10) TO R
           DISPLAY "ITEM=" R
           MOVE FUNCTION BASECONVERT(NU 8 16) TO RN
           IF RN = N"F" DISPLAY "NAT=F" ELSE DISPLAY "NAT WRONG" END-IF
           MOVE FUNCTION BASECONVERT("1A" 11 10) TO R
           DISPLAY "B11=" R
           MOVE FUNCTION BASECONVERT(U B8 10) TO R
           DISPLAY "DYN=" R
           MOVE 0 TO U
           MOVE FUNCTION BASECONVERT(U 10 2) TO R
           DISPLAY "ZERO=[" R "]"
           STOP RUN.
