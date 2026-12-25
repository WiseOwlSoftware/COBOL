*>--- conformance-case
*> id: report_counters_over_pages
*> rules: [GR-8.4.3.15.4-2, GR-8.4.3.15.4-4, FMT-8.4.3.15.2]
*> accept: {from: 2023}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*>---
*> §2023:8.4.3.15.4 GR2: PAGE-COUNTER is 1 after INITIATE, is "updated by 1 during each page advance" and is "reset to 1 when a
*> report group that contains a NEXT GROUP clause with a RESET phrase is printed", from the start of the next page on
*> (§2023:13.18.37.4 GR6). GR4: LINE-COUNTER is the line on which each line is printed, and afterwards the last line printed, or
*> what the NEXT GROUP clause makes of it (§2023:13.18.37.4 GR4).
*> The page has the heading on line 1, first detail 3, last detail 12, footing 15. After each GENERATE the program shows the
*> counters; the report file, read back, has the counters that each line was printed with. How a page advance is written to the
*> file is the implementor's, so a printed line is found by its first four characters wherever it stands in a record.
*>  ONE   LINE PLUS 1                          line 3, the first detail line: LINE-COUNTER 3
*>  TWO   LINE PLUS 1 and LINE PLUS 2          lines 4 and 6: 6
*>  REL   LINE PLUS 1, NEXT GROUP PLUS 2       line 7: 7 + 2 = 9
*>  ONE                                        line 10: 10
*>  ABS   LINE PLUS 1, NEXT GROUP 12           line 11: 12
*>  ONE                                        line 13 is past 12: page 2, line 3: 3
*>  RST   LINE PLUS 1, NEXT PAGE WITH RESET    line 4: the footing line, 15; PAGE-COUNTER still 2
*>  ONE                                        next page, whose number is 1: line 3
*>  NXT   LINE PLUS 1, NEXT PAGE               line 4: 15
*>  ONE                                        page 2, line 3
*> After TERMINATE, with other values in both counters, a second INITIATE statement sets PAGE-COUNTER to 1 and (GR3) LINE-COUNTER to 0
*> again: the last line of the first part. No line is printed for that initiation (§2023:14.9.46.4).
*> Fails if a counter has its first value from the start of the program and not from INITIATE, if it is not changed by the page advance, the reset or the NEXT GROUP clause, or is changed at another time.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8RPC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "S23C8RP" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT IN-FILE ASSIGN TO "S23C8RP" ORGANIZATION IS LINE SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
FD IN-FILE.
01 IN-REC PIC X(80).
WORKING-STORAGE SECTION.
01 P PIC Z9.
01 L PIC Z9.
01 AT-END PIC X VALUE "N".
01 I PIC 99.
REPORT SECTION.
RD RPT PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3 LAST DETAIL 12 FOOTING 15.
01 TYPE IS PAGE HEADING LINE 1.
   05 COLUMN 1 PIC X(4) VALUE "HEAD".
   05 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
   05 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
01 ONE TYPE IS DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X(4) VALUE "ONE".
   05 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
   05 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
01 TWO TYPE IS DETAIL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X(4) VALUE "TWO1".
      10 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
      10 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
   05 LINE PLUS 2.
      10 COLUMN 1 PIC X(4) VALUE "TWO2".
      10 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
      10 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
01 REL TYPE IS DETAIL LINE PLUS 1 NEXT GROUP PLUS 2.
   05 COLUMN 1 PIC X(4) VALUE "REL".
   05 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
   05 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
01 ABSO TYPE IS DETAIL LINE PLUS 1 NEXT GROUP 12.
   05 COLUMN 1 PIC X(4) VALUE "ABS".
   05 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
   05 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
01 RST TYPE IS DETAIL LINE PLUS 1 NEXT GROUP NEXT PAGE WITH RESET.
   05 COLUMN 1 PIC X(4) VALUE "RST".
   05 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
   05 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
01 NXT TYPE IS DETAIL LINE PLUS 1 NEXT GROUP NEXT PAGE.
   05 COLUMN 1 PIC X(4) VALUE "NXT".
   05 COLUMN 6 PIC Z9 SOURCE IS PAGE-COUNTER.
   05 COLUMN 9 PIC Z9 SOURCE IS LINE-COUNTER.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    PERFORM SHOW-COUNTERS
    GENERATE ONE
    PERFORM SHOW-COUNTERS
    GENERATE TWO
    PERFORM SHOW-COUNTERS
    GENERATE REL
    PERFORM SHOW-COUNTERS
    GENERATE ONE
    PERFORM SHOW-COUNTERS
    GENERATE ABSO
    PERFORM SHOW-COUNTERS
    GENERATE ONE
    PERFORM SHOW-COUNTERS
    GENERATE RST
    PERFORM SHOW-COUNTERS
    GENERATE ONE
    PERFORM SHOW-COUNTERS
    GENERATE NXT
    PERFORM SHOW-COUNTERS
    GENERATE ONE
    PERFORM SHOW-COUNTERS
    TERMINATE RPT
    INITIATE RPT
    PERFORM SHOW-COUNTERS
    TERMINATE RPT
    CLOSE RPT-FILE
    OPEN INPUT IN-FILE
    PERFORM UNTIL AT-END = "Y"
        READ IN-FILE
            AT END MOVE "Y" TO AT-END
            NOT AT END
                PERFORM VARYING I FROM 1 BY 1 UNTIL I > 70
                    IF IN-REC(I:4) = "HEAD" OR = "ONE " OR = "TWO1" OR = "TWO2" OR = "REL " OR = "ABS " OR = "RST "
                            OR = "NXT "
                        DISPLAY "[" IN-REC(I:10) "]"
                    END-IF
                END-PERFORM
        END-READ
    END-PERFORM
    CLOSE IN-FILE
    STOP RUN.
SHOW-COUNTERS.
    MOVE PAGE-COUNTER TO P
    MOVE LINE-COUNTER TO L
    DISPLAY "PAGE " P " LINE " L.
