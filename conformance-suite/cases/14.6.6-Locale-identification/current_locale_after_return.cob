      *>--- conformance-case
      *> id: current_locale_after_return
      *> rules: [GR-14.6.6-9, GR-14.9.39.4-25, 2014-GR-14.6.6-9,
      *>    2002-GR-14.5.6-9, 2002-FMT-14.8.35.1, 2002-GR-14.5.6-3,
      *>    2014-GR-14.6.6-3, GR-14.6.6-3, 2002-GR-14.8.35.3-22,
      *>    2014-GR-14.9.35.3-25]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 9): "Upon return of control from another COBOL
      *> runtime element, the locale in effect for each locale category
      *> at the time of exit from the returning runtime element becomes
      *> the current locale for that category." The harness promises
      *> that L1 and L2 write the date 2002-12-31 differently and that
      *> L1 and L3 order i and I differently. The main program makes L1
      *> current for LC_TIME and LC_COLLATE. The called program sets
      *> LC_TIME to L2 and LC_COLLATE to L3, the function sets LC_TIME
      *> back to L1, and the functions without a locale show the
      *> current one after each return.
      *> Fails if a return restores the locale of the activating
      *> element: LC_TIME L1 and LC_COLLATE L1 then print after the
      *> program.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. LOCFUN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R        PIC X.
       PROCEDURE DIVISION RETURNING R.
       P1.
           SET LOCALE LC_TIME TO L1
           MOVE "F" TO R
           GOBACK.
       END FUNCTION LOCFUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME
           LOCALE L3 IS SUITE-OTHER-LC-COLLATE.
       REPOSITORY.
           FUNCTION LOCFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1       PIC X(40).
       01  D2       PIC X(40).
       01  DCUR     PIC X(40).
       01  C1       PIC X.
       01  C3       PIC X.
       01  CCUR     PIC X.
       01  W        PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE("20021231" L2) TO D2
           MOVE FUNCTION LOCALE-COMPARE("i" "I" L1) TO C1
           MOVE FUNCTION LOCALE-COMPARE("i" "I" L3) TO C3
           SET LOCALE LC_TIME LC_COLLATE TO L1
           CALL "LOCSUB"
           DISPLAY "AFTER PROGRAM"
           PERFORM SHOW-CURRENT
           MOVE FUNCTION LOCFUN TO W
           DISPLAY "AFTER FUNCTION"
           PERFORM SHOW-CURRENT
           STOP RUN.
       SHOW-CURRENT.
           MOVE FUNCTION LOCALE-DATE("20021231") TO DCUR
           EVALUATE TRUE
               WHEN D1 = D2   DISPLAY "THE LOCALES AGREE"
               WHEN DCUR = D1 DISPLAY "LC_TIME L1"
               WHEN DCUR = D2 DISPLAY "LC_TIME L2"
               WHEN OTHER     DISPLAY "LC_TIME OF NEITHER"
           END-EVALUATE
           MOVE FUNCTION LOCALE-COMPARE("i" "I") TO CCUR
           EVALUATE TRUE
               WHEN C1 = C3   DISPLAY "THE LOCALES AGREE"
               WHEN CCUR = C1 DISPLAY "LC_COLLATE L1"
               WHEN CCUR = C3 DISPLAY "LC_COLLATE L3"
               WHEN OTHER     DISPLAY "LC_COLLATE OF NEITHER"
           END-EVALUATE.
       END PROGRAM LOCMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L2 IS SUITE-OTHER-LC-TIME
           LOCALE L3 IS SUITE-OTHER-LC-COLLATE.
       PROCEDURE DIVISION.
       P1.
           SET LOCALE LC_TIME TO L2
           SET LOCALE LC_COLLATE TO L3
           GOBACK.
       END PROGRAM LOCSUB.
