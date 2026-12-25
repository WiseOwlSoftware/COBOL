      *>--- conformance-case
      *> id: national_comparison_by_locale_or_standard
      *> rules: [GR-8.8.4.2.9-p2, GR-8.8.4.2.11-p2,
      *>    2014-GR-8.8.4.1.1.8.2-p2, 2002-GR-8.8.4.1.1.8.2-p2,
      *>    2002-GR-8.8.4.1.1.8-p2, 2014-GR-8.8.4.1.1.8-p2,
      *>    2002-GR-8.8.4.1.1.8.1-1, 2014-GR-8.8.4.1.1.8.1-1,
      *>    GR-8.8.4.2.10-1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.9: "Locale-based comparison is used when the
      *> national program collating sequence in effect is locale based;
      *> otherwise, standard comparison is used." Four programs compare
      *> the same two national values. In the first two the national
      *> program collating sequence is that of a locale. Which order
      *> each locale has is its own and is not shown; the harness
      *> promises that the two locales order these letters differently,
      *> so the results differ, and each is that of LOCALE-COMPARE in
      *> the same locale. In the other two the sequence is an alphabet
      *> of literals, and the standard comparison gives the order of
      *> the literal: "i" first, then "I" first.
      *> Fails if the locale is not used (THE LOCALES AGREE) or an
      *> alphabet that is not locale based is not used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC X.
       01  R2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8BNL1" USING R1
           CALL "C8BNL2" USING R2
           IF R1 = R2 DISPLAY "THE LOCALES AGREE"
           ELSE DISPLAY "THE LOCALES DIFFER" END-IF
           CALL "C8BNS1" USING R1
           CALL "C8BNS2" USING R2
           DISPLAY R1 R2
           STOP RUN.
       END PROGRAM C8BNLM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NS.
       SPECIAL-NAMES.
           ALPHABET NS FOR NATIONAL IS LOCALE L1
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N VALUE N"i".
       01  N2 PIC N VALUE N"I".
       01  F PIC X.
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF N1 < N2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           MOVE FUNCTION LOCALE-COMPARE (N1 N2 L1) TO F
           IF F = R DISPLAY "AS THE FUNCTION"
           ELSE DISPLAY "NOT AS THE FUNCTION" END-IF
           GOBACK.
       END PROGRAM C8BNL1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NS.
       SPECIAL-NAMES.
           ALPHABET NS FOR NATIONAL IS LOCALE L1
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N VALUE N"i".
       01  N2 PIC N VALUE N"I".
       01  F PIC X.
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF N1 < N2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           MOVE FUNCTION LOCALE-COMPARE (N1 N2 L1) TO F
           IF F = R DISPLAY "AS THE FUNCTION"
           ELSE DISPLAY "NOT AS THE FUNCTION" END-IF
           GOBACK.
       END PROGRAM C8BNL2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNS1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NS.
       SPECIAL-NAMES.
           ALPHABET NS FOR NATIONAL IS N"iI".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N VALUE N"i".
       01  N2 PIC N VALUE N"I".
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF N1 < N2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           GOBACK.
       END PROGRAM C8BNS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NS.
       SPECIAL-NAMES.
           ALPHABET NS FOR NATIONAL IS N"Ii".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N VALUE N"i".
       01  N2 PIC N VALUE N"I".
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF N1 < N2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           GOBACK.
       END PROGRAM C8BNS2.
