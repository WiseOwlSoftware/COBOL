*>--- conformance-case
*> id: write_advancing_bytes_between_the_lines
*> rules: [2002-GR-14.8.47.3-21, 2014-GR-14.9.47.3-22, GR-14.9.51.4-25]
*> accept: {from: 2002}
*> requires: [A.3-37]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR25 e) and f) (§2014:14.9.47.3 GR22, §2002:14.8.47.3 GR21):
*> with BEFORE the line is presented before the page is advanced, with AFTER it
*> is presented after. The program reads the printed file back one character at
*> a time and shows the characters from A to G, / for a line feed and ^ for a
*> form feed; a carriage return is passed over.
*> A is presented and 2 lines follow; B and 1 line. C comes after 2 lines and D
*> after 1. E comes after the page advance and F before one, so a form feed
*> stands between D and E and between F and G; E and F are on one line. A
*> compiler that puts the lines of AFTER behind the record shows no // before
*> C; one that takes PAGE to be one line shows / for ^.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRADVBY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-CR SYM-LF SYM-FF ARE 14 11 13.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT Q ASSIGN TO "wradvby.prt" ORGANIZATION IS SEQUENTIAL.
    SELECT R ASSIGN TO "wradvby.prt" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD Q.
01 QR PIC X.
FD R.
01 RR PIC X.
WORKING-STORAGE SECTION.
01 EOF-SW PIC X VALUE "N".
01 OUTL PIC X(30) VALUE SPACES.
01 I PIC 99 VALUE 0.
01 N PIC 9 VALUE 2.
PROCEDURE DIVISION.
M1.
    OPEN OUTPUT Q
    WRITE QR FROM "A" BEFORE ADVANCING N LINES
    WRITE QR FROM "B" BEFORE ADVANCING 1 LINE
    WRITE QR FROM "C" AFTER ADVANCING N LINES
    WRITE QR FROM "D" AFTER ADVANCING 1 LINE
    WRITE QR FROM "E" AFTER ADVANCING PAGE
    WRITE QR FROM "F" BEFORE ADVANCING PAGE
    WRITE QR FROM "G" BEFORE ADVANCING 1 LINE
    CLOSE Q
    OPEN INPUT R
    PERFORM UNTIL EOF-SW = "Y"
        READ R
            AT END MOVE "Y" TO EOF-SW
            NOT AT END PERFORM TAKE-CH
        END-READ
    END-PERFORM
    CLOSE R
    DISPLAY OUTL
    STOP RUN.
TAKE-CH.
    IF RR = "A" MOVE 1 TO I END-IF
    IF I > 0 AND RR NOT = SYM-CR
        EVALUATE RR
            WHEN SYM-LF MOVE "/" TO OUTL (I:1)
            WHEN SYM-FF MOVE "^" TO OUTL (I:1)
            WHEN OTHER MOVE RR TO OUTL (I:1)
        END-EVALUATE
        ADD 1 TO I
        IF RR = "G" MOVE 0 TO I END-IF
    END-IF.
