      *>--- conformance-case
      *> id: pb6070_rewrite_record_relative_past_description
      *> rules: [GR-13.18.43.4-2, GR-14.9.33.4-2, GR-14.9.35.4-16, GR-14.9.35.4-18, GR-14.9.35.4-20,
      *>    GR-13.18.43.4-10]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> REWRITE of a record sequential and a relative record that the READ
      *> delivered whole past the one record description: RECORD IS VARYING 1
      *> TO 120 over a PIC X(110) record (legal, §2023:13.18.43.3 SR4). Positions
      *> 111 to 120 of the record area (§2023:13.18.43.4 GR2: the RECORD clause
      *> "specifies the size of records in the record area") hold what the READ
      *> delivered, so a REWRITE at DR=120 writes them back as read, never spaces.
      *> Each file holds two 120-byte records: A x119 Z and B x119 Y.
      *> SEQUENTIAL. rec 1: X into column 1, REWRITE at DR=120: '00'.
      *>   rec 2: DR=115, not the size of the record replaced:
      *>   §2023:14.9.35.4 GR16 '44', the record unchanged.
      *> RELATIVE. rec 1: as above, '00'. rec 2: DR=121, above integer-3:
      *>   §2023:14.9.35.4 GR20 '44', the record unchanged. (GR18: a relative
      *>   record's size may differ, so the length itself is no refusal.)
      *> Read back: X A..A Z (columns 1, 110, 111, 120) and B..B Y.
      *> Each '44' runs the USE procedure (§2023:14.9.49.4), which displays the
      *>   status and resumes at the next statement (§2023:14.9.33.4 GR2).
      *> EXPECTED OUTPUT, derived from those rules: the lines below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6070S.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SR ASSIGN TO "PB6070S.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT RW ASSIGN TO "PB6070T.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL.
           SELECT RR ASSIGN TO "PB6070T.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SW RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DW.
       01 SWR PIC X(120).
       FD SR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 SRR PIC X(110).
       FD RW RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DW.
       01 RWR PIC X(120).
       FD RR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 RRR PIC X(110).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DR PIC 999.
       01 DRE PIC ZZ9.
       01 DW PIC 999 VALUE 120.
       01 W PIC X(120).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SR RR.
       D-IO-P.
           DISPLAY "USE FS=" FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT SW RW.
           MOVE ALL "A" TO SWR.
           MOVE "Z" TO SWR(120:1).
           MOVE SWR TO RWR.
           WRITE SWR.
           WRITE RWR.
           MOVE ALL "B" TO SWR.
           MOVE "Y" TO SWR(120:1).
           MOVE SWR TO RWR.
           WRITE SWR.
           WRITE RWR.
           CLOSE SW RW.
           OPEN I-O SR.
           READ SR.
           MOVE DR TO DRE
           DISPLAY "SEQ READ1 FS=" FS " DR=" DRE.
           MOVE "X" TO SRR(1:1).
           REWRITE SRR.
           DISPLAY "SEQ REWRITE1 FS=" FS.
           READ SR.
           MOVE DR TO DRE
           DISPLAY "SEQ READ2 FS=" FS " DR=" DRE.
           MOVE "X" TO SRR(1:1).
           MOVE 115 TO DR.
           REWRITE SRR.
           DISPLAY "SEQ REWRITE2 FS=" FS.
           CLOSE SR.
           OPEN I-O RR.
           READ RR.
           MOVE DR TO DRE
           DISPLAY "REL READ1 FS=" FS " DR=" DRE.
           MOVE "X" TO RRR(1:1).
           REWRITE RRR.
           DISPLAY "REL REWRITE1 FS=" FS.
           READ RR.
           MOVE DR TO DRE
           DISPLAY "REL READ2 FS=" FS " DR=" DRE.
           MOVE "X" TO RRR(1:1).
           MOVE 121 TO DR.
           REWRITE RRR.
           DISPLAY "REL REWRITE2 FS=" FS.
           CLOSE RR.
           OPEN INPUT SR RR.
           PERFORM 2 TIMES
               MOVE ALL "*" TO W
               READ SR INTO W
               MOVE DR TO DRE
               DISPLAY "SEQ FS=" FS " DR=" DRE " [" W(1:1) "|" W(110:2)
                   "|" W(120:1) "]"
           END-PERFORM.
           PERFORM 2 TIMES
               MOVE ALL "*" TO W
               READ RR INTO W
               MOVE DR TO DRE
               DISPLAY "REL FS=" FS " DR=" DRE " [" W(1:1) "|" W(110:2)
                   "|" W(120:1) "]"
           END-PERFORM.
           CLOSE SR RR.
           STOP RUN.
