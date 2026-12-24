*>--- conformance-case
*> id: pb4522_seconds_from_formatted_time_fraction
*> rules: [RV-15.79.4-1, 2014-RV-15.74.3-1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4522, PB4613. Fails on the fault that record is of: SECONDS-FROM-FORMATTED-TIME with fractional seconds returns
*> a wrong value that depends on the previous call.
*> §2023:15.79.4 rule 1 (2014 and 2023): the returned value is "((H * 3600) + (M * 60) + S)", where "S is the portion of
*> argument-2 corresponding to the seconds subfield of argument-1". §2023:15.3.3.2 makes the fraction digits part of that
*> subfield: a fractional-seconds time format has "at least one lowercase 's' character representing a digit in the decimal
*> fraction portion of the seconds subfield". Nothing in the rule depends on an earlier call.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4522FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-NUM PIC 9(5)V9(9) VALUE 0.
PROCEDURE DIVISION.
    COMPUTE WS-NUM = FUNCTION SECONDS-FROM-FORMATTED-TIME
        ("hh:mm:ss.s" "00:00:01.5")
    DISPLAY "F1 " WS-NUM
    COMPUTE WS-NUM = FUNCTION SECONDS-FROM-FORMATTED-TIME
        ("hh:mm:ss.ss" "00:00:01.50")
    DISPLAY "F2 " WS-NUM
    COMPUTE WS-NUM = FUNCTION SECONDS-FROM-FORMATTED-TIME
        ("hh:mm:ss.ssssss" "23:59:59.999999")
    DISPLAY "F6 " WS-NUM
    COMPUTE WS-NUM = FUNCTION SECONDS-FROM-FORMATTED-TIME
        ("hh:mm:ss.s" "00:00:01.5")
    DISPLAY "F1 " WS-NUM
    STOP RUN.
