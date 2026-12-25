*>--- conformance-case
*> id: table_national_functions_of_2023
*> rules: [RV-15.6-T21.12, RV-15.6-T21.81]
*> accept: {from: 2023}
*> source-format: free
*>---
*> Table 21 of §2023:15.6: CONCAT lists Alph1, Anum1, Nat1, Int1 and Bool1,
*> SUBSTITUTE Alph1, Anum1 and Nat1; both are "Anum or Nat". Of national
*> arguments they are national functions: DISPLAY-OF takes an argument of
*> class national only (§2023:15.26.3 AR1), so a compiler that gives them
*> another type refuses the program. Of arguments of usage display they are
*> not: NATIONAL-OF takes no national argument (§2023:15.66.3 AR1).
*> "The returned value of the function shall contain all of the characters
*> in argument-1 followed by all of the characters in argument-2"
*> (§2023:15.18.4 RV1), here also of an unsigned integer item, whose
*> characters are its digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABNAT23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AL PIC A(2) VALUE "AB".
01 AN PIC X(2) VALUE "C1".
01 NA PIC N(2) VALUE N"D2".
01 NB PIC N(2) VALUE N"2E".
01 N12 PIC 99 VALUE 12.
01 BO PIC 1(3) USAGE DISPLAY VALUE B"101".
01 X PIC X(9).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION DISPLAY-OF(FUNCTION CONCAT(NA NB)) TO X
    DISPLAY "CONCAT NATIONAL " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(
        FUNCTION CONCAT(AL AN N12 BO))) TO X
    DISPLAY "CONCAT DISPLAY " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(
        FUNCTION CONCAT(N12 AL))) TO X
    DISPLAY "CONCAT INTEGER FIRST " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION SUBSTITUTE(NA N"2" N"ZZ")) TO X
    DISPLAY "SUBSTITUTE NATIONAL " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(
        FUNCTION SUBSTITUTE(AL "A" "YY"))) TO X
    DISPLAY "SUBSTITUTE ALPHABETIC " X
    STOP RUN.
