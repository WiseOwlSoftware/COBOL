      *>--- conformance-case
      *> id: 2002-GR-14_6_7-2
      *> rules: [2002-GR-14.6.7-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.7 GR2 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CHR PIC X.
          88 IN-RANGE VALUE "0" THRU "Z" IN ASC.
       PROCEDURE DIVISION.
           MOVE "M" TO CHR
           IF IN-RANGE
               DISPLAY "M IN"
           ELSE
               DISPLAY "M OUT"
           END-IF
           MOVE "5" TO CHR
           IF IN-RANGE
               DISPLAY "5 IN"
           ELSE
               DISPLAY "5 OUT"
           END-IF
           MOVE "a" TO CHR
           IF IN-RANGE
               DISPLAY "a IN"
           ELSE
               DISPLAY "a OUT"
           END-IF
           STOP RUN.
