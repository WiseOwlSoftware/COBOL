*>--- conformance-case
*> id: formatted_time_utc_offset_with_minutes
*> rules: [RV-15.41.4-2, 2014-RV-15.37.3-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:15.41.4 RV2 and §2014:15.37.3 RV2: "If the format in argument-1 indicates that the returned value is to be
*> expressed in UTC, the time portion of the returned value reflects the adjustment of the value in argument-2 by the
*> offset in argument-3." Argument-3 is in minutes (§2023:15.41.3 AR4), and a positive offset is subtracted
*> (§2023:15.3.3.6.1, "adjusted downward by the offset values to represent UTC").
*> 45296 seconds are 12:34:56, and 345 minutes are 5 hours and 45 minutes: 12:34:56 less 05:45 is 06:49:56, and 12:34:56
*> plus 05:45 is 18:19:56.
*> A compiler that adjusts the hours alone returns 07:34:56Z and 17:34:56Z.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2FT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(9).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 45296 345) TO T
    DISPLAY "AHEAD OF UTC [" T "]"
    MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 45296 -345) TO T
    DISPLAY "BEHIND UTC [" T "]"
    STOP RUN.
