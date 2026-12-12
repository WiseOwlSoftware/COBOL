*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb334_read_previous_sequential_2002
*> rules: [GR-14.9.30.4-19, GR-14.9.30.4-21]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB334 — READ ... PREVIOUS on a file with SEQUENTIAL organization, the 2002 leg.
      *> Until PB334 this arm of the binder never called readDirection(): PREVIOUS bound as a forward
      *> read at every edition and the COBOL0900 gate never fired.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.30.4 GR19 - "An implicit or explicit NEXT phrase or a PREVIOUS phrase results in a
      *>    sequential read", so every READ here is Format 1 (12.4.5.5.2 SR2 bars ACCESS RANDOM/DYNAMIC
      *>    on a sequential file, and 14.9.30.3 SR8 then implies NEXT when no direction is written).
      *>  14.9.30.4 GR21 "When the file is a sequential file":
      *>    b) file position indicator established by a prior OPEN -> "the first existing record that is
      *>       selected is made available, regardless of whether NEXT or PREVIOUS is specified"  (R1, R9)
      *>    c) established by a prior successful READ -> the first existing record whose number is
      *>       "greater than the file position indicator if NEXT ... or is less than the file position
      *>       indicator if PREVIOUS"                                        (R2-R7)
      *>    e) no such record -> the at end condition                        (R8)
      *>    f) the indicator becomes the number of the record made available (R4 proves it: the forward
      *>       read after a backward one resumes from the REPOSITIONED indicator, not from record 3)
      *>  14.9.30.4 GR24 a)/c) - the at end condition sets '10' and transfers control to the AT END
      *>    imperative                                                       (R8)
      *>  14.9.35.4 GR5 - "the operating environment logically replaces the record that was accessed by
      *>    the READ statement", so the REWRITE after a backward READ replaces RECORD 1        (RW)
      *>
      *> EDITIONS: Annex E is INFORMATIVE and its only READ-positioning change, E.2 item 22, amends the
      *> INDEXED after-OPEN rule (GR21 d.3); the SEQUENTIAL block prints rule b) unamended in 2023, so
      *> this behaviour is identical at 2002, 2014 and 2023 -- which is what the three copies of this
      *> program assert. At --std 85 the whole program is rejected: negative/pb334-read-previous-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334P2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb334p2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT VRF ASSIGN TO "pb334v2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-V.
           SELECT EMF ASSIGN TO "pb334e2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-E.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC        PIC X(4).
       FD  VRF RECORD IS VARYING IN SIZE FROM 3 TO 8
               DEPENDING ON WS-LEN.
       01  VR-REC        PIC X(8).
       FD  EMF.
       01  EM-REC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       01  WS-V          PIC XX.
       01  WS-E          PIC XX.
       01  WS-LEN        PIC 9(4) COMP.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SQF
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           MOVE "BBBB" TO SQ-REC
           WRITE SQ-REC
           MOVE "CCCC" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
      *> Phase 1 - the walk. GR21 b) for R1, then c) both ways.
           OPEN INPUT SQF
           READ SQF NEXT RECORD
           DISPLAY "R1=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R2=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R3=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R4=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R5=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R6=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R7=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
               AT END DISPLAY "R8=ATEND|" WS-ST
           END-READ
           CLOSE SQF
      *> Phase 2 - GR21 b) on its own: after OPEN, PREVIOUS gives the FIRST record.
           OPEN INPUT SQF
           READ SQF PREVIOUS RECORD
           DISPLAY "R9=" SQ-REC "|" WS-ST
           CLOSE SQF
      *> Phase 3 - 14.9.35.4 GR5: the backward read establishes the REWRITE target.
           OPEN I-O SQF
           READ SQF NEXT RECORD
           READ SQF NEXT RECORD
           READ SQF PREVIOUS RECORD
           MOVE "AZZZ" TO SQ-REC
           REWRITE SQ-REC
           CLOSE SQF
           OPEN INPUT SQF
           READ SQF NEXT RECORD
           DISPLAY "RW=" SQ-REC "|" WS-ST
           CLOSE SQF
      *> Phase 4 - the same GR21 rules on a RECORD VARYING file, whose frames are NOT uniformly
      *> wide: the record number still selects the record, and 13.18.43 GR15 restores each record's
      *> length into the DEPENDING item on the way back.
           OPEN OUTPUT VRF
           MOVE 3 TO WS-LEN
           MOVE "AAA" TO VR-REC
           WRITE VR-REC
           MOVE 6 TO WS-LEN
           MOVE "BBBBBB" TO VR-REC
           WRITE VR-REC
           MOVE 4 TO WS-LEN
           MOVE "CCCC" TO VR-REC
           WRITE VR-REC
           CLOSE VRF
           OPEN INPUT VRF
           READ VRF NEXT RECORD
           READ VRF NEXT RECORD
           READ VRF NEXT RECORD
           DISPLAY "V3=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
           DISPLAY "V4=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
           DISPLAY "V5=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
               AT END DISPLAY "V6=ATEND|" WS-V
           END-READ
           CLOSE VRF
      *> Phase 5 - GR21 e) on an EMPTY file. Rule b) targets the first record and there is none, so
      *> this is the at end condition ('10' + the AT END imperative), NOT a positioning failure.
           OPEN OUTPUT EMF
           CLOSE EMF
           OPEN INPUT EMF
           READ EMF PREVIOUS RECORD
               AT END DISPLAY "E1=ATEND|" WS-E
           END-READ
           CLOSE EMF
           GOBACK.
