      *>--- conformance-case
      *> id: 2014-GR-15_3_1_2_1_3-p1
      *> rules: [2014-GR-15.3.1.2.1.3-p1, 2014-GR-15.3.1.2.1.3-p2, 2014-GR-15.3.1.2.5-p1,
      *>    2014-RV-15.85.3-1, 2014-RV-15.6-T22.79,
      *>    2014-GR-15.3.1.2.1.2-p2, 2014-GR-15.3.1.2.1.2-p1,
      *>    2014-GR-15.3.1.3-p4, 2014-GR-15.3.1.2.3-p1,
      *>    GR-15.3.3.2-p1, GR-15.3.3.2-p2, GR-15.3.3.5-p1,
      *>    RV-15.92.4-1, GR-15.3.3.3-p2, 2014-GR-7.3.15.3-7,
      *>    GR-7.3.17.4-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.2.1.3 p1; §2014:15.3.1.2.1.3 p2; §2014:15.3.1.2.5
      *> p1 (Common time formats). An output test: the program must
      *> translate and run and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TIMEFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       01 T PIC X(20).
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME("hhmmss.s" 45296.5) TO T
           DISPLAY "BF1=[" T "]"
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "240000") TO R
           MOVE R TO R-E
           DISPLAY "H24=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "236000") TO R
           MOVE R TO R-E
           DISPLAY "M60=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "235959") TO R
           MOVE R TO R-E
           DISPLAY "MAX=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss" "123456")
               TO R
           MOVE R TO R-E
           DISPLAY "NOCOLON=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "240000+0100") TO R
           MOVE R TO R-E
           DISPLAY "OH24=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "236000+0100") TO R
           MOVE R TO R-E
           DISPLAY "OM60=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "123456*0100") TO R
           MOVE R TO R-E
           DISPLAY "SIGNSTAR=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "123456-0100") TO R
           MOVE R TO R-E
           DISPLAY "SIGNMINUS=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:34:56001:00") TO R
           MOVE R TO R-E
           DISPLAY "EXTZERO=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:34:56+0100") TO R
           MOVE R TO R-E
           DISPLAY "EXTNOCOLON=" R-E
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss+hh:mm" 3600 0) TO T
           DISPLAY "EXTZERORECV=[" T "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 3600) TO T
           DISPLAY "EXTZ=[" T "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss" 3600) TO T
           DISPLAY "EXTLOC=[" T "]"
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
               "19950215 123456") TO R
           MOVE R TO R-E
           DISPLAY "NOT-T=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "121500+2400") TO R
           MOVE R TO R-E
           DISPLAY "P-OH24=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "121500+2359") TO R
           MOVE R TO R-E
           DISPLAY "OH23=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:15:00-24:00") TO R
           MOVE R TO R-E
           DISPLAY "XOH24=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:15:00-23:60") TO R
           MOVE R TO R-E
           DISPLAY "XOM60=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss" "24:00:00")
               TO R
           MOVE R TO R-E
           DISPLAY "XH24=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ssZ"
               "23:60:00Z") TO R
           MOVE R TO R-E
           DISPLAY "XM60Z=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "000000") TO R
           MOVE R TO R-E
           DISPLAY "MIN=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss.s" "123456.5")
               TO R
           MOVE R TO R-E
           DISPLAY "BSEP=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss.s"
               "12:34:565") TO R
           MOVE R TO R-E
           DISPLAY "ENOSEP=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmssZ" "123456z")
               TO R
           MOVE R TO R-E
           DISPLAY "LOWZ=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
               "19950215t123456") TO R
           MOVE R TO R-E
           DISPLAY "LOWT=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
               "19950215T240000") TO R
           MOVE R TO R-E
           DISPLAY "DT24=" R-E
           STOP RUN.
