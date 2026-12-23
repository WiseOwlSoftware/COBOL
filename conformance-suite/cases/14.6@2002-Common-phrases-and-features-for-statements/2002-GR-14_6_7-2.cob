      *>--- conformance-case
      *> id: 2002-GR-14_6_7-2
      *> rules: [2002-GR-14.6.7-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.7 GR2: "When the IN alphabet-name phrase is
      *> specified, the collating sequence used for range evaluation
      *> is the collating sequence defined by that alphabet." DOWN
      *> lists the digits from 9 to 0, so in DOWN the range "7" THRU
      *> "4" is 7, 6, 5 and 4. The program collating sequence is
      *> STANDARD-1, in which that range is empty, so a compiler that
      *> reads the program's or the native sequence prints OUT five
      *> times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET DOWN-SEQ IS "9" "8" "7" "6" "5" "4" "3" "2" "1" "0".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CHR PIC X VALUE "0".
          88 IN-RANGE VALUE "7" THRU "4" IN DOWN-SEQ.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "8" TO CHR
           PERFORM SHOW
           MOVE "7" TO CHR
           PERFORM SHOW
           MOVE "5" TO CHR
           PERFORM SHOW
           MOVE "4" TO CHR
           PERFORM SHOW
           MOVE "3" TO CHR
           PERFORM SHOW
           STOP RUN.
       SHOW.
           IF IN-RANGE
               DISPLAY CHR " IN"
           ELSE
               DISPLAY CHR " OUT"
           END-IF.
