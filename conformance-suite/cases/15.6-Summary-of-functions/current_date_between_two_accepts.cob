*>--- conformance-case
*> id: current_date_between_two_accepts
*> rules: [2002-RV-15.5-T22.11, 2014-RV-15.6-T22.12, RV-15.6-T21.15]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6 and §2002:15.5): CURRENT-
*> DATE is "Current date and time and local time differential".
*> ACCEPT FROM DATE YYYYMMDD and FROM TIME give the system's date and time
*> of day before and after the function is evaluated, taken again until
*> both fall on one day. The date of the function is that day, and its time
*> to the hundredth of a second lies between the two. The differential is a
*> sign and four digits, at most 13 hours and 59 minutes, or 0 and 0000
*> (§2023:15.21.3 RV1, §2002:15.16.2 RV1).
*> A compiler that returns the date or the time of the compilation, the
*> time of another zone, or spaces for the differential prints another
*> line.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABCUR02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C.
    05 C-DATE PIC 9(8).
    05 C-TIME PIC 9(8).
    05 C-SIGN PIC X.
    05 C-HOURS PIC 9(2).
    05 C-MINUTES PIC 9(2).
01 D1 PIC 9(8).
01 D2 PIC 9(8).
01 T1 PIC 9(8).
01 T2 PIC 9(8).
PROCEDURE DIVISION.
MAIN-P.
    PERFORM WITH TEST AFTER UNTIL D1 = D2
        ACCEPT D1 FROM DATE YYYYMMDD
        ACCEPT T1 FROM TIME
        MOVE FUNCTION CURRENT-DATE TO C
        ACCEPT T2 FROM TIME
        ACCEPT D2 FROM DATE YYYYMMDD
    END-PERFORM
    IF C-DATE = D1 DISPLAY "THE DATE"
    ELSE DISPLAY "ANOTHER DATE " C END-IF
    IF C-TIME NOT < T1 AND C-TIME NOT > T2 DISPLAY "THE TIME"
    ELSE DISPLAY "ANOTHER TIME " C END-IF
    IF C (18:4) IS NOT NUMERIC
        DISPLAY "NO DIFFERENTIAL " C
    ELSE
        IF ((C-SIGN = "+" OR "-") AND C-HOURS < 14 AND C-MINUTES < 60)
            OR (C-SIGN = "0" AND C-HOURS = 0 AND C-MINUTES = 0)
            DISPLAY "A DIFFERENTIAL"
        ELSE
            DISPLAY "ANOTHER DIFFERENTIAL " C
        END-IF
    END-IF
    STOP RUN.
