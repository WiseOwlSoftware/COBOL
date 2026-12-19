*>--- conformance-case
*> id: pb7275-baseconvert-alphanumeric-item-below-base-11
*> rules: [AR-15.12.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> PB7275 - ISO §2023:15.12.3 AR1: below base 11 argument-1 "shall also be an unsigned integer data item or literal". A data
      *> item of category alphanumeric is not an unsigned integer data item whatever it holds, so A, holding the base-2 digits
      *> "1010", breaks the rule under the literal base 2. A compiler that judges the item's content accepts it and fails.
      *> Refused with COBOL1642.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVANITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A     PIC X(4) VALUE "1010".
       01 R     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(A 2 16) TO R.
           STOP RUN.
