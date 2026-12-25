*>--- conformance-case
*> id: screen_name_qualified_by_a_screen_name
*> rules: [FMT-8.4.2.2.2, 2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1, GR-8.3.2.2-p2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2023:8.4.2.2.2, §2014:8.4.1.1.1, §2002:8.4.1.1.1, format 5: screen-name-1 with IN or OF screen-name-2, more than once. The two
*> screens have the same names inside and the outer screen-name alone tells them apart. The item of the second screen is shown
*> first, then that of the first screen: SECOND stands before FIRST on the terminal.
*> Fails if the qualifier is refused or both references are resolved to one screen: then one of the two texts is not shown.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24QSN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RESULT-GAP PIC X(60) VALUE ALL "*".
01 RESULT-LINE PIC X(60) VALUE "DONE".
SCREEN SECTION.
01 S1.
    05 PART-A.
        10 TXT LINE 2 COLUMN 1 VALUE "FIRST".
01 S2.
    05 PART-A.
        10 TXT LINE 3 COLUMN 1 VALUE "SECOND".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY TXT IN S2
    DISPLAY TXT OF PART-A OF S1
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
