      *>--- conformance-case
      *> id: 2014-RV-15_50_3-1
      *> rules: [2014-RV-15.50.3-1]
      *> accept: [2014]
      *> portable: unverified
      *> requires: [2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:15.50.3 RV1 (LOCALE-TIME-FROM-SECONDS function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D072LTFS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE"
           LOCALE USA IS "en-US"
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(20).
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED-LOCALE-MISSING"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(47109 USA) TO S
           DISPLAY "US=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME-FROM-SECONDS(47109 USA)) TO N
           MOVE N TO N-E
           DISPLAY "LEN-US=" N-E
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME-FROM-SECONDS(47109 GER)) TO N
           MOVE N TO N-E
           DISPLAY "LEN-DE=" N-E
           SET LOCALE LC_TIME TO USA
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(47109) TO S
           DISPLAY "CUR=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(47109 GER) TO S
           DISPLAY "NAMED=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(47109 XX) TO S
           DISPLAY "AFTER-MISSING"
           STOP RUN.
