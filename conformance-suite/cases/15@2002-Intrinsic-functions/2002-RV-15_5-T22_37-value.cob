      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_37-value
      *> rules: [2002-RV-15.5-T22.37, 2014-RV-15.6-T22.43]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 37 and §2002:15.42.3 RV2: LOCALE-TIME
      *> returns the time argument-1 specifies, hours, minutes and seconds,
      *> in the locale's format. The format is the locale's, so no text
      *> is shown. The locale named shows the hour, the minute and the
      *> second (the harness promises it): a time that differs in one
      *> of them has another text, and one time has one text. A
      *> function that returned a fixed or blank string fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6LTIME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T  PIC X(6) VALUE "104758".
       01 R1 PIC X(60).
       01 R2 PIC X(60).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME(T L1) TO R1
           MOVE FUNCTION LOCALE-TIME("104758" L1) TO R2
           IF R1 = R2 AND R1 NOT = SPACES
               DISPLAY "ONE TIME, ONE TEXT"
           ELSE DISPLAY "WRONG: ONE TIME" END-IF
           MOVE FUNCTION LOCALE-TIME("104757" L1) TO R2
           IF R1 NOT = R2 DISPLAY "THE SECOND SHOWS"
           ELSE DISPLAY "WRONG: THE SECOND" END-IF
           MOVE FUNCTION LOCALE-TIME("104658" L1) TO R2
           IF R1 NOT = R2 DISPLAY "THE MINUTE SHOWS"
           ELSE DISPLAY "WRONG: THE MINUTE" END-IF
           MOVE FUNCTION LOCALE-TIME("094758" L1) TO R2
           IF R1 NOT = R2 DISPLAY "THE HOUR SHOWS"
           ELSE DISPLAY "WRONG: THE HOUR" END-IF
           STOP RUN.
