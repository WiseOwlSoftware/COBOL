*>--- conformance-case
*> id: pb9166_group_indicate_occasions
*> rules: [GR-13.18.28.4-1, 2014-GR-13.18.28.3-1, 2002-GR-13.16.26.3-1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The determination docs/conformance/3/D-RW-GROUP-INDICATE.md (kb/Work PB9166):
*> the two occasions of a GROUP INDICATE clause that the text leaves open.
*> The condition of a GROUP INDICATE clause "is true only on the first
*> occasion that a GENERATE is issued for the current detail group after any
*> of the following events" (§2023:13.18.28.4 GR1).
*>
*> R1: the page advance that the detail's own page fit test takes. The detail
*> is the first on the new page, so its indicated entry is there and is
*> added. FIRST DETAIL 2, LAST DETAIL 4; DA has an indicated line and a line.
*>   DA  lines 2 and 3                                PAGE 1 LINE 3 SUM 1
*>   DA  entry omitted: line 4                        PAGE 1 LINE 4 SUM 1
*>   DA  entry omitted, 5 is past 4: page advance;
*>       the entry is present: lines 2 and 3          PAGE 2 LINE 3 SUM 2
*>   DA  entry omitted: line 4                        PAGE 2 LINE 4 SUM 2
*>
*> R2: GENERATE report-name, "the same processing as for a GENERATE data-name
*> statement for the same report, except that no detail is printed"
*> (§2023:14.9.16.4 GR2). The first of them is the first occasion, so the sum
*> is what the detail report has: 1 for the control group, not one for each
*> GENERATE. The GENERATE of DB after them finds its one line omitted.
*>   R2, R2                                           SUM 1, SUM 1
*>   DB                                               SUM 1
*>   control break, R2                                SUM 1
IDENTIFICATION DIVISION.
PROGRAM-ID. GIOCCAS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT1 ASSIGN TO "gioccas1.rpt".
    SELECT PRT2 ASSIGN TO "gioccas2.rpt".
DATA DIVISION.
FILE SECTION.
FD  PRT1 REPORT IS R1.
FD  PRT2 REPORT IS R2.
WORKING-STORAGE SECTION.
01  W-KEY PIC X VALUE "A".
01  ONE   PIC 9 VALUE 1.
01  E-PC  PIC 9.
01  E-LC  PIC Z9.
01  E-T   PIC Z9.
REPORT SECTION.
RD  R1 CONTROL IS FINAL
    PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 2
    LAST DETAIL 4 FOOTING 6.
01  DA TYPE IS DETAIL.
    05  GA LINE PLUS 1 COLUMN 1 PIC 9 SOURCE ONE GROUP INDICATE.
    05  LINE PLUS 1 COLUMN 3 PIC X VALUE "D".
01  TYPE IS CONTROL FOOTING FINAL.
    05  LINE PLUS 1.
        10  TOTA COLUMN 1 PIC 99 SUM GA.
RD  R2 CONTROL IS W-KEY.
01  DB TYPE IS DETAIL.
    05  GB LINE PLUS 1 COLUMN 1 PIC 9 SOURCE ONE GROUP INDICATE.
01  TYPE IS CONTROL FOOTING W-KEY.
    05  LINE PLUS 1.
        10  TOTB COLUMN 1 PIC 99 SUM GB.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT1
    INITIATE R1
    PERFORM 4 TIMES
        GENERATE DA
        MOVE PAGE-COUNTER OF R1 TO E-PC
        MOVE LINE-COUNTER OF R1 TO E-LC
        MOVE TOTA TO E-T
        DISPLAY "DA PAGE " E-PC " LINE " E-LC " SUM " E-T
    END-PERFORM
    TERMINATE R1
    CLOSE PRT1
    OPEN OUTPUT PRT2
    INITIATE R2
    GENERATE R2
    PERFORM SHOW-B
    GENERATE R2
    PERFORM SHOW-B
    GENERATE DB
    PERFORM SHOW-B
    MOVE "B" TO W-KEY
    GENERATE R2
    PERFORM SHOW-B
    TERMINATE R2
    CLOSE PRT2
    STOP RUN.
SHOW-B.
    MOVE LINE-COUNTER OF R2 TO E-LC
    MOVE TOTB TO E-T
    DISPLAY "R2 LINE " E-LC " SUM " E-T.
