*>--- conformance-case
*> id: pb7331-baseconvert-decimal-point-base
*> rules: [AR-15.12.3-1, SR-8.3.3.3.2-p2]
*> source-format: free
*> portable: unverified
*>---
      *> PB7331 - ISO §2023:15.12.3 AR1: argument-2 and argument-3 "shall be positive nonzero numeric integer literals or data
      *> items". §2023:8.3.3.3.2: "An integer literal is a fixed-point numeric literal that contains no decimal point", so the
      *> base 16.0 is not one although its value is 16. A compiler that tests only the value accepts it and fails. Refused with
      *> COBOL1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVDECPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT("FF" 16.0 10) TO R.
           STOP RUN.