END PROGRAM PB334P2.
*>--- test
*> id: pb334_read_previous_sequential_2014
*> rules: [GR-14.9.30.4-19, GR-14.9.30.4-21]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB334 — READ ... PREVIOUS on a file with SEQUENTIAL organization, the 2014 leg.
      *> Until PB334 this arm of the binder never called readDirection(): PREVIOUS bound as a forward
      *> read at every edition and the COBOL0900 gate never fired.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.30.4 GR19 - "An implicit or explicit NEXT phrase or a PREVIOUS phrase results in a
      *>    sequential read", so every READ here is Format 1 (12.4.5.5.2 SR2 bars ACCESS RANDOM/DYNAMIC
      *>    on a sequential file, and 14.9.30.3 SR8 then implies NEXT when no direction is written).
      *>  14.9.30.4 GR21 "When the file is a sequential file":
      *>    b) file position indicator established by a prior OPEN -> "the first existing record that is
      *>       selected is made available, regardless of whether NEXT or PREVIOUS is specified"  (R1, R9)
      *>    c) established by a prior successful READ -> the first existing record whose number is
      *>       "greater than the file position indicator if NEXT ... or is less than the file position
      *>       indicator if PREVIOUS"                                        (R2-R7)
      *>    e) no such record -> the at end condition                        (R8)
      *>    f) the indicator becomes the number of the record made available (R4 proves it: the forward
      *>       read after a backward one resumes from the REPOSITIONED indicator, not from record 3)
      *>  14.9.30.4 GR24 a)/c) - the at end condition sets '10' and transfers control to the AT END
      *>    imperative                                                       (R8)
      *>  14.9.35.4 GR5 - "the operating environment logically replaces the record that was accessed by
      *>    the READ statement", so the REWRITE after a backward READ replaces RECORD 1        (RW)
      *>
      *> EDITIONS: Annex E is INFORMATIVE and its only READ-positioning change, E.2 item 22, amends the
      *> INDEXED after-OPEN rule (GR21 d.3); the SEQUENTIAL block prints rule b) unamended in 2023, so
      *> this behaviour is identical at 2002, 2014 and 2023 -- which is what the three copies of this
      *> program assert. At --std 85 the whole program is rejected: negative/pb334-read-previous-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334P4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb334p4.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT VRF ASSIGN TO "pb334v4.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-V.
           SELECT EMF ASSIGN TO "pb334e4.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-E.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC        PIC X(4).
       FD  VRF RECORD IS VARYING IN SIZE FROM 3 TO 8
               DEPENDING ON WS-LEN.
       01  VR-REC        PIC X(8).
       FD  EMF.
       01  EM-REC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       01  WS-V          PIC XX.
       01  WS-E          PIC XX.
       01  WS-LEN        PIC 9(4) COMP.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SQF
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           MOVE "BBBB" TO SQ-REC
           WRITE SQ-REC
           MOVE "CCCC" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
      *> Phase 1 - the walk. GR21 b) for R1, then c) both ways.
           OPEN INPUT SQF
           READ SQF NEXT RECORD
           DISPLAY "R1=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R2=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R3=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R4=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R5=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R6=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R7=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
               AT END DISPLAY "R8=ATEND|" WS-ST
           END-READ
           CLOSE SQF
      *> Phase 2 - GR21 b) on its own: after OPEN, PREVIOUS gives the FIRST record.
           OPEN INPUT SQF
           READ SQF PREVIOUS RECORD
           DISPLAY "R9=" SQ-REC "|" WS-ST
           CLOSE SQF
      *> Phase 3 - 14.9.35.4 GR5: the backward read establishes the REWRITE target.
           OPEN I-O SQF
           READ SQF NEXT RECORD
           READ SQF NEXT RECORD
           READ SQF PREVIOUS RECORD
           MOVE "AZZZ" TO SQ-REC
           REWRITE SQ-REC
           CLOSE SQF
           OPEN INPUT SQF
           READ SQF NEXT RECORD
           DISPLAY "RW=" SQ-REC "|" WS-ST
           CLOSE SQF
      *> Phase 4 - the same GR21 rules on a RECORD VARYING file, whose frames are NOT uniformly
      *> wide: the record number still selects the record, and 13.18.43 GR15 restores each record's
      *> length into the DEPENDING item on the way back.
           OPEN OUTPUT VRF
           MOVE 3 TO WS-LEN
           MOVE "AAA" TO VR-REC
           WRITE VR-REC
           MOVE 6 TO WS-LEN
           MOVE "BBBBBB" TO VR-REC
           WRITE VR-REC
           MOVE 4 TO WS-LEN
           MOVE "CCCC" TO VR-REC
           WRITE VR-REC
           CLOSE VRF
           OPEN INPUT VRF
           READ VRF NEXT RECORD
           READ VRF NEXT RECORD
           READ VRF NEXT RECORD
           DISPLAY "V3=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
           DISPLAY "V4=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
           DISPLAY "V5=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
               AT END DISPLAY "V6=ATEND|" WS-V
           END-READ
           CLOSE VRF
      *> Phase 5 - GR21 e) on an EMPTY file. Rule b) targets the first record and there is none, so
      *> this is the at end condition ('10' + the AT END imperative), NOT a positioning failure.
           OPEN OUTPUT EMF
           CLOSE EMF
           OPEN INPUT EMF
           READ EMF PREVIOUS RECORD
               AT END DISPLAY "E1=ATEND|" WS-E
           END-READ
           CLOSE EMF
           GOBACK.
END PROGRAM PB334P4.
*>--- test
*> id: pb334_read_previous_sequential_2023
*> rules: [GR-14.9.30.4-19, GR-14.9.30.4-21]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB334 — READ ... PREVIOUS on a file with SEQUENTIAL organization, the 2023 leg.
      *> Until PB334 this arm of the binder never called readDirection(): PREVIOUS bound as a forward
      *> read at every edition and the COBOL0900 gate never fired.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.30.4 GR19 - "An implicit or explicit NEXT phrase or a PREVIOUS phrase results in a
      *>    sequential read", so every READ here is Format 1 (12.4.5.5.2 SR2 bars ACCESS RANDOM/DYNAMIC
      *>    on a sequential file, and 14.9.30.3 SR8 then implies NEXT when no direction is written).
      *>  14.9.30.4 GR21 "When the file is a sequential file":
      *>    b) file position indicator established by a prior OPEN -> "the first existing record that is
      *>       selected is made available, regardless of whether NEXT or PREVIOUS is specified"  (R1, R9)
      *>    c) established by a prior successful READ -> the first existing record whose number is
      *>       "greater than the file position indicator if NEXT ... or is less than the file position
      *>       indicator if PREVIOUS"                                        (R2-R7)
      *>    e) no such record -> the at end condition                        (R8)
      *>    f) the indicator becomes the number of the record made available (R4 proves it: the forward
      *>       read after a backward one resumes from the REPOSITIONED indicator, not from record 3)
      *>  14.9.30.4 GR24 a)/c) - the at end condition sets '10' and transfers control to the AT END
      *>    imperative                                                       (R8)
      *>  14.9.35.4 GR5 - "the operating environment logically replaces the record that was accessed by
      *>    the READ statement", so the REWRITE after a backward READ replaces RECORD 1        (RW)
      *>
      *> EDITIONS: Annex E is INFORMATIVE and its only READ-positioning change, E.2 item 22, amends the
      *> INDEXED after-OPEN rule (GR21 d.3); the SEQUENTIAL block prints rule b) unamended in 2023, so
      *> this behaviour is identical at 2002, 2014 and 2023 -- which is what the three copies of this
      *> program assert. At --std 85 the whole program is rejected: negative/pb334-read-previous-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334P3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb334p3.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT VRF ASSIGN TO "pb334v3.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-V.
           SELECT EMF ASSIGN TO "pb334e3.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-E.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC        PIC X(4).
       FD  VRF RECORD IS VARYING IN SIZE FROM 3 TO 8
               DEPENDING ON WS-LEN.
       01  VR-REC        PIC X(8).
       FD  EMF.
       01  EM-REC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       01  WS-V          PIC XX.
       01  WS-E          PIC XX.
       01  WS-LEN        PIC 9(4) COMP.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SQF
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           MOVE "BBBB" TO SQ-REC
           WRITE SQ-REC
           MOVE "CCCC" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
      *> Phase 1 - the walk. GR21 b) for R1, then c) both ways.
           OPEN INPUT SQF
           READ SQF NEXT RECORD
           DISPLAY "R1=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R2=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R3=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R4=" SQ-REC "|" WS-ST
           READ SQF NEXT RECORD
           DISPLAY "R5=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R6=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
           DISPLAY "R7=" SQ-REC "|" WS-ST
           READ SQF PREVIOUS RECORD
               AT END DISPLAY "R8=ATEND|" WS-ST
           END-READ
           CLOSE SQF
      *> Phase 2 - GR21 b) on its own: after OPEN, PREVIOUS gives the FIRST record.
           OPEN INPUT SQF
           READ SQF PREVIOUS RECORD
           DISPLAY "R9=" SQ-REC "|" WS-ST
           CLOSE SQF
      *> Phase 3 - 14.9.35.4 GR5: the backward read establishes the REWRITE target.
           OPEN I-O SQF
           READ SQF NEXT RECORD
           READ SQF NEXT RECORD
           READ SQF PREVIOUS RECORD
           MOVE "AZZZ" TO SQ-REC
           REWRITE SQ-REC
           CLOSE SQF
           OPEN INPUT SQF
           READ SQF NEXT RECORD
           DISPLAY "RW=" SQ-REC "|" WS-ST
           CLOSE SQF
      *> Phase 4 - the same GR21 rules on a RECORD VARYING file, whose frames are NOT uniformly
      *> wide: the record number still selects the record, and 13.18.43 GR15 restores each record's
      *> length into the DEPENDING item on the way back.
           OPEN OUTPUT VRF
           MOVE 3 TO WS-LEN
           MOVE "AAA" TO VR-REC
           WRITE VR-REC
           MOVE 6 TO WS-LEN
           MOVE "BBBBBB" TO VR-REC
           WRITE VR-REC
           MOVE 4 TO WS-LEN
           MOVE "CCCC" TO VR-REC
           WRITE VR-REC
           CLOSE VRF
           OPEN INPUT VRF
           READ VRF NEXT RECORD
           READ VRF NEXT RECORD
           READ VRF NEXT RECORD
           DISPLAY "V3=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
           DISPLAY "V4=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
           DISPLAY "V5=" VR-REC "|" WS-LEN "|" WS-V
           READ VRF PREVIOUS RECORD
               AT END DISPLAY "V6=ATEND|" WS-V
           END-READ
           CLOSE VRF
      *> Phase 5 - GR21 e) on an EMPTY file. Rule b) targets the first record and there is none, so
      *> this is the at end condition ('10' + the AT END imperative), NOT a positioning failure.
           OPEN OUTPUT EMF
           CLOSE EMF
           OPEN INPUT EMF
           READ EMF PREVIOUS RECORD
               AT END DISPLAY "E1=ATEND|" WS-E
           END-READ
           CLOSE EMF
           GOBACK.
