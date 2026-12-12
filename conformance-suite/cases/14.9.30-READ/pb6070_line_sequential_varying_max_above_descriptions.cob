      *>--- conformance-case
      *> id: pb6070_line_sequential_varying_max_above_descriptions
      *> rules: [GR-13.18.43.4-7, GR-13.18.43.4-15, GR-14.9.30.4-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> READ of a LINE SEQUENTIAL file whose RECORD IS VARYING ... TO integer-3 exceeds its one record
      *> description (80 positions); integer-3 is 120.
      *> §2023:13.18.43.4 GR7: "Integer-3 specifies the maximum number of bytes in any record of the file."
      *> §2023:13.18.43.4 GR15: DEPENDING ON's item "will indicate the number of bytes in the record just read".
      *> §2023:14.9.30.4 GR15: a record longer than the maximum size "is truncated on the right to the maximum
      *>   size", the READ is successful with status '06', and "the file position indicator will reference the
      *>   next unread character in the record".
      *> The maximum a record of this file has is the clause's 120, so:
      *> line 1 (100 positions, A to column 99 and Z in column 100): inside the maximum, FS=00 and DR=100,
      *>   INTO sends the 100 positions (§2023:13.18.43.4 GR16a), so W(100:1) is Z.
      *> line 2 (130 positions, B and a Y in column 130): truncated to 120, FS=06 and DR=120; the next READ
      *>   delivers the remaining 10 positions (columns 121 to 130): FS=00, DR= 10, and W(10:1) is Y.
      *> then end of file, FS=10.
      *> EXPECTED OUTPUT, derived: the five lines below.
      *> Each leg can fail: a bound at the description's 80 positions made line 1 status 06 with DR=80.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB6070A.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT FR ASSIGN TO "PB6070A.DAT"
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
