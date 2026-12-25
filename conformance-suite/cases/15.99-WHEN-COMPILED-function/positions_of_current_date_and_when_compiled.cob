*>--- conformance-case
*> id: positions_of_current_date_and_when_compiled
*> rules: [RV-15.21.3-1, 2014-RV-15.18.2-1, 2002-RV-15.16.2-1, RV-15.99.3-1,
*>    2014-RV-15.92.2-1, 2002-RV-15.80.2-1, RV-15.6-T21.93]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The table of the character positions of CURRENT-DATE (§2023:15.21.3 RV1,
*> §2014:15.18.2 RV1, §2002:15.16.2 RV1) and the one of WHEN-COMPILED
*> (§2023:15.99.3 RV1, §2014:15.92.2 RV1, §2002:15.80.2 RV1): digits at 1 to 16
*> and 18 to 21, a month of 01 to 12, a day of 01 to 31, an hour of 00 to 23, a
*> minute of 00 to 59 and, as no LEAP-SECOND directive is written, a second of 00
*> to 59. Position 17 is -, + or 0: after - the hours of the offset are 00 to 12,
*> after + 00 to 13, its minutes 00 to 59, and after 0 all four digits are zeros.
*> Fails if a function returns another number of characters, or if a part of its
*> value stands in another place or has a value that the table does not give it.
IDENTIFICATION DIVISION.
PROGRAM-ID. DATELAY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V.
   05 V-YEAR PIC 9(4).
   05 V-MONTH PIC 9(2).
   05 V-DAY PIC 9(2).
   05 V-HOUR PIC 9(2).
   05 V-MINUTE PIC 9(2).
   05 V-SECOND PIC 9(2).
   05 V-HUNDREDTH PIC 9(2).
   05 V-SIGN PIC X.
   05 V-OFF-HOUR PIC 9(2).
   05 V-OFF-MINUTE PIC 9(2).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(FUNCTION CURRENT-DATE) TO E
    DISPLAY "CURRENT-DATE  " E
    MOVE FUNCTION CURRENT-DATE TO V
    PERFORM SHOW-LAYOUT
    MOVE FUNCTION LENGTH(FUNCTION WHEN-COMPILED) TO E
    DISPLAY "WHEN-COMPILED " E
    MOVE FUNCTION WHEN-COMPILED TO V
    PERFORM SHOW-LAYOUT
    STOP RUN.
SHOW-LAYOUT.
    IF V(1:16) IS NUMERIC AND V(18:4) IS NUMERIC
        DISPLAY "  DIGITS"
    ELSE
        DISPLAY "  NOT DIGITS"
    END-IF
    IF V-MONTH >= 1 AND V-MONTH <= 12 AND V-DAY >= 1 AND V-DAY <= 31
        DISPLAY "  DATE IN RANGE"
    ELSE
        DISPLAY "  DATE OUT OF RANGE"
    END-IF
    IF V-HOUR <= 23 AND V-MINUTE <= 59 AND V-SECOND <= 59
        DISPLAY "  TIME IN RANGE"
    ELSE
        DISPLAY "  TIME OUT OF RANGE"
    END-IF
    EVALUATE TRUE
        WHEN V-SIGN = "-" AND V-OFF-HOUR <= 12 AND V-OFF-MINUTE <= 59
        WHEN V-SIGN = "+" AND V-OFF-HOUR <= 13 AND V-OFF-MINUTE <= 59
        WHEN V-SIGN = "0" AND V-OFF-HOUR = 0 AND V-OFF-MINUTE = 0
            DISPLAY "  OFFSET IN RANGE"
        WHEN OTHER
            DISPLAY "  OFFSET OUT OF RANGE"
    END-EVALUATE.
