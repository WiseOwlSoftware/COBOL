*>--- conformance-case
*> id: pb9110_saved_next_group_heading_not_counted
*> rules: [GR-13.18.37.4-4, GR-13.18.57.4-7, 2014-GR-13.18.37.3-4,
*>    2002-GR-13.16.35.3-4]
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
*> The determination docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md (c): the
*> "next non-dummy body group" is the detail the page was advanced for, and not
*> the repeated heading, which prints on 3 and 4 as on any page.
*> DERIVATION. PAGE LIMIT 14, FIRST DETAIL 3, LAST DETAIL 10, FOOTING 12. The heading has
*> two lines, on 3 and 4 of page 1. D, LINE PLUS 1, is on 5, which is not below
*> its NEXT GROUP integer: the integer is saved. Shown: PAGE-COUNTER and
*> LINE-COUNTER after the second detail.
*>   R1, saved 4, E is LINE PLUS 2. The heading ends ON the saved line: E on 5
*>     (not 4 + 2), its upper limit too. The other reading: heading 5, 6; E on 8.
*>   R2, saved 5, E is LINE PLUS 3. The heading ends one line before: E on 6
*>     (not 4 + 3). The other reading: heading 6, 7; E on 10.
*>   R3, saved 4, E is LINE 5: 5 is greater than 4, E on 5 of page 2. The other
*>     reading: heading 5, 6, so E on 5 of page 3.
*>   R5, saved 3, E is LINE 5. The heading ends one line past: E on 5 of page 2.
*>     The other reading: heading 4, 5, so E on 5 of page 3.
*>   R6, saved 4, E has six lines: 5 to 10, the last ON LAST DETAIL: page 2. The
*>     other reading: heading 5, 6; 7 to 12 passes it, so page 3.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9110HN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB9110HN.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORTS ARE R1 R2 R3 R5 R6.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 PCN PIC 9.
01 PC REDEFINES PCN PIC X.
01 LCN PIC 99.
01 LC REDEFINES LCN PIC XX.
REPORT SECTION.
RD R1 CONTROL IS K PAGE LIMIT 14 LINES HEADING 1
    FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 TYPE CH K OR PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
01 D1 TYPE DE LINE PLUS 1 NEXT GROUP 4 COLUMN 1 PIC X VALUE "D".
01 E1 TYPE DE LINE PLUS 2 COLUMN 1 PIC X VALUE "E".
RD R2 CONTROL IS K PAGE LIMIT 14 LINES HEADING 1
    FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 TYPE CH K OR PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
01 D2 TYPE DE LINE PLUS 1 NEXT GROUP 5 COLUMN 1 PIC X VALUE "D".
01 E2 TYPE DE LINE PLUS 3 COLUMN 1 PIC X VALUE "E".
RD R3 CONTROL IS K PAGE LIMIT 14 LINES HEADING 1
    FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 TYPE CH K OR PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
01 D3 TYPE DE LINE PLUS 1 NEXT GROUP 4 COLUMN 1 PIC X VALUE "D".
01 E3 TYPE DE LINE 5 COLUMN 1 PIC X VALUE "E".
RD R5 CONTROL IS K PAGE LIMIT 14 LINES HEADING 1
    FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 TYPE CH K OR PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
01 D5 TYPE DE LINE PLUS 1 NEXT GROUP 3 COLUMN 1 PIC X VALUE "D".
01 E5 TYPE DE LINE 5 COLUMN 1 PIC X VALUE "E".
RD R6 CONTROL IS K PAGE LIMIT 14 LINES HEADING 1
    FIRST DETAIL 3 LAST DETAIL 10 FOOTING 12.
01 TYPE CH K OR PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "H".
01 D6 TYPE DE LINE PLUS 1 NEXT GROUP 4 COLUMN 1 PIC X VALUE "D".
01 E6 TYPE DE.
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
   02 LINE PLUS 1 COLUMN 1 PIC X VALUE "E".
PROCEDURE DIVISION.
P0.
    OPEN OUTPUT PRT.
    INITIATE R1. GENERATE D1. GENERATE E1.
    MOVE PAGE-COUNTER OF R1 TO PCN.
    MOVE LINE-COUNTER OF R1 TO LCN.
    DISPLAY "R1 " PC "/" LC.
    TERMINATE R1.
    INITIATE R2. GENERATE D2. GENERATE E2.
    MOVE PAGE-COUNTER OF R2 TO PCN.
    MOVE LINE-COUNTER OF R2 TO LCN.
    DISPLAY "R2 " PC "/" LC.
    TERMINATE R2.
    INITIATE R3. GENERATE D3. GENERATE E3.
    MOVE PAGE-COUNTER OF R3 TO PCN.
    MOVE LINE-COUNTER OF R3 TO LCN.
    DISPLAY "R3 " PC "/" LC.
    TERMINATE R3.
    INITIATE R5. GENERATE D5. GENERATE E5.
    MOVE PAGE-COUNTER OF R5 TO PCN.
    MOVE LINE-COUNTER OF R5 TO LCN.
    DISPLAY "R5 " PC "/" LC.
    TERMINATE R5.
    INITIATE R6. GENERATE D6. GENERATE E6.
    MOVE PAGE-COUNTER OF R6 TO PCN.
    MOVE LINE-COUNTER OF R6 TO LCN.
    DISPLAY "R6 " PC "/" LC.
    TERMINATE R6.
    CLOSE PRT.
    STOP RUN.
