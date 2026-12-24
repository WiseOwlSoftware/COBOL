      *>--- conformance-case
      *> id: suite14_locale_picture_digits
      *> rules: [SR-13.18.40.3-35, 2014-SR-13.18.40.2-32]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR32, of a format 2 (LOCALE) PICTURE clause:
      *> "The number of digit positions described by character-string-1
      *> shall range from 1 through 31."
      *> The legal side at both ends: one digit position and 31. No
      *> locale is named, so the current one is used, and nothing it
      *> decides (separators, grouping) is shown: the size of each item
      *> is integer-1 of its SIZE phrase, and a value edited into the
      *> item and moved from it under the same locale comes back, so
      *> all 31 digit positions exist. 199 character positions hold 31
      *> digits and any separators between them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOCDG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L1  PIC 9 LOCALE SIZE IS 12.
       01  L31 PIC 9(31) LOCALE SIZE IS 199.
       01  LZ  PIC Z(30)9 LOCALE SIZE IS 199.
       01  N1  PIC 9 VALUE 0.
       01  N31 PIC 9(31) VALUE 0.
       01  NZ  PIC 9(31) VALUE 0.
       01  V31 PIC 9(31) VALUE 9876543210987654321098765432109.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH(L1) = 12
               AND FUNCTION LENGTH(L31) = 199
               DISPLAY "SIZE OK"
           ELSE
               DISPLAY "SIZE ?"
           END-IF
           MOVE 7 TO L1
           MOVE L1 TO N1
           IF N1 = 7
               DISPLAY "1 DIGIT OK"
           ELSE
               DISPLAY "1 DIGIT ?"
           END-IF
           MOVE V31 TO L31
           MOVE L31 TO N31
           IF N31 = V31
               DISPLAY "31 DIGITS OK"
           ELSE
               DISPLAY "31 DIGITS ?"
           END-IF
           MOVE V31 TO LZ
           MOVE LZ TO NZ
           IF NZ = V31
               DISPLAY "31 SUPPRESSED OK"
           ELSE
               DISPLAY "31 SUPPRESSED ?"
           END-IF
           STOP RUN.
