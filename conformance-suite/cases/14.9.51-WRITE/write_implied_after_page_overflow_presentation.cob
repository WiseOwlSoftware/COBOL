*>--- conformance-case
*> id: write_implied_after_page_overflow_presentation
*> rules: [2002-GR-14.8.47.3-22, 2014-GR-14.9.47.3-23, GR-14.9.51.4-26]
*> accept: {from: 2002}
*> requires: [A.3-37, A.3-37-line, A.4.11]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR26 a) (§2014:14.9.47.3 GR23 a), §2002:14.8.47.3 GR22 a)): at the logical end of the page, "If the
*> AFTER phrase is specified or implied, the device is repositioned to the first line that may be written on the next
*> logical page and the logical record is presented on that line." A WRITE without the ADVANCING phrase acts as
*> AFTER ADVANCING 1 LINE (GR25).
*> A logical page has 3 lines: a top margin of 1, a body of 1 and a bottom margin of 1. OPEN stands at line 2 of the
*> file, the body line of the first page. Neither WRITE has an ADVANCING phrase, so each advances past the page size:
*> C is presented on the body line of the second page, line 5 of the file, and D on that of the third, line 8, with an
*> end-of-page condition each. "/" is a line end (A.3-37-line): four before C, three before D, and the one that ends the
*> last line.
*> A compiler that looks for a written AFTER phrase presents first and repositions then, as for BEFORE: C is on line 2 and
*> D on line 5.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRIMPAFT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-CR SYM-LF ARE 14 11.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT Q ASSIGN TO "wrimpaft.prt" ORGANIZATION IS SEQUENTIAL.
    SELECT R ASSIGN TO "wrimpaft.prt" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD Q LINAGE IS 1 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
01 QR PIC X.
FD R.
01 RR PIC X.
WORKING-STORAGE SECTION.
01 EOF-SW PIC X VALUE "N".
01 OUTL PIC X(30) VALUE SPACES.
01 I PIC 99 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT Q
    MOVE "C" TO QR
    WRITE QR AT END-OF-PAGE DISPLAY "C EOP" END-WRITE
    MOVE "D" TO QR
    WRITE QR AT END-OF-PAGE DISPLAY "D EOP" END-WRITE
    CLOSE Q
    OPEN INPUT R
    PERFORM UNTIL EOF-SW = "Y"
        READ R
            AT END MOVE "Y" TO EOF-SW
            NOT AT END PERFORM SHOW-CH
        END-READ
    END-PERFORM
    CLOSE R
    DISPLAY "LINES=" OUTL
    STOP RUN.
SHOW-CH.
    EVALUATE RR
        WHEN SYM-CR CONTINUE
        WHEN SYM-LF MOVE "/" TO OUTL (I:1) ADD 1 TO I
        WHEN OTHER MOVE RR TO OUTL (I:1) ADD 1 TO I
    END-EVALUATE.
