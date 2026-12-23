      *>--- conformance-case
      *> id: pb8242_format_external_text_of_non_finite
      *> rules: [GR-13.18.24.4-10, DOC-A.1-84, 2014-DOC-A.1-77,
      *>    2002-DOC-B.1-64]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8242. The representation on the medium is the
      *> implementor's (§2023:13.18.24.4 GR10), and WiseOwl COBOL
      *> documents it in docs/conformance/7/DOC-A.1-84.md (c): an
      *> infinity is its sign and the word Infinity, a NaN its sign
      *> and the hexadecimal digits of its fraction field, each
      *> filled with spaces to the width of the item's numbers. The
      *> file read without the FORMAT clause shows the text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8242C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8242c.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT G ASSIGN TO "p8242c.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT NUMERIC DATA.
       01 F-REC.
          05 G-1.
             10 I-1 USAGE FLOAT-LONG.
          05 S-1 PIC X.
          05 G-2.
             10 I-2 USAGE FLOAT-LONG.
          05 S-2 PIC X.
          05 G-3.
             10 I-3 USAGE FLOAT-SHORT.
          05 S-3 PIC X.
          05 G-4.
             10 I-4 USAGE FLOAT-SHORT.
          05 S-4 PIC X.
          05 G-5.
             10 I-5 USAGE FLOAT-SHORT.
          05 S-5 PIC X.
       FD G RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS.
       01 G-REC PIC X(200).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE X"7FF0000000000000" TO G-1. MOVE "/" TO S-1.
           MOVE X"FFF8000000000001" TO G-2. MOVE "/" TO S-2.
           MOVE X"FF800000" TO G-3. MOVE "/" TO S-3.
           MOVE X"7FC00000" TO G-4. MOVE "/" TO S-4.
           MOVE X"3FC00000" TO G-5. MOVE "/" TO S-5.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT G.
           READ G AT END DISPLAY "END" END-READ.
           DISPLAY G-REC (1:50).
           DISPLAY G-REC (51:51).
           CLOSE G.
           STOP RUN.
