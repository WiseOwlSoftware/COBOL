      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_36-value
      *> rules: [2002-RV-15.5-T22.36, 2014-RV-15.6-T22.42]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 36 and §2002:15.41.3 RV2: LOCALE-DATE
      *> returns the date argument-1 specifies, in the locale's format. The
      *> format is the locale's, so only the day digits are asserted: 31 is
      *> in the result for 20021231, 15 in the result for 20030415, and 31 is
      *> not. A function that returned a fixed or blank string fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6LDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(8) VALUE "20021231".
       01 D2 PIC X(8) VALUE "20030415".
       01 R  PIC X(60).
       01 C  PIC 9(3).
       01 CE PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE(D1) TO R
           MOVE 0 TO C
           INSPECT R TALLYING C FOR ALL "31"
           MOVE C TO CE
           DISPLAY "D1 HAS 31:" CE
           MOVE FUNCTION LOCALE-DATE(D2) TO R
           MOVE 0 TO C
           INSPECT R TALLYING C FOR ALL "15"
           MOVE C TO CE
           DISPLAY "D2 HAS 15:" CE
           MOVE 0 TO C
           INSPECT R TALLYING C FOR ALL "31"
           MOVE C TO CE
           DISPLAY "D2 HAS 31:" CE
           STOP RUN.
