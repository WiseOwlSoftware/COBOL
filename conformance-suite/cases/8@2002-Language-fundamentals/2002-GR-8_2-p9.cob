      *>--- conformance-case
      *> id: 2002-GR-8_2-p9
      *> rules: [2014-GR-8.2-p9, 2002-GR-8.2-p9]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p9: "A locale switch for any locale categories by an
      *> activated COBOL runtime module is utilized on return by the
      *> activating runtime module." The program sets L1; the program
      *> that it calls sets LC_TIME to L2 and returns. LOCALE-TIME
      *> without a locale-name then writes the time of L2 in the calling
      *> program. The harness promises that the two locales write it
      *> differently; the texts are the locales' and are not shown.
      *> Fails if the locale of the calling program is restored on
      *> return.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCKEPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 PIC X(40).
       01 T2 PIC X(40).
       01 TN PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-TIME("134507" L1) TO T1
           MOVE FUNCTION LOCALE-TIME("134507" L2) TO T2
           IF T1 = T2 DISPLAY "THE LOCALES AGREE" END-IF
           SET LOCALE LC_ALL TO L1
           PERFORM SHOW-LOCALE
           CALL "LCKEPT2"
           PERFORM SHOW-LOCALE
           STOP RUN.
       SHOW-LOCALE.
           MOVE FUNCTION LOCALE-TIME("134507") TO TN
           EVALUATE TRUE
               WHEN TN = T1 DISPLAY "L1"
               WHEN TN = T2 DISPLAY "L2"
               WHEN OTHER DISPLAY "NEITHER"
           END-EVALUATE.
       END PROGRAM LCKEPT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCKEPT2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CALLED"
           SET LOCALE LC_TIME TO L2
           GOBACK.
       END PROGRAM LCKEPT2.
