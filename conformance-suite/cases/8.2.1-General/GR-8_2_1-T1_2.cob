      *>--- conformance-case
      *> id: GR-8_2_1-T1_2
      *> rules: [GR-8.2.1-T1.2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.2.1 table: LC_CTYPE governs case conversion, so a switch
      *> of the category changes the case of the letters.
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
