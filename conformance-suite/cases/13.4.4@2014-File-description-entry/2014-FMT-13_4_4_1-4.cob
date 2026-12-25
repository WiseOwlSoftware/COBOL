      *>--- conformance-case
      *> id: 2014-FMT-13_4_4_1-4
      *> rules: [2014-FMT-13.4.4.1, 2014-FMT-13.18.13.1, FMT-13.4.5.2,
      *>    2002-FMT-13.3.4.1]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.4.4.1 and §2023:13.4.5.2, format 3: the file
      *> description entry of a report file. The seven entries write
      *> EXTERNAL with and without AS, BLOCK CONTAINS with RECORDS, with
      *> integer-1 TO and CHARACTERS and with neither, and CODE-SET in
      *> its forms: IS alphabet-name-1 (F5), two alphabet-names without
      *> IS (F4), FOR ALPHANUMERIC alone (F3), FOR NATIONAL before FOR
      *> ALPHANUMERIC (F6) and both without FOR (F7). Each file is
      *> opened, its report is produced and the file is closed; the name
      *> of the report shows after that. Fails to translate if the clause
      *> of a report file takes an alphanumeric alphabet only.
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
