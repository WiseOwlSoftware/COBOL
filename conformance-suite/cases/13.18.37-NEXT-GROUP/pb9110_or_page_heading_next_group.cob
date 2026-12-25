*>--- conformance-case
*> id: pb9110_or_page_heading_next_group
*> rules: [GR-13.18.37.4-2, GR-13.18.37.4-4, GR-13.18.57.4-6,
*>    2014-GR-13.18.37.3-2, 2014-GR-13.18.37.3-4, 2014-GR-13.18.57.3-6,
*>    2002-GR-13.16.35.3-2, 2002-GR-13.16.35.3-4, 2002-GR-13.16.55.3-6, 2002-GR-13.16.55.3-7, 2014-GR-13.18.57.3-7, GR-13.18.57.4-7]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> kb/Work PB9110 - the NEXT GROUP clause of a control heading that a page
*> advance prints again. ISO §2023:13.18.57.4 GR6 c): "The OR PAGE phrase causes
*> the associated control heading to be printed in addition after each page
*> advance, following any page heading". §2023:13.18.37.4 GR2: "The NEXT GROUP
*> clause modifies the value of the current report's LINE-COUNTER after the
*> printing of the last line, if any, of the report group in whose description
*> the clause appears". No rule excepts a printing that a page advance caused.
*> The texts of 2002 (13.16.55.3 GR6, 13.16.35.3 GR2) and 2014 (13.18.57.3 GR6,
*> 13.18.37.3 GR2) are the same.
*> DERIVATION. Each report: PAGE LIMIT 8, HEADING 1, FIRST DETAIL 2, so LAST
*> DETAIL and FOOTING are 8; the page heading is on line 1, the control heading
*> CH is the first body group of each page (line 2), the detail is LINE PLUS 1.
*> PAGE-COUNTER and LINE-COUNTER are shown after each GENERATE.
*>   R1, NEXT GROUP PLUS 1. Page 1: CH on 2, LINE-COUNTER 3, details on 4 to 8.
*>     The sixth detail does not fit (8 + 1 = 9), page 2: CH on 2, LINE-COUNTER
*>     3, the detail on 4, then 5. Without the clause it would be on 3.
*>   R2, NEXT GROUP LINE 5 (above line 2, GR4 a): LINE-COUNTER 5 after CH on
*>     both pages: details on 6, 7, 8; page 2: 6, 7.
*>   R3, two headings: CJ (major) NEXT GROUP PLUS 2, CK without the clause.
*>     Page 1: CJ on 2, LINE-COUNTER 4, CK on 5, details on 6, 7, 8. Page 2
*>     prints both again: details on 6, 7.
*>   R4, NEXT GROUP PLUS 1 and a control break that fits on the page: CH on 2,
*>     details on 4, 5; break: CH on 6, LINE-COUNTER 7, detail on 8; the fourth
*>     detail advances the page: CH on 2, the detail on 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9110NG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB9110NG.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORTS ARE R1 R2 R3 R4.
WORKING-STORAGE SECTION.
01 J PIC 9 VALUE 1.
01 K PIC 9 VALUE 1.
01 PCN PIC 9.
01 PC REDEFINES PCN PIC X.
01 LCN PIC 9.
01 LC REDEFINES LCN PIC X.
REPORT SECTION.
RD R1 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE LINE PLUS 1 NEXT GROUP PLUS 1 COLUMN 1 PIC XX VALUE "CH".
01 D1 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
RD R2 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE LINE PLUS 1 NEXT GROUP 5 COLUMN 1 PIC XX VALUE "CH".
01 D2 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
RD R3 CONTROLS ARE J K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH J OR PAGE LINE PLUS 1 NEXT GROUP PLUS 2 COLUMN 1 PIC XX VALUE "CJ".
01 TYPE CH K OR PAGE LINE PLUS 1 COLUMN 1 PIC XX VALUE "CK".
01 D3 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
RD R4 CONTROL IS K PAGE LIMIT 8 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 TYPE CH K OR PAGE LINE PLUS 1 NEXT GROUP PLUS 1 COLUMN 1 PIC XX VALUE "CH".
01 D4 TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
PROCEDURE DIVISION.
P0.
    OPEN OUTPUT PRT.
    DISPLAY "R1" WITH NO ADVANCING.
    INITIATE R1. PERFORM G1 7 TIMES. TERMINATE R1.
    DISPLAY " ".
    DISPLAY "R2" WITH NO ADVANCING.
    INITIATE R2. PERFORM G2 5 TIMES. TERMINATE R2.
    DISPLAY " ".
    DISPLAY "R3" WITH NO ADVANCING.
    INITIATE R3. PERFORM G3 5 TIMES. TERMINATE R3.
    DISPLAY " ".
    DISPLAY "R4" WITH NO ADVANCING.
    INITIATE R4. PERFORM G4 2 TIMES.
    MOVE 2 TO K. PERFORM G4 2 TIMES. TERMINATE R4.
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
SHOW.
    DISPLAY " " PC "/" LC WITH NO ADVANCING.
