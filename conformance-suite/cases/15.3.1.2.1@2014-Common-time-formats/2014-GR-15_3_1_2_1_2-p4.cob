      *>--- conformance-case
      *> id: 2014-GR-15_3_1_2_1_2-p4
      *> rules: [2014-GR-15.3.1.2.1.2-p4, 2014-FMT-15.37.1,
      *>    2014-RV-15.74.3-1, GR-15.3.3.2-p4, 2014-GR-15.3.1.2.1.2-p5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.2.1.2 p4 (Common time formats). An output test:
      *> the program must translate and run and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       01 S PIC 9(5),99.
       01 T PIC X(30).
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss,ss" 45296,5) TO T
           DISPLAY "EXT=[" FUNCTION TRIM(T) "]"
           MOVE FUNCTION FORMATTED-TIME("hhmmss,ss" 45296,5) TO T
           DISPLAY "BAS=[" FUNCTION TRIM(T) "]"
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss,s"
               "12:34:56.5") TO R
           MOVE R TO R-E
           DISPLAY "PERIODDATA=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss,s" "1234565")
               TO R
           MOVE R TO R-E
           DISPLAY "B-OK=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hhmmss,s" "123456,5")
               TO R
           MOVE R TO R-E
           DISPLAY "B-SEPDATA=" R-E
           MOVE FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss,s"
               "12:34:56,5") TO R
           MOVE R TO R-E
           DISPLAY "E-OK=" R-E
           MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "hh:mm:ss,ss" "12:34:56,50") TO S
           DISPLAY "SFT=" S
           MOVE FUNCTION FORMATTED-DATETIME(
               "YYYY-MM-DDThh:mm:ss,s+hh:mm" 143951 45296,5 60) TO T
           DISPLAY "DT=" T
           MOVE FUNCTION FORMATTED-CURRENT-DATE(
               "YYYY-MM-DDThh:mm:ss,s") TO T
           DISPLAY "CUR=" T(20:1)
           CALL "P1C"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss,s" 45296,5) TO T
           DISPLAY "CONTAINED=" T
           EXIT PROGRAM.
       END PROGRAM P1C.
       END PROGRAM P1.
