*>--- conformance-case
*> id: suite14_datetime_formats
*> rules: [GR-15.3.3.6.1-1, GR-15.3.3.6.1-2, GR-15.3.3.6.1-3,
*>    AR-15.39.3-2, RV-15.39.4-1, AR-15.40.3-2, AR-15.41.3-2,
*>    AR-15.41.3-6, FMT-15.41.2,
*>    GR-15.5.1-p1, GR-15.3.1.1-p1, GR-15.3.1.1-p2, GR-15.3.2-p2,
*>    GR-15.3.3.4-p1, GR-15.3.3.6.2-p1, GR-15.3.3.6.1-p5,
*>    GR-15.3.1.1-p3, GR-15.3.1.2-p1, GR-15.3.1.2-p2,
*>    GR-15.3.1.4-p1, GR-15.3.1.4-p2, GR-15.3.1.6-p1,
*>    GR-15.3.1.6-p2, GR-15.3.2-p1, GR-15.3.3.1-p1, GR-15.3.3.1-p2,
*>    GR-15.3.3.5-p1, GR-15.3.3.6-p1, GR-15.3.3.6.1-p1,
*>    GR-15.3.3.6.1-p2, GR-15.3.3.6.1-p6, GR-15.3.1.7-p4,
*>    GR-15.3.3.6.2-p2, GR-15.3.3.6.2-p4, GR-15.3.3.7-p2,
*>    GR-15.5.2-p1, GR-15.3.3.6.2-p3, GR-15.3.3.7-p4,
*>    2014-GR-15.3.1.1-p1, 2014-GR-15.3.1.1.1-p1,
*>    2014-GR-15.3.1.1.1-p2, 2014-GR-15.3.1.1.3-p1,
*>    2014-GR-15.3.1.1.3-p2, 2014-GR-15.3.1.1.5-p1,
*>    2014-GR-15.3.1.1.5-p2, 2014-GR-15.3.1.1.6-p4,
*>    2014-GR-15.3.1.2-p1, 2014-GR-15.3.1.2.1.1-p1,
*>    2014-GR-15.3.1.2.1.1-p2, 2014-GR-15.3.1.2.2-p1,
*>    2014-GR-15.3.1.2.3-p1, 2014-GR-15.3.1.2.4-p1,
*>    2014-GR-15.3.1.2.4.1-p1, 2014-GR-15.3.1.2.4.1-p2,
*>    2014-GR-15.3.1.2.4.1-p6, 2014-GR-15.3.1.2.5-p2,
*>    2014-GR-15.3.1.2.5-p3, 2014-GR-15.3.1.2.5-p4,
*>    2014-GR-15.3.1.3-p2, 2014-GR-15.5.1-p1,
*>    2014-GR-15.3.1.2.4.1-1, 2014-GR-15.3.1.2.4.1-2,
*>    2014-AR-15.35.2-2, 2014-RV-15.35.3-1, 2014-AR-15.37.2-6,
*>    2014-GR-15.3.1.3-p1, 2014-GR-15.3.1.3-p4, 2014-AR-15.37.2-2,
*>    GR-15.3.3.7-p1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> The date, time and combined date-and-time formats of
      *> §2014:15.3.1, each with the value FORMATTED-DATE, FORMATTED-TIME
      *> or FORMATTED-DATETIME returns for it.
      *> Integer date 100000 is 1874-10-16, day 289 of 1874, the Friday
      *> of week 42; 3600 seconds are 01:00:00. An omitted offset is 0;
      *> 1439 minutes are 23:59.
      *> §2014:15.3.1.3: "A basic combined date and time format consists
      *> of a basic date format followed by an uppercase 'T' character
      *> followed by a basic time format", and the T "appears in the
      *> data associated with the format": the lines DT-B and DT-E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DTFM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(22).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 100000) TO T
           DISPLAY "CAL-B=" T
           MOVE FUNCTION FORMATTED-DATE("YYYY-MM-DD" 100000) TO T
           DISPLAY "CAL-E=" T
           MOVE FUNCTION FORMATTED-DATE("YYYYDDD" 100000) TO T
           DISPLAY "ORD-B=" T
           MOVE FUNCTION FORMATTED-DATE("YYYY-DDD" 100000) TO T
           DISPLAY "ORD-E=" T
           MOVE FUNCTION FORMATTED-DATE("YYYYWwwD" 100000) TO T
           DISPLAY "WK-B=" T
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D" 100000) TO T
           DISPLAY "WK-E=" T
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 3600) TO T
           DISPLAY "T-B=" T
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss.ss" 3600) TO T
           DISPLAY "T-EF=" T
           MOVE FUNCTION FORMATTED-TIME("hhmmssZ" 3600) TO T
           DISPLAY "T-UTC=" T
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss+hh:mm" 3600 60) TO T
           DISPLAY "T-OFF=" T
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" 100000 3600) TO T
           DISPLAY "DT-B=" T
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss" 100000 3600) TO T
           DISPLAY "DT-E=" T
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 3600) TO T
           DISPLAY "OMIT-OFF=" T
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" 100000 3600) TO T
           DISPLAY "OMIT-DT-UTC=" T
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 3600 1439) TO T
           DISPLAY "OFF-MAX=" T
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 3600 -1439) TO T
           DISPLAY "OFF-MIN=" T
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86399) TO T
           DISPLAY "SEC-MAX=" T
           STOP RUN.
