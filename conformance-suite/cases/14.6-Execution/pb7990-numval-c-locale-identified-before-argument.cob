      *>--- conformance-case
      *> id: pb7990-numval-c-locale-identified-before-argument
      *> rules: [GR-14.6.4-1, AR-15.68.3-5, 2014-GR-14.6.4-1,
      *>    2014-FMT-15.63.1, 2014-FMT-15.87.1,
      *>    FMT-15.68.2, 2002-FMT-15.55.1, FMT-15.94.2,
      *>    2002-GR-14.5.4-1, 2002-FMT-15.76.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4, §2014:14.6.4): "The item
      *> identification steps that are applicable to that identifier
      *> are evaluated in the following order: 1) locale
      *> identification 2) function evaluation ...", and the
      *> arguments of a function are evaluated within step 2.
      *> NUMVAL-C and TEST-NUMVAL-C with LOCALE and no locale-name
      *> read argument-1 by the current locale (§2023:15.68.3 AR5,
      *> §2002:15.55.2 AR6, §2014:15.63.2 AR6). Step 1 identifies
      *> that locale, L2, before step 2 runs argument-1's own
      *> function, which sets LC_MONETARY to L1.
      *> DERIVATION. What "1,234.50" is depends on the locale: an
      *> amount in one, not in another. P2 is what TEST-NUMVAL-C gives
      *> for it with L2 as argument, P1 with L1. With the current
      *> locale L2, the reference whose argument switches the locale
      *> gives P2, and the one after it, in L1, gives P1. When P2 is 0,
      *> an amount in L2, NUMVAL-C gives its value in L2 too.
      *> WHY IT CAN FAIL. A locale read after the argument is evaluated
      *> is L1, which gives P1 for P2: the harness promises that the two
      *> differ (kb/Work PB7990).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7990SW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(8).
       PROCEDURE DIVISION RETURNING R.
           SET LOCALE LC_MONETARY TO L1
           MOVE "1,234.50" TO R
           GOBACK.
       END FUNCTION P7990SW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7990ORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
       REPOSITORY.
           FUNCTION P7990SW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 PIC 99.
       01 P2 PIC 99.
       01 T PIC 99.
       01 V PIC S9(6)V99 VALUE 0.
       01 X PIC S9(6)V99 VALUE 0.
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION TEST-NUMVAL-C("1,234.50" LOCALE L1) TO P1
           MOVE FUNCTION TEST-NUMVAL-C("1,234.50" LOCALE L2) TO P2
           IF P1 NOT = P2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           SET LOCALE LC_MONETARY TO L2
           MOVE FUNCTION TEST-NUMVAL-C(FUNCTION P7990SW LOCALE) TO T
           IF T = P2
               DISPLAY "TEST-NUMVAL-C IN THE LOCALE BEFORE"
           ELSE
               DISPLAY "TEST-NUMVAL-C IN ANOTHER LOCALE" END-IF
           MOVE FUNCTION TEST-NUMVAL-C("1,234.50" LOCALE) TO T
           IF T = P1
               DISPLAY "THEN THE LOCALE THE ARGUMENT SET"
           ELSE
               DISPLAY "THEN ANOTHER LOCALE" END-IF
           SET LOCALE LC_MONETARY TO L2
           IF P2 = 0
               MOVE FUNCTION NUMVAL-C("1,234.50" LOCALE L2) TO V
               MOVE FUNCTION NUMVAL-C(FUNCTION P7990SW LOCALE) TO X
           END-IF
           IF X = V
               DISPLAY "NUMVAL-C IN THE LOCALE BEFORE"
           ELSE
               DISPLAY "NUMVAL-C IN ANOTHER LOCALE" END-IF
           STOP RUN.
       END PROGRAM P7990ORD.