END PROGRAM PB334P3.
*>--- test
*> id: pb3350_read_previous_varying_span
*> rules: [GR-14.9.30.4-19, GR-14.9.30.4-21]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3350 - READ ... PREVIOUS over a RECORD VARYING sequential file of 4100 records, whose
      *> frames are NOT uniformly wide (lengths 4 to 8). WiseOwl COBOL finds a frame by a checkpoint per
      *> 4096 frames and a window of the exact starts of the span being read, so 4100 records put the file's
      *> last four records in the SECOND span and every backward walk below crosses the span boundary
      *> (ordinal 4097 is the first record of span 2). The rule does not know of any span: it is the same
      *> record number as for a three-record file.
      *>
      *> THE RULES, and every expected value derived from them (no observation):
      *>  14.9.30.4 GR19 - "An implicit or explicit NEXT phrase or a PREVIOUS phrase results in a
      *>    sequential read".
      *>  14.9.30.4 GR21 c) - "If the file position indicator was established by a prior successful READ
      *>    statement, the first existing record in the physical file whose relative key number is greater
      *>    than the file position indicator if NEXT is specified or is less than the file position
      *>    indicator if PREVIOUS is specified" is made available. After the 4100th READ NEXT the indicator
      *>    is 4100, so the first PREVIOUS makes record 4099 available, then 4098 and so on to 1.
      *>  14.9.30.4 GR21 e) - "If no record is found that satisfies the above rules, the at end condition
      *>    exists": the PREVIOUS after record 1 is the at end condition, not a failure.
      *>  13.18.43 GR15 restores each record's length into the DEPENDING item (4 + MOD (n, 5) here).
      *>
      *> THE FILE: record n holds the 4-digit number n then "zzzz", written with the length
      *> 4 + MOD (n, 5), so record n's 4 digits are always whole and its tail is cut at 0 to 4 characters.
      *> WHY EACH LEG CAN FAIL: BACK counts the PREVIOUS reads that delivered the expected record (the
      *> number and the length); a frame index that mis-numbered a record at a span boundary makes BAD
      *> non-zero. SPAN is the walk that PREVIOUS makes from record 4098 across the boundary; it fails
      *> when ordinal 4097 or 4096 is taken from the wrong span.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3350A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VRF ASSIGN TO "pb3350a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-V.
       DATA DIVISION.
       FILE SECTION.
       FD  VRF RECORD IS VARYING IN SIZE FROM 4 TO 8
               DEPENDING ON WS-LEN.
       01  VR-REC.
           05  VR-NUM        PIC 9(4).
           05  VR-PAD        PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-V              PIC XX.
       01  WS-LEN            PIC 9(4) COMP.
       01  WS-N              PIC 9(5).
       01  WS-EXP            PIC 9(5).
       01  WS-BAD            PIC 9(5) VALUE 0.
       01  WS-BACK           PIC 9(5) VALUE 0.
       01  WS-GO             PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT VRF
           PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 4100
               MOVE WS-N TO VR-NUM
               MOVE ALL "z" TO VR-PAD
               COMPUTE WS-LEN = 4 + FUNCTION MOD (WS-N, 5)
               WRITE VR-REC
           END-PERFORM
           CLOSE VRF
      *> Phase 1 - read every record forward, then walk back over all of them.
           OPEN INPUT VRF
           PERFORM 4100 TIMES
               READ VRF NEXT RECORD
           END-PERFORM
           DISPLAY "FWD=" VR-NUM "|" WS-LEN "|" WS-V
           MOVE 4099 TO WS-EXP
           PERFORM UNTIL WS-GO = "N"
               READ VRF PREVIOUS RECORD
                   AT END
                       MOVE "N" TO WS-GO
                   NOT AT END
                       PERFORM CHECK-BACK
               END-READ
           END-PERFORM
           DISPLAY "BACK=" WS-BACK "|BAD=" WS-BAD "|" WS-V
           CLOSE VRF
      *> Phase 2 - the walk across the span boundary: forward to record 4098, then three backward.
           OPEN INPUT VRF
           PERFORM 4098 TIMES
               READ VRF NEXT RECORD
           END-PERFORM
           PERFORM 3 TIMES
               READ VRF PREVIOUS RECORD
               DISPLAY "SPAN=" VR-NUM "|" WS-LEN "|" WS-V
           END-PERFORM
           READ VRF NEXT RECORD
           DISPLAY "SPAN=" VR-NUM "|" WS-LEN "|" WS-V
           CLOSE VRF
           GOBACK.
       CHECK-BACK.
           IF VR-NUM NOT = WS-EXP OR WS-LEN NOT = 4 + FUNCTION MOD (WS-EXP, 5)
               ADD 1 TO WS-BAD
           END-IF
           ADD 1 TO WS-BACK
           SUBTRACT 1 FROM WS-EXP.
END PROGRAM PB3350A.
*>--- test
*> id: pb334-read-previous-85
*> rules: [GR-14.9.30.4-21]
*> portable: unverified
*>---
      *> kb/Work PB334 — READ ... PREVIOUS is a COBOL-2002 introduction (constructs.json
      *> `read-previous-2002`, COBOL0900). The gate keys on the bound read's KIND, and the
      *> sequential-organization node had no kind: this program compiled CLEAN at --std 85 while the
      *> identical statement on an INDEXED file was correctly rejected — one rule, two dispatch arms,
      *> one of them fixed. The behaviour leg is 2002|2014|2023/pb334_read_previous_sequential.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb334n85.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT SQF
           READ SQF PREVIOUS RECORD
               AT END CONTINUE
           END-READ
           CLOSE SQF
           STOP RUN.
*>--- test
*> id: pb343-read-previous-relative-85
*> rules: [GR-14.9.30.4-21]
*> portable: unverified
*>---
      *> kb/Work PB343 — READ ... PREVIOUS is a COBOL-2002 introduction (constructs.json
      *> `read-previous-2002`, COBOL0900).  The gate is ONE parse arm (VisitReadDirection), so it
      *> shall fire on the RELATIVE organization exactly as it does on the sequential one
      *> (negative/pb334-read-previous-85) and the indexed one
      *> (unit:EditionGateDiagnosticTests.ReadPrevious_At85_Registry0900_Not0860).  The
      *> behaviour leg is 2002|2014|2023/pb343_read_previous_relative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB343N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb343n85.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-K
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RL-REC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       01  WS-K          PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT RLF
           READ RLF PREVIOUS RECORD
               AT END CONTINUE
           END-READ
           CLOSE RLF
           STOP RUN.
