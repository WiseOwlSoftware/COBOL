*>--- conformance-case
*> id: current_date_is_the_clock_of_formatted_current_date
*> rules: [2002-RV-15.5-T22.11, 2014-RV-15.6-T22.12, RV-15.6-T21.15,
*>    2014-RV-15.18-p1, RV-15.21.1-p1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6): CURRENT-DATE is
*> "Current date and time and local time differential".
*> The date and the time are those of FORMATTED-CURRENT-DATE, "provided by
*> the system on which the function is evaluated" (§2023:15.38.4 RV1),
*> taken again until both fall in one second. Its format has an offset,
*> which is the differential of positions 17 to 21; a system without one
*> returns 0 and 0000 there (§2023:15.21.3 RV1). The date of the ACCEPT
*> statement is the same clock's. A compiler that gives the time of another
*> zone, a date alone, or no differential shows another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABCUR14.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC X(21).
01 F PIC X(20).
01 D PIC 9(8).
01 DX REDEFINES D PIC X(8).
01 N PIC 9(4) VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM WITH TEST AFTER
        UNTIL (C (1:8) = F (1:8) AND C (9:6) = F (10:6) AND C (1:8) = DX)
            OR N = 1000
        ADD 1 TO N
        MOVE FUNCTION CURRENT-DATE TO C
        MOVE FUNCTION FORMATTED-CURRENT-DATE("YYYYMMDDThhmmss+hhmm") TO F
        ACCEPT D FROM DATE YYYYMMDD
    END-PERFORM
    IF C (1:8) = F (1:8) AND C (1:8) = DX DISPLAY "THE DATE"
    ELSE DISPLAY "ANOTHER DATE " C " " F END-IF
    IF C (9:6) = F (10:6) DISPLAY "THE TIME"
    ELSE DISPLAY "ANOTHER TIME " C " " F END-IF
    IF C (17:5) = F (16:5) OR C (17:5) = "00000" DISPLAY "THE DIFFERENTIAL"
    ELSE DISPLAY "ANOTHER DIFFERENTIAL " C " " F END-IF
    STOP RUN.
