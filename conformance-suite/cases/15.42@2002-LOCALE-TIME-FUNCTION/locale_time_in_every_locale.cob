      *>--- conformance-case
      *> id: locale_time_in_every_locale
      *> rules: [2002-FMT-15.42.1, 2002-AR-15.42.2-2,
      *>    2002-AR-15.42.2-3, 2002-AR-15.42.2-4,
      *>    2002-RV-15.42.3-1, 2002-RV-15.42.3-2,
      *>    2002-RV-15.42.3-3, 2014-FMT-15.49.1,
      *>    2014-AR-15.49.2-2, 2014-AR-15.49.2-3,
      *>    2014-AR-15.49.2-4, 2014-RV-15.49.3-1,
      *>    2014-RV-15.49.3-2, 2014-RV-15.49.3-3,
      *>    RV-15.53.4-3, RV-15.6-T21.47, 2014-RV-15.6-T22.43,
      *>    2002-RV-15.5-T22.37, AR-15.53.3-2, AR-15.53.3-3,
      *>    RV-15.53.4-1, RV-15.53.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.42 LOCALE-TIME, with what holds in every locale. The
      *> text of a time is the locale's own; g2002-locale-time-
      *> function shows it for three of WiseOwl COBOL's and is not
      *> portable. The harness promises that L1 and L2 write 13:45:07
      *> differently.
      *> §2002:15.42.2 AR4 - L1, L2 and LX are associated with locales
      *>   in SPECIAL-NAMES, and each use of one is accepted.
      *> §2002:15.42.3 RV2 - the value contains "hours, minutes, and
      *>   seconds of the time specified by argument-1 in the
      *>   culturally-appropriate format indicated in the locale by
      *>   locale field t_fmt": FORMAT, the two locales' texts of one
      *>   time differ; HOUR, MINUTE and SECOND, one locale's texts of
      *>   two times that differ in that part alone differ, since each
      *>   contains its time; NATIONAL, a national argument
      *>   gives the text of the same time.
      *> §2002:15.42.3 RV1 - CURRENT and NAMED: without a locale-name
      *>   the current locale is used, with one the locale named, and
      *>   another category set in between changes nothing. LX is not
      *>   available: the EC-LOCALE-MISSING condition is set to exist.
      *> §2002:15.42.3 RV3 - LENGTH: the length the LENGTH function
      *>   gives is the number of characters STRING takes from the
      *>   value, in both locales; BY THE FORMAT, the text of L3 is
      *>   longer than that of L1, as the harness promises, so the two
      *>   values have two lengths.
      *> Fails if the text leaves out the hours, the minutes or the
      *> seconds, or if every value has one length, padded with spaces.
      *> §2023:15.53.4 RV3 is RV3 of 2002 in the same words.
      *> §2002:15.42.2 AR3 - "The hours past midnight shall be 00
      *>   through 24" and "The seconds past the minutes shall be 00
      *>   through 99": 240000 and 235999 are valid and set no
      *>   condition, and 235999 does not give the text of 235998.
      *> §2002:15.42.2 AR2 - minutes 60 and letters are not valid, nor
      *>   are hours 25 (AR3), so EC-ARGUMENT-FUNCTION is set to exist
      *>   (§2002:15.2) and its declarative runs.
       >>TURN EC-LOCALE-MISSING EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTIMEALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME
           LOCALE L3 IS SUITE-LONGER-LC-TIME
           LOCALE LX IS SUITE-LOCALE-MISSING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T      PIC X(6) VALUE "134507".
       01  TN     PIC N(6) VALUE N"134507".
       01  S1     PIC X(60).
       01  S2     PIC X(60).
       01  S      PIC X(60).
       01  LEN    PIC 99.
       01  PTR    PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING
                                         EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-TIME(T L1) TO S1
           MOVE FUNCTION LOCALE-TIME(T L2) TO S2
           IF S1 NOT = S2 DISPLAY "FORMAT BY THE LOCALE"
           ELSE DISPLAY "ONE FORMAT" END-IF
           MOVE FUNCTION LOCALE-TIME("134507" L1) TO S1
           MOVE FUNCTION LOCALE-TIME("124507" L1) TO S
           IF S NOT = S1 DISPLAY "HOUR IN THE TEXT"
           ELSE DISPLAY "HOUR NOT IN THE TEXT" END-IF
           MOVE FUNCTION LOCALE-TIME("134407" L1) TO S
           IF S NOT = S1 DISPLAY "MINUTE IN THE TEXT"
           ELSE DISPLAY "MINUTE NOT IN THE TEXT" END-IF
           MOVE FUNCTION LOCALE-TIME("134506" L1) TO S
           IF S NOT = S1 DISPLAY "SECOND IN THE TEXT"
           ELSE DISPLAY "SECOND NOT IN THE TEXT" END-IF
           MOVE FUNCTION LOCALE-TIME(T L1) TO S1
           MOVE FUNCTION LOCALE-TIME(TN L1) TO S
           IF S = S1 DISPLAY "NATIONAL THE SAME"
           ELSE DISPLAY "NATIONAL WRONG" END-IF
           SET LOCALE LC_TIME TO L1
           SET LOCALE LC_COLLATE TO L2
           MOVE FUNCTION LOCALE-TIME(T) TO S
           IF S = S1 DISPLAY "CURRENT L1"
           ELSE DISPLAY "CURRENT WRONG" END-IF
           MOVE FUNCTION LOCALE-TIME(T L2) TO S
           IF S = S2 DISPLAY "NAMED L2"
           ELSE DISPLAY "NAMED WRONG" END-IF
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-TIME(T) TO S
           IF S = S2 DISPLAY "CURRENT L2"
           ELSE DISPLAY "CURRENT WRONG" END-IF
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-TIME(T L1)) TO LEN
           MOVE 1 TO PTR
           STRING FUNCTION LOCALE-TIME(T L1) DELIMITED BY SIZE
               INTO S WITH POINTER PTR
           IF PTR = LEN + 1 AND LEN > 0 DISPLAY "LENGTH L1"
           ELSE DISPLAY "LENGTH WRONG" END-IF
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-TIME(T L2)) TO LEN
           MOVE 1 TO PTR
           STRING FUNCTION LOCALE-TIME(T L2) DELIMITED BY SIZE
               INTO S WITH POINTER PTR
           IF PTR = LEN + 1 AND LEN > 0 DISPLAY "LENGTH L2"
           ELSE DISPLAY "LENGTH WRONG" END-IF
           IF FUNCTION LENGTH(FUNCTION LOCALE-TIME(T L3)) >
              FUNCTION LENGTH(FUNCTION LOCALE-TIME(T L1))
               DISPLAY "LENGTH BY THE FORMAT"
           ELSE DISPLAY "ONE LENGTH" END-IF
           DISPLAY "HOURS 24"
           MOVE FUNCTION LOCALE-TIME("240000" L1) TO S
           DISPLAY "SECONDS 99"
           MOVE FUNCTION LOCALE-TIME("235999" L1) TO S1
           MOVE FUNCTION LOCALE-TIME("235998" L1) TO S2
           IF S1 NOT = S2 DISPLAY "SECONDS IN THE TEXT"
           ELSE DISPLAY "SECONDS NOT IN THE TEXT" END-IF
           DISPLAY "HOURS 25"
           MOVE FUNCTION LOCALE-TIME("250000" L1) TO S
           DISPLAY "MINUTES 60"
           MOVE FUNCTION LOCALE-TIME("236000" L1) TO S
           DISPLAY "LETTERS"
           MOVE FUNCTION LOCALE-TIME("12AB00" L1) TO S
           DISPLAY "LOCALE MISSING"
           MOVE FUNCTION LOCALE-TIME(T LX) TO S
           DISPLAY "DONE"
           STOP RUN.
