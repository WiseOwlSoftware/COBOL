*>--- conformance-case
*> id: 2014-GR-13_18_28_3-1
*> rules: [2014-GR-13.18.28.3-1, 2002-GR-13.16.26.3-1, GR-13.18.28.4-1, 2014-GR-13.18.54.3-11, GR-13.18.54.4-11, 2002-GR-13.16.52.3-11]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2014:13.18.28.3 GR1: "The GROUP INDICATE clause has the same effect as a
*> PRESENT WHEN clause where the associated condition is true only on the
*> first occasion that a GENERATE is issued for the current detail group
*> after any of the following events: a) Execution of an INITIATE statement."
*> b) is a page advance and c) a control break.
*> When the condition is false "the effect on processing is as though the
*> entry were omitted from the description of the report group"
*> (§2014:13.18.41.3 GR2 b), so its LINE clause takes no line, and "data-name-1 is
*> not added into the sum counter" (§2014:13.18.54.3 GR11). LINE-COUNTER and the sum counter show both.
*>
*> The detail DA has two lines, the first of them one GROUP INDICATE entry.
*> The page advance is caused by the other detail, DB, so that the GENERATE
*> of DA after it is issued after the page advance.
*>
*> FIRST DETAIL 2, LAST DETAIL 8. LINE is LINE-COUNTER and SUM the sum
*> counter of the control footing, after each GENERATE:
*>   INITIATE
*>   DA  first after INITIATE: lines 2 and 3          LINE 3  SUM 1
*>   DA  entry omitted: line 4                        LINE 4  SUM 1
*>   DB  line 5                                       LINE 5  SUM 1
*>   DA  entry omitted: line 6                        LINE 6  SUM 1
*>   DB  lines 7 and 8                                LINE 8  SUM 1
*>   DB  9 is past LAST DETAIL: page advance, line 2  LINE 2  SUM 1
*>   DA  first after the page advance: lines 3 and 4  LINE 4  SUM 2
*>   control break: the footing prints on line 5 and its counter is reset
*>   DA  first after the break: lines 6 and 7         LINE 7  SUM 1
*>   DA  entry omitted: line 8                        LINE 8  SUM 1
*>   TERMINATE, INITIATE
*>   DA  first after INITIATE: lines 2 and 3          LINE 3  SUM 1
IDENTIFICATION DIVISION.
PROGRAM-ID. GIABSENT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "giabsent.rpt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R1.
WORKING-STORAGE SECTION.
01  W-KEY PIC X VALUE "A".
01  ONE   PIC 9 VALUE 1.
01  E-LC  PIC Z9.
01  E-T   PIC Z9.
REPORT SECTION.
RD  R1 CONTROL IS W-KEY
    PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
    LAST DETAIL 8 FOOTING 12.
01  DA TYPE IS DETAIL.
    05  GI LINE PLUS 1 COLUMN 1 PIC 9 SOURCE ONE GROUP INDICATE.
    05  LINE PLUS 1 COLUMN 3 PIC X VALUE "D".
01  DB TYPE IS DETAIL.
    05  LINE PLUS 1 COLUMN 3 PIC X VALUE "B".
01  TYPE IS CONTROL FOOTING W-KEY.
    05  LINE PLUS 1.
        10  TOT COLUMN 1 PIC 99 SUM GI.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R1
    PERFORM GEN-A
    PERFORM GEN-A
    PERFORM GEN-B
    PERFORM GEN-A
    GENERATE DB
    PERFORM GEN-B
    PERFORM GEN-B
    PERFORM GEN-A
    MOVE "B" TO W-KEY
    PERFORM GEN-A
    PERFORM GEN-A
    TERMINATE R1
    INITIATE R1
    PERFORM GEN-A
    TERMINATE R1
    CLOSE PRT
    STOP RUN.
GEN-A.
    GENERATE DA
    MOVE LINE-COUNTER TO E-LC
    MOVE TOT TO E-T
    DISPLAY "DA LINE " E-LC " SUM " E-T.
GEN-B.
    GENERATE DB
    MOVE LINE-COUNTER TO E-LC
    MOVE TOT TO E-T
    DISPLAY "DB LINE " E-LC " SUM " E-T.
