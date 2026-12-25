*>--- conformance-case
*> id: formatted_date_and_time_argument_classes
*> rules: [AR-15.39.3-1, AR-15.48.3-3, AR-15.79.3-3, GR-15.3.3.7-p1, RV-15.6-T21.86,
*>    2014-GR-15.3.1.3-p1, 2014-AR-15.44.2-3, 2014-AR-15.74.2-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:15.39.3 AR1: the format is an alphanumeric or a national
*> literal. §2023:15.48.3 AR3 and §2023:15.79.3 AR3: the value has the
*> type of the format; both types are given.
*> 143951 is February 15, 1995: 394 years of 365 days and 95 leap days
*> are 143905 days, 45 days more end February 14, and integer date 1 is
*> January 1, 1601. It is day 046 of the year and Wednesday, day 3, of
*> week 07. 45296 seconds are 12:34:56.
*> §2023:15.3.3.7: "A basic combined date and time format consists of a
*> basic date format followed by an uppercase 'T' character followed by
*> a basic time format". The three basic dates and four basic times are
*> combined (COMB lines): the offset of 300 minutes is +0500, and Z is
*> the time less the offset, 07:34:56. "The decimal separator does not
*> appear in the data associated with a basic common time format with
*> fractional seconds representation" (§2023:15.3.3.2), so 45296.789
*> seconds are 123456789. A value conforms with the T in its place, and
*> not with a space or a lowercase t there: position 9 is in error.
*> Fails if a type or a combination is refused, or if the T is not part
*> of the format.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTCLASS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XD PIC X(8) VALUE "19950215".
01 ND PIC N(8) VALUE N"19950215".
01 XT PIC X(6) VALUE "123456".
01 NT PIC N(6) VALUE N"123456".
01 R PIC X(30).
01 E PIC Z(6)9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FORMATTED-DATE("YYYY-MM-DD" 143951) TO R
    DISPLAY "DATE " R
    MOVE FUNCTION DISPLAY-OF(
        FUNCTION FORMATTED-DATE(N"YYYYMMDD" 143951)) TO R
    DISPLAY "DATE " R
    MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" XD) TO E
    DISPLAY "INT  " E
    MOVE FUNCTION INTEGER-OF-FORMATTED-DATE(N"YYYYMMDD" ND) TO E
    DISPLAY "INT  " E
    COMPUTE E = FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss" XT)
    DISPLAY "SEC  " E
    COMPUTE E = FUNCTION SECONDS-FROM-FORMATTED-TIME(N"hhmmss" NT)
    DISPLAY "SEC  " E
    MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss"
        143951 45296) TO R
    DISPLAY "COMB " R
    MOVE FUNCTION FORMATTED-DATETIME("YYYYDDDThhmmss"
        143951 45296) TO R
    DISPLAY "COMB " R
    MOVE FUNCTION FORMATTED-DATETIME("YYYYWwwDThhmmss"
        143951 45296) TO R
    DISPLAY "COMB " R
    MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss.sss+hhmm"
        143951 45296.789 300) TO R
    DISPLAY "COMB " R
    MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ"
        143951 45296 300) TO R
    DISPLAY "COMB " R
    MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
        "19950215T123456") TO E
    DISPLAY "TEST " E
    MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
        "19950215 123456") TO E
    DISPLAY "TEST " E
    MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
        "19950215t123456") TO E
    DISPLAY "TEST " E
    STOP RUN.