*>--- test
*> id: pb343_read_previous_relative_2002
*> rules: [GR-14.9.30.4-21]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB343 — READ ... PREVIOUS on a file with RELATIVE organization, the 2002 leg.
      *> Until PB343 the connector applied the INDEXED block's after-OPEN carve-out here: a READ
      *> PREVIOUS immediately after OPEN INPUT returned the at end condition where the relative
      *> block's own rule b) owes the first existing record (kb/Work PB5742: at 2002 and 2014 the rule is
      *> the "less than or equal to" comparison below, not rule b)).
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.27.4 GR14 - "When the organization of the file referenced by file-name-1 is
      *>    sequential or relative and the INPUT or I-O phrase is specified in the OPEN statement,
      *>    the file position indicator for that file connector is set to 1."
      *>  14.9.30.4 GR21 "When the file is a relative file":
      *>    b) indicator established by a prior successful OPEN or START -> "the first existing
      *>       record that is selected is made available, REGARDLESS of whether NEXT or PREVIOUS is
      *>       specified" -- the 2023 text.  At 2002 the rule is the comparison of
      *>       §2002:14.8.29.3 GR18c.2, for PREVIOUS "the first existing record in the
      *>       physical file whose record number or key value is less than or equal to the file
      *>       position indicator"                                 (R1, S1, T1; S2 and T2 are NEXT)
      *>    c) established by a prior successful READ -> the first existing record whose relative
      *>       key number is "greater than the file position indicator if NEXT ... or is less than
      *>       the file position indicator if PREVIOUS"             (R2, R4, R5, R6)
      *>    e) no record found -> the at end condition               (R2, E1)
      *>    f) the indicator becomes the RRN of the record made available (R6 proves it: the
      *>       forward read after two backward ones resumes from the REPOSITIONED indicator)
      *>  14.9.30.4 GR24 a)/c) - the at end condition sets '10' and transfers control to the AT END
      *>    imperative                                              (R2, E1)
      *>  14.9.30.4 GR25 - a successful sequential READ MOVEs the RRN of the record made available
      *>    into the RELATIVE KEY item, which is what the middle field of each line shows
      *>  14.9.41.4 GR9 a)/b) - START sets the indicator to "the relative record number of the first
      *>    logical record in the file whose key satisfies the comparison", searching forward for
      *>    EQUAL/GREATER/NOT LESS/GREATER OR EQUAL and IN REVERSE ORDER for LESS/NOT GREATER/LESS
      *>    OR EQUAL; c) makes an unsatisfied comparison the invalid key condition.  So a relative
      *>    file's indicator, when a START established it, always names an EXISTING record  (T1, T2)
      *>
      *> WHY THE SPARSE FILE IS HERE.  On a DENSE file rule b) cannot be told apart from a backward
      *> walk that merely includes the indicator: both answer RRN 1.  The sparse file has its lowest
      *> record at RRN 5, so OPEN's indicator of 1 names an EMPTY slot: the 2023 direction-BLIND
      *> rule b) makes S1 (PREVIOUS) and S2 (NEXT) name the same record, the 2002/2014 comparison does not.
      *>
      *> EDITIONS: DIFFERENT at one point (kb/Work PB5742).  OPEN sets the indicator to 1
      *> (§2002:14.8.26.3 GR12, and the same in 2014), and for PREVIOUS the 2002/2014 rule is
      *> "less than or equal to" it, so the sparse file whose lowest record is RRN 5 is AT END
      *> for the READ PREVIOUS that follows the OPEN (S1=ATEND|10); 2023's direction-blind rule b)
      *> returns RRN 5 (see the 2023 copy).  A START names an existing record, so T1 is unchanged.
      *> At --std 85 the whole program is rejected: negative/pb343-read-previous-relative-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB343R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEN ASSIGN TO "pb343d2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS D-K
               FILE STATUS IS D-ST.
           SELECT SPA ASSIGN TO "pb343s2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS S-K
               FILE STATUS IS S-ST.
           SELECT EMP ASSIGN TO "pb343e2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS E-K
               FILE STATUS IS E-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  DEN.
       01  D-REC         PIC X(4).
       FD  SPA.
       01  S-REC         PIC X(4).
       FD  EMP.
       01  E-REC         PIC X(4).
       WORKING-STORAGE SECTION.
       01  D-ST          PIC XX.
       01  S-ST          PIC XX.
       01  E-ST          PIC XX.
       01  D-K           PIC 9(4).
       01  S-K           PIC 9(4).
       01  E-K           PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT DEN
           MOVE 1 TO D-K
           MOVE "AAAA" TO D-REC
           WRITE D-REC
           MOVE 2 TO D-K
           MOVE "BBBB" TO D-REC
           WRITE D-REC
           MOVE 3 TO D-K
           MOVE "CCCC" TO D-REC
           WRITE D-REC
           CLOSE DEN
      *> Phase 1 - rule b) on its own: PREVIOUS immediately after OPEN INPUT makes RRN 1
      *> available (indicator 1 per 14.9.27.4 GR14), and the SECOND backward read is then
      *> governed by rule c) - no RRN less than 1 exists, so rule e)'s at end condition.
           OPEN INPUT DEN
           READ DEN PREVIOUS RECORD
               AT END DISPLAY "R1=ATEND|" D-ST
               NOT AT END DISPLAY "R1=" D-REC "|" D-K "|" D-ST
           END-READ
           READ DEN PREVIOUS RECORD
               AT END DISPLAY "R2=ATEND|" D-ST
               NOT AT END DISPLAY "R2=" D-REC "|" D-K "|" D-ST
           END-READ
           CLOSE DEN
      *> Phase 2 - rule c) in both directions, and rule f).
           OPEN INPUT DEN
           READ DEN NEXT RECORD
           READ DEN NEXT RECORD
           READ DEN NEXT RECORD
           DISPLAY "R3=" D-REC "|" D-K "|" D-ST
           READ DEN PREVIOUS RECORD
           DISPLAY "R4=" D-REC "|" D-K "|" D-ST
           READ DEN PREVIOUS RECORD
           DISPLAY "R5=" D-REC "|" D-K "|" D-ST
           READ DEN NEXT RECORD
           DISPLAY "R6=" D-REC "|" D-K "|" D-ST
           CLOSE DEN
      *> Phase 3 - the SPARSE file: OPEN's indicator of 1 names an EMPTY slot.  PREVIOUS
      *> compares "less than or equal to" 1, so S1 is at end; NEXT's "greater than or equal to" gives S2.
           OPEN OUTPUT SPA
           MOVE 5 TO S-K
           MOVE "EEEE" TO S-REC
           WRITE S-REC
           MOVE 6 TO S-K
           MOVE "FFFF" TO S-REC
           WRITE S-REC
           CLOSE SPA
           OPEN INPUT SPA
           READ SPA PREVIOUS RECORD
               AT END DISPLAY "S1=ATEND|" S-ST
               NOT AT END DISPLAY "S1=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
           OPEN INPUT SPA
           READ SPA NEXT RECORD
               AT END DISPLAY "S2=ATEND|" S-ST
               NOT AT END DISPLAY "S2=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
      *> Phase 4 - rule b)'s START leg, forward and REVERSE START.  T2's START searches in
      *> reverse (14.9.41.4 GR9 b) and lands on RRN 5; rule b) then makes RRN 5 itself
      *> available to a FORWARD read, which is the same "regardless" from the other side.
           OPEN INPUT SPA
           MOVE 6 TO S-K
           START SPA KEY IS EQUAL TO S-K
               INVALID KEY DISPLAY "T1=BADSTART"
           END-START
           READ SPA PREVIOUS RECORD
               AT END DISPLAY "T1=ATEND|" S-ST
               NOT AT END DISPLAY "T1=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
           OPEN INPUT SPA
           MOVE 6 TO S-K
           START SPA KEY IS LESS THAN S-K
               INVALID KEY DISPLAY "T2=BADSTART"
           END-START
           READ SPA NEXT RECORD
               AT END DISPLAY "T2=ATEND|" S-ST
               NOT AT END DISPLAY "T2=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
      *> Phase 5 - rule e) on an EMPTY file, backward: rule b) selects the first existing
      *> record and there is none, so this is the at end condition, NOT a positioning failure.
           OPEN OUTPUT EMP
           CLOSE EMP
           OPEN INPUT EMP
           READ EMP PREVIOUS RECORD
               AT END DISPLAY "E1=ATEND|" E-ST
               NOT AT END DISPLAY "E1=" E-REC "|" E-K "|" E-ST
           END-READ
           CLOSE EMP
           GOBACK.
