      *>--- conformance-case
      *> id: pb7981_invoke_counter_arguments
      *> rules: [GR-14.9.23.4-6, GR-8.4.3.15.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7981. LINE-COUNTER, PAGE-COUNTER and LINAGE-COUNTER
      *> as arguments of INVOKE, keyword-less and BY CONTENT. No
      *> section defines them, so BY CONTENT is assumed for the omitted
      *> phrase, and BY VALUE for a BY VALUE formal parameter
      *> (§2023:14.9.23.4 GR6). MN has a numeric formal, MV a numeric
      *> one BY VALUE, MX an alphanumeric one, whose value is shown
      *> because the digits of LINE-COUNTER are the implementor's.
      *> D1 is printed at line 2 (FIRST DETAIL 2) of page 1; OPEN sets
      *> LINAGE-COUNTER to 1.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7981K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 9(6).
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
           MOVE L TO E.
           DISPLAY "MN [" E "]".
           GOBACK.
       END METHOD MN.
       IDENTIFICATION DIVISION.
       METHOD-ID. MV.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 9(6).
       LINKAGE SECTION.
       01 L PIC S9(5).
       PROCEDURE DIVISION USING BY VALUE L.
           MOVE L TO E.
           DISPLAY "MV [" E "]".
           GOBACK.
       END METHOD MV.
       IDENTIFICATION DIVISION.
       METHOD-ID. MX.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 9(6).
       LINKAGE SECTION.
       01 L PIC X(20).
       PROCEDURE DIVISION USING L.
           COMPUTE E = FUNCTION NUMVAL (L).
           DISPLAY "MX [" E "]".
           GOBACK.
       END METHOD MX.
       END FACTORY.
       END CLASS PB7981K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7981I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7981K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7981i.dat".
           SELECT G ASSIGN TO "pb7981ig.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       FD G LINAGE IS 20 LINES.
       01 G-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD R1 CONTROL FINAL PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F G.
           INITIATE R1.
           GENERATE D1.
           INVOKE PB7981K "MN" USING LINE-COUNTER.
           INVOKE PB7981K "MV" USING LINE-COUNTER.
           INVOKE PB7981K "MX" USING LINE-COUNTER.
           INVOKE PB7981K "MN" USING BY CONTENT LINE-COUNTER.
           INVOKE PB7981K "MN" USING PAGE-COUNTER.
           INVOKE PB7981K "MV" USING PAGE-COUNTER.
           INVOKE PB7981K "MX" USING PAGE-COUNTER.
           INVOKE PB7981K "MN" USING BY CONTENT PAGE-COUNTER.
           INVOKE PB7981K "MN" USING LINAGE-COUNTER.
           INVOKE PB7981K "MV" USING LINAGE-COUNTER.
           INVOKE PB7981K "MX" USING LINAGE-COUNTER.
           INVOKE PB7981K "MN" USING BY CONTENT LINAGE-COUNTER.
           TERMINATE R1.
           CLOSE F G.
           STOP RUN.
