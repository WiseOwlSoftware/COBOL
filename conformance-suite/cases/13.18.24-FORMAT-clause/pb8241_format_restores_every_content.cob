      *>--- conformance-case
      *> id: pb8241_format_restores_every_content
      *> rules: [GR-13.18.24.4-11, GR-13.18.24.4-8,
      *>    2014-GR-13.18.24.3-11, 2002-GR-13.16.22.3-11,
      *>    DOC-A.1-85, 2014-DOC-A.1-78, 2002-DOC-B.1-65]
      *> accept: {from: 2002}
      *> constructs: [format-clause-2002]
      *> requires: [A.3-15, A.3-22, A.3-23, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8241. "Data items selected for formatting are
      *> restored to the same internal representation when read
      *> with the same FORMAT clause on the same implementation,
      *> except for exclusions specified by the implementor"
      *> (§2023:13.18.24.4 GR11, §2014:13.18.24.3 GR11,
      *> §2002:13.16.22.3 GR11). The rule excepts no content: a
      *> numeric item whose sign is in another accepted form, a
      *> zero with a negative sign and an item that holds no number
      *> all come back bit for bit.
      *> NOT PORTABLE: each SAME line rests on the implementor
      *> excluding none of these contents, and the contents are
      *> written in the representations of this implementation.
      *> Why it can fail: a record formatted by value, which reads
      *> "12" in S99 back as "1B" and spaces as "0{".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8241A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8241a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT NUMERIC CHARACTER DATA.
       01 F-REC.
          05 G-01.
             10 I-01 PIC S99.
          05 G-02.
             10 I-02 PIC S99.
          05 G-03.
             10 I-03 PIC S99.
          05 G-04.
             10 I-04 PIC S99.
          05 G-05.
             10 I-05 PIC S99 SIGN IS LEADING.
          05 G-06.
             10 I-06 PIC S9 SIGN LEADING SEPARATE.
          05 G-07.
             10 I-07 PIC S9 SIGN TRAILING SEPARATE.
          05 G-08.
             10 I-08 PIC S9 SIGN TRAILING SEPARATE.
          05 G-09.
             10 I-09 PIC 99.
          05 G-10.
             10 I-10 PIC S9(3) PACKED-DECIMAL.
          05 G-11.
             10 I-11 PIC S9(3) PACKED-DECIMAL.
          05 G-12.
             10 I-12 PIC S9(3) PACKED-DECIMAL.
          05 G-13.
             10 I-13 PIC S9(3) PACKED-DECIMAL.
          05 G-14.
             10 I-14 PIC 9(3) PACKED-DECIMAL.
          05 G-15.
             10 I-15 PIC S9(4) BINARY.
          05 G-16.
             10 I-16 PIC S9 USAGE NATIONAL
               SIGN IS LEADING SEPARATE.
          05 G-17.
             10 I-17 USAGE FLOAT-LONG.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "12" TO G-01.
           MOVE SPACES TO G-02.
           MOVE "AB" TO G-03.
           MOVE "0}" TO G-04.
           MOVE "12" TO G-05.
           MOVE SPACES TO G-06.
           MOVE "12" TO G-07.
           MOVE "0-" TO G-08.
           MOVE "1X" TO G-09.
           MOVE X"123F" TO G-10.
           MOVE X"2020" TO G-11.
           MOVE X"000D" TO G-12.
           MOVE X"FFFF" TO G-13.
           MOVE X"123C" TO G-14.
           MOVE X"8000" TO G-15.
           MOVE X"00200020" TO G-16.
           MOVE X"8000000000000000" TO G-17.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE LOW-VALUES TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS.
           IF G-01 = "12"
               DISPLAY "ZONED-PLAIN-DIGIT SAME"
           ELSE DISPLAY "ZONED-PLAIN-DIGIT CHANGED" END-IF.
           IF G-02 = SPACES
               DISPLAY "ZONED-SPACES SAME"
           ELSE DISPLAY "ZONED-SPACES CHANGED" END-IF.
           IF G-03 = "AB"
               DISPLAY "ZONED-LETTERS SAME"
           ELSE DISPLAY "ZONED-LETTERS CHANGED" END-IF.
           IF G-04 = "0}"
               DISPLAY "ZONED-NEGATIVE-ZERO SAME"
           ELSE DISPLAY "ZONED-NEGATIVE-ZERO CHANGED" END-IF.
           IF G-05 = "12"
               DISPLAY "LEADING-PLAIN-DIGIT SAME"
           ELSE DISPLAY "LEADING-PLAIN-DIGIT CHANGED" END-IF.
           IF G-06 = SPACES
               DISPLAY "LEADING-SEPARATE-SPACES SAME"
           ELSE DISPLAY "LEADING-SEPARATE-SPACES CHANGED" END-IF.
           IF G-07 = "12"
               DISPLAY "TRAILING-SEPARATE-NO-SIGN SAME"
           ELSE DISPLAY "TRAILING-SEPARATE-NO-SIGN CHANGED" END-IF.
           IF G-08 = "0-"
               DISPLAY "TRAILING-SEPARATE-ZERO SAME"
           ELSE DISPLAY "TRAILING-SEPARATE-ZERO CHANGED" END-IF.
           IF G-09 = "1X"
               DISPLAY "UNSIGNED-LETTER SAME"
           ELSE DISPLAY "UNSIGNED-LETTER CHANGED" END-IF.
           IF G-10 = X"123F"
               DISPLAY "PACKED-SIGN-F SAME"
           ELSE DISPLAY "PACKED-SIGN-F CHANGED" END-IF.
           IF G-11 = X"2020"
               DISPLAY "PACKED-SPACES SAME"
           ELSE DISPLAY "PACKED-SPACES CHANGED" END-IF.
           IF G-12 = X"000D"
               DISPLAY "PACKED-NEGATIVE-ZERO SAME"
           ELSE DISPLAY "PACKED-NEGATIVE-ZERO CHANGED" END-IF.
           IF G-13 = X"FFFF"
               DISPLAY "PACKED-ALL-ONES SAME"
           ELSE DISPLAY "PACKED-ALL-ONES CHANGED" END-IF.
           IF G-14 = X"123C"
               DISPLAY "UNSIGNED-PACKED-SIGN-C SAME"
           ELSE DISPLAY "UNSIGNED-PACKED-SIGN-C CHANGED" END-IF.
           IF G-15 = X"8000"
               DISPLAY "BINARY-LIMIT SAME"
           ELSE DISPLAY "BINARY-LIMIT CHANGED" END-IF.
           IF G-16 = X"00200020"
               DISPLAY "NATIONAL-SPACES SAME"
           ELSE DISPLAY "NATIONAL-SPACES CHANGED" END-IF.
           IF G-17 = X"8000000000000000"
               DISPLAY "FLOAT-NEGATIVE-ZERO SAME"
           ELSE DISPLAY "FLOAT-NEGATIVE-ZERO CHANGED" END-IF.
           CLOSE F.
           STOP RUN.
