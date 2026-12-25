*>--- conformance-case
*> id: write_before_after_presents_the_line_first
*> rules: [GR-14.9.51.4-25]
*> accept: {from: 2023}
*> requires: [A.3-37, A.3-37-line]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR25 f): "If the AFTER phrase is used and the BEFORE phrase
*> is also used, the printed page is advanced according to General rule 25a,
*> 25b, 25c, and 25d above after the line was presented as specified in General
*> rule 25e."
*> A.3-37-line in requires: an advance of n lines is n line ends in the file.
*> The program reads the printed file back one character at a time and shows
*> the characters from A to D, / for a line feed; a carriage return is passed
*> over. After A one line follows. B is presented and 2 lines follow; C, with
*> the two words in the other order, is presented and 3 lines follow. A
*> compiler that treats the two phrases as AFTER shows A///B///CD; one that
*> advances before and after shows A///B/////C///D.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRBOTH.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-CR SYM-LF ARE 14 11.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT Q ASSIGN TO "wrboth.prt" ORGANIZATION IS SEQUENTIAL.
    SELECT R ASSIGN TO "wrboth.prt" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD Q.
01 QR PIC X.
FD R.
01 RR PIC X.
WORKING-STORAGE SECTION.
01 EOF-SW PIC X VALUE "N".
01 OUTL PIC X(20) VALUE SPACES.
01 I PIC 99 VALUE 0.
PROCEDURE DIVISION.
M1.
    OPEN OUTPUT Q
    WRITE QR FROM "A" BEFORE ADVANCING 1 LINE
    WRITE QR FROM "B" BEFORE AFTER ADVANCING 2 LINES
    WRITE QR FROM "C" AFTER BEFORE ADVANCING 3 LINES
    WRITE QR FROM "D" BEFORE ADVANCING 1 LINE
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
            WHEN OTHER MOVE RR TO OUTL (I:1)
        END-EVALUATE
        ADD 1 TO I
        IF RR = "D" MOVE 0 TO I END-IF
    END-IF.
