      *>--- conformance-case
      *> id: 2014-RV-15_89_3-1
      *> rules: [2014-RV-15.89.3-1, 2014-RV-15.89.3-2,
      *>    2014-RV-15.6-T22.83, 2014-FMT-15.89.1, 2014-AR-15.89.2-1,
      *>    2014-RV-15.89-T1.2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.89.3 RV1; §2014:15.89.3 RV2 (TRIM function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRIMLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8) VALUE "  A B   ".
       01 N PIC N(8) VALUE N"  A B   ".
       01 R PIC X(10).
       01 RN PIC N(10).
       01 L PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(X LEADING)) TO L
           DISPLAY "LEAD-LEN=" L
           STRING FUNCTION TRIM(X LEADING) "|" DELIMITED BY SIZE
               INTO R
           DISPLAY "LEAD=[" R "]"
           MOVE FUNCTION LENGTH(FUNCTION TRIM(N LEADING)) TO L
           DISPLAY "NLEAD-LEN=" L
           MOVE FUNCTION LENGTH(FUNCTION TRIM(X TRAILING)) TO L
           DISPLAY "TRAIL-LEN=" L
           MOVE SPACES TO R
           STRING FUNCTION TRIM(X TRAILING) "|" DELIMITED BY SIZE
               INTO R
           DISPLAY "TRAIL=[" R "]"
           MOVE FUNCTION LENGTH(FUNCTION TRIM(N TRAILING)) TO L
           DISPLAY "NTRAIL-LEN=" L
           MOVE FUNCTION LENGTH(FUNCTION TRIM(X)) TO L
           DISPLAY "BOTH-LEN=" L
           STOP RUN.
