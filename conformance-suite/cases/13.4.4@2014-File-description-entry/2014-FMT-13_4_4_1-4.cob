      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1-4
      *> rules: [2014-FMT-13.4.4.1, 2014-FMT-13.18.13.1]
      *> accept: [2014]
      *> requires: [2014-A.3-21, 2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.1 (File description entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF044.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-A IS NATIVE
           ALPHABET AL-N FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rfr1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "rfr2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "rfr3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "rfr4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F5 ASSIGN TO "rfr5.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F6 ASSIGN TO "rfr6.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F7 ASSIGN TO "rfr7.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 EXTERNAL AS "RFREP1"
           REPORT IS RP1.
       FD F2 EXTERNAL
           BLOCK CONTAINS 2 RECORDS
           REPORT IS RP2.
       FD F3 BLOCK CONTAINS 100 TO 500 CHARACTERS
           CODE-SET FOR ALPHANUMERIC AL-A
           REPORT IS RP3.
       FD F4 BLOCK 500
           CODE-SET AL-A AL-N
           REPORT IS RP4.
       FD F5 CODE-SET IS AL-A
           REPORT IS RP5.
       FD F6 CODE-SET FOR NATIONAL IS AL-N
           FOR ALPHANUMERIC IS AL-A
           REPORT IS RP6.
       FD F7 CODE-SET ALPHANUMERIC IS AL-A NATIONAL AL-N
           REPORT IS RP7.
       REPORT SECTION.
       RD RP1.
       01 DE1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "rep1".
       RD RP2.
       01 DE2 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "rep2".
       RD RP3.
       01 DE3 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "rep3".
       RD RP4.
       01 DE4 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "rep4".
       RD RP5.
       01 DE5 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "rep5".
       RD RP6.
       01 DE6 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "rep6".
       RD RP7.
       01 DE7 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(4) VALUE "rep7".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           INITIATE RP1
           GENERATE DE1
           TERMINATE RP1
           CLOSE F1
           DISPLAY "rep1"
           OPEN OUTPUT F2
           INITIATE RP2
           GENERATE DE2
           TERMINATE RP2
           CLOSE F2
           DISPLAY "rep2"
           OPEN OUTPUT F3
           INITIATE RP3
           GENERATE DE3
           TERMINATE RP3
           CLOSE F3
           DISPLAY "rep3"
           OPEN OUTPUT F4
           INITIATE RP4
           GENERATE DE4
           TERMINATE RP4
           CLOSE F4
           DISPLAY "rep4"
           OPEN OUTPUT F5
           INITIATE RP5
           GENERATE DE5
           TERMINATE RP5
           CLOSE F5
           DISPLAY "rep5"
           OPEN OUTPUT F6
           INITIATE RP6
           GENERATE DE6
           TERMINATE RP6
           CLOSE F6
           DISPLAY "rep6"
           OPEN OUTPUT F7
           INITIATE RP7
           GENERATE DE7
           TERMINATE RP7
           CLOSE F7
           DISPLAY "rep7"
           STOP RUN.
