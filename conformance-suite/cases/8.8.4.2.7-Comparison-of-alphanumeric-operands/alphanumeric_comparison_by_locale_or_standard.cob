      *>--- conformance-case
      *> id: alphanumeric_comparison_by_locale_or_standard
      *> rules: [GR-8.8.4.2.7-p2, GR-8.8.4.2.7-p6,
      *>    2014-GR-8.8.4.1.1.6-p2, 2014-GR-8.8.4.1.1.6.2-p3,
      *>    2002-GR-8.8.4.1.1.6-p2, 2002-GR-8.8.4.1.1.6.2-p3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7 (§2014:8.8.4.1.1.6, §2002:8.8.4.1.1.6):
      *> "Locale-based comparison is used when the alphanumeric program
      *> collating sequence in effect is locale based; otherwise,
      *> standard comparison is used." A locale-based one "proceeds by
      *> the algorithm associated with the collating sequence defined
      *> by category LC_COLLATE from the current locale"
      *> (§2002:8.8.4.1.1.6.2).
      *> Four programs compare the same two values. In the first two
      *> the sequence is that of a locale. Which order each locale has
      *> is its own and is not shown; the harness promises that the two
      *> locales order these letters differently, so the results
      *> differ, and each is that of LOCALE-COMPARE in the same locale.
      *> In the other two the sequence is an alphabet of literals, and
      *> the standard comparison gives the order of the literal: "i"
      *> first, then "I" first.
      *> Fails if the locale is not used (THE LOCALES AGREE) or an
      *> alphabet that is not locale based is not used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ALM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC X.
       01  R2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "A1ALL1" USING R1
           CALL "A1ALL2" USING R2
           IF R1 = R2 DISPLAY "THE LOCALES AGREE"
           ELSE DISPLAY "THE LOCALES DIFFER" END-IF
           CALL "A1ALS1" USING R1
           CALL "A1ALS2" USING R2
           DISPLAY R1 R2
           STOP RUN.
       END PROGRAM A1ALM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ALL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AQ.
       SPECIAL-NAMES.
           ALPHABET AQ FOR ALPHANUMERIC IS LOCALE L1
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "i".
       01  X2 PIC X VALUE "I".
       01  F PIC X.
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF X1 < X2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           MOVE FUNCTION LOCALE-COMPARE (X1 X2 L1) TO F
           IF F = R DISPLAY "AS THE FUNCTION"
           ELSE DISPLAY "NOT AS THE FUNCTION" END-IF
           GOBACK.
       END PROGRAM A1ALL1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ALL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AQ.
       SPECIAL-NAMES.
           ALPHABET AQ FOR ALPHANUMERIC IS LOCALE L1
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "i".
       01  X2 PIC X VALUE "I".
       01  F PIC X.
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF X1 < X2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           MOVE FUNCTION LOCALE-COMPARE (X1 X2 L1) TO F
           IF F = R DISPLAY "AS THE FUNCTION"
           ELSE DISPLAY "NOT AS THE FUNCTION" END-IF
           GOBACK.
       END PROGRAM A1ALL2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ALS1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AQ.
       SPECIAL-NAMES.
           ALPHABET AQ FOR ALPHANUMERIC IS "iI".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "i".
       01  X2 PIC X VALUE "I".
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF X1 < X2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           GOBACK.
       END PROGRAM A1ALS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ALS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AQ.
       SPECIAL-NAMES.
           ALPHABET AQ FOR ALPHANUMERIC IS "Ii".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "i".
       01  X2 PIC X VALUE "I".
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF X1 < X2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           GOBACK.
       END PROGRAM A1ALS2.
