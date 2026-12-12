      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5801_linage_level66_85
      *> rules: [1985-SR-VII.3.7.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5801. §1985:VII.3.7.3 SR1: "Data-name-1, data-name-2,
      *>   data-name-3, data-name-4 must reference elementary unsigned
      *>   numeric integer data items". Each is a level 66 entry renaming
      *>   one PIC 99 item, and §1985:VI.5.11.4 GR2 gives it "all of the
      *>   data attributes of data-name-2", so each operand is legal.
      *> DERIVATION. Page body 4 (L66), footing area from line 3 (F66,
      *>   §1985:VII.3.7.4 GR3). §1985:VII.3.7.4 GR9: LINAGE-COUNTER is
      *>   "set to one at the time an OPEN statement with the OUTPUT
      *>   phrase" is executed, and each WRITE BEFORE ADVANCING 1 LINE
      *>   increments it by 1: 2, 3, 4. §1985:VII.4.7.4 GR18: the
      *>   end-of-page condition occurs when a WRITE with END-OF-PAGE
      *>   makes LINAGE-COUNTER "equal or exceed" data-name-2's value:
      *>   not on the first WRITE (2), on the second (3) and third (4);
      *>   4 does not exceed the page body, so no page overflow.
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801) or reads a LINAGE value from anywhere but the storage
      *>   each 66 entry renames.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801LN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO P5801LN.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD
           LINAGE IS L66 LINES WITH FOOTING AT F66
               LINES AT TOP T66 LINES AT BOTTOM B66.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-L PIC 99 VALUE 4.
           02  G-F PIC 99 VALUE 3.
           02  G-T PIC 99 VALUE 1.
           02  G-B PIC 99 VALUE 1.
       66  L66 RENAMES G-L.
       66  F66 RENAMES G-F.
       66  T66 RENAMES G-T.
       66  B66 RENAMES G-B.
       01  W-LC PIC 9.
       01  W-LC-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE LINAGE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "OPEN " W-LC-E.
           MOVE "LINE ONE" TO R1.
           WRITE R1 BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP-1"
               NOT AT END-OF-PAGE DISPLAY "NOEOP-1"
           END-WRITE.
           MOVE LINAGE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "LC " W-LC-E.
           MOVE "LINE TWO" TO R1.
           WRITE R1 BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP-2"
               NOT AT END-OF-PAGE DISPLAY "NOEOP-2"
           END-WRITE.
           MOVE LINAGE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "LC " W-LC-E.
           MOVE "LINE THREE" TO R1.
           WRITE R1 BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP-3"
               NOT AT END-OF-PAGE DISPLAY "NOEOP-3"
           END-WRITE.
           MOVE LINAGE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "LC " W-LC-E.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB5801LN.
      *>--- test
      *> id: 1985-SR-VII_3_7_3-2
      *> rules: [1985-SR-VII.3.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.7.3 SR2 (THE LINAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS PAGE-LEN OF LIMITS-A LINES
           WITH FOOTING AT FOOT-AT OF LIMITS-A
           LINES AT TOP TOP-M OF LIMITS-A
           LINES AT BOTTOM BOT-M OF LIMITS-A.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  LIMITS-A.
           05 PAGE-LEN PIC 99 VALUE 20.
           05 FOOT-AT  PIC 99 VALUE 18.
           05 TOP-M    PIC 99 VALUE 2.
           05 BOT-M    PIC 99 VALUE 2.
       01  LIMITS-B.
           05 PAGE-LEN PIC 99 VALUE 30.
           05 FOOT-AT  PIC 99 VALUE 28.
           05 TOP-M    PIC 99 VALUE 3.
           05 BOT-M    PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           MOVE "LINE ONE" TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING 1 LINE.
           CLOSE PRT-FILE.
           DISPLAY "LINAGE OK".
           EXIT PROGRAM.
       END PROGRAM LINQUAL.
      *>--- test
      *> id: g85_bf10_07
      *> rules: [1985-SR-VII.3.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.7.3 SR2 - "Data-name-1, data-name-2, data-name-3,
      *> data-name-4 may be qualified." All four LINAGE data-names are written
      *> OF PG-A; PG-B holds items of the same names with other values.
      *> Derivation (§1985:VII.3.7.4 GR9 d, GR9 c 2; §1985:VII.4.7.4 GR18):
      *> LINAGE-COUNTER is 1 after OPEN OUTPUT; each WRITE BEFORE ADVANCING 1
      *> LINE adds 1; the end-of-page condition occurs when a WRITE makes it
      *> equal or exceed the footing value, FT OF PG-A = 3.
      *>   W1 LC=2       : no end-of-page (2 < 3).
      *>   EOP W2 / W2 LC=3 : end-of-page at the second WRITE (3 >= 3); with
      *>                   FT OF PG-B (40) it would not occur.
      *>   W3 OVERFLOW   : BEFORE ADVANCING 5 LINES from 3 would exceed LN OF
      *>                   PG-A (6): page overflow repositions to the next
      *>                   logical page, LINAGE-COUNTER is reset to one (GR9 c 4)
      *>                   so it is below 8; with LN OF PG-B (50) it would be 8.
      *> TOP and BOTTOM (data-name-3, -4, both 0 OF PG-A) are accepted; their
      *> lines are not observed (the print file's layout is implementor's).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1007.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "bf1007.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF
           LABEL RECORDS ARE OMITTED
           LINAGE IS LN OF PG-A LINES
               WITH FOOTING AT FT OF PG-A
               LINES AT TOP TP OF PG-A
               LINES AT BOTTOM BT OF PG-A.
       01  PREC                    PIC X(10).
       WORKING-STORAGE SECTION.
       01  PG-A.
           05  LN                  PIC 99 VALUE 6.
           05  FT                  PIC 99 VALUE 3.
           05  TP                  PIC 9 VALUE 0.
           05  BT                  PIC 9 VALUE 0.
       01  PG-B.
           05  LN                  PIC 99 VALUE 50.
           05  FT                  PIC 99 VALUE 40.
           05  TP                  PIC 9 VALUE 2.
           05  BT                  PIC 9 VALUE 2.
       01  WS-LC                   PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRTF.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "OPEN LC=" WS-LC-E.
           MOVE "LINE 1" TO PREC.
           WRITE PREC BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP W1".
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "W1 LC=" WS-LC-E.
           MOVE "LINE 2" TO PREC.
           WRITE PREC BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP W2".
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "W2 LC=" WS-LC-E.
           MOVE "LINE 3" TO PREC.
           WRITE PREC BEFORE ADVANCING 5 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           IF WS-LC < 8
               DISPLAY "W3 OVERFLOW"
           ELSE
               DISPLAY "W3 SAME PAGE".
           CLOSE PRTF.
           EXIT PROGRAM.
       END PROGRAM G85BF1007.
