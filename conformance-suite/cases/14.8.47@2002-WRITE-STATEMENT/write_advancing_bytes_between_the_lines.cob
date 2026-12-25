*>--- conformance-case
*> id: write_advancing_bytes_between_the_lines
*> rules: [2002-GR-14.8.47.3-21, 2014-GR-14.9.47.3-22, GR-14.9.51.4-25]
*> accept: {from: 2002}
*> requires: [A.3-37, A.3-37-line]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR25 e) and f) (§2014:14.9.47.3 GR22, §2002:14.8.47.3 GR21):
*> with BEFORE the line is presented before the page is advanced, with AFTER it
*> is presented after. "If the physical file does not support vertical
*> positioning, the ADVANCING and END-OF-PAGE phrases are ignored": so the
*> form of an advance in the file is the implementor's, and A.3-37-line in
*> requires says that an advance of n lines is n line ends there. The program reads the printed file back one character at a time and
*> shows the letters A to F and / for a line feed; any other character is
*> passed over.
*> A is presented and 2 lines follow; B and 1 line. C comes after 2 lines, D
*> after 1, F after 1 and E after 3: F has no ADVANCING phrase, which acts "as
*> if the user has specified AFTER ADVANCING 1 LINE". A compiler that puts the
*> lines of AFTER behind the record shows A//B/C//D/F/E; one that puts the
*> lines of BEFORE in front of it shows A/B//C/D/F///E; one that takes the
*> absent phrase as BEFORE ADVANCING 1 LINE shows A//B///C/DF////E.
*> ADVANCING PAGE is not used: what a page advance leaves in the file is not
*> fixed, for "If physical page has no meaning in conjunction with a specific
*> device" it is an advance of one line (h of the same rule).
IDENTIFICATION DIVISION.
PROGRAM-ID. WRADVBY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-LF ARE 11.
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
    WRITE QR FROM "F"
    WRITE QR FROM "E" AFTER ADVANCING 3 LINES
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
    IF I > 0 AND (RR = SYM-LF OR "A" OR "B" OR "C" OR "D" OR "E"
        OR "F")
        EVALUATE RR
            WHEN SYM-LF MOVE "/" TO OUTL (I:1)
            WHEN OTHER MOVE RR TO OUTL (I:1)
        END-EVALUATE
        ADD 1 TO I
        IF RR = "E" MOVE 0 TO I END-IF
    END-IF.
