      *>--- conformance-case
      *> id: 2002-GR-14_5_6-8-2
      *> rules: [2002-GR-14.5.6-8, 2014-GR-14.6.6-8, 2014-GR-8.2-T1.6,
      *>    2014-GR-8.2-p3, 2002-GR-8.2-p3, 2002-GR-8.2-T1.6]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR8: "For a LOCALE-DATE or LOCALE-TIME intrinsic
      *> function specifying a locale as an argument, category LC_TIME
      *> from the specified locale is used for evaluation of that
      *> function-identifier; if a locale is not specified as an
      *> argument, category LC_TIME from the current locale is used."
      *> The harness promises that L1 and L2 write the date 2002-12-31
      *> and the time 13:45:07 differently, which the first two lines
      *> show. The texts are the locales' and are not shown.
      *> With LC_TIME of L2 current, the functions without a locale
      *> give L2's texts, and with L1 as the argument L1's. Setting
      *> LC_COLLATE and LC_MONETARY to L1 changes neither; setting
      *> LC_TIME to L1 does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR8DRAFT.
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
           STOP RUN.
       GET-CURRENT.
           MOVE FUNCTION LOCALE-DATE("20021231") TO DCUR
           MOVE FUNCTION LOCALE-TIME("134507") TO TCUR.