END PROGRAM PB343R2.
*>--- test
*> id: pb343_read_previous_relative_2014
*> rules: [GR-14.9.30.4-21]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB343 — READ ... PREVIOUS on a file with RELATIVE organization, the 2014 leg.
      *> Until PB343 the connector applied the INDEXED block's after-OPEN carve-out here: a READ
      *> PREVIOUS immediately after OPEN INPUT returned the at end condition where the relative
      *> block's own rule b) owes the first existing record (kb/Work PB5742: at 2002 and 2014 the rule is
      *> the "less than or equal to" comparison below, not rule b)).
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.27.4 GR14 - "When the organization of the file referenced by file-name-1 is
      *>    sequential or relative and the INPUT or I-O phrase is specified in the OPEN statement,
      *>    the file position indicator for that file connector is set to 1."
      *>  14.9.30.4 GR21 "When the file is a relative file":
      *>    b) indicator established by a prior successful OPEN or START -> "the first existing
      *>       record that is selected is made available, REGARDLESS of whether NEXT or PREVIOUS is
      *>       specified" -- the 2023 text.  At 2014 the rule is the comparison of
      *>       §2014:14.9.29.3 GR19c.2, for PREVIOUS "the first existing record in the
      *>       physical file whose record number or key value is less than or equal to the file
      *>       position indicator"                                 (R1, S1, T1; S2 and T2 are NEXT)
      *>    c) established by a prior successful READ -> the first existing record whose relative
      *>       key number is "greater than the file position indicator if NEXT ... or is less than
      *>       the file position indicator if PREVIOUS"             (R2, R4, R5, R6)
      *>    e) no record found -> the at end condition               (R2, E1)
      *>    f) the indicator becomes the RRN of the record made available (R6 proves it: the
      *>       forward read after two backward ones resumes from the REPOSITIONED indicator)
      *>  14.9.30.4 GR24 a)/c) - the at end condition sets '10' and transfers control to the AT END
      *>    imperative                                              (R2, E1)
      *>  14.9.30.4 GR25 - a successful sequential READ MOVEs the RRN of the record made available
      *>    into the RELATIVE KEY item, which is what the middle field of each line shows
      *>  14.9.41.4 GR9 a)/b) - START sets the indicator to "the relative record number of the first
      *>    logical record in the file whose key satisfies the comparison", searching forward for
      *>    EQUAL/GREATER/NOT LESS/GREATER OR EQUAL and IN REVERSE ORDER for LESS/NOT GREATER/LESS
      *>    OR EQUAL; c) makes an unsatisfied comparison the invalid key condition.  So a relative
      *>    file's indicator, when a START established it, always names an EXISTING record  (T1, T2)
      *>
      *> WHY THE SPARSE FILE IS HERE.  On a DENSE file rule b) cannot be told apart from a backward
      *> walk that merely includes the indicator: both answer RRN 1.  The sparse file has its lowest
      *> record at RRN 5, so OPEN's indicator of 1 names an EMPTY slot: the 2023 direction-BLIND
      *> rule b) makes S1 (PREVIOUS) and S2 (NEXT) name the same record, the 2002/2014 comparison does not.
      *>
      *> EDITIONS: DIFFERENT at one point (kb/Work PB5742).  OPEN sets the indicator to 1
      *> (§2002:14.8.26.3 GR12, and the same in 2014), and for PREVIOUS the 2002/2014 rule is
      *> "less than or equal to" it, so the sparse file whose lowest record is RRN 5 is AT END
      *> for the READ PREVIOUS that follows the OPEN (S1=ATEND|10); 2023's direction-blind rule b)
      *> returns RRN 5 (see the 2023 copy).  A START names an existing record, so T1 is unchanged.
      *> At --std 85 the whole program is rejected: negative/pb343-read-previous-relative-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB343R4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEN ASSIGN TO "pb343d4.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS D-K
               FILE STATUS IS D-ST.
           SELECT SPA ASSIGN TO "pb343s4.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS S-K
               FILE STATUS IS S-ST.
           SELECT EMP ASSIGN TO "pb343e4.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS E-K
               FILE STATUS IS E-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  DEN.
       01  D-REC         PIC X(4).
       FD  SPA.
       01  S-REC         PIC X(4).
       FD  EMP.
       01  E-REC         PIC X(4).
       WORKING-STORAGE SECTION.
       01  D-ST          PIC XX.
       01  S-ST          PIC XX.
       01  E-ST          PIC XX.
       01  D-K           PIC 9(4).
       01  S-K           PIC 9(4).
       01  E-K           PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT DEN
           MOVE 1 TO D-K
           MOVE "AAAA" TO D-REC
           WRITE D-REC
           MOVE 2 TO D-K
           MOVE "BBBB" TO D-REC
           WRITE D-REC
           MOVE 3 TO D-K
           MOVE "CCCC" TO D-REC
           WRITE D-REC
           CLOSE DEN
      *> Phase 1 - rule b) on its own: PREVIOUS immediately after OPEN INPUT makes RRN 1
      *> available (indicator 1 per 14.9.27.4 GR14), and the SECOND backward read is then
      *> governed by rule c) - no RRN less than 1 exists, so rule e)'s at end condition.
           OPEN INPUT DEN
           READ DEN PREVIOUS RECORD
               AT END DISPLAY "R1=ATEND|" D-ST
               NOT AT END DISPLAY "R1=" D-REC "|" D-K "|" D-ST
           END-READ
           READ DEN PREVIOUS RECORD
               AT END DISPLAY "R2=ATEND|" D-ST
               NOT AT END DISPLAY "R2=" D-REC "|" D-K "|" D-ST
           END-READ
           CLOSE DEN
      *> Phase 2 - rule c) in both directions, and rule f).
           OPEN INPUT DEN
           READ DEN NEXT RECORD
           READ DEN NEXT RECORD
           READ DEN NEXT RECORD
           DISPLAY "R3=" D-REC "|" D-K "|" D-ST
           READ DEN PREVIOUS RECORD
           DISPLAY "R4=" D-REC "|" D-K "|" D-ST
           READ DEN PREVIOUS RECORD
           DISPLAY "R5=" D-REC "|" D-K "|" D-ST
           READ DEN NEXT RECORD
           DISPLAY "R6=" D-REC "|" D-K "|" D-ST
           CLOSE DEN
      *> Phase 3 - the SPARSE file: OPEN's indicator of 1 names an EMPTY slot.  PREVIOUS
      *> compares "less than or equal to" 1, so S1 is at end; NEXT's "greater than or equal to" gives S2.
           OPEN OUTPUT SPA
           MOVE 5 TO S-K
           MOVE "EEEE" TO S-REC
           WRITE S-REC
           MOVE 6 TO S-K
           MOVE "FFFF" TO S-REC
           WRITE S-REC
           CLOSE SPA
           OPEN INPUT SPA
           READ SPA PREVIOUS RECORD
               AT END DISPLAY "S1=ATEND|" S-ST
               NOT AT END DISPLAY "S1=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
           OPEN INPUT SPA
           READ SPA NEXT RECORD
               AT END DISPLAY "S2=ATEND|" S-ST
               NOT AT END DISPLAY "S2=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
      *> Phase 4 - rule b)'s START leg, forward and REVERSE START.  T2's START searches in
      *> reverse (14.9.41.4 GR9 b) and lands on RRN 5; rule b) then makes RRN 5 itself
      *> available to a FORWARD read, which is the same "regardless" from the other side.
           OPEN INPUT SPA
           MOVE 6 TO S-K
           START SPA KEY IS EQUAL TO S-K
               INVALID KEY DISPLAY "T1=BADSTART"
           END-START
           READ SPA PREVIOUS RECORD
               AT END DISPLAY "T1=ATEND|" S-ST
               NOT AT END DISPLAY "T1=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
           OPEN INPUT SPA
           MOVE 6 TO S-K
           START SPA KEY IS LESS THAN S-K
               INVALID KEY DISPLAY "T2=BADSTART"
           END-START
           READ SPA NEXT RECORD
               AT END DISPLAY "T2=ATEND|" S-ST
               NOT AT END DISPLAY "T2=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
      *> Phase 5 - rule e) on an EMPTY file, backward: rule b) selects the first existing
      *> record and there is none, so this is the at end condition, NOT a positioning failure.
           OPEN OUTPUT EMP
           CLOSE EMP
           OPEN INPUT EMP
           READ EMP PREVIOUS RECORD
               AT END DISPLAY "E1=ATEND|" E-ST
               NOT AT END DISPLAY "E1=" E-REC "|" E-K "|" E-ST
           END-READ
           CLOSE EMP
           GOBACK.
