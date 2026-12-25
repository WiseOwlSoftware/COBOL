      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_36-value
      *> rules: [2002-RV-15.5-T22.36, 2014-RV-15.6-T22.42]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 36 and §2002:15.41.3 RV2: LOCALE-DATE
      *> returns the date argument-1 specifies, in the locale's format.
      *> The format is the locale's, so no text is shown. The locale
      *> named shows the year, the month and the day (the harness
      *> promises it): a date that differs in one of them has another
      *> text, and one date has one text. A function that returned a
      *> fixed or blank string fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6LDATE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC X(8) VALUE "20021130".
       01 R1 PIC X(60).
       01 R2 PIC X(60).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE(D L1) TO R1
           MOVE FUNCTION LOCALE-DATE("20021130" L1) TO R2
           IF R1 = R2 AND R1 NOT = SPACES
               DISPLAY "ONE DATE, ONE TEXT"
           ELSE DISPLAY "WRONG: ONE DATE" END-IF
           MOVE FUNCTION LOCALE-DATE("20021129" L1) TO R2
           IF R1 NOT = R2 DISPLAY "THE DAY SHOWS"
           ELSE DISPLAY "WRONG: THE DAY" END-IF
           MOVE FUNCTION LOCALE-DATE("20021030" L1) TO R2
           IF R1 NOT = R2 DISPLAY "THE MONTH SHOWS"
           ELSE DISPLAY "WRONG: THE MONTH" END-IF
           MOVE FUNCTION LOCALE-DATE("20011130" L1) TO R2
           IF R1 NOT = R2 DISPLAY "THE YEAR SHOWS"
           ELSE DISPLAY "WRONG: THE YEAR" END-IF
           STOP RUN.
