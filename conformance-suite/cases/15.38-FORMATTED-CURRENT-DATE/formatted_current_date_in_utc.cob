*>--- conformance-case
*> id: formatted_current_date_in_utc
*> rules: [2014-RV-15.34.3-1, RV-15.38.4-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2014:15.34.3 RV1 and §2023:15.38.4 RV1: the value represents "the current
*> date and time" and "is formatted according to the format in argument-1".
*> A UTC format gives the time in UTC, an offset format the local time and its
*> offset, which a plus sign says is to be taken away "to represent UTC"
*> (§2014:15.3.1.2.4.1, §2023:15.3.3.6.1). So the first value is the second
*> less its offset, and the second is taken no earlier. The least step of an
*> offset in use is 15 minutes, so ten minutes tell the two times apart.
*> Fails, where the local time is not UTC, if the local time gets the Z.
IDENTIFICATION DIVISION.
PROGRAM-ID. FCDUTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(16).
01 L PIC X(20).
01 D8 PIC X(8).
01 T6 PIC X(6).
01 HH PIC 99.
01 MM PIC 99.
01 W-SECS PIC S9(12).
01 L-SECS PIC S9(12).
01 OFS PIC S9(6).
01 DIF PIC S9(12).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FORMATTED-CURRENT-DATE("YYYYMMDDThhmmssZ") TO W
    MOVE FUNCTION FORMATTED-CURRENT-DATE("YYYYMMDDThhmmss+hhmm") TO L
    DISPLAY "LAST CHARACTER " W (16:1)
    MOVE W (1:8) TO D8
    MOVE W (10:6) TO T6
    COMPUTE W-SECS = 86400 * FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D8)
        + FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss" T6)
    MOVE L (1:8) TO D8
    MOVE L (10:6) TO T6
    COMPUTE L-SECS = 86400 * FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D8)
        + FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss" T6)
    MOVE L (17:2) TO HH
    MOVE L (19:2) TO MM
    COMPUTE OFS = HH * 3600 + MM * 60
    IF L (16:1) = "-" COMPUTE OFS = 0 - OFS END-IF
    COMPUTE DIF = L-SECS - OFS - W-SECS
    IF DIF >= 0 AND DIF < 600
        DISPLAY "UTC"
    ELSE
        DISPLAY "NOT UTC"
    END-IF
    STOP RUN.
