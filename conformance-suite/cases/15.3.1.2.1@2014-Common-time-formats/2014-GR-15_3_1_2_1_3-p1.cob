      *>--- conformance-case
      *> id: 2014-GR-15_3_1_2_1_3-p1
      *> rules: [2014-GR-15.3.1.2.1.3-p1, 2014-GR-15.3.1.2.1.3-p2, 2014-GR-15.3.1.2.5-p1,
      *>    2014-RV-15.85.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.2.1.3 p1; §2014:15.3.1.2.1.3 p2; §2014:15.3.1.2.5
      *> p1 (Common time formats). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TIMEFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       01 T PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME("hhmmss.s" 45296.5) TO T
           DISPLAY "BF1=[" T "]"
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "240000") TO R
           DISPLAY "H24=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "236000") TO R
           DISPLAY "M60=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "235959") TO R
           DISPLAY "MAX=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss" "123456")
               TO R
           DISPLAY "NOCOLON=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "240000+0100") TO R
           DISPLAY "OH24=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "236000+0100") TO R
           DISPLAY "OM60=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "123456*0100") TO R
           DISPLAY "SIGNSTAR=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "123456-0100") TO R
           DISPLAY "SIGNMINUS=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:34:56001:00") TO R
           DISPLAY "EXTZERO=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:34:56+0100") TO R
           DISPLAY "EXTNOCOLON=" R
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss+hh:mm" 3600 0) TO T
           DISPLAY "EXTZERORECV=[" T "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 3600) TO T
           DISPLAY "EXTZ=[" T "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss" 3600) TO T
           DISPLAY "EXTLOC=[" T "]"
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
               "19950215 123456") TO R
           DISPLAY "NOT-T=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "121500+2400") TO R
           DISPLAY "P-OH24=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm"
               "121500+2359") TO R
           DISPLAY "OH23=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:15:00-24:00") TO R
           DISPLAY "XOH24=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss+hh:mm"
               "12:15:00-23:60") TO R
           DISPLAY "XOM60=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss" "24:00:00")
               TO R
           DISPLAY "XH24=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ssZ"
               "23:60:00Z") TO R
           DISPLAY "XM60Z=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss" "000000") TO R
           DISPLAY "MIN=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss.s" "123456.5")
               TO R
           DISPLAY "BSEP=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss.s"
               "12:34:565") TO R
           DISPLAY "ENOSEP=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmssZ" "123456z")
               TO R
           DISPLAY "LOWZ=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
               "19950215t123456") TO R
           DISPLAY "LOWT=" R
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDDThhmmss"
               "19950215T240000") TO R
           DISPLAY "DT24=" R
           STOP RUN.
