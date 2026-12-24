      *>--- conformance-case
      *> id: suite14_national_editing_characters
      *> rules: [2014-GR-8.1.1-p13, 2014-GR-8.1.1-p15, GR-8.1.2-p13,
      *>    GR-8.1.2-p15]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.1.1 (§2023:8.1.2): the implementor specifies "one and
      *> only one national coded character value associated with each
      *> of the following COBOL elements", among them SPACE, QUOTE and
      *> ZERO associated with a national item, the space filling and
      *> the editing characters.
      *> Each line compares the characters that editing, space filling
      *> or a digit stores in a national item with the national literal
      *> of the same characters, or with the figurative constant. A
      *> second value for one of them would give NO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5EACFEE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC NBN0N/N.
       01  E2 PIC -9,999.9 USAGE NATIONAL.
       01  E3 PIC +Z,ZZ9 USAGE NATIONAL.
       01  E4 PIC **9 USAGE NATIONAL.
       01  E5 PIC 99CR USAGE NATIONAL.
       01  E6 PIC 99DB USAGE NATIONAL.
       01  E7 PIC +9.9E+99 USAGE NATIONAL.
       01  D1 PIC 9(3) USAGE NATIONAL VALUE 105.
       01  N3 PIC N(3).
       01  N1 PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"ABCD" TO E1
           DISPLAY "B, 0 AND /"
           IF E1 = N"A B0C/D" DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           IF E1 (2:1) = SPACE DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           IF E1 (4:1) = ZERO DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           MOVE -1234.5 TO E2
           DISPLAY "MINUS, COMMA AND PERIOD"
           IF E2 = N"-1,234.5" DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           MOVE 5 TO E3
           DISPLAY "PLUS AND SUPPRESSED DIGITS"
           IF E3 = N"+    5" DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           IF E3 (2:4) = SPACE DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           MOVE 5 TO E4
           DISPLAY "ASTERISK"
           IF E4 = N"**5" DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           MOVE -5 TO E5 E6
           DISPLAY "CR AND DB"
           IF E5 = N"05CR" DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           IF E6 = N"05DB" DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           MOVE 1500 TO E7
           DISPLAY "E"
           IF E7 = N"+1.5E+03" DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           DISPLAY "DIGIT 0"
           IF D1 (2:1) = ZERO DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           IF D1 (2:1) = E1 (4:1) DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           MOVE N"A" TO N3
           DISPLAY "SPACE FILLING"
           IF N3 (2:2) = N"  " DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           MOVE QUOTE TO N1
           DISPLAY "QUOTE"
           IF N1 = N'"' DISPLAY "YES" ELSE DISPLAY "NO" END-IF
           STOP RUN.
