      *>--- conformance-case
      *> id: value_entry_valid_invalid_range_and_when
      *> rules: [DOC-A.4.14-7, 2014-DOC-A.4.13-7]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:A.4.14 item 7 (§2014:A.4.13 item 7): the VALUE clause of
      *> a content-validation-entry. The program has each part of the
      *> format: VALID, INVALID, a list, a range, and the WHEN phrase.
      *> S shows, item by item, whether VALIDATE found an error on
      *> content (E) or none (.).
      *>   1  10 is in 1 THRU 50, A is not forbidden, Y is allowed.
      *>   2  60 is outside the range, X is forbidden, Q is neither Y
      *>      nor N.
      *>   3  50 is the end of the range and in it. STRICT is 0, so the
      *>      entry of FLAG is not in effect and Q is no error.
      *>   4  51 is outside, Z is the second value forbidden, N is the
      *>      second one allowed.
      *> Fails if a part is read and not used: its item then shows . in
      *> 2 or 4, or E in 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STRICT      PIC 9 VALUE 1.
       01  REC.
           05  QTY     PIC 99.
               88  VALUES 1 THRU 50 ARE VALID.
           05  KIND    PIC X.
               88  VALUES "X" "Z" ARE INVALID.
           05  FLAG    PIC X.
               88  VALUES "Y" "N" ARE VALID WHEN STRICT = 1.
       01  S.
           05  S1      PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR QTY
               VALIDATE-STATUS "." WHEN NO ERROR ON CONTENT FOR QTY.
           05  S2      PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR KIND
               VALIDATE-STATUS "." WHEN NO ERROR ON CONTENT FOR KIND.
           05  S3      PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR FLAG
               VALIDATE-STATUS "." WHEN NO ERROR ON CONTENT FOR FLAG.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "10AY" TO REC
           VALIDATE REC
           DISPLAY "1 " S
           MOVE "60XQ" TO REC
           VALIDATE REC
           DISPLAY "2 " S
           MOVE 0 TO STRICT
           MOVE "50AQ" TO REC
           VALIDATE REC
           DISPLAY "3 " S
           MOVE 1 TO STRICT
           MOVE "51ZN" TO REC
           VALIDATE REC
           DISPLAY "4 " S
           STOP RUN.
