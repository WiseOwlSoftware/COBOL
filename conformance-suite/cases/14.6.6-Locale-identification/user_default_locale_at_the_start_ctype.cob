      *>--- conformance-case
      *> id: user_default_locale_at_the_start_ctype
      *> rules: [2002-GR-14.5.6-1, 2014-GR-14.6.6-1, GR-14.6.6-1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> default-locales: {user: SUITE-OTHER-LC-CTYPE, system:
      *>    SUITE-LOCALE}
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR1 (§2002:14.5.6 GR1, §2014:14.6.6 GR1): "At run
      *> unit activation, the user default locale becomes the current
      *> locale for the run unit for all locale categories." This is the
      *> category LC_CTYPE.
      *> The run has two default locales: U is the user default and S the
      *> system default, and the harness promises that the two differ in
      *> this category. UPPER-CASE writes the letters a to z in capitals
      *> by the character classification of its program: of the locale
      *> R7CLCTU and R7CLCTS name, and of the current one in R7CLCTC.
      *> No SET LOCALE is executed before the first text. After SET
      *> LOCALE LC_ALL TO USER-DEFAULT the text is the same one.
      *> Fails if the run unit begins with the system default locale, or
      *> with a locale of the compiler's own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CLCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LETTERS PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01  T-U PIC N(26).
       01  T-S PIC N(26).
       01  T-C PIC N(26).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AT THE START"
           PERFORM SHOW-CURRENT
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "AFTER SET TO USER-DEFAULT"
           PERFORM SHOW-CURRENT
           STOP RUN.
       SHOW-CURRENT.
           CALL "R7CLCTU" USING LETTERS T-U
           CALL "R7CLCTS" USING LETTERS T-S
           CALL "R7CLCTC" USING LETTERS T-C
           EVALUATE TRUE
               WHEN T-U = T-S DISPLAY "THE LOCALES AGREE"
               WHEN T-C = T-U DISPLAY "THE USER DEFAULT LOCALE"
               WHEN T-C = T-S DISPLAY "THE SYSTEM DEFAULT LOCALE"
               WHEN OTHER DISPLAY "ANOTHER LOCALE"
           END-EVALUATE.
       END PROGRAM R7CLCT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CLCTU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS L L.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LETTERS PIC N(26).
       01  CAPITALS PIC N(26).
       PROCEDURE DIVISION USING LETTERS CAPITALS.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO CAPITALS
           GOBACK.
       END PROGRAM R7CLCTU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CLCTS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS L L.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LETTERS PIC N(26).
       01  CAPITALS PIC N(26).
       PROCEDURE DIVISION USING LETTERS CAPITALS.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO CAPITALS
           GOBACK.
       END PROGRAM R7CLCTS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CLCTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOCALE LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LETTERS PIC N(26).
       01  CAPITALS PIC N(26).
       PROCEDURE DIVISION USING LETTERS CAPITALS.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO CAPITALS
           GOBACK.
       END PROGRAM R7CLCTC.
