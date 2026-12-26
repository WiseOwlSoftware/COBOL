*>--- conformance-case
*> id: national_alphabet_of_ordinal_one
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.7.3 SR14 c 1 (§2014:12.3.6.2 SR14, §2002:12.2.6.2 SR14): "Each numeric literal shall be an unsigned integer and shall have a
*> value within the range of one through the maximum number of characters in the native national character set."
*> The one literal of N1 is 1, the lowest value of the range. The only character of N1 is then the first of the native national set,
*> so SB, the first of N1, is SA, the first of the native set (§2023:12.3.7.4 GR7, GR11), and is not SC, the second.
*> A compiler that refuses an ordinal that is not greater than one in a national alphabet refuses the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7EN1.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET N1 FOR NATIONAL IS 1
    SYMBOLIC CHARACTERS FOR NATIONAL SA SC ARE 1 2
    SYMBOLIC CHARACTERS FOR NATIONAL SB IS 1 IN N1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CA PIC N.
01 CB PIC N.
01 CC PIC N.
PROCEDURE DIVISION.
MAIN-P.
    MOVE SA TO CA
    MOVE SB TO CB
    MOVE SC TO CC
    IF CB = CA
        DISPLAY "THE FIRST NATIONAL CHARACTER"
    ELSE
        DISPLAY "ANOTHER NATIONAL CHARACTER"
    END-IF
    IF CB = CC
        DISPLAY "THE SECOND NATIONAL CHARACTER"
    ELSE
        DISPLAY "NOT THE SECOND"
    END-IF
    STOP RUN.