END PROGRAM PB343R4.
*>--- test
*> id: pb343_read_previous_relative_2023
*> rules: [GR-14.9.30.4-21]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB343 — READ ... PREVIOUS on a file with RELATIVE organization, the 2023 leg.
      *> Until PB343 the connector applied the INDEXED block's after-OPEN carve-out here: a READ
      *> PREVIOUS immediately after OPEN INPUT returned the at end condition where the relative
      *> block's own rule b) owes the first existing record.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.27.4 GR14 - "When the organization of the file referenced by file-name-1 is
      *>    sequential or relative and the INPUT or I-O phrase is specified in the OPEN statement,
      *>    the file position indicator for that file connector is set to 1."
      *>  14.9.30.4 GR21 "When the file is a relative file":
      *>    b) indicator established by a prior successful OPEN or START -> "the first existing
      *>       record that is selected is made available, REGARDLESS of whether NEXT or PREVIOUS is
      *>       specified"                                          (R1, S1/S2, T1, T2)
      *>    c) established by a prior successful READ -> the first existing record whose relative
      *>       key number is "greater than the file position indicator if NEXT ... or is less than
      *>       the file position indicator if PREVIOUS"             (R2, R4, R5, R6)
      *>    e) no record found -> the at end condition               (R2, E1)
      *>    f) the indicator becomes the RRN of the record made available (R6 proves it: the
      *>       forward read after two backward ones resumes from the REPOSITIONED indicator)
      *>  14.9.30.4 GR24 a)/c) - the at end condition sets '10' and transfers control to the AT END
      *>    imperative                                              (R2, E1)
      *>  14.9.30.4 GR25 - a successful sequential READ MOVEs the RRN of the record made available
      *>    into the RELATIVE KEY item, which is what the middle field of each line shows
      *>  14.9.41.4 GR9 a)/b) - START sets the indicator to "the relative record number of the first
      *>    logical record in the file whose key satisfies the comparison", searching forward for
      *>    EQUAL/GREATER/NOT LESS/GREATER OR EQUAL and IN REVERSE ORDER for LESS/NOT GREATER/LESS
      *>    OR EQUAL; c) makes an unsatisfied comparison the invalid key condition.  So a relative
      *>    file's indicator, when a START established it, always names an EXISTING record  (T1, T2)
      *>
      *> WHY THE SPARSE FILE IS HERE.  On a DENSE file rule b) cannot be told apart from a backward
      *> walk that merely includes the indicator: both answer RRN 1.  The sparse file has its lowest
      *> record at RRN 5, so OPEN's indicator of 1 names an EMPTY slot: the 2023 direction-BLIND
      *> rule b) makes S1 (PREVIOUS) and S2 (NEXT) name the same record, the 2002/2014 comparison does not.
      *>
      *> EDITIONS: this 2023 copy asserts the direction-blind rule b); the 2002 and 2014 copies assert
      *> the "less than or equal to" comparison for PREVIOUS after OPEN (kb/Work PB5742).  Annex E is
      *> INFORMATIVE and its READ-positioning item 22 amends the INDEXED sub-rule d.3 only, so the
      *> relative change is read from the two texts themselves.
      *> At --std 85 the whole program is rejected: negative/pb343-read-previous-relative-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB343R3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEN ASSIGN TO "pb343d3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS D-K
               FILE STATUS IS D-ST.
           SELECT SPA ASSIGN TO "pb343s3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS S-K
               FILE STATUS IS S-ST.
           SELECT EMP ASSIGN TO "pb343e3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS E-K
               FILE STATUS IS E-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  DEN.
       01  D-REC         PIC X(4).
       FD  SPA.
       01  S-REC         PIC X(4).
       FD  EMP.
       01  E-REC         PIC X(4).
       WORKING-STORAGE SECTION.
       01  D-ST          PIC XX.
       01  S-ST          PIC XX.
       01  E-ST          PIC XX.
       01  D-K           PIC 9(4).
       01  S-K           PIC 9(4).
       01  E-K           PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT DEN
           MOVE 1 TO D-K
           MOVE "AAAA" TO D-REC
           WRITE D-REC
           MOVE 2 TO D-K
           MOVE "BBBB" TO D-REC
           WRITE D-REC
           MOVE 3 TO D-K
           MOVE "CCCC" TO D-REC
           WRITE D-REC
           CLOSE DEN
      *> Phase 1 - rule b) on its own: PREVIOUS immediately after OPEN INPUT makes RRN 1
      *> available (indicator 1 per 14.9.27.4 GR14), and the SECOND backward read is then
      *> governed by rule c) - no RRN less than 1 exists, so rule e)'s at end condition.
           OPEN INPUT DEN
           READ DEN PREVIOUS RECORD
               AT END DISPLAY "R1=ATEND|" D-ST
               NOT AT END DISPLAY "R1=" D-REC "|" D-K "|" D-ST
           END-READ
           READ DEN PREVIOUS RECORD
               AT END DISPLAY "R2=ATEND|" D-ST
               NOT AT END DISPLAY "R2=" D-REC "|" D-K "|" D-ST
           END-READ
           CLOSE DEN
      *> Phase 2 - rule c) in both directions, and rule f).
           OPEN INPUT DEN
           READ DEN NEXT RECORD
           READ DEN NEXT RECORD
           READ DEN NEXT RECORD
           DISPLAY "R3=" D-REC "|" D-K "|" D-ST
           READ DEN PREVIOUS RECORD
           DISPLAY "R4=" D-REC "|" D-K "|" D-ST
           READ DEN PREVIOUS RECORD
           DISPLAY "R5=" D-REC "|" D-K "|" D-ST
           READ DEN NEXT RECORD
           DISPLAY "R6=" D-REC "|" D-K "|" D-ST
           CLOSE DEN
      *> Phase 3 - the SPARSE file: OPEN's indicator of 1 names an EMPTY slot.  At 2023 rule b)
      *> ignores the direction ("regardless of whether NEXT or PREVIOUS is specified"), so S1 = S2;
      *> at 2002 and 2014 PREVIOUS compares "less than or equal to" 1 and S1 is at end.
           OPEN OUTPUT SPA
           MOVE 5 TO S-K
           MOVE "EEEE" TO S-REC
           WRITE S-REC
           MOVE 6 TO S-K
           MOVE "FFFF" TO S-REC
           WRITE S-REC
           CLOSE SPA
           OPEN INPUT SPA
           READ SPA PREVIOUS RECORD
               AT END DISPLAY "S1=ATEND|" S-ST
               NOT AT END DISPLAY "S1=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
           OPEN INPUT SPA
           READ SPA NEXT RECORD
               AT END DISPLAY "S2=ATEND|" S-ST
               NOT AT END DISPLAY "S2=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
      *> Phase 4 - rule b)'s START leg, forward and REVERSE START.  T2's START searches in
      *> reverse (14.9.41.4 GR9 b) and lands on RRN 5; rule b) then makes RRN 5 itself
      *> available to a FORWARD read, which is the same "regardless" from the other side.
           OPEN INPUT SPA
           MOVE 6 TO S-K
           START SPA KEY IS EQUAL TO S-K
               INVALID KEY DISPLAY "T1=BADSTART"
           END-START
           READ SPA PREVIOUS RECORD
               AT END DISPLAY "T1=ATEND|" S-ST
               NOT AT END DISPLAY "T1=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
           OPEN INPUT SPA
           MOVE 6 TO S-K
           START SPA KEY IS LESS THAN S-K
               INVALID KEY DISPLAY "T2=BADSTART"
           END-START
           READ SPA NEXT RECORD
               AT END DISPLAY "T2=ATEND|" S-ST
               NOT AT END DISPLAY "T2=" S-REC "|" S-K "|" S-ST
           END-READ
           CLOSE SPA
      *> Phase 5 - rule e) on an EMPTY file, backward: rule b) selects the first existing
      *> record and there is none, so this is the at end condition, NOT a positioning failure.
           OPEN OUTPUT EMP
           CLOSE EMP
           OPEN INPUT EMP
           READ EMP PREVIOUS RECORD
               AT END DISPLAY "E1=ATEND|" E-ST
               NOT AT END DISPLAY "E1=" E-REC "|" E-K "|" E-ST
           END-READ
           CLOSE EMP
           GOBACK.
