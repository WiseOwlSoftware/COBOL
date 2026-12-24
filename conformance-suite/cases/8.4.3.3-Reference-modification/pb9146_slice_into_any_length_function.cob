*>--- conformance-case
*> id: pb9146_slice_into_any_length_function
*> rules: [GR-8.4.3.3.4-5, GR-8.4.3.3.4-6, GR-13.18.2.4-1, 2002-GR-8.4.2.3.3-5, 2002-GR-8.4.2.3.3-6, 2014-GR-8.4.2.3.3-5, 2014-GR-8.4.2.3.3-6]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> For a formal parameter described with the ANY LENGTH clause, "its length is considered to match the length of the
*> corresponding argument" (14.8.2.3.2), and the item is "treated as though there were n repetitions of the picture symbol"
*> (13.18.2.4 GR1 b)), n being the length of the argument: here the length of the slice.
*> DERIVATION (X = "abcdefg", N = 2, G = "456gh"): X (3:2) is "cd", X (4:N) is "de", X (N + 4:) is "fg" and G (2:3) is "56g";
*> the function returns the length, 2, 2, 2 and 3. The argument is not changed.
IDENTIFICATION DIVISION.
FUNCTION-ID. N9146FA.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X ANY LENGTH.
01 R PIC 9(4).
PROCEDURE DIVISION USING BY REFERENCE A RETURNING R.
    DISPLAY "A:" A "|"
    MOVE FUNCTION LENGTH (A) TO R
    GOBACK.
END FUNCTION N9146FA.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146FM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION N9146FA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
01 G.
   05 G1 PIC 9(3) VALUE 456.
   05 G2 PIC X(2) VALUE "gh".
01 R PIC 9(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION N9146FA (X (3:2)) TO R
    DISPLAY R
    MOVE FUNCTION N9146FA (X (4:N)) TO R
    DISPLAY R
    MOVE FUNCTION N9146FA (X (N + 4:)) TO R
    DISPLAY R
    MOVE FUNCTION N9146FA (G (2:3)) TO R
    DISPLAY R
    DISPLAY "X=" X "|"
    STOP RUN.
END PROGRAM N9146FM.
