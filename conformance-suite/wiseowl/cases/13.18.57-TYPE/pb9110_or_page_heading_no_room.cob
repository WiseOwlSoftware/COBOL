*>--- conformance-case
*> id: pb9110_or_page_heading_no_room
*> rules: [GR-13.18.37.4-4, GR-13.18.37.4-6, GR-13.18.57.4-6, GR-13.18.57.4-7]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The determination docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md (kb/Work
*> PB9110): where the body group goes that a page advance was taken for, when the
*> NEXT GROUP clause of the OR PAGE heading printed again leaves it no room. The
*> text would have the group printed past its lower limit, or a further page
*> advance to a page that holds the same heading and asks for another, without
*> end (ISO §2023:13.18.37.4 GR4 a, b, c with §2023:13.18.57.4 GR6 c). WiseOwl COBOL
*> prints it directly after the heading.
*> DERIVATION. PAGE LIMIT 8, FIRST DETAIL 2, LAST DETAIL and FOOTING 8, a page
*> heading on line 1. PAGE-COUNTER and LINE-COUNTER after each GENERATE.
*>   R1, NEXT GROUP NEXT PAGE: page 1 holds the heading alone (LINE-COUNTER 8, the
*>     detail does not fit); page 2: the heading on 2, the details on 3, 4.
*>   R2, NEXT GROUP PLUS 4, a detail of four lines: heading on 2, LINE-COUNTER 6,
*>     lines 7 to 10 do not fit; page 2: 6 + 4 does not fit either, so the detail
*>     follows the heading: 3 to 6. The second detail (6 + 4) goes to page 3.
*>   R3, NEXT GROUP LINE 5, two details, then a control break. Heading on 2,
*>     LINE-COUNTER 5, details on 6, 7. The break: heading on 8, 5 is saved,
*>     LINE-COUNTER 8. The detail advances; page 2: heading on 2, before the save
*>     location: the detail, LINE PLUS 2, on 6, the line following the save location
*>     (GR4 a 3), wherever the heading's own clause left LINE-COUNTER.
*>   R4, NEXT GROUP LINE 3 and a heading of three lines: the heading always ends
*>     past 3 (on 4), so 3 is saved and the detail advances; page 2: heading on 2
*>     to 4, the detail on 5, not over the heading on 4; the next on 6.
*>   R5, NEXT GROUP NEXT PAGE WITH RESET: every printing of the heading makes the
*>     next page advance set PAGE-COUNTER to 1 (GR6). Heading alone on page 1;
*>     the next page is 1 again, details on 3 to 8; the page after it is 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9110NR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB9110NR.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORTS ARE R1 R2 R3 R4 R5.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 PCN PIC 9.
01 PC REDEFINES PCN PIC X.
01 LCN PIC 9.
01 LC REDEFINES LCN PIC X.
REPORT SECTION.
RD R1 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE LINE PLUS 1 NEXT GROUP NEXT PAGE COLUMN 1 PIC XX VALUE "CH".
01 D1 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
RD R2 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE LINE PLUS 1 NEXT GROUP PLUS 4 COLUMN 1 PIC XX VALUE "CH".
01 D2 TYPE DE.
   02 LINE PLUS 1 OCCURS 4 TIMES STEP 1 COLUMN 1 PIC X VALUE "D".
RD R3 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE LINE PLUS 1 NEXT GROUP 5 COLUMN 1 PIC XX VALUE "CH".
01 D3 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
01 E3 TYPE DE LINE PLUS 2 COLUMN 1 PIC X VALUE "E".
RD R4 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE NEXT GROUP 3.
   02 LINE PLUS 1 OCCURS 3 TIMES STEP 1 COLUMN 1 PIC XX VALUE "CH".
01 D4 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
RD R5 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE LINE PLUS 1 NEXT GROUP NEXT PAGE WITH RESET COLUMN 1 PIC XX VALUE "CH".
01 D5 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
PROCEDURE DIVISION.
P0.
    OPEN OUTPUT PRT.
    DISPLAY "R1" WITH NO ADVANCING.
    INITIATE R1. PERFORM G1 2 TIMES. TERMINATE R1.
    DISPLAY " ".
    DISPLAY "R2" WITH NO ADVANCING.
    INITIATE R2. PERFORM G2 2 TIMES. TERMINATE R2.
    DISPLAY " ".
    DISPLAY "R3" WITH NO ADVANCING.
    INITIATE R3. PERFORM G3 2 TIMES.
    MOVE 2 TO K.
    GENERATE E3. MOVE PAGE-COUNTER OF R3 TO PCN. MOVE LINE-COUNTER OF R3 TO LCN. PERFORM SHOW.
    TERMINATE R3.
    DISPLAY " ".
    DISPLAY "R4" WITH NO ADVANCING.
    INITIATE R4. PERFORM G4 2 TIMES. TERMINATE R4.
    DISPLAY " ".
    DISPLAY "R5" WITH NO ADVANCING.
    INITIATE R5. PERFORM G5 7 TIMES. TERMINATE R5.
    DISPLAY " ".
    CLOSE PRT.
    STOP RUN.
G1.
    GENERATE D1. MOVE PAGE-COUNTER OF R1 TO PCN. MOVE LINE-COUNTER OF R1 TO LCN. PERFORM SHOW.
G2.
    GENERATE D2. MOVE PAGE-COUNTER OF R2 TO PCN. MOVE LINE-COUNTER OF R2 TO LCN. PERFORM SHOW.
G3.
    GENERATE D3. MOVE PAGE-COUNTER OF R3 TO PCN. MOVE LINE-COUNTER OF R3 TO LCN. PERFORM SHOW.
G4.
    GENERATE D4. MOVE PAGE-COUNTER OF R4 TO PCN. MOVE LINE-COUNTER OF R4 TO LCN. PERFORM SHOW.
G5.
    GENERATE D5. MOVE PAGE-COUNTER OF R5 TO PCN. MOVE LINE-COUNTER OF R5 TO LCN. PERFORM SHOW.
SHOW.
    DISPLAY " " PC "/" LC WITH NO ADVANCING.
