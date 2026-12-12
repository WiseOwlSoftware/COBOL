      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_3_4-20
      *> rules: [1985-GR-VII.4.3.4-20]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR20 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MFREEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO TAPE1
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-B ASSIGN TO TAPE1
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS FILE-A POSITION 1
               FILE-B POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A LABEL RECORDS ARE STANDARD.
       01  REC-A PIC X(10).
       FD  FILE-B LABEL RECORDS ARE STANDARD.
       01  REC-B PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A.
           MOVE "FILEA-DATA" TO REC-A.
           WRITE REC-A.
           CLOSE FILE-A.
           OPEN OUTPUT FILE-B.
           MOVE "FILEB-DATA" TO REC-B.
           WRITE REC-B.
           CLOSE FILE-B.
           OPEN INPUT FILE-B.
           READ FILE-B AT END DISPLAY "EOF-B".
           DISPLAY "B=" REC-B.
           CLOSE FILE-B.
           EXIT PROGRAM.
       END PROGRAM MFREEL.
      *>--- test
      *> id: pb6389-multiple-file-reel-relative-member-85
      *> rules: [1985-GR-VII.4.3.4-20]
      *>---
      *> §1985:VII.4.3.4 GR20d (THE OPEN STATEMENT): "Whenever a set
      *> of files resides on a multiple file reel, and one of this set
      *> of files is referenced in an OPEN statement, the following
      *> rules apply: ... d. Each of the files must be a sequential
      *> file." The MULTIPLE FILE TAPE clause below puts the relative
      *> file REL-F on the reel with SEQ-F (§1985:VII.2.11.1), so
      *> the OPEN of SEQ-F breaks rule d. A refusal: WiseOwl refuses it
      *> at 85 with COBOL6816, and its message names the member's
      *> organization, RELATIVE, the fact the programmer needs to fix
      *> the reel (§2023:4.2.2: the indication is of the violation).
      *> It fails when the OPEN is accepted, and when the message
      *> names anything other than RELATIVE as REL-F's organization
      *> (kb/Work PB6389: it printed a delegate's type name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6389R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-F ASSIGN TO TAPE1
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-F ASSIGN TO TAPE1
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS SEQ-F POSITION 1
               REL-F POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-F LABEL RECORDS ARE STANDARD.
       01  REC-S PIC X(10).
       FD  REL-F LABEL RECORDS ARE STANDARD.
       01  REC-R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT SEQ-F.
           CLOSE SEQ-F.
           STOP RUN.
      *>--- test
      *> id: g85_f19_02
      *> rules: [1985-GR-VII.4.3.4-21]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR21 - an unavailable OPTIONAL sequential
      *> file opened EXTEND (OE) or I-O (OI) is created as if by OPEN
      *> OUTPUT then CLOSE, then the program's own OPEN runs:
      *> - OE: the OPEN reports 05 (§1985:VII.1.3.5, "If the open mode
      *>   is I-O or extend, the file has been created"), the record
      *>   written after it is the file's only record.
      *> - OI: the OPEN reports 05 and the first READ meets the end of
      *>   a file that "contains no data records" (status 10); a later
      *>   OPEN INPUT finds the file present (00, not 05) and empty.
      *> - OO: OPEN OUTPUT "creates the file" and, on re-creation of a
      *>   file that held O1, the file "contains no data records".
      *> A leg fails if creation is skipped (05 on the second open, or
      *> 35), if a record leaks into a created file, or if OUTPUT
      *> keeps the earlier record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1902.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OE ASSIGN TO "F1902E"
               FILE STATUS IS OE-S.
           SELECT OPTIONAL OI ASSIGN TO "F1902I"
               FILE STATUS IS OI-S.
           SELECT OO ASSIGN TO "F1902O"
               FILE STATUS IS OO-S.
       DATA DIVISION.
       FILE SECTION.
       FD  OE
           LABEL RECORDS ARE STANDARD.
       01  OE-R PIC X(2).
       FD  OI
           LABEL RECORDS ARE STANDARD.
       01  OI-R PIC X(2).
       FD  OO
           LABEL RECORDS ARE STANDARD.
       01  OO-R PIC X(2).
       WORKING-STORAGE SECTION.
       01  OE-S PIC XX VALUE "99".
       01  OI-S PIC XX VALUE "99".
       01  OO-S PIC XX VALUE "99".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN EXTEND OE.
           DISPLAY "OE EXTEND " OE-S.
           MOVE "E1" TO OE-R.
           WRITE OE-R.
           CLOSE OE.
           OPEN INPUT OE.
           DISPLAY "OE INPUT " OE-S.
           READ OE AT END DISPLAY "OE AT END " OE-S.
           DISPLAY "OE " OE-R.
           READ OE AT END DISPLAY "OE AT END " OE-S.
           CLOSE OE.
           OPEN I-O OI.
           DISPLAY "OI I-O " OI-S.
           READ OI AT END DISPLAY "OI AT END " OI-S.
           CLOSE OI.
           OPEN INPUT OI.
           DISPLAY "OI INPUT " OI-S.
           READ OI AT END DISPLAY "OI AT END " OI-S.
           CLOSE OI.
           OPEN OUTPUT OO.
           DISPLAY "OO OUTPUT " OO-S.
           MOVE "O1" TO OO-R.
           WRITE OO-R.
           CLOSE OO.
           OPEN OUTPUT OO.
           DISPLAY "OO OUTPUT " OO-S.
           CLOSE OO.
           OPEN INPUT OO.
           DISPLAY "OO INPUT " OO-S.
           READ OO AT END DISPLAY "OO AT END " OO-S.
           CLOSE OO.
           EXIT PROGRAM.
       END PROGRAM G85F1902.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-25
      *> rules: [1985-GR-VII.4.3.4-25]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR25 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR25.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDEFGHIJ" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE SPACES TO R1.
           READ F1 AT END MOVE "Y" TO W-EOF.
           IF W-EOF = "N" DISPLAY R1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM GR25.
      *>--- test
      *> id: g85_bf25_01
      *> rules: [1985-GR-VII.4.3.4-25]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR25 - the record sizes of a sequential file
      *> are established when the file is created and stay with it.
      *  GR25: "The minimum and maximum record sizes for a file are
      *  established at the time the file is created and must not
      *  subsequently be changed." GR21: "The successful execution of
      *  an OPEN statement with the OUTPUT phrase creates the file.
      *  After the successful creation of a file, that file contains
      *  no data records." §1985:VII.1.3.5: status 04 is a READ whose
      *  record length "does not conform to the fixed file attributes
      *  for that file"; 00 is plain success; 10 is the end of file.
      *  Every connector below agrees with the sizes the file was
      *  created with, so no line depends on the implementor's choice
      *  of validated attributes (GR8).
      *  S1  OPEN OUTPUT F-A creates the file: sizes 10/10. 00.
      *  S2  OPEN EXTEND F-A (the same sizes; not a creation) appends
      *      a third 10-character record. 00.
      *  S3  The three records read back through the same FD, each
      *      00, then 10.
      *  S4  OPEN OUTPUT F-B is a NEW creation, so it establishes
      *      sizes 15/15 and the file holds no data records.
      *  S5  F-B reads its one 15-character record 00, then 10: the
      *      three records of the first creation are gone.
      *  Only S4/S5 (the 15-character record read back after the
      *  re-creation) depends on the size established at creation.
      *  Each leg fails if an OPEN or READ status differs, if EXTEND
      *  loses a record, or if a re-creation keeps the old records
      *  or the old record size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2501.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "g85bf2501.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "g85bf2501.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F-A
           RECORD CONTAINS 10 CHARACTERS.
       01  A-REC PIC X(10).
       FD  F-B
           RECORD CONTAINS 15 CHARACTERS.
       01  B-REC PIC X(15).
       WORKING-STORAGE SECTION.
       01  A-ST PIC XX.
       01  B-ST PIC XX.
       01  N    PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F-A.
           DISPLAY "S1-CREATE=" A-ST.
           MOVE "REC-ONE" TO A-REC.
           WRITE A-REC.
           MOVE "REC-TWO" TO A-REC.
           WRITE A-REC.
           CLOSE F-A.
           OPEN EXTEND F-A.
           DISPLAY "S2-EXTEND=" A-ST.
           MOVE "REC-THREE" TO A-REC.
           WRITE A-REC.
           CLOSE F-A.
           OPEN INPUT F-A.
           PERFORM READ-A 4 TIMES.
           CLOSE F-A.
           OPEN OUTPUT F-B.
           DISPLAY "S4-RECREATE=" B-ST.
           MOVE "FIFTEEN-CHARS-X" TO B-REC.
           WRITE B-REC.
           CLOSE F-B.
           OPEN INPUT F-B.
           MOVE ALL "*" TO B-REC.
           READ F-B AT END DISPLAY "S5-UNEXPECTED-END".
           DISPLAY "S5-READ=" B-ST " [" B-REC "]".
           READ F-B AT END DISPLAY "S5-END=" B-ST.
           CLOSE F-B.
           EXIT PROGRAM.
       READ-A.
           ADD 1 TO N.
           MOVE ALL "*" TO A-REC.
           READ F-A AT END DISPLAY "S3-END=" A-ST.
           IF A-ST = "00"
               MOVE N TO N-E
               DISPLAY "S3-READ" N-E "=" A-ST " [" A-REC "]".
       END PROGRAM G85BF2501.
      *>--- test
      *> id: pb5829_sizes_unchanged_by_later_open_85
      *> rules: [1985-GR-VII.4.3.4-25]
      *> accept: [85]
      *>---
      *> kb/Work PB5829's lead: the witness of the SECOND half of
      *> §1985:VII.4.3.4 GR25, which g85_bf25_01 cannot fail on.
      *  GR25: "The minimum and maximum record sizes for a file are
      *  established at the time the file is created and must not
      *  subsequently be changed." g85_bf25_01 witnesses the first
      *  half (its S4/S5 re-creation establishes 15/15); no leg of it
      *  opens the existing file, without creating it, through a
      *  description of other sizes, so a compiler that changes the
      *  sizes at such an OPEN prints what it expects. This one does.
      *  F-A creates the file at 10/10 (GR21: "The successful
      *  execution of an OPEN statement with the OUTPUT phrase creates
      *  the file"). OPEN EXTEND through F-B, whose records are 15
      *  characters, is no creation, so the sizes stay 10/10; which
      *  fixed file attributes an OPEN validates is the implementor's
      *  (GR8: "The implementor defines which of the fixed file
      *  attributes are validated"; DOC-A.1-129: a fixed-length
      *  sequential file encodes none, so the OPEN is 00, and nothing
      *  is written). Read back through F-A, each record conforms to
      *  the attributes of the creation, so each READ is 00, not the
      *  04 of §1985:VII.1.3.5 GRL2.1b ("the length of the record
      *  being processed does not conform to the fixed file
      *  attributes for that file"), then 10 at the end.
      *  A compiler that records the sizes in the file and takes them
      *  again from the description at a later OPEN breaks the rule:
      *  after the EXTEND it holds 15/15 and READs the 10-character
      *  records 04, so it fails S3; one that re-frames the records
      *  at the EXTEND fails the record areas.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5829SZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "pb5829sz.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb5829sz.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F-A
           RECORD CONTAINS 10 CHARACTERS.
       01  A-REC PIC X(10).
       FD  F-B
           RECORD CONTAINS 15 CHARACTERS.
       01  B-REC PIC X(15).
       WORKING-STORAGE SECTION.
       01  A-ST PIC XX.
       01  B-ST PIC XX.
       01  N    PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F-A.
           DISPLAY "S1-CREATE=" A-ST.
           MOVE "REC-ONE" TO A-REC.
           WRITE A-REC.
           MOVE "REC-TWO" TO A-REC.
           WRITE A-REC.
           CLOSE F-A.
           OPEN EXTEND F-B.
           DISPLAY "S2-EXTEND-15=" B-ST.
           CLOSE F-B.
           OPEN INPUT F-A.
           PERFORM READ-A 3 TIMES.
           CLOSE F-A.
           EXIT PROGRAM.
       READ-A.
           ADD 1 TO N.
           MOVE ALL "*" TO A-REC.
           READ F-A AT END DISPLAY "S3-END=" A-ST.
           IF A-ST NOT = "10"
               MOVE N TO N-E
               DISPLAY "S3-READ" N-E "=" A-ST " [" A-REC "]".
       END PROGRAM PB5829SZ.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-26
      *> rules: [1985-GR-VII.4.3.4-26]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.3.4 GR26 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8OPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C8F1.DAT"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "C8F2.DAT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "XX".
       01  ST2 PIC XX VALUE "XX".
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-PARA.
           DISPLAY "USE F1 " ST1.
       F2-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       F2-ERR-PARA.
           DISPLAY "USE F2 " ST2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "XX" TO ST1.
           OPEN EXTEND F1.
           DISPLAY "AFTER OPEN EXTEND F1 " ST1.
           MOVE "XX" TO ST1.
           OPEN INPUT F1.
           DISPLAY "AFTER OPEN INPUT F1 " ST1.
           OPEN OUTPUT F2.
           MOVE "AAAA" TO R2.
           WRITE R2.
           MOVE "BBBB" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           MOVE "XX" TO ST2.
           OPEN OUTPUT F2.
           DISPLAY "AFTER OPEN OUTPUT F2 " ST2.
           CLOSE F2.
           OPEN INPUT F2.
           PERFORM READ-F2 UNTIL EOF-SW = "Y".
           CLOSE F2.
           EXIT PROGRAM.
       READ-F2.
           READ F2
               AT END MOVE "Y" TO EOF-SW
           END-READ.
           IF EOF-SW = "Y"
               DISPLAY "F2 AT END"
           ELSE
               DISPLAY "F2 RECORD " R2.
       END PROGRAM C8OPEN.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-26-use-85
      *> rules: [1985-GR-VII.4.3.4-26]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR26: "A value is placed in the I-O status
      *> associated with file-name to indicate the condition"
      *> §1985:VII.4.3.4 GR26: "Any applicable USE AFTER EXCEPTION
      *> procedure is executed"
      *> An unsuccessful OPEN places the I-O status first and then
      *> executes the applicable USE procedure: the status 35 is
      *> already in place when the USE procedure of F1 displays it.
      *> Sibling of the withdrawn 1985-GR-VII_4_3_4-26 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8OPENU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C8F1.DAT"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "C8F2.DAT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "XX".
       01  ST2 PIC XX VALUE "XX".
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-PARA.
           DISPLAY "USE F1 " ST1.
           STOP RUN.
       F2-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       F2-ERR-PARA.
           DISPLAY "USE F2 " ST2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "XX" TO ST1.
           OPEN EXTEND F1.
           DISPLAY "AFTER OPEN EXTEND F1 " ST1.
           MOVE "XX" TO ST1.
           OPEN INPUT F1.
           DISPLAY "AFTER OPEN INPUT F1 " ST1.
           OPEN OUTPUT F2.
           MOVE "AAAA" TO R2.
           WRITE R2.
           MOVE "BBBB" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           MOVE "XX" TO ST2.
           OPEN OUTPUT F2.
           DISPLAY "AFTER OPEN OUTPUT F2 " ST2.
           CLOSE F2.
           OPEN INPUT F2.
           PERFORM READ-F2 UNTIL EOF-SW = "Y".
           CLOSE F2.
           STOP RUN.
       READ-F2.
           READ F2
               AT END MOVE "Y" TO EOF-SW
           END-READ.
           IF EOF-SW = "Y"
               DISPLAY "F2 AT END"
           ELSE
               DISPLAY "F2 RECORD " R2.
      *>--- test
      *> id: pb5200_use_mode_of_open_refused_closed_with_lock_38
      *> rules: [1985-GR-VII.4.3.4-26]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5200 -- an OPEN of a file closed WITH LOCK is unsuccessful with I-O status 38 (§1985:VII.1.3.5
      *> "I-O Status = 38. A permanent error exists because an OPEN statement is attempted on a file previously
      *> closed with lock"), and the OPEN's USE procedures then run (§1985:VII.4.3.4 GR26b: "Any applicable USE
      *> AFTER EXCEPTION procedure is executed"). §1985:VII.4.6.4 GR5 c) and b) make the OUTPUT and INPUT procedures
      *> applicable to a file "in the process of being opened" in that mode, so each refused OPEN runs the procedure
      *> of ITS mode, after the status is set (§1985:VII.4.3.4 GR26a.
      *> DERIVATION -- every expected line follows from the rules, nothing from the compiler:
      *>  - OPEN OUTPUT of an absent file creates it (status 00); WRITE 00; CLOSE WITH LOCK 00.
      *>  - OPEN OUTPUT: status 38, then the OUTPUT procedure: "USE OUTPUT 38", "OPEN OUTPUT 38".
      *>  - OPEN INPUT: status 38, then the INPUT procedure: "USE INPUT 38", "OPEN INPUT 38".
      *>  - READ of the file, which is not open and is being opened in no mode: 47 (§1985:VII.1.3.5), and no procedure
      *>    applies: the file is in no mode once the refused OPEN has ended, exactly as before any OPEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "pb5200c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FL.
       01  LR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       UO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       UO-P.
           DISPLAY "USE OUTPUT " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FL.
           MOVE "ABCD" TO LR.
           WRITE LR.
           CLOSE FL WITH LOCK.
           OPEN OUTPUT FL.
           DISPLAY "OPEN OUTPUT " ST.
           OPEN INPUT FL.
           DISPLAY "OPEN INPUT " ST.
           READ FL.
           DISPLAY "READ " ST.
           EXIT PROGRAM.
       END PROGRAM PB5200C.
      *>--- test
      *> id: pb5200_use_mode_of_open_refused_closed_with_lock_38-use-85
      *> rules: [1985-GR-VII.4.3.4-26]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.6.4 GR5: "for any file open in the output mode
      *> or in the process of being opened in the output mode"
      *> §1985:VII.4.3.4 GR26: "Any applicable USE AFTER EXCEPTION
      *> procedure is executed"
      *> An OPEN OUTPUT refused 38 (the file was closed with lock) is
      *> in the process of being opened in the output mode, so the
      *> USE ON OUTPUT procedure runs, not the one ON INPUT.
      *> Sibling of the withdrawn
      *> pb5200_use_mode_of_open_refused_closed_with_lock_38 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200CU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "pb5200c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FL.
       01  LR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       UO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       UO-P.
           DISPLAY "USE OUTPUT " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FL.
           MOVE "ABCD" TO LR.
           WRITE LR.
           CLOSE FL WITH LOCK.
           OPEN OUTPUT FL.
           DISPLAY "UNREACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf24_06
      *> rules: [1985-GR-VII.4.3.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.3.4 GR3 - "When a file is not in an open mode, no
      *> statement may be executed which references the file ...
      *> except for a MERGE statement with the USING or GIVING phrase,
      *> an OPEN statement, or a SORT statement with the USING or
      *> GIVING phrase." Every exempt form is executed on sequential
      *> files that are NOT open:
      *>   OPEN OUTPUT F -> 00 (§1985:VII.1.3.5 successful completion).
      *>   SORT ... USING F GIVING G with F and G closed; SORT leaves
      *>   both not open (§1985:XI.4.4.4 GR6), so OPEN INPUT F and
      *>   OPEN INPUT G each give 00 (an open file gives 41), and G
      *>   holds A001 B002 C003 in ascending order.
      *>   MERGE ... USING G H GIVING F with all three closed
      *>   (§1985:XI.4.1.4 GR7); F then holds the five keys in
      *>   ascending order, then the at end condition (F-EOF).
      *> Last, the forbidden form: a WRITE on F, which is not open.
      *> §1985:VII.1.3.5 4g sets I-O status 48, shown by the USE
      *> procedure (USE-F=48). A 4x status is critical, so what
      *> follows the USE procedure is the implementor's; nothing after
      *> it is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2406.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf2406f.dat"
               FILE STATUS IS ST-F.
           SELECT G ASSIGN TO "g85bf2406g.dat"
               FILE STATUS IS ST-G.
           SELECT H ASSIGN TO "g85bf2406h.dat"
               FILE STATUS IS ST-H.
           SELECT SW ASSIGN TO "g85bf2406w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       FD  H.
       01  H-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-F PIC XX.
       01  ST-G PIC XX.
       01  ST-H PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "USE-F=" ST-F.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           DISPLAY "OPEN-F=" ST-F.
           MOVE "C003" TO F-REC.
           WRITE F-REC.
           MOVE "A001" TO F-REC.
           WRITE F-REC.
           MOVE "B002" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN OUTPUT H.
           MOVE "A000" TO H-REC.
           WRITE H-REC.
           MOVE "B005" TO H-REC.
           WRITE H-REC.
           CLOSE H.
           SORT SW ON ASCENDING KEY SW-KEY USING F GIVING G.
           OPEN INPUT F.
           DISPLAY "OPEN-F2=" ST-F.
           CLOSE F.
           OPEN INPUT G.
           DISPLAY "OPEN-G=" ST-G.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G1=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G2=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G3=" G-REC.
           CLOSE G.
           MERGE SW ON ASCENDING KEY SW-KEY USING G H GIVING F.
           OPEN INPUT F.
           DISPLAY "OPEN-F3=" ST-F.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F1=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F2=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F3=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F4=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F5=" F-REC.
           READ F AT END DISPLAY "F-EOF".
           CLOSE F.
           WRITE F-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2406.
      *>--- test
      *> id: g85_bf24_06-use-85
      *> rules: [1985-GR-VII.4.3.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR3: "except for a MERGE statement with the
      *> USING or GIVING phrase, an OPEN statement, or a SORT
      *> statement with the USING or GIVING phrase"
      *> SORT and MERGE with USING and GIVING reference files that
      *> are not open and open and close them themselves; an ordinary
      *> WRITE to a closed file ends 48 in the USE procedure.
      *> Sibling of the withdrawn g85_bf24_06 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2406U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf2406f.dat"
               FILE STATUS IS ST-F.
           SELECT G ASSIGN TO "g85bf2406g.dat"
               FILE STATUS IS ST-G.
           SELECT H ASSIGN TO "g85bf2406h.dat"
               FILE STATUS IS ST-H.
           SELECT SW ASSIGN TO "g85bf2406w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       FD  H.
       01  H-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-F PIC XX.
       01  ST-G PIC XX.
       01  ST-H PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "USE-F=" ST-F.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           DISPLAY "OPEN-F=" ST-F.
           MOVE "C003" TO F-REC.
           WRITE F-REC.
           MOVE "A001" TO F-REC.
           WRITE F-REC.
           MOVE "B002" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN OUTPUT H.
           MOVE "A000" TO H-REC.
           WRITE H-REC.
           MOVE "B005" TO H-REC.
           WRITE H-REC.
           CLOSE H.
           SORT SW ON ASCENDING KEY SW-KEY USING F GIVING G.
           OPEN INPUT F.
           DISPLAY "OPEN-F2=" ST-F.
           CLOSE F.
           OPEN INPUT G.
           DISPLAY "OPEN-G=" ST-G.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G1=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G2=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G3=" G-REC.
           CLOSE G.
           MERGE SW ON ASCENDING KEY SW-KEY USING G H GIVING F.
           OPEN INPUT F.
           DISPLAY "OPEN-F3=" ST-F.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F1=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F2=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F3=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F4=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F5=" F-REC.
           READ F AT END DISPLAY "F-EOF".
           CLOSE F.
           WRITE F-REC.
           STOP RUN.
