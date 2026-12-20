      *>--- conformance-case
      *> id: pb6070_rewrite_line_sequential_past_description
      *> rules: [GR-13.18.43.4-2, GR-14.9.33.4-2, GR-14.9.35.4-17]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> REWRITE of a LINE SEQUENTIAL record that the READ delivered whole past its
      *> one record description: RECORD IS VARYING 1 TO 120 over a PIC X(80)
      *> record (legal, §2023:13.18.43.3 SR4), so a 100-column line is one record
      *> of the file (§2023:13.18.43.4 GR7) and positions 81 to 100 of the record
      *> area (§2023:13.18.43.4 GR2: the RECORD clause "specifies the size of
      *> records in the record area") hold what the READ delivered.
      *> Three 100-column lines: A..A Z, B..B Y, C x80 D x10 E x9 F.
      *> rec 1: DR=100 (as read). REWRITE R80 after X into column 1: '00', and
      *>   columns 81-100 are written back as read (A..A Z), never spaces.
      *> rec 2: DR=110, more bytes than the record replaced:
      *>   §2023:14.9.35.4 GR17b '44', the line unchanged.
      *> rec 3: DR=90, fewer bytes: §2023:14.9.35.4 GR17c, the record is
      *>   space filled to the replaced record's 100 and replaces it, '00':
      *>   X, C x79, the D x10 of
      *>   columns 81-90 as read, then spaces in 91-100.
      *> Read back: each line whole (FS=00 DR=100).
      *> Each '44' runs the USE procedure (§2023:14.9.49.4), which displays the
      *>   status and resumes at the next statement (§2023:14.9.33.4 GR2).
      *> EXPECTED OUTPUT, derived from those rules: the lines below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB6070R.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT FR ASSIGN TO "PB6070R.DAT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW.
       01 RW PIC X(100).
       FD FR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 R80 PIC X(80).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DR PIC 999.
       01 DRE PIC ZZ9.
       01 W PIC X(120).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FR.
       D-IO-P.
           DISPLAY "USE FS=" FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT FW.
           MOVE ALL "A" TO RW.
           MOVE "Z" TO RW(100:1).
           WRITE RW.
           MOVE ALL "B" TO RW.
           MOVE "Y" TO RW(100:1).
           WRITE RW.
           MOVE ALL "C" TO RW.
           MOVE ALL "D" TO RW(81:10).
           MOVE ALL "E" TO RW(91:9).
           MOVE "F" TO RW(100:1).
           WRITE RW.
           CLOSE FW.
           OPEN I-O FR.
           READ FR.
           MOVE DR TO DRE
           DISPLAY "READ1 FS=" FS " DR=" DRE.
           MOVE "X" TO R80(1:1).
           REWRITE R80.
           DISPLAY "REWRITE1 FS=" FS.
           READ FR.
           MOVE DR TO DRE
           DISPLAY "READ2 FS=" FS " DR=" DRE.
           MOVE "X" TO R80(1:1).
           MOVE 110 TO DR.
           REWRITE R80.
           DISPLAY "REWRITE2 FS=" FS.
           READ FR.
           MOVE DR TO DRE
           DISPLAY "READ3 FS=" FS " DR=" DRE.
           MOVE "X" TO R80(1:1).
           MOVE 90 TO DR.
           REWRITE R80.
           DISPLAY "REWRITE3 FS=" FS.
           CLOSE FR.
           OPEN INPUT FR.
           PERFORM 3 TIMES
               MOVE ALL "*" TO W
               READ FR INTO W
               MOVE DR TO DRE
               DISPLAY "FS=" FS " DR=" DRE " [" W(1:2) "|" W(80:2)
                   "|" W(90:2) "|" W(99:2) "]"
           END-PERFORM.
           CLOSE FR.
           STOP RUN.
