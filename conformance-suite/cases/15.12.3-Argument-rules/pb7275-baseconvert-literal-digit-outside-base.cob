*>--- conformance-case
*> id: pb7275-baseconvert-literal-digit-outside-base
*> rules: [AR-15.12.3-2]
*> source-format: free
*> portable: unverified
*>---
      *> PB7275 - ISO §2023:15.12.3 AR2: "The characters used in argument-1 shall be digits in the range appropriate to the base
      *> indicated by argument-2". With a literal argument-1 and a literal base the characters are known when the program is
      *> compiled (§2023:4.2.2), and the integer literal 19 holds 9, which is no digit of base 8. A compiler that leaves the
      *> literal to a run-time screen, or reads 19 as a decimal value, accepts it and fails. Refused with COBOL1642.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVDIGIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(19 8 10) TO R.
           STOP RUN.
