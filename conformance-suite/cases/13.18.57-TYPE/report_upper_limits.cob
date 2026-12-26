*>--- conformance-case
*> id: report_upper_limits
*> rules: [2002-GR-13.16.55.3-7, 2014-GR-13.18.57.3-7, GR-13.18.57.4-7,
*>    2014-FMT-13.18.35.1, 2002-FMT-13.16.33.1]
*> accept: {from: 2002}
*> requires: [A.4.11, A.1-159]
*> source-format: free
*>---
*> §2023:13.18.57.4 GR7, the upper limit of a report group: d) with an OR
*> PAGE control heading, of a detail "the line following the last line of
*> the lowest-level control heading that has an OR PAGE phrase"; e) of a
*> page footing "the line number obtained by adding 1 to the FOOTING
*> integer"; f) of a report footing on a page by itself "the line given by
*> the HEADING integer"; g) of another report footing "the line following
*> the last line of the page footing". The rule is GR7 of §2014:13.18.57.3
*> and §2002:13.16.55.3.
*> Each line prints the line number it is on. In R1 the heading has lines 4
*> and 5 (FIRST DETAIL is 4), the detail line 6, the first it may have
*> after that heading, the page footing line 10 (FOOTING is 9) and the
*> report footing line 11. The second detail is on a second page with the
*> same lines. The report footing of R2 is on a page by itself, on line 2,
*> HEADING.
IDENTIFICATION DIVISION.
PROGRAM-ID. UPPERLIM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "UPPERLIM.TXT".
    SELECT CHK ASSIGN TO "UPPERLIM.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORTS ARE R1 R2.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  C PIC 9 VALUE 1.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R1 CONTROL IS C PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 4 LAST DETAIL 7 FOOTING 9.
01  H TYPE CONTROL HEADING C OR PAGE.
    02  LINE PLUS 1.
        03  COLUMN 1 PIC X(3) VALUE "CH1".
        03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
    02  LINE PLUS 1.
        03  COLUMN 1 PIC X(3) VALUE "CH2".
        03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
01  D TYPE DETAIL LINE 6.
    03  COLUMN 1 PIC X(3) VALUE "DE".
    03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
01  PF1 TYPE PAGE FOOTING LINE PLUS 1.
    03  COLUMN 1 PIC X(3) VALUE "PF".
    03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
01  RF1 TYPE REPORT FOOTING LINE PLUS 1.
    03  COLUMN 1 PIC X(3) VALUE "RF".
    03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
RD  R2 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 4 LAST DETAIL 7 FOOTING 9.
01  E TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC X(3) VALUE "DE".
    03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
01  RF2 TYPE REPORT FOOTING LINE 2 NEXT PAGE.
    03  COLUMN 1 PIC X(3) VALUE "RF".
    03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
    03  COLUMN 8 PIC 9 SOURCE PAGE-COUNTER.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R1
    GENERATE D
    GENERATE D
    TERMINATE R1
    INITIATE R2
    GENERATE E
    TERMINATE R2
    CLOSE PRT
    OPEN INPUT CHK
    PERFORM UNTIL WS-EOF = "Y"
        READ CHK
            AT END MOVE "Y" TO WS-EOF
            NOT AT END PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    CLOSE CHK
    PERFORM SHOW-LINE
    STOP RUN.
TAKE-BYTE.
    IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
        PERFORM SHOW-LINE
    ELSE
        ADD 1 TO WS-I
        IF WS-I NOT > 20 MOVE CHK-REC TO WS-LINE (WS-I:1) END-IF
    END-IF.
SHOW-LINE.
    IF WS-LINE NOT = SPACES DISPLAY "[" WS-LINE "]" END-IF
    MOVE SPACES TO WS-LINE
    MOVE 0 TO WS-I.
