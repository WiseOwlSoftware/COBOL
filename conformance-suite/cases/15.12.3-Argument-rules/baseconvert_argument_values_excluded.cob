*>--- conformance-case
*> id: baseconvert_argument_values_excluded
*> rules: [AR-15.12.3-1, AR-15.12.3-2]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.12.3 AR1: "Argument-2 and argument-3 shall be positive nonzero
*> numeric integer literals or data items with unequal values in the range
*> 2 to 16." AR2: "The characters used in argument-1 shall be digits in the
*> range appropriate to the base indicated by argument-2".
*> The bases 2 and 16, the ends of the range, are taken: 101 in base 2 is
*> 5, and F in base 16 is 1111 in base 2. The bases 1, 17, 0 and -2 and two
*> equal bases are excluded, the digit 8 in base 8, the letter G in base 16,
*> and the letter B in base 11, whose last digit is A: 1A in base 11 is 21,
*> 10101 in base 2. Base 1 is excluded for argument-2 also: Z holds the digit
*> 0, a digit of every base, so only the base is at fault. Each stands in a data item, so its value is known when the
*> program runs: "If the evaluation of an argument results in an incorrect
*> value for that argument" and nothing else was raised, "the EC-ARGUMENT-
*> FUNCTION exception condition is set to exist" (§2023:15.3), and the
*> declarative runs. Fails if an excluded value is taken: its EXCLUDED line
*> is missing.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. BASEEXC23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BASE-A PIC S99.
01 BASE-B PIC S99.
01 N3 PIC 9(3) VALUE 101.
01 N2 PIC 99 VALUE 18.
01 L2 PIC XX VALUE "1B".
01 A2 PIC XX VALUE "1A".
01 Z PIC 9 VALUE 0.
01 F PIC X VALUE "F".
01 G PIC X VALUE "G".
01 R PIC X(8).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  EXCLUDED".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    MOVE 2 TO BASE-A
    MOVE 16 TO BASE-B
    MOVE FUNCTION BASECONVERT(N3 BASE-A BASE-B) TO R
    DISPLAY "101 IN BASE 2: " R
    MOVE FUNCTION BASECONVERT(F BASE-B BASE-A) TO R
    DISPLAY "F IN BASE 16: " R
    DISPLAY "BASE 1"
    MOVE 1 TO BASE-B
    MOVE FUNCTION BASECONVERT(N3 BASE-A BASE-B) TO R
    DISPLAY "BASE 17"
    MOVE 17 TO BASE-B
    MOVE FUNCTION BASECONVERT(N3 BASE-A BASE-B) TO R
    DISPLAY "BASE 17 OF ARGUMENT-1"
    MOVE FUNCTION BASECONVERT(F BASE-B BASE-A) TO R
    DISPLAY "BASE 0"
    MOVE 0 TO BASE-B
    MOVE FUNCTION BASECONVERT(N3 BASE-A BASE-B) TO R
    DISPLAY "BASE -2"
    MOVE -2 TO BASE-B
    MOVE FUNCTION BASECONVERT(N3 BASE-A BASE-B) TO R
    DISPLAY "EQUAL BASES"
    MOVE 2 TO BASE-B
    MOVE FUNCTION BASECONVERT(N3 BASE-A BASE-B) TO R
    DISPLAY "8 IN BASE 8"
    MOVE 8 TO BASE-A
    MOVE FUNCTION BASECONVERT(N2 BASE-A BASE-B) TO R
    DISPLAY "G IN BASE 16"
    MOVE 16 TO BASE-A
    MOVE FUNCTION BASECONVERT(G BASE-A BASE-B) TO R
    MOVE 11 TO BASE-A
    MOVE FUNCTION BASECONVERT(A2 BASE-A BASE-B) TO R
    DISPLAY "1A IN BASE 11: " R
    DISPLAY "B IN BASE 11"
    MOVE FUNCTION BASECONVERT(L2 BASE-A BASE-B) TO R
    DISPLAY "BASE 1 OF ARGUMENT-1"
    MOVE 1 TO BASE-A
    MOVE 2 TO BASE-B
    MOVE FUNCTION BASECONVERT(Z BASE-A BASE-B) TO R
    DISPLAY "END"
    STOP RUN.
