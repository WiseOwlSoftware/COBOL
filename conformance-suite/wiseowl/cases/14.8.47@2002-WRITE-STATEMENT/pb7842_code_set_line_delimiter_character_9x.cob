      *>--- conformance-case
      *> id: pb7842_code_set_line_delimiter_character_9x
      *> rules: [2002-GR-14.8.47.3-10, 2002-GR-14.8.33.3-13, 2014-DOC-A.1-101]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-11, 2014-A.3-21]
      *> source-format: fixed
      *>---
      *> F is a sequential file whose records the implementor-name LINE-SEQUENTIAL ends with a line delimiter (kb/Work PB5844), and
      *> its CODE-SET clause converts each character to CCSID 37 (2002 13.16.13.3 GR6, 2014 13.18.13.3 GR6), where the
      *> delimiter's byte X'0A' is the coded character of U+008E. A record holding U+008E would be read back as two records, so
      *> the WRITE and the REWRITE are unsuccessful, by this implementation's documented 9x status 99 before 2023 (2002
      *> 9.1.12.9 GR1; docs/FILES_DESIGN.md D33), and the file is unchanged. U+008D is X'09', no delimiter, and is written.
      *> Why it can fail: the line character set asked of the native characters and not of the bytes they are written as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7842B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7842B.dat"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-EBC
           RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  O PIC 999.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ABxCD" TO F-REC.
           MOVE FUNCTION CHAR (143) TO F-REC (3:1).
           WRITE F-REC.
           DISPLAY "W1 " FS.
           MOVE FUNCTION CHAR (142) TO F-REC (3:1).
           WRITE F-REC.
           DISPLAY "W2 " FS.
           CLOSE F.
           OPEN I-O F.
           READ F.
           MOVE FUNCTION ORD (F-REC (3:1)) TO O.
           DISPLAY "R1 " FS " " F-REC (1:2) F-REC (4:2) " " O.
           MOVE FUNCTION CHAR (143) TO F-REC (3:1).
           REWRITE F-REC.
           DISPLAY "X1 " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           MOVE FUNCTION ORD (F-REC (3:1)) TO O.
           DISPLAY "R2 " FS " " F-REC (1:2) F-REC (4:2) " " O.
           READ F AT END DISPLAY "END" END-READ.
           CLOSE F.
           STOP RUN.
