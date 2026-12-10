      *>--- conformance-case
      *> id: pb6070_line_sequential_varying_refused_below_2023
      *> rules: [GR-13.18.43.4-7, GR-14.9.30.4-15]
      *> source-format: fixed
      *>---
      *> kb/Work PB6070 - the line sequential READ of pb6070_line_sequential_varying_max_above_descriptions
      *> rests on ORGANIZATION IS LINE SEQUENTIAL, introduced by COBOL-2023 (12.4.5.10.3 GR2), so it is
      *> refused below it on that gate and runs only at 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB6070B.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT FR ASSIGN TO "PB6070B.DAT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW.
       01 RW PIC X(130).
       FD FR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 R80 PIC X(80).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DR PIC 999.
       01 DRE PIC ZZ9.
       01 W PIC X(130).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FW.
           MOVE SPACES TO RW.
           MOVE ALL "A" TO RW(1:99).
           MOVE "Z" TO RW(100:1).
           WRITE RW.
           MOVE ALL "B" TO RW(1:129).
           MOVE "Y" TO RW(130:1).
           WRITE RW.
           CLOSE FW.
           OPEN INPUT FR.
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W100=" W(100:1)
               " W101=" W(101:1).
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W120=" W(120:1).
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W10=" W(10:1).
           READ FR INTO W AT END DISPLAY "EOF".
           DISPLAY "FS=" FS.
           CLOSE FR.
           STOP RUN.
