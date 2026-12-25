*>--- conformance-case
*> id: pb9110_saved_next_group_after_repeated_heading
*> rules: [GR-13.18.37.4-4, GR-13.18.57.4-7, 2014-GR-13.18.37.3-4,
*>    2002-GR-13.16.35.3-4, 2014-GR-13.18.57.3-7, 2002-GR-13.16.55.3-7]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> kb/Work PB9110 - a saved absolute NEXT GROUP integer, and the OR PAGE heading
*> printed again by the page advance it forces. ISO §2023:13.18.37.4 GR4 a) (2002
*> 13.16.35.3 GR4 a, 2014 13.18.37.3 GR4 a the same): 3. a group of relative
*> lines: "its first line will be printed on the next line following the line
*> number in the save location"; 1. a group that begins with an absolute line: "the
*> save location is moved to LINE-COUNTER and the page fit test is re-applied".
*> §2023:13.18.57.4 GR7 d) 3.: the upper limit of a detail "is the line following the
*> last line of the lowest-level control heading that has an OR PAGE phrase".
*> DERIVATION. The text does not say whether the repeated heading or the detail
*> is the "next non-dummy body group" that the saved integer places. The reports
*> here end alike in both readings: (a) the detail, the heading being on 3 and 4;
*> (b) the heading, which then starts on the line after the saved integer.
*> PAGE LIMIT 14, FIRST DETAIL 3, LAST DETAIL 10, FOOTING 12. The heading has
*> two lines, on 3 and 4 of page 1. D, LINE PLUS 1, is on 5, which is not below
*> its NEXT GROUP integer: the integer is saved. Shown: PAGE-COUNTER and
*> LINE-COUNTER after the second detail.
*>   R4, saved 5, E is LINE 5. (a) 5 is not greater than 5, the page fit test of
*>     GR4 a) 1 fails: a second page advance. (b) The heading is on 6 and 7 of
*>     page 2 and 5 is not greater than 7: the same. Page 3 has the heading on 3
*>     and 4 and E on 5.
*>   R7, saved 5, E has six lines. (a) 6 to 11 passes LAST DETAIL: a second page
*>     advance. (b) The heading is on 6 and 7 and 8 to 13 passes it too. On page 3
*>     there is "no reference to the save location": the heading on 3 and 4, E on 5
*>     to 10.
*> A compiler that lost the page fit test would print E on page 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9110SR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB9110SR.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORTS ARE R4 R7.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 PCN PIC 9.
01 PC REDEFINES PCN PIC X.
01 LCN PIC 99.
01 LC REDEFINES LCN PIC XX.
REPORT SECTION.
RD R4 CONTROL IS K PAGE LIMIT 14 LINES HEADING 1
    FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 TYPE CH K OR PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
01 D4 TYPE DE LINE PLUS 1 NEXT GROUP 5 COLUMN 1 PIC X VALUE "D".
01 E4 TYPE DE LINE 5 COLUMN 1 PIC X VALUE "E".
RD R7 CONTROL IS K PAGE LIMIT 14 LINES HEADING 1
    FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 TYPE CH K OR PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
01 D7 TYPE DE LINE PLUS 1 NEXT GROUP 5 COLUMN 1 PIC X VALUE "D".
01 E7 TYPE DE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
PROCEDURE DIVISION.
P0.
    OPEN OUTPUT PRT.
    INITIATE R4. GENERATE D4. GENERATE E4.
    MOVE PAGE-COUNTER OF R4 TO PCN.
    MOVE LINE-COUNTER OF R4 TO LCN.
    DISPLAY "R4 " PC "/" LC.
    TERMINATE R4.
    INITIATE R7. GENERATE D7. GENERATE E7.
    MOVE PAGE-COUNTER OF R7 TO PCN.
    MOVE LINE-COUNTER OF R7 TO LCN.
    DISPLAY "R7 " PC "/" LC.
    TERMINATE R7.
    CLOSE PRT.
    STOP RUN.
