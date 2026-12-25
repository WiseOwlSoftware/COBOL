*>--- conformance-case
*> id: generate_next_page_with_reset
*> rules: [GR-14.9.16.4-6, 2014-GR-14.9.15.3-6, 2002-GR-14.8.15.3-6]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.9.16.4 GR6 d): "If the page advance was preceded by the printing of a group whose description has a NEXT GROUP clause
*> with the NEXT PAGE and WITH RESET phrases, PAGE-COUNTER is set to 1; otherwise PAGE-COUNTER is incremented by 1."
*> The details use the lines 2 to 4. The fourth D1 does not fit: page 2. D2 has the NEXT GROUP clause, so the D1 after it is on a
*> new page, whose number is 1. D3 has NEXT GROUP NEXT PAGE without WITH RESET, so the last D1 is on a new page whose number is
*> 1 + 1. Part c), the CODE identifier, shows in the report file alone and is not here.
*> Fails if the counter is 3 after D2, is 1 after an ordinary page advance or after D3, or if a page heading is missing.
IDENTIFICATION DIVISION.
PROGRAM-ID. GENRESET23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "genreset.prt".
DATA DIVISION.
FILE SECTION.
FD PRT REPORT IS R1.
WORKING-STORAGE SECTION.
01 PC PIC Z9.
REPORT SECTION.
RD R1 PAGE LIMIT 6 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 4 FOOTING 5.
01 PH1 TYPE PH.
   02 LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 D1 TYPE DE.
   02 LINE PLUS 1 COLUMN 1 PIC XX VALUE "D1".
01 D2 TYPE DE NEXT GROUP NEXT PAGE WITH RESET.
   02 LINE PLUS 1 COLUMN 1 PIC XX VALUE "D2".
01 D3 TYPE DE NEXT GROUP NEXT PAGE.
   02 LINE PLUS 1 COLUMN 1 PIC XX VALUE "D3".
PROCEDURE DIVISION.
DECLARATIVES.
S1 SECTION. USE BEFORE REPORTING PH1.
P1. MOVE PAGE-COUNTER TO PC DISPLAY "PH" PC.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R1
    PERFORM 4 TIMES
        GENERATE D1
    END-PERFORM
    GENERATE D2
    GENERATE D1
    GENERATE D3
    GENERATE D1
    TERMINATE R1
    CLOSE PRT
    STOP RUN.
