      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_2-2
      *> rules: [2002-GR-8.2-T1.2, 2014-GR-12.3.5.3-8,
      *>    2014-GR-12.3.5.3-5, 2014-GR-8.2-T1.2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1: locale category LC_CTYPE governs
      *> character classification and case conversion. A program
      *> under CHARACTER CLASSIFICATION IS LOCALE is called after SET
      *> LOCALE LC_CTYPE to en-US, after the other categories are
      *> switched to tr-TR, and after LC_CTYPE is switched to tr-TR;
      *> the case of the letter i turns Turkish only in the last.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCCT12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR"
           LOCALE US IS "en-US".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_CTYPE TO US
           CALL "LCCT12SUB"
           SET LOCALE LC_COLLATE LC_MONETARY LC_TIME TO TR
           CALL "LCCT12SUB"
           SET LOCALE LC_CTYPE TO TR
           CALL "LCCT12SUB"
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
       01 U PIC X(4).
       01 DOTLESS PIC X VALUE "ı".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE("i") TO U
           IF U(1:1) = "I" DISPLAY "UP=I"
           ELSE DISPLAY "UP=DOTTED" END-IF
           MOVE FUNCTION LOWER-CASE("I") TO U
           IF U(1:1) = "i" DISPLAY "LO=i"
           ELSE DISPLAY "LO=DOTLESS" END-IF
           EXIT PROGRAM.
       END PROGRAM LCCT12SUB.
