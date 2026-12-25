*>--- conformance-case
*> id: pb8294_nonfatal_condition_in_a_source_clause
*> rules: [GR-14.9.16.4-8, GR-14.9.46.4-5, GR-7.3.25.4-6, 2014-GR-14.9.15.3-8, 2014-GR-14.9.42.3-5, 2014-GR-7.3.20.3-5, 2002-GR-14.8.15.3-8, 2002-GR-14.8.42.3-5, 2002-GR-7.2.19.3-4]
*> accept: {from: 2002}
*> requires: [A.4.11, A.4.12]
*> source-format: free
*>---
*> kb/Work PB8294. A function in a SOURCE clause is activated while a
*> GENERATE or TERMINATE statement presents the report group. The condition
*> it propagates is raised if checking for it is enabled in that statement:
*> TURN enables checking "for the procedure division statements" that follow
*> (2023:7.3.25.4 GR6, 2014:7.3.20.3 GR5, 2002:7.2.19.3 GR4), and the clause
*> is none. A USE procedure for it then runs, and "execution resumes at the
*> next report item, line, or report group, whichever follows in logical
*> order" (GENERATE 2023:14.9.16.4 GR8, 2014:14.9.15.3 GR8, 2002:14.8.15.3
*> GR8; TERMINATE 2023:14.9.46.4 GR5, 2014:14.9.42.3 GR5, 2002:14.8.42.3
*> GR5), so the second item of the line is evaluated too. In the control
*> footing the condition is also raised by the one item of the second line,
*> after which the third line follows, and by the last item of the third
*> line, after which the report footing follows. RESUME AT a
*> procedure-name transfers control there.
IDENTIFICATION DIVISION.
FUNCTION-ID. GIVES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SHOWN.
   05 SHOWN-N PIC 9.
LINKAGE SECTION.
01 N PIC 9.
01 R PIC 9.
PROCEDURE DIVISION USING N RETURNING R RAISING EC-USER-A.
P1.
    MOVE N TO SHOWN-N
    DISPLAY "value " SHOWN
    MOVE N TO R
    IF N = 1 GOBACK RAISING EXCEPTION EC-USER-A END-IF
    GOBACK.
END FUNCTION GIVES.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8294A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION GIVES.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRINTED ASSIGN TO "pb8294.rpt".
DATA DIVISION.
FILE SECTION.
FD PRINTED REPORT IS SALES.
WORKING-STORAGE SECTION.
01 PRICES.
   05 PRICE PIC 9 OCCURS 5 VALUE 5.
01 AWAY PIC X VALUE "N".
REPORT SECTION.
RD SALES CONTROL IS FINAL.
01 A-LINE TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 9 SOURCE PRICE(GIVES(1)).
   05 COLUMN 5 PIC 9 SOURCE PRICE(GIVES(2)).
01 TYPE CONTROL FOOTING FINAL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC 9 SOURCE PRICE(GIVES(1)).
      10 COLUMN 5 PIC 9 SOURCE PRICE(GIVES(3)).
   05 LINE PLUS 1.
      10 COLUMN 1 PIC 9 SOURCE PRICE(GIVES(1)).
   05 LINE PLUS 1.
      10 COLUMN 1 PIC 9 SOURCE PRICE(GIVES(4)).
      10 COLUMN 5 PIC 9 SOURCE PRICE(GIVES(1)).
01 TYPE REPORT FOOTING LINE PLUS 1.
   05 COLUMN 1 PIC 9 SOURCE PRICE(GIVES(5)).
PROCEDURE DIVISION.
DECLARATIVES.
TAKES SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-A.
TP.
    DISPLAY "procedure for " FUNCTION EXCEPTION-STATUS (1:9)
    IF AWAY = "Y" MOVE "N" TO AWAY RESUME AT ELSEWHERE END-IF.
END DECLARATIVES.
MAIN SECTION.
P1.
    OPEN OUTPUT PRINTED
    INITIATE SALES
    DISPLAY "GENERATE, checking off"
    GENERATE A-LINE.
>>TURN EC-USER-A CHECKING ON
P2.
    DISPLAY "GENERATE, checking on"
    GENERATE A-LINE
    MOVE "Y" TO AWAY
    DISPLAY "GENERATE, resumed elsewhere"
    GENERATE A-LINE
    DISPLAY "not reached".
ELSEWHERE.
    DISPLAY "TERMINATE"
    TERMINATE SALES
    CLOSE PRINTED
    DISPLAY "end"
    STOP RUN.
END PROGRAM PB8294A.
