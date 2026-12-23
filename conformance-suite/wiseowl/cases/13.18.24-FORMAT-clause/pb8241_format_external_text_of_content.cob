      *>--- conformance-case
      *> id: pb8241_format_external_text_of_content
      *> rules: [GR-13.18.24.4-10, DOC-A.1-84, 2014-DOC-A.1-77,
      *>    2002-DOC-B.1-64]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8241. The representation on the medium is the
      *> implementor's, "including any control information"
      *> (§2023:13.18.24.4 GR10), and WiseOwl COBOL documents it in
      *> docs/conformance/7/DOC-A.1-84.md (b): the sign position of
      *> a numeric item holds + or - before the digits of a stored
      *> value, a space before the characters of a display item in
      *> any other form or before the digits of a packed item whose
      *> sign half-byte is F, and the hexadecimal digit of any
      *> other sign half-byte. The file read without the FORMAT
      *> clause shows the text, the items parted by a slash.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8241D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8241d.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT G ASSIGN TO "p8241d.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT NUMERIC CHARACTER DATA.
       01 F-REC.
          05 G-01.
             10 I-01 PIC S99.
          05 S-01 PIC X.
          05 G-02.
             10 I-02 PIC S99.
          05 S-02 PIC X.
          05 G-03.
             10 I-03 PIC S99.
          05 S-03 PIC X.
          05 G-04.
             10 I-04 PIC S99.
          05 S-04 PIC X.
          05 G-05.
             10 I-05 PIC S9 SIGN TRAILING SEPARATE.
          05 S-05 PIC X.
          05 G-06.
             10 I-06 PIC S9(3) PACKED-DECIMAL.
          05 S-06 PIC X.
          05 G-07.
             10 I-07 PIC S9(3) PACKED-DECIMAL.
          05 S-07 PIC X.
          05 G-08.
             10 I-08 PIC S9(3) PACKED-DECIMAL.
          05 S-08 PIC X.
          05 G-09.
             10 I-09 PIC 9(3) PACKED-DECIMAL.
          05 S-09 PIC X.
          05 G-10.
             10 I-10 PIC 9(3) PACKED-DECIMAL.
          05 S-10 PIC X.
       FD G RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS.
       01 G-REC PIC X(200).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "12" TO G-01. MOVE "/" TO S-01.
           MOVE SPACES TO G-02. MOVE "/" TO S-02.
           MOVE "0}" TO G-03. MOVE "/" TO S-03.
           MOVE "1B" TO G-04. MOVE "/" TO S-04.
           MOVE "1-" TO G-05. MOVE "/" TO S-05.
           MOVE X"123F" TO G-06. MOVE "/" TO S-06.
           MOVE X"123D" TO G-07. MOVE "/" TO S-07.
           MOVE X"2020" TO G-08. MOVE "/" TO S-08.
           MOVE X"123F" TO G-09. MOVE "/" TO S-09.
           MOVE X"123C" TO G-10. MOVE "/" TO S-10.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT G.
           READ G AT END DISPLAY "END" END-READ.
           DISPLAY G-REC (1:44).
           CLOSE G.
           STOP RUN.
