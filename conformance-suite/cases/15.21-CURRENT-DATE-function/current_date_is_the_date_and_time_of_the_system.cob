*>--- conformance-case
*> id: current_date_is_the_date_and_time_of_the_system
*> rules: [RV-15.21.1-p1, FMT-15.21.2, 2014-RV-15.18-p1,
*>    2002-RV-15.16-p1, 2002-SR-8.4.2.2.2-4, SR-8.4.3.2.3-6,
*>    2014-SR-8.4.2.2.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.21.1: "a 21-character alphanumeric value that represents
*> the calendar date, time of day, and local time differential factor
*> provided by the system". The function has no argument.
*> LENGTH: 21. The value is alphanumeric: NATIONAL-OF takes it, and it
*> is reference modified.
*> DATE and TIME: the first eight characters are the date that ACCEPT
*> FROM DATE YYYYMMDD gives just before or just after, and where these
*> two are one day the next six lie between the two values of ACCEPT
*> FROM TIME (§2023:14.9.1).
*> OFFSET (§2023:15.21.3): position 17 is -, + or 0, and four digits
*> follow, the last two below 60; after 0 they are zeros.
*> Fails if the value has another length, is constant, or lacks the
*> offset.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURDATE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D1 PIC 9(8).
01 D2 PIC 9(8).
01 T1 PIC 9(8).
01 T2 PIC 9(8).
01 V.
  05 V-DATE PIC 9(8).
  05 V-TIME PIC 9(6).
  05 V-HUND PIC 9(2).
  05 V-SIGN PIC X.
  05 V-OFF.
    10 V-OH PIC 9(2).
    10 V-OM PIC 9(2).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    ACCEPT D1 FROM DATE YYYYMMDD
    ACCEPT T1 FROM TIME
    MOVE FUNCTION CURRENT-DATE TO V
    ACCEPT T2 FROM TIME
    ACCEPT D2 FROM DATE YYYYMMDD
    MOVE FUNCTION LENGTH(FUNCTION CURRENT-DATE) TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF(FUNCTION CURRENT-DATE))
        TO E
    DISPLAY "NATIONAL " E
    IF FUNCTION CURRENT-DATE (1:2) = V (1:2)
        DISPLAY "MODIFIED OK"
    ELSE DISPLAY "MODIFIED WRONG" END-IF
    IF V-DATE = D1 OR V-DATE = D2 DISPLAY "DATE OK"
    ELSE DISPLAY "DATE WRONG" END-IF
    IF V-TIME IS NOT NUMERIC OR V-HUND IS NOT NUMERIC
        DISPLAY "TIME WRONG"
    ELSE IF D1 = D2 AND (V-TIME < FUNCTION INTEGER(T1 / 100)
            OR V-TIME > FUNCTION INTEGER(T2 / 100))
        DISPLAY "TIME WRONG"
    ELSE DISPLAY "TIME OK" END-IF END-IF
    IF V-OFF IS NOT NUMERIC DISPLAY "OFFSET WRONG"
    ELSE IF ((V-SIGN = "+" OR "-") AND V-OM < 60)
            OR (V-SIGN = "0" AND V-OFF = "0000")
        DISPLAY "OFFSET OK"
    ELSE DISPLAY "OFFSET WRONG" END-IF END-IF
    STOP RUN.
