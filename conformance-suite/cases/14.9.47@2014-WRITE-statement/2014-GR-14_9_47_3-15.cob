      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-15
      *> rules: [2014-GR-14.9.47.3-15]
      *> accept: [2014]
      *> requires: [2014-A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.3 GR15: the bytes of literal-1 "shall not be
      *> larger than the largest or smaller than the smallest number of
      *> bytes allowed by the RECORD IS VARYING clause", else status
      *> 44. The file takes 5 to 10 bytes: SHORT 2 bytes, LONG 12, FITS
      *> 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D5LIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V ASSIGN TO "d5lit.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD V RECORD IS VARYING FROM 5 TO 10 CHARACTERS.
       01 VR PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT V
           WRITE FILE V FROM "AB"
           DISPLAY "SHORT " FS
           WRITE FILE V FROM "ABCDEFGHIJKL"
           DISPLAY "LONG " FS
           WRITE FILE V FROM "ABCDEFG"
           DISPLAY "FITS " FS
           CLOSE V
           STOP RUN.
