*>--- conformance-case
*> id: pb4524_negative_offset_under_one_hour
*> rules: [RV-15.41.4-3, RV-15.40.4-3, 2014-RV-15.37.3-3, 2014-RV-15.36.3-3,
*>    2014-GR-15.3.1.2.4.1-p5, GR-15.3.3.6.1-p5]
*> accept: {from: 2014}
*> source-format: free
*>---
*> kb/Work PB4524, PB4613. Fails on the fault that record is of: FORMATTED-TIME / FORMATTED-DATETIME: a negative offset under
*> one hour is written with a plus sign.
*> §2023:15.41.4 rule 3 (2014 and 2023): "the offset in argument-3 is reflected directly in the offset portion of the
*> returned value"; §2023:15.40.4 rule 3 says the same of FORMATTED-DATETIME: "the offset in argument-4 is reflected directly
*> in the offset portion of the returned value". §2023:15.3.3.6.1 gives the sign position its meaning: a plus sign means the
*> time is adjusted downward to give UTC, and "A minus sign to indicate that the common time portion of the data is adjusted
*> upward by the offset values to represent UTC". An offset of -45 minutes is therefore written with a minus sign.
*> An offset of -60 or below is written correctly (`-01:00`, and `-01:45` for -105); -1 gives `+00:01`.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4524FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-OFF PIC S9(4) VALUE -45.
PROCEDURE DIVISION.
    DISPLAY "A [" FUNCTION FORMATTED-TIME
        ("hh:mm:ss+hh:mm" 3600 WS-OFF) "]"
    DISPLAY "B [" FUNCTION FORMATTED-TIME
        ("hhmmss+hhmm" 3600 WS-OFF) "]"
    DISPLAY "C [" FUNCTION FORMATTED-DATETIME
        ("YYYYMMDDThhmmss+hhmm" 1 3600 WS-OFF) "]"
    STOP RUN.