END PROGRAM PB343R3.
*>--- test
*> id: pb344_read_previous_indexed_2002
*> rules: [GR-14.9.30.4-21]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.30.4 GR21, the "When the file is an indexed file" block, rule d) 3 — "If no such record is
      *>    found or PREVIOUS is specified and the previous operation on the file was an OPEN statement, the
      *>    at end condition exists and execution proceeds as indicated in General rule 24."   (P1 at 2023, P3)
      *>  14.9.30.4 GR24 a)/c) — the at end condition sets '10' and transfers control to the AT END
      *>    imperative.                                                                        (P1 at 2023, P3)
      *>  14.9.27.4 GR14 — OPEN INPUT sets the file position indicator to "the characters that have the lowest
      *>    ordinal position in the collating sequence associated with the file", so the first record made
      *>    available under the key of reference is the LOWEST key, K002.                      (P1, P2)
      *>  14.9.41.4 GR17 / GR9 — START positions the indicator at the first record whose key satisfies the
      *>    comparison; a later READ NEXT makes that record available.                         (P4A, P4B)
      *>
      *> EDITIONS.  Rule d) 3 IS THE 2023 RULE; at 2002 the text is §2002:14.8.29.3 GR18c.2 and §2002:14.8.26.3 GR12: OPEN sets the file position
      *> indicator to "the characters that have the lowest ordinal position in the collating sequence", and a
      *> PREVIOUS selects "the first existing record ... whose record number or key value is less than or equal to
      *> the file position indicator".  No key here is that low, so P1 is the at end condition, '10' (the
      *> standard's own NOTE: "normally get an at end condition for indexed"), exactly as at 2023 (kb/Work PB5639
      *> overturned kb/Work PB344, which derived the prior rule from Annex E.2 item 22 alone).  P5 is where the
      *> editions part: a record whose key IS the lowest value (LOW-VALUES) satisfies "less than or equal", so
      *> here PREVIOUS makes it available, where 2023 raises the at end condition whatever the file holds.
      *> VERSION_CHANGE_REFERENCE row 29; WiseOwl.Cobol.Runtime.DialectBehavior.IndexedReadPreviousAfterOpenAtEnd.
      *> INDEXED ONLY: the relative block prints rule b) unamended (kb/Work PB343,
      *> tests/conformance/*/pb343_read_previous_relative.cob).  READ ... PREVIOUS is a 2002 introduction, so
      *> there is no --std 85 copy (negative/pb334-read-previous-85 owns that rejection).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344P02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "pb344p02.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS I-K
               FILE STATUS IS I-ST.
           SELECT LOWX ASSIGN TO "pb344p02l.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS L-K
               FILE STATUS IS L-ST.
       DATA DIVISION.
       FILE SECTION.
       FD IDX.
       01 I-REC.
          05 I-K PIC X(4).
          05 I-V PIC X(6).
       FD LOWX.
       01 L-REC.
          05 L-K PIC X(4).
          05 L-V PIC X(6).
       WORKING-STORAGE SECTION.
       01 I-ST PIC XX.
       01 L-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IDX
           MOVE "K002" TO I-K MOVE "BBBBBB" TO I-V WRITE I-REC
           MOVE "K004" TO I-K MOVE "DDDDDD" TO I-V WRITE I-REC
           MOVE "K006" TO I-K MOVE "FFFFFF" TO I-V WRITE I-REC
           CLOSE IDX
      *> P1 — READ ... PREVIOUS as the FIRST operation after OPEN INPUT (2002+: at end unless a key is the lowest value; see P5).
           OPEN INPUT IDX
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P1=ATEND|" I-ST
               NOT AT END DISPLAY "P1=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P2 — the NEXT control from the same position: the lowest key, at every edition.
           OPEN INPUT IDX
           READ IDX NEXT RECORD
               AT END DISPLAY "P2=ATEND|" I-ST
               NOT AT END DISPLAY "P2=" I-K "|" I-ST
           END-READ
      *> P3 — rule d) 3's OTHER leg, "if no such record is found": a PREVIOUS whose previous operation was a
      *>      successful READ of the lowest record finds nothing.  At end at EVERY edition.
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P3=ATEND|" I-ST
               NOT AT END DISPLAY "P3=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P4 — the backward walk itself, unchanged by the edition: START to K006, READ NEXT makes it available,
      *>      READ PREVIOUS then makes K004 available.
           OPEN INPUT IDX
           MOVE "K006" TO I-K
           START IDX KEY IS EQUAL TO I-K
               INVALID KEY DISPLAY "P4=STARTFAIL|" I-ST
           END-START
           READ IDX NEXT RECORD
               AT END DISPLAY "P4A=ATEND|" I-ST
               NOT AT END DISPLAY "P4A=" I-K "|" I-ST
           END-READ
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P4B=ATEND|" I-ST
               NOT AT END DISPLAY "P4B=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P5 — a file whose lowest key IS the lowest-ordinal value OPEN sets the indicator to (LOW-VALUES), beside K002.
           OPEN OUTPUT LOWX
           MOVE LOW-VALUES TO L-K MOVE "AAAAAA" TO L-V WRITE L-REC
           MOVE "K002" TO L-K MOVE "BBBBBB" TO L-V WRITE L-REC
           CLOSE LOWX
           OPEN INPUT LOWX
           READ LOWX PREVIOUS RECORD
               AT END DISPLAY "P5=ATEND|" L-ST
               NOT AT END DISPLAY "P5=" L-V "|" L-ST
           END-READ
           CLOSE LOWX
           GOBACK.
END PROGRAM PB344P02.
*>--- test
*> id: pb344_read_previous_indexed_2014
*> rules: [GR-14.9.30.4-21]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.30.4 GR21, the "When the file is an indexed file" block, rule d) 3 — "If no such record is
      *>    found or PREVIOUS is specified and the previous operation on the file was an OPEN statement, the
      *>    at end condition exists and execution proceeds as indicated in General rule 24."   (P1 at 2023, P3)
      *>  14.9.30.4 GR24 a)/c) — the at end condition sets '10' and transfers control to the AT END
      *>    imperative.                                                                        (P1 at 2023, P3)
      *>  14.9.27.4 GR14 — OPEN INPUT sets the file position indicator to "the characters that have the lowest
      *>    ordinal position in the collating sequence associated with the file", so the first record made
      *>    available under the key of reference is the LOWEST key, K002.                      (P1, P2)
      *>  14.9.41.4 GR17 / GR9 — START positions the indicator at the first record whose key satisfies the
      *>    comparison; a later READ NEXT makes that record available.                         (P4A, P4B)
      *>
      *> EDITIONS.  Rule d) 3 IS THE 2023 RULE; at 2014 the text is §2014:14.9.29.3 GR19c.2 and §2014:14.9.26.3 GR12: OPEN sets the file position
      *> indicator to "the characters that have the lowest ordinal position in the collating sequence", and a
      *> PREVIOUS selects "the first existing record ... whose record number or key value is less than or equal to
      *> the file position indicator".  No key here is that low, so P1 is the at end condition, '10' (the
      *> standard's own NOTE: "normally get an at end condition for indexed"), exactly as at 2023 (kb/Work PB5639
      *> overturned kb/Work PB344, which derived the prior rule from Annex E.2 item 22 alone).  P5 is where the
      *> editions part: a record whose key IS the lowest value (LOW-VALUES) satisfies "less than or equal", so
      *> here PREVIOUS makes it available, where 2023 raises the at end condition whatever the file holds.
      *> VERSION_CHANGE_REFERENCE row 29; WiseOwl.Cobol.Runtime.DialectBehavior.IndexedReadPreviousAfterOpenAtEnd.
      *> INDEXED ONLY: the relative block prints rule b) unamended (kb/Work PB343,
      *> tests/conformance/*/pb343_read_previous_relative.cob).  READ ... PREVIOUS is a 2002 introduction, so
      *> there is no --std 85 copy (negative/pb334-read-previous-85 owns that rejection).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344P14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "pb344p14.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS I-K
               FILE STATUS IS I-ST.
           SELECT LOWX ASSIGN TO "pb344p14l.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS L-K
               FILE STATUS IS L-ST.
       DATA DIVISION.
       FILE SECTION.
       FD IDX.
       01 I-REC.
          05 I-K PIC X(4).
          05 I-V PIC X(6).
       FD LOWX.
       01 L-REC.
          05 L-K PIC X(4).
          05 L-V PIC X(6).
       WORKING-STORAGE SECTION.
       01 I-ST PIC XX.
       01 L-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IDX
           MOVE "K002" TO I-K MOVE "BBBBBB" TO I-V WRITE I-REC
           MOVE "K004" TO I-K MOVE "DDDDDD" TO I-V WRITE I-REC
           MOVE "K006" TO I-K MOVE "FFFFFF" TO I-V WRITE I-REC
           CLOSE IDX
      *> P1 — READ ... PREVIOUS as the FIRST operation after OPEN INPUT (2002+: at end unless a key is the lowest value; see P5).
           OPEN INPUT IDX
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P1=ATEND|" I-ST
               NOT AT END DISPLAY "P1=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P2 — the NEXT control from the same position: the lowest key, at every edition.
           OPEN INPUT IDX
           READ IDX NEXT RECORD
               AT END DISPLAY "P2=ATEND|" I-ST
               NOT AT END DISPLAY "P2=" I-K "|" I-ST
           END-READ
      *> P3 — rule d) 3's OTHER leg, "if no such record is found": a PREVIOUS whose previous operation was a
      *>      successful READ of the lowest record finds nothing.  At end at EVERY edition.
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P3=ATEND|" I-ST
               NOT AT END DISPLAY "P3=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P4 — the backward walk itself, unchanged by the edition: START to K006, READ NEXT makes it available,
      *>      READ PREVIOUS then makes K004 available.
           OPEN INPUT IDX
           MOVE "K006" TO I-K
           START IDX KEY IS EQUAL TO I-K
               INVALID KEY DISPLAY "P4=STARTFAIL|" I-ST
           END-START
           READ IDX NEXT RECORD
               AT END DISPLAY "P4A=ATEND|" I-ST
               NOT AT END DISPLAY "P4A=" I-K "|" I-ST
           END-READ
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P4B=ATEND|" I-ST
               NOT AT END DISPLAY "P4B=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P5 — a file whose lowest key IS the lowest-ordinal value OPEN sets the indicator to (LOW-VALUES), beside K002.
           OPEN OUTPUT LOWX
           MOVE LOW-VALUES TO L-K MOVE "AAAAAA" TO L-V WRITE L-REC
           MOVE "K002" TO L-K MOVE "BBBBBB" TO L-V WRITE L-REC
           CLOSE LOWX
           OPEN INPUT LOWX
           READ LOWX PREVIOUS RECORD
               AT END DISPLAY "P5=ATEND|" L-ST
               NOT AT END DISPLAY "P5=" L-V "|" L-ST
           END-READ
           CLOSE LOWX
           GOBACK.
