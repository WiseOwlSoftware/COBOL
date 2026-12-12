      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_4_4-11
      *> rules: [1985-GR-VII.4.4.4-11]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR11 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(5) VALUE SPACES.
       01  W-FLAG PIC XX VALUE "NO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDE" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 INTO W-REC AT END MOVE "AE" TO W-FLAG.
           DISPLAY W-REC.
           DISPLAY W-FLAG.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM RDTEST.
      *>--- test
      *> id: 1985-GR-VII_4_4_4-12
      *> rules: [1985-GR-VII.4.4.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.4.4 GR12 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " SQ-STATUS.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-CREATE.
           OPEN OUTPUT SQ-FILE.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "REC-0002" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
       P-READ.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE
               AT END DISPLAY "READ 1 AT END"
               NOT AT END DISPLAY "READ 1 " SQ-REC
           END-READ.
           DISPLAY "READ 1 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 2 AT END"
               NOT AT END DISPLAY "READ 2 " SQ-REC
           END-READ.
           DISPLAY "READ 2 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 3 AT END"
               NOT AT END DISPLAY "READ 3 " SQ-REC
           END-READ.
           DISPLAY "READ 3 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 4 AT END"
               NOT AT END DISPLAY "READ 4 NOT AT END"
           END-READ.
           DISPLAY "READ 4 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 5 AT END"
               NOT AT END DISPLAY "READ 5 NOT AT END"
           END-READ.
           DISPLAY "READ 5 STATUS " SQ-STATUS.
           CLOSE SQ-FILE.
       P-REOPEN.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE
               AT END DISPLAY "READ 6 AT END"
               NOT AT END DISPLAY "READ 6 " SQ-REC
           END-READ.
           DISPLAY "READ 6 STATUS " SQ-STATUS.
           CLOSE SQ-FILE.
           EXIT PROGRAM.
       END PROGRAM W85C2.
      *>--- test
      *> id: 1985-GR-VII_4_4_4-12-use-85
      *> rules: [1985-GR-VII.4.4.4-12]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.4.4 GR12: "the file position indicator is set to
      *> indicate that no valid next record has been established"
      *> §1985:VII.1.3.5: "The preceding READ statement caused an at
      *> end condition"
      *> After the unsuccessful READ that found the end of the file
      *> no valid next record is established: the next READ is not an
      *> at end condition but 46, which the AT END phrase does not
      *> take, and the USE procedure runs.
      *> Sibling of the withdrawn 1985-GR-VII_4_4_4-12 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C2U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c2u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " SQ-STATUS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-CREATE.
           OPEN OUTPUT SQ-FILE.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "REC-0002" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
       P-READ.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE
               AT END DISPLAY "READ 1 AT END"
               NOT AT END DISPLAY "READ 1 " SQ-REC
           END-READ.
           DISPLAY "READ 1 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 2 AT END"
               NOT AT END DISPLAY "READ 2 " SQ-REC
           END-READ.
           DISPLAY "READ 2 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 3 AT END"
               NOT AT END DISPLAY "READ 3 " SQ-REC
           END-READ.
           DISPLAY "READ 3 STATUS " SQ-STATUS.
           READ SQ-FILE
               AT END DISPLAY "READ 4 AT END"
               NOT AT END DISPLAY "READ 4 NOT AT END"
           END-READ.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM W85C2U.
      *>--- test
      *> id: g85_bf18_03
      *> rules: [1985-GR-VII.4.4.4-13]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR13 - a record read that is shorter than the
      *> minimum size of the record description entries leaves the
      *> record area right of its last character undefined; one longer
      *> than the maximum "is truncated on the right to the maximum
      *> size"; "In either of these cases, the READ statement is
      *> successful and an I-O status is set indicating a record length
      *> conflict has occurred", which §1985:VII.1.3.5 GRL2.1 item b
      *> names as 04. OUTF writes a 3-, an 8- and a 15-character record
      *> to a variable-length sequential file (RECORD CONTAINS 3 TO 15,
      *> §1985:VII.3.8.2). INF reads the same file through RECORD
      *> CONTAINS 5 TO 10: the 3-character record is below its minimum
      *> (04; only the 3 characters read are shown, the rest is
      *> undefined), the 8-character record is inside it (00) and the
      *> 15-character record is above it (04, truncated to its first 10
      *> characters). Because each READ is successful, its NOT AT END
      *> phrase runs and its AT END phrase does not. A sequential file's
      *> record sizes are not validated at OPEN (§1985:VII.4.3.4 GR8
      *> leaves the set to the implementor; docs/conformance
      *> D-IO-STATUS-39), so INF's OPEN is 00. Each leg fails if a
      *> length conflict reads 00, an in-range record reads 04, the long
      *> record is not truncated to 10, or a conflicting READ takes the
      *> AT END path.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1803.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "G85BF1803.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS.
           SELECT INF ASSIGN TO "G85BF1803.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS RS.
       DATA DIVISION.
       FILE SECTION.
       FD  OUTF
           RECORD CONTAINS 3 TO 15 CHARACTERS.
       01  W3 PIC X(3).
       01  W8 PIC X(8).
       01  W15 PIC X(15).
       FD  INF
           RECORD CONTAINS 5 TO 10 CHARACTERS.
       01  R5 PIC X(5).
       01  R10 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS PIC XX.
       01  RS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUTF.
           MOVE "AAA" TO W3.
           WRITE W3.
           MOVE "BBBBBBBB" TO W8.
           WRITE W8.
           MOVE "CCCCCCCCCCDDDDD" TO W15.
           WRITE W15.
           CLOSE OUTF.
           DISPLAY "WRITTEN " WS.
           OPEN INPUT INF.
           DISPLAY "OPEN " RS.
           READ INF
               AT END DISPLAY "READ-1 AT END"
               NOT AT END DISPLAY "READ-1 NOT AT END"
           END-READ.
           DISPLAY "READ-1 " RS " [" R10(1:3) "]".
           READ INF
               AT END DISPLAY "READ-2 AT END"
               NOT AT END DISPLAY "READ-2 NOT AT END"
           END-READ.
           DISPLAY "READ-2 " RS " [" R10(1:8) "]".
           READ INF
               AT END DISPLAY "READ-3 AT END"
               NOT AT END DISPLAY "READ-3 NOT AT END"
           END-READ.
           DISPLAY "READ-3 " RS " [" R10 "]".
           READ INF
               AT END DISPLAY "READ-4 AT END"
               NOT AT END DISPLAY "READ-4 NOT AT END"
           END-READ.
           DISPLAY "READ-4 " RS.
           CLOSE INF.
           EXIT PROGRAM.
       END PROGRAM G85BF1803.
      *>--- test
      *> id: pb5903_line_delimited_length_conflict_85
      *> rules: [1985-GR-VII.4.4.4-13, 1985-GR-VII.2.8.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5903 - a sequential file whose records the line
      *> delimiter frames (RECORD DELIMITER IS LINE-SEQUENTIAL, Annex A.1
      *> item 150) keeps the 1985 record rules. The rules, each checked
      *> with cite.py:
      *> - §1985:VII.2.8.4 GR1: the clause names "the method of
      *>   determining the length of a variable length record on the
      *>   external medium. Any method used will not be reflected in the
      *>   record area or the record size used within the program." So
      *>   a WRITE writes the record at its size, trailing spaces kept.
      *> - §1985:VII.4.4.4 GR13: a record read that is shorter than the
      *>   minimum size leaves the rest of the record area undefined, a
      *>   longer one "is truncated on the right to the maximum size",
      *>   and "In either of these cases, the READ statement is
      *>   successful and an I-O status is set indicating a record
      *>   length conflict has occurred": '04' (§1985:VII.1.3.5).
      *>   The next READ reads the next record: a truncated line leaves
      *>   no remainder (the remainder is a 2023 line sequential rule,
      *>   §2023:14.9.30.4 GR15, which also pads a short line with no
      *>   conflict; kb/Work PB5903).
      *> - §1985:VII.3.8.4 GR11: after a successful READ, IL holds "the
      *>   number of character positions in the record just read".
      *> The writer's records are 20, 5, 9 and 8 characters long (its
      *> DEPENDING item); the reader's sizes are 8 to 10. EXPECTED:
      *>  R1: 20 characters, over the maximum: 04, ABCDEFGHIJ.
      *>  R2: the NEXT record, SHORT, 5 characters, under the minimum: 04,
      *>   IL 05, the first five positions SHORT (the rest undefined).
      *>  R3: NINE and five spaces, 9 characters (the spaces were
      *>   written): 00, IL 09.
      *>  R4: LASTLINE, 8 characters: 00, IL 08.
      *>  R5: the at end condition: 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5903LS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LW ASSIGN TO "P5903LS.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FSW.
           SELECT LR ASSIGN TO "P5903LS.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FSR.
       DATA DIVISION.
       FILE SECTION.
       FD  LW
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON OL.
       01  OREC        PIC X(20).
       FD  LR
           RECORD IS VARYING IN SIZE FROM 8 TO 10 CHARACTERS
               DEPENDING ON IL.
       01  IREC        PIC X(10).
       WORKING-STORAGE SECTION.
       01  FSW         PIC XX.
       01  FSR         PIC XX.
       01  OL          PIC 99.
       01  IL          PIC 99.
       01  IL-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LW.
           MOVE 20 TO OL.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO OREC.
           WRITE OREC.
           MOVE 5 TO OL.
           MOVE "SHORT" TO OREC.
           WRITE OREC.
           MOVE 9 TO OL.
           MOVE "NINE" TO OREC.
           WRITE OREC.
           MOVE 8 TO OL.
           MOVE "LASTLINE" TO OREC.
           WRITE OREC.
           CLOSE LW.
           DISPLAY "W " FSW.
           OPEN INPUT LR.
           READ LR AT END DISPLAY "EOF".
           DISPLAY "R1 " FSR " [" IREC "]".
           READ LR AT END DISPLAY "EOF".
           MOVE IL TO IL-E
           DISPLAY "R2 " FSR " " IL-E " [" IREC (1:5) "]".
           READ LR AT END DISPLAY "EOF".
           MOVE IL TO IL-E
           DISPLAY "R3 " FSR " " IL-E " [" IREC (1:IL) "]".
           READ LR AT END DISPLAY "EOF".
           MOVE IL TO IL-E
           DISPLAY "R4 " FSR " " IL-E " [" IREC (1:IL) "]".
           READ LR AT END DISPLAY "R5 EOF " FSR.
           CLOSE LR.
           EXIT PROGRAM.
       END PROGRAM P5903LS.
      *>--- test
      *> id: g85_f21_01
      *> rules: [1985-GR-VII.4.4.4-2, 1985-GR-VII.4.4.4-14]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR2 - "The NEXT phrase is optional and has no
      *> effect on the execution of the READ statement": the reads
      *> R1 (NEXT), R2 (no NEXT) and R3 (NEXT) walk the three records
      *> in order with status 00, exactly as three plain READs would.
      *> A NEXT that skipped, repeated or failed changes R1..R3.
      *> §1985:VII.4.4.4 GR14 - "The END-READ phrase delimits the scope
      *> of the READ statement": in each IF the DISPLAY after END-READ
      *> is outside the READ. Leg 1 takes the at-end path; without the
      *> delimiting it would belong to NOT AT END and not run. Leg 2
      *> succeeds; without the delimiting it would belong to AT END and
      *> not run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2101.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G85F2101.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-FLAG PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "AAA" TO F1-REC.
           WRITE F1-REC.
           MOVE "BBB" TO F1-REC.
           WRITE F1-REC.
           MOVE "CCC" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 NEXT RECORD AT END DISPLAY "EOF-1".
           DISPLAY "R1 " F1-REC " " WS-STAT.
           READ F1 RECORD AT END DISPLAY "EOF-2".
           DISPLAY "R2 " F1-REC " " WS-STAT.
           READ F1 NEXT AT END DISPLAY "EOF-3".
           DISPLAY "R3 " F1-REC " " WS-STAT.
           IF WS-FLAG = 1
               READ F1 NEXT RECORD
                   AT END DISPLAY "AT END " WS-STAT
                   NOT AT END DISPLAY "NOT AT END"
               END-READ
               DISPLAY "AFTER END-READ 1"
           END-IF.
           CLOSE F1.
           OPEN INPUT F1.
           IF WS-FLAG = 1
               READ F1
                   AT END DISPLAY "UNEXPECTED AT END"
               END-READ
               DISPLAY "AFTER END-READ 2 " F1-REC
           END-IF.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM G85F2101.
      *>--- test
      *> id: g85_f22_01
      *> rules: [1985-GR-VII.4.4.4-5, 1985-GR-VII.4.4.4-6]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR5 - the record is available before
      *> imperative-statement-2 (NOT AT END) and, with no
      *> imperative-statement-2, before the next statement.
      *> §1985:VII.4.4.4 GR6 - two record descriptions of one FD
      *> share one record area (implicit redefinition): a record
      *> written through RA is seen through the fields of RB after
      *> READ. Both records are as long as the area, so no field
      *> lies beyond the current record (the undefined part is not
      *> observed). A leg fails if NOT AT END sees the old area,
      *> or RB does not alias RA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2201.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G85F2201.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  RA PIC X(6).
       01  RB.
           05  RB-1 PIC X(2).
           05  RB-2 PIC 9(4).
       WORKING-STORAGE SECTION.
       01  W PIC 9(4).
       01  RB-2-E PIC ZZZ9.
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AB1234" TO RA.
           WRITE RA.
           MOVE "CD0042" TO RA.
           WRITE RA.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END
           DISPLAY "EOF-1"
               NOT AT END
               MOVE RB-2 TO RB-2-E
               DISPLAY "IN-NAE " RB-1 " " RB-2-E
           END-READ.
           READ F AT END
           DISPLAY "EOF-2".
           MOVE RB-2 TO RB-2-E
           DISPLAY "AFTER " RB-1 " " RB-2-E.
           ADD 1 RB-2 GIVING W.
           MOVE W TO W-E
           DISPLAY "SUM " W-E.
           DISPLAY "RA " RA.
           MOVE "EF" TO RB-1.
           DISPLAY "RA2 " RA.
           READ F AT END
           DISPLAY "EOF-3".
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM G85F2201.
      *>--- test
      *> id: pb5729_fd_later_record_redefines_85
      *> rules: [1985-GR-VII.4.4.4-6]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR6: the records of one FD "share the same record
      *> area" (an implicit redefinition). A REDEFINES written under
      *> the SECOND or a LATER record names a sibling inside that
      *> record, which the area makes an alias of the first record's
      *> bytes; the clause is legal there (it is level 05, not the
      *> level 01 SR3 bars). WRITE through RA puts "12AB" in the
      *> area, so after READ: RG-1 = 12, RG-1X (redefining RG-1) = 12,
      *> RG-2 = AB; and in RC, CA = CR = 12AB with CB (a group over
      *> the same area) splitting into 12 and AB. A leg fails if the
      *> compiler crashes or refuses a REDEFINES under record 2 or 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5729A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5729A.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RA PIC X(4).
       01  RG.
           05 RG-1 PIC 99.
           05 RG-1X REDEFINES RG-1 PIC XX.
           05 RG-2 PIC XX.
       01  RC.
           05 CA PIC X(4).
           05 CR REDEFINES CA PIC X(4).
           05 CB REDEFINES CA.
              10 CB-1 PIC X(2).
              10 CB-2 PIC X(2).
       WORKING-STORAGE SECTION.
       01  RG-1-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F.
           MOVE "12AB" TO RA.
           WRITE RA.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END
           DISPLAY "EOF".
           MOVE RG-1 TO RG-1-E
           DISPLAY "RG-1=" RG-1-E " RG-1X=" RG-1X " RG-2=" RG-2.
           DISPLAY "CA=" CA " CR=" CR " CB=" CB-1 "/" CB-2.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM PB5729A.
