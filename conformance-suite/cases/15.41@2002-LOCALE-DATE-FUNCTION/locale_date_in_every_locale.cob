      *>--- conformance-case
      *> id: locale_date_in_every_locale
      *> rules: [2002-FMT-15.41.1, 2002-AR-15.41.2-3,
      *>    2002-RV-15.41.3-1, 2002-RV-15.41.3-2,
      *>    2002-RV-15.41.3-3, 2014-FMT-15.48.1,
      *>    2014-AR-15.48.2-3, 2014-RV-15.48.3-1,
      *>    2014-RV-15.48.3-2, 2014-RV-15.48.3-3,
      *>    RV-15.52.4-2, RV-15.52.4-3, RV-15.6-T21.46,
      *>    2014-RV-15.6-T22.42, 2002-RV-15.5-T22.36, RV-15.52.4-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.41 LOCALE-DATE, with what holds in every locale. The
      *> text of a date is the locale's own; g2002-locale-date-
      *> function shows it for three of WiseOwl COBOL's and is not
      *> portable. The harness promises that L1 and L2 write
      *> 2002-12-31 differently.
      *> §2002:15.41.2 AR3 - L1, L2 and LX are associated with locales
      *>   in SPECIAL-NAMES, and each use of one is accepted.
      *> §2002:15.41.3 RV2 - the value contains "the date specified by
      *>   argument-1 in the appropriate date format as indicated in
      *>   the locale by locale field d_fmt": FORMAT, the two locales'
      *>   texts of one date differ; YEAR, MONTH and DAY, one locale's
      *>   texts of two dates that differ in that part alone differ,
      *>   since each contains its date; NATIONAL, a
      *>   national argument gives the text of the same date.
      *> §2002:15.41.3 RV1 - CURRENT and NAMED: without a locale-name
      *>   the current locale is used, with one the locale named, and
      *>   another category set in between changes nothing. LX is not
      *>   available: "the EC-LOCALE-MISSING exception condition is
      *>   set to exist", the declarative runs, and RESUME goes on
      *>   with the next statement.
      *> §2002:15.41.3 RV3 - "The length of the returned value depends
      *>   on the format indicated in the locale": LENGTH, the length
      *>   the LENGTH function gives is the number of characters STRING
      *>   takes from the value, in both locales; BY THE FORMAT, the
      *>   text of L3 is longer than that of L1, as the harness
      *>   promises, so the two values have two lengths.
      *> Fails if the text leaves out the year, the month or the day,
      *> or if every value has one length, padded with spaces.
      *> §2023:15.52.4 RV2 and RV3 are RV2 and RV3 of 2002 in the same
      *> words.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LDATEALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME
           LOCALE L3 IS SUITE-LONGER-LC-TIME
           LOCALE LX IS SUITE-LOCALE-MISSING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D      PIC X(8) VALUE "20021231".
       01  DN     PIC N(8) VALUE N"20021231".
       01  S1     PIC X(60).
       01  S2     PIC X(60).
       01  S      PIC X(60).
       01  LEN    PIC 99.
       01  PTR    PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE(D L1) TO S1
           MOVE FUNCTION LOCALE-DATE(D L2) TO S2
           IF S1 NOT = S2 DISPLAY "FORMAT BY THE LOCALE"
           ELSE DISPLAY "ONE FORMAT" END-IF
           MOVE FUNCTION LOCALE-DATE("20021130" L1) TO S1
           MOVE FUNCTION LOCALE-DATE("20011130" L1) TO S
           IF S NOT = S1 DISPLAY "YEAR IN THE TEXT"
           ELSE DISPLAY "YEAR NOT IN THE TEXT" END-IF
           MOVE FUNCTION LOCALE-DATE("20021030" L1) TO S
           IF S NOT = S1 DISPLAY "MONTH IN THE TEXT"
           ELSE DISPLAY "MONTH NOT IN THE TEXT" END-IF
           MOVE FUNCTION LOCALE-DATE("20021129" L1) TO S
           IF S NOT = S1 DISPLAY "DAY IN THE TEXT"
           ELSE DISPLAY "DAY NOT IN THE TEXT" END-IF
           MOVE FUNCTION LOCALE-DATE(D L1) TO S1
           MOVE FUNCTION LOCALE-DATE(DN L1) TO S
           IF S = S1 DISPLAY "NATIONAL THE SAME"
           ELSE DISPLAY "NATIONAL WRONG" END-IF
           SET LOCALE LC_TIME TO L1
           SET LOCALE LC_COLLATE TO L2
           MOVE FUNCTION LOCALE-DATE(D) TO S
           IF S = S1 DISPLAY "CURRENT L1"
           ELSE DISPLAY "CURRENT WRONG" END-IF
           MOVE FUNCTION LOCALE-DATE(D L2) TO S
           IF S = S2 DISPLAY "NAMED L2"
           ELSE DISPLAY "NAMED WRONG" END-IF
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE(D) TO S
           IF S = S2 DISPLAY "CURRENT L2"
           ELSE DISPLAY "CURRENT WRONG" END-IF
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-DATE(D L1)) TO LEN
           MOVE 1 TO PTR
           STRING FUNCTION LOCALE-DATE(D L1) DELIMITED BY SIZE
               INTO S WITH POINTER PTR
           IF PTR = LEN + 1 AND LEN > 0 DISPLAY "LENGTH L1"
           ELSE DISPLAY "LENGTH WRONG" END-IF
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-DATE(D L2)) TO LEN
           MOVE 1 TO PTR
           STRING FUNCTION LOCALE-DATE(D L2) DELIMITED BY SIZE
               INTO S WITH POINTER PTR
           IF PTR = LEN + 1 AND LEN > 0 DISPLAY "LENGTH L2"
           ELSE DISPLAY "LENGTH WRONG" END-IF
           IF FUNCTION LENGTH(FUNCTION LOCALE-DATE(D L3)) >
              FUNCTION LENGTH(FUNCTION LOCALE-DATE(D L1))
               DISPLAY "LENGTH BY THE FORMAT"
           ELSE DISPLAY "ONE LENGTH" END-IF
           DISPLAY "BEFORE-MISSING"
           MOVE FUNCTION LOCALE-DATE(D LX) TO S
           DISPLAY "AFTER-MISSING"
           STOP RUN.
