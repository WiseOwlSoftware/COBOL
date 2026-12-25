      *>--- conformance-case
      *> id: GR-8_2_1-T1_2
      *> rules: [GR-8.2.1-T1.2, RV-15.57.4-2, RV-15.57.4-3,
      *>    RV-15.97.4-2, RV-15.97.4-3, 2014-RV-15.53.3-2,
      *>    2014-RV-15.53.3-3, 2014-RV-15.90.3-2, 2014-RV-15.90.3-3,
      *>    2014-GR-8.2-T1.2]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.2.1 table: LC_CTYPE governs case conversion. The
      *> program LCCT12SUB maps letters by the current locale, which
      *> its CLASSIFICATION clause puts in effect, and shows whether
      *> they come out as with locale L1, and as with locale L2, given
      *> as the argument. After SET LOCALE of the other categories
      *> alone they stay those of the locale of LC_CTYPE. CANCEL puts
      *> the program in its initial state, with which the
      *> classification takes effect (§2023:12.3.6.4 GR8), before the
      *> call under L1. The letters are the locales' and are not
      *> shown; the harness promises that the two locales map them in
      *> two ways.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCCT12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC X(80).
       01 U2 PIC X(80).
       01 LO1 PIC X(80).
       01 LO2 PIC X(80).
       01 LETTERS PIC X(52) VALUE
           "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L1) TO U1
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L2) TO U2
           MOVE FUNCTION LOWER-CASE(LETTERS LOCALE L1) TO LO1
           MOVE FUNCTION LOWER-CASE(LETTERS LOCALE L2) TO LO2
           IF U1 NOT = U2 AND LO1 NOT = LO2
               DISPLAY "THE LOCALES DIFFER"
           ELSE
               DISPLAY "THE LOCALES AGREE"
           END-IF
           SET LOCALE LC_CTYPE TO L2
           CALL "LCCT12SUB" USING LETTERS U2 LO2
           SET LOCALE LC_COLLATE LC_MONETARY LC_TIME TO L1
           CALL "LCCT12SUB" USING LETTERS U2 LO2
           SET LOCALE LC_CTYPE TO L1
           CANCEL "LCCT12SUB"
           CALL "LCCT12SUB" USING LETTERS U1 LO1
           STOP RUN.
       END PROGRAM LCCT12.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCCT12SUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(80).
       LINKAGE SECTION.
       01 LETTERS PIC X(52).
       01 U PIC X(80).
       01 LO PIC X(80).
       PROCEDURE DIVISION USING LETTERS U LO.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE(LETTERS) TO T
           IF T = U DISPLAY "UPPER BY LC_CTYPE"
           ELSE DISPLAY "UPPER BY ANOTHER LOCALE" END-IF
           MOVE FUNCTION LOWER-CASE(LETTERS) TO T
           IF T = LO DISPLAY "LOWER BY LC_CTYPE"
           ELSE DISPLAY "LOWER BY ANOTHER LOCALE" END-IF
           EXIT PROGRAM.
       END PROGRAM LCCT12SUB.
