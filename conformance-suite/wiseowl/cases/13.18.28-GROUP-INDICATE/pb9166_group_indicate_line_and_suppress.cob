*>--- conformance-case
*> id: pb9166_group_indicate_line_and_suppress
*> rules: [GR-13.18.28.4-1, 2014-GR-13.18.28.3-1, 2002-GR-13.16.26.3-1, GR-13.18.54.4-11, SR-13.18.35.3-6]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The determination docs/conformance/3/D-RW-GROUP-INDICATE.md (kb/Work PB9166)
*> with a line that has two descriptions, a SUPPRESS statement and a sum in
*> another report. LINE 2 is described twice, once under GROUP INDICATE and once
*> under PRESENT WHEN. Lines that overlap "shall each be subject to a different
*> PRESENT WHEN clause" (ISO §2023:13.18.35.3 SR6 b), and the GROUP INDICATE clause
*> "has the same effect as a PRESENT WHEN clause" (§2023:13.18.28.4 GR1), so the
*> description is legal.
*>
*> FIRST DETAIL 2, LAST DETAIL 4, S always 1. TA is the sum of GA in R1, TB in R2.
*>   1. first occasion: lines 2 and 3                    LC 3  TA 1  TB 1
*>   2. GA omitted: line 4                               LC 4  TA 1  TB 1
*>   3. suppressed: no line, no page advance, so GA is
*>      still omitted and is not added                   LC 4  TA 1  TB 1
*>   4. 5 is past 4: page advance, GA present: lines 2
*>      and 3; added in both reports                     LC 3  TA 2  TB 2
*>   5. GA omitted: line 4                               LC 4  TA 2  TB 2
IDENTIFICATION DIVISION.
PROGRAM-ID. GIOTHER.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT P1 ASSIGN TO "giother1.rpt".
    SELECT P2 ASSIGN TO "giother2.rpt".
DATA DIVISION.
FILE SECTION.
FD P1 REPORT IS R1.
FD P2 REPORT IS R2.
WORKING-STORAGE SECTION.
01 S PIC 9 VALUE 0.
01 H PIC 9 VALUE 0.
01 E1 PIC ZZ9.
01 E2 PIC ZZ9.
01 L1 PIC Z9.
REPORT SECTION.
RD R1 CONTROL FINAL PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 4 FOOTING 6.
01 DA TYPE DE.
   05 GA LINE 2 COLUMN 1 PIC 9 SOURCE S GROUP INDICATE.
   05 PRESENT WHEN S > 1. 10 LINE 2 COLUMN 1 PIC X VALUE "W".
   05 LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
01 TYPE CF FINAL.
   05 LINE PLUS 1. 10 TA COLUMN 1 PIC 999 SUM GA.
RD R2 CONTROL FINAL.
01 DB TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "x".
01 TYPE CF FINAL.
   05 LINE PLUS 1. 10 TB COLUMN 1 PIC 999 SUM GA.
PROCEDURE DIVISION.
DECLARATIVES.
U SECTION. USE BEFORE REPORTING DA.
U1. IF H = 1 SUPPRESS PRINTING.
END DECLARATIVES.
M SECTION.
M1.
    OPEN OUTPUT P1 P2 INITIATE R1 R2.
    MOVE 1 TO S. PERFORM G. MOVE 1 TO S. PERFORM G.
    MOVE 1 TO H. MOVE 1 TO S. PERFORM G. MOVE 0 TO H.
    MOVE 1 TO S. PERFORM G. PERFORM G.
    TERMINATE R1 R2 CLOSE P1 P2 STOP RUN.
G. GENERATE DA. MOVE TA TO E1. MOVE TB TO E2. MOVE LINE-COUNTER OF R1 TO L1.
   DISPLAY "LC " L1 " TA " E1 " TB " E2.