END PROGRAM PB344P14.
*>--- test
*> id: pb344_read_previous_indexed_2023
*> rules: [GR-14.9.30.4-21]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.30.4 GR21, the "When the file is an indexed file" block, rule d) 3 — "If no such record is
      *>    found or PREVIOUS is specified and the previous operation on the file was an OPEN statement, the
      *>    at end condition exists and execution proceeds as indicated in General rule 24."   (P1 at 2023, P3)
      *>  14.9.30.4 GR24 a)/c) — the at end condition sets '10' and transfers control to the AT END
      *>    imperative.                                                                        (P1 at 2023, P3)
      *>  14.9.27.4 GR14 — OPEN INPUT sets the file position indicator to "the characters that have the lowest
      *>    ordinal position in the collating sequence associated with the file", so the first record made
      *>    available under the key of reference is the LOWEST key, K002.                      (P1, P2)
      *>  14.9.41.4 GR17 / GR9 — START positions the indicator at the first record whose key satisfies the
      *>    comparison; a later READ NEXT makes that record available.                         (P4A, P4B)
      *>
      *> EDITIONS.  Rule d) 3 IS THE 2023 RULE and 2023 amended it (Annex E.2 item 22): a READ PREVIOUS whose
      *> previous operation was an OPEN is the at end condition, whatever the file holds, so P1 and P5 are both
      *> at end here.  Before 2023 the same READ is the ordinary comparison of §2002:14.8.29.3 GR18c.2 against the
      *> lowest-ordinal position OPEN sets (§2002:14.8.26.3 GR12): at end unless a key IS that lowest value (the
      *> 2002 and 2014 copies of this program, where P5 makes it available).  VERSION_CHANGE_REFERENCE row 29;
      *> WiseOwl.Cobol.Runtime.DialectBehavior.IndexedReadPreviousAfterOpenAtEnd.
      *> INDEXED ONLY: the relative block prints rule b) unamended (kb/Work PB343,
      *> tests/conformance/*/pb343_read_previous_relative.cob).  READ ... PREVIOUS is a 2002 introduction, so
      *> there is no --std 85 copy (negative/pb334-read-previous-85 owns that rejection).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344P23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "pb344p23.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS I-K
               FILE STATUS IS I-ST.
           SELECT LOWX ASSIGN TO "pb344p23l.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS L-K
               FILE STATUS IS L-ST.
       DATA DIVISION.
       FILE SECTION.
       FD IDX.
       01 I-REC.
          05 I-K PIC X(4).
          05 I-V PIC X(6).
       FD LOWX.
       01 L-REC.
          05 L-K PIC X(4).
          05 L-V PIC X(6).
       WORKING-STORAGE SECTION.
       01 I-ST PIC XX.
       01 L-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IDX
           MOVE "K002" TO I-K MOVE "BBBBBB" TO I-V WRITE I-REC
           MOVE "K004" TO I-K MOVE "DDDDDD" TO I-V WRITE I-REC
           MOVE "K006" TO I-K MOVE "FFFFFF" TO I-V WRITE I-REC
           CLOSE IDX
      *> P1 — READ ... PREVIOUS as the FIRST operation after OPEN INPUT (2002+: at end unless a key is the lowest value; see P5).
           OPEN INPUT IDX
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P1=ATEND|" I-ST
               NOT AT END DISPLAY "P1=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P2 — the NEXT control from the same position: the lowest key, at every edition.
           OPEN INPUT IDX
           READ IDX NEXT RECORD
               AT END DISPLAY "P2=ATEND|" I-ST
               NOT AT END DISPLAY "P2=" I-K "|" I-ST
           END-READ
      *> P3 — rule d) 3's OTHER leg, "if no such record is found": a PREVIOUS whose previous operation was a
      *>      successful READ of the lowest record finds nothing.  At end at EVERY edition.
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P3=ATEND|" I-ST
               NOT AT END DISPLAY "P3=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P4 — the backward walk itself, unchanged by the edition: START to K006, READ NEXT makes it available,
      *>      READ PREVIOUS then makes K004 available.
           OPEN INPUT IDX
           MOVE "K006" TO I-K
           START IDX KEY IS EQUAL TO I-K
               INVALID KEY DISPLAY "P4=STARTFAIL|" I-ST
           END-START
           READ IDX NEXT RECORD
               AT END DISPLAY "P4A=ATEND|" I-ST
               NOT AT END DISPLAY "P4A=" I-K "|" I-ST
           END-READ
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P4B=ATEND|" I-ST
               NOT AT END DISPLAY "P4B=" I-K "|" I-ST
           END-READ
           CLOSE IDX
      *> P5 — a file whose lowest key IS the lowest-ordinal value OPEN sets the indicator to (LOW-VALUES), beside K002.
           OPEN OUTPUT LOWX
           MOVE LOW-VALUES TO L-K MOVE "AAAAAA" TO L-V WRITE L-REC
           MOVE "K002" TO L-K MOVE "BBBBBB" TO L-V WRITE L-REC
           CLOSE LOWX
           OPEN INPUT LOWX
           READ LOWX PREVIOUS RECORD
               AT END DISPLAY "P5=ATEND|" L-ST
               NOT AT END DISPLAY "P5=" L-V "|" L-ST
           END-READ
           CLOSE LOWX
           GOBACK.
END PROGRAM PB344P23.
