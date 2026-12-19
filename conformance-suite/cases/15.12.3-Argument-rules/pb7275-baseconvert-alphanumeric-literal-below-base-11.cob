*>--- conformance-case
*> id: pb7275-baseconvert-alphanumeric-literal-below-base-11
*> rules: [AR-15.12.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> PB7275 - ISO §2023:15.12.3 AR1: argument-1 "shall be a usage display or national data item or literal, and, if the base
      *> specified in argument-2 is less than 11, shall also be an unsigned integer data item or literal". §2023:8.3.3.3.2: "An
      *> integer literal is a fixed-point numeric literal that contains no decimal point", so "17" is an alphanumeric literal and
      *> never an integer literal, although its characters are digits of base 8. A compiler that reads the rule as a test of the
      *> literal's characters accepts it and fails. Refused with COBOL1642.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVANLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT("17" 8 10) TO R.
           STOP RUN.
