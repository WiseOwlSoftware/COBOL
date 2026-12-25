      *>--- conformance-case
      *> id: locale_date_time_and_category_switch
      *> rules: [GR-14.6.6-8, GR-14.6.6-3, GR-14.9.39.4-25,
      *>    2014-GR-14.6.6-3, 2002-GR-14.5.6-3, FMT-14.9.39.2,
      *>    2014-FMT-14.9.35.1, 2014-GR-8.2-p8, 2002-GR-8.2-p8,
      *>    2002-GR-14.5.6-8, 2014-GR-14.6.6-8, 2002-GR-14.8.35.3-22,
      *>    2014-GR-14.9.35.3-25, GR-14.9.39.4-23,
      *>    2014-GR-14.9.35.3-23, 2002-GR-14.8.35.3-20]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 8): "For a LOCALE-DATE or LOCALE-TIME intrinsic
      *> function specifying a locale as an argument, category LC_TIME
      *> from the specified locale is used for evaluation of that
      *> function-identifier; if a locale is not specified as an
      *> argument, category LC_TIME from the current locale is used."
      *> 3): "When execution of a set-locale format SET statement
      *> switches the locale for one or more locale categories, the new
      *> locale becomes the current locale for the run unit for the
      *> switched categories; the current locale remains unchanged for
      *> categories that are not switched." The harness promises that
      *> L1 and L2 write the date 2002-12-31 and the time 13:45:07
      *> differently, which the first two lines show. The texts are the
      *> locales' and are not shown.
      *> Fails if the argument or the SET statement is ignored (CURRENT
      *> BAD or ARGUMENT BAD), or if the switch of LC_COLLATE and
      *> LC_MONETARY changes LC_TIME (OTHER CATEGORIES LEAK).
      *> The last two SET statements name two categories, LC_TIME once
      *> as the second and once as the first. A compiler that switches
      *> only the first, or only the last, leaves LC_TIME as it was.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTIME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 DCUR PIC X(40).
       01 T1 PIC X(40).
       01 T2 PIC X(40).
       01 TCUR PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE("20021231" L2) TO D2
           MOVE FUNCTION LOCALE-TIME("134507" L1) TO T1
           MOVE FUNCTION LOCALE-TIME("134507" L2) TO T2
           IF D1 NOT = D2 DISPLAY "DATES DIFFER"
           ELSE DISPLAY "DATES AGREE" END-IF
           IF T1 NOT = T2 DISPLAY "TIMES DIFFER"
           ELSE DISPLAY "TIMES AGREE" END-IF
           SET LOCALE LC_TIME TO L2
           PERFORM GET-CURRENT
           IF DCUR = D2 DISPLAY "DATE CURRENT=L2"
           ELSE DISPLAY "DATE CURRENT BAD" END-IF
           IF TCUR = T2 DISPLAY "TIME CURRENT=L2"
           ELSE DISPLAY "TIME CURRENT BAD" END-IF
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO DCUR
           MOVE FUNCTION LOCALE-TIME("134507" L1) TO TCUR
           IF DCUR = D1 AND TCUR = T1 DISPLAY "ARGUMENT WINS"
           ELSE DISPLAY "ARGUMENT BAD" END-IF
           SET LOCALE LC_COLLATE LC_MONETARY TO L1
           PERFORM GET-CURRENT
           IF DCUR = D2 AND TCUR = T2 DISPLAY "LC_TIME ONLY"
           ELSE DISPLAY "OTHER CATEGORIES LEAK" END-IF
           SET LOCALE LC_TIME TO L1
           PERFORM GET-CURRENT
           IF DCUR = D1 AND TCUR = T1 DISPLAY "CURRENT=L1"
           ELSE DISPLAY "CURRENT BAD" END-IF
           SET LOCALE LC_COLLATE LC_TIME TO L2
           PERFORM GET-CURRENT
           IF DCUR = D2 AND TCUR = T2
               DISPLAY "SECOND CATEGORY SWITCHED"
           ELSE DISPLAY "SECOND CATEGORY NOT SWITCHED" END-IF
           SET LOCALE LC_TIME LC_MONETARY TO L1
           PERFORM GET-CURRENT
           IF DCUR = D1 AND TCUR = T1
               DISPLAY "FIRST CATEGORY SWITCHED"
           ELSE DISPLAY "FIRST CATEGORY NOT SWITCHED" END-IF
           STOP RUN.
       GET-CURRENT.
           MOVE FUNCTION LOCALE-DATE("20021231") TO DCUR
           MOVE FUNCTION LOCALE-TIME("134507") TO TCUR.
