      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_3_3_2
      *> rules: [1985-FMT-VII.3.3.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5115 - §1985:VII.3.3.2 General Format: BLOCK CONTAINS
      *> [integer-1 TO] integer-2 {RECORDS | CHARACTERS}; the clause has no
      *> syntax rules, and §1985:VII.3.3.3 GR4 says only that integer-1 and
      *> integer-2 "refer to the minimum and maximum size of the physical
      *> record, respectively" (cite.py OK). So equal bounds (2 TO 2) translate
      *> at 85 and the file works as any other. The 2002 text first requires
      *> integer-2 to be greater than integer-1 (§2002:13.16.10.2 SR1): the
      *> twin pb1217-block-contains-equal-bounds is refused from 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKEQUAL85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-D ASSIGN TO "BLKEQUAL85.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-D
           BLOCK CONTAINS 2 TO 2 RECORDS.
       01  REC-D               PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF              PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-D.
           MOVE "D001" TO REC-D. WRITE REC-D.
           MOVE "D002" TO REC-D. WRITE REC-D.
           MOVE "D003" TO REC-D. WRITE REC-D.
           CLOSE FILE-D.
           OPEN INPUT FILE-D.
           PERFORM READ-D UNTIL WS-EOF = "Y".
           CLOSE FILE-D.
           EXIT PROGRAM.
       READ-D.
           READ FILE-D
               AT END MOVE "Y" TO WS-EOF
                      DISPLAY "D END".
           IF WS-EOF = "N"
               DISPLAY REC-D.
       END PROGRAM BLKEQUAL85.
      *>--- test
      *> id: 1985-GR-VII_3_3_3-1
      *> rules: [1985-GR-VII.3.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:VII.3.3.3 GR1 (THE BLOCK CONTAINS CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DATAFIL1
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO DATAFIL2
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           BLOCK CONTAINS 3 RECORDS
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "BLOCKED-01" TO R1.
           WRITE R1.
           MOVE "BLOCKED-02" TO R1.
           WRITE R1.
           MOVE "BLOCKED-03" TO R1.
           WRITE R1.
           MOVE "BLOCKED-04" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "UNBLOCK-01" TO R2.
           WRITE R2.
           MOVE "UNBLOCK-02" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F1.
       P2.
           READ F1 AT END GO TO P3.
           DISPLAY R1.
           GO TO P2.
       P3.
           DISPLAY "F1 END".
           CLOSE F1.
           OPEN INPUT F2.
       P4.
           READ F2 AT END GO TO P5.
           DISPLAY R2.
           GO TO P4.
       P5.
           DISPLAY "F2 END".
           CLOSE F2.
           EXIT PROGRAM.
       END PROGRAM BLKTST.
      *>--- test
      *> id: g85_f17_03
      *> rules: [1985-GR-VII.3.3.3-2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.3.3 GR2 - the size of a physical record may be
      *> stated in terms of records. SQ-R states BLOCK CONTAINS 3
      *> RECORDS for fixed 8-character records (none of the GR2 a-c
      *> situations: no padding, no record spans a block); 5 records,
      *> so the last block is short, are written and read back in order.
      *> A compiler that refuses the RECORDS phrase fails translation;
      *> one that blocks wrongly loses or reorders records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1703.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-R ASSIGN TO "G85F17BR.DAT"
               FILE STATUS IS ST-R.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-R
           BLOCK CONTAINS 3 RECORDS
           RECORD CONTAINS 8 CHARACTERS.
       01  SQ-R-REC.
           05  R-TAG PIC X(7).
           05  R-NUM PIC 9.
       WORKING-STORAGE SECTION.
       01  ST-R PIC XX.
       01  I PIC 9 VALUE 0.
       01  EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT SQ-R.
           PERFORM WRITE-ONE VARYING I FROM 1 BY 1 UNTIL I > 5.
           CLOSE SQ-R.
           OPEN INPUT SQ-R.
           PERFORM READ-ONE UNTIL EOF = "Y".
           DISPLAY "END " ST-R.
           CLOSE SQ-R.
           EXIT PROGRAM.
       WRITE-ONE.
           MOVE "RECORD-" TO R-TAG.
           MOVE I TO R-NUM.
           WRITE SQ-R-REC.
       READ-ONE.
           READ SQ-R AT END MOVE "Y" TO EOF.
           IF EOF = "N"
               DISPLAY SQ-R-REC " " ST-R.
       END PROGRAM G85F1703.
      *>--- test
      *> id: g85_f18_01
      *> rules: [1985-GR-VII.3.3.3-3, 1985-GR-VII.3.3.3-4]
      *> accept: [85]
      *>---
      *> §1985:VII.3.3.3 GR3 - BLOCK CONTAINS ... CHARACTERS sizes
      *> the physical record in character positions "regardless of
      *> the types of characters used to represent the items"; FC
      *> blocks a record of DISPLAY, COMP and PACKED-DECIMAL items
      *> in CHARACTERS.
      *> §1985:VII.3.3.3 GR4 - integer-2 alone is the EXACT physical
      *> record size (FC: 60 CHARACTERS); integer-1 TO integer-2 are
      *> the minimum and maximum (FV: 10 TO 60 CHARACTERS; FR: 2 TO
      *> 5 RECORDS).
      *> The physical record is not visible to the program: the
      *> clause governs only how logical records are grouped on the
      *> medium, so each file must still deliver, READ by READ, the
      *> logical records written, in order, then AT END. Each leg
      *> fails only if its form is refused at 85 or a logical
      *> record is lost or reordered; the physical block, and so
      *> the CHARACTERS unit of §1985:VII.3.3.3 GR3, is not
      *> observable, and this case witnesses only that the form is
      *> accepted and the file works.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1801.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FC ASSIGN TO "g85f1801c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FV ASSIGN TO "g85f1801v.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FR ASSIGN TO "g85f1801r.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FC
           BLOCK CONTAINS 60 CHARACTERS.
       01  RC.
           05 RC-X PIC X(4).
           05 RC-B PIC 9(4) COMP.
           05 RC-P PIC 9(5) PACKED-DECIMAL.
       FD  FV
           BLOCK CONTAINS 10 TO 60 CHARACTERS.
       01  RV PIC X(10).
       FD  FR
           BLOCK CONTAINS 2 TO 5 RECORDS.
       01  RR PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  K  PIC 9.
       01  DB PIC 9(4).
       01  DP PIC 9(5).
       01  K-E PIC X.
       01  DB-E PIC ZZZ9.
       01  DP-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FC.
           MOVE "AAAA" TO RC-X. MOVE 1234 TO RC-B. MOVE 56789 TO RC-P.
           WRITE RC.
           MOVE "BBBB" TO RC-X. MOVE 9 TO RC-B. MOVE 10 TO RC-P.
           WRITE RC.
           MOVE "CCCC" TO RC-X. MOVE 4321 TO RC-B. MOVE 98765 TO RC-P.
           WRITE RC.
           DISPLAY "FC W " FS.
           CLOSE FC.
           OPEN INPUT FC.
           MOVE 0 TO K.
       P1.
           READ FC AT END GO TO P2.
           ADD 1 TO K.
           MOVE RC-B TO DB. MOVE RC-P TO DP.
           MOVE K TO K-E
           MOVE DB TO DB-E
           MOVE DP TO DP-E
           DISPLAY "C" K-E " " RC-X " " DB-E " " DP-E.
           GO TO P1.
       P2.
           MOVE K TO K-E
           DISPLAY "FC END " K-E.
           CLOSE FC.
           OPEN OUTPUT FV.
           MOVE "V1V1V1V1V1" TO RV. WRITE RV.
           MOVE "V2V2V2V2V2" TO RV. WRITE RV.
           MOVE "V3V3V3V3V3" TO RV. WRITE RV.
           MOVE "V4V4V4V4V4" TO RV. WRITE RV.
           DISPLAY "FV W " FS.
           CLOSE FV.
           OPEN INPUT FV.
           MOVE 0 TO K.
       P3.
           READ FV AT END GO TO P4.
           ADD 1 TO K.
           MOVE K TO K-E
           DISPLAY "V" K-E " " RV.
           GO TO P3.
       P4.
           MOVE K TO K-E
           DISPLAY "FV END " K-E.
           CLOSE FV.
           OPEN OUTPUT FR.
           MOVE "R1R1R1" TO RR. WRITE RR.
           MOVE "R2R2R2" TO RR. WRITE RR.
           MOVE "R3R3R3" TO RR. WRITE RR.
           DISPLAY "FR W " FS.
           CLOSE FR.
           OPEN INPUT FR.
           MOVE 0 TO K.
       P5.
           READ FR AT END GO TO P6.
           ADD 1 TO K.
           MOVE K TO K-E
           DISPLAY "R" K-E " " RR.
           GO TO P5.
       P6.
           MOVE K TO K-E
           DISPLAY "FR END " K-E.
           CLOSE FR.
           EXIT PROGRAM.
       END PROGRAM G85F1801.
      *>--- test
      *> id: 1985-GR-VII_3_3_3-5
      *> rules: [1985-GR-VII.3.3.3-5]
      *> accept: [85]
      *>---
      *> §1985:VII.3.3.3 GR5 (THE BLOCK CONTAINS CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTFILE ASSIGN TO "EXTF".
       DATA DIVISION.
       FILE SECTION.
       FD  EXTFILE IS EXTERNAL
           BLOCK CONTAINS 1 TO 4 RECORDS.
       01  EXT-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXTFILE.
           CALL "BLKWRITE".
           CLOSE EXTFILE.
           OPEN INPUT EXTFILE.
           READ EXTFILE AT END DISPLAY "EOF".
           DISPLAY EXT-REC.
           CLOSE EXTFILE.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKWRITE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTFILE ASSIGN TO "EXTF".
       DATA DIVISION.
       FILE SECTION.
       FD  EXTFILE IS EXTERNAL
           BLOCK CONTAINS 1 TO 4 RECORDS.
       01  EXT-REC PIC X(5).
       PROCEDURE DIVISION.
       WRITE-PARA.
           MOVE "HELLO" TO EXT-REC.
           WRITE EXT-REC.
           EXIT PROGRAM.
       END PROGRAM BLKWRITE.
       END PROGRAM BLKMAIN.
      *>--- test
      *> id: pb5300-external-block-contains-differ
      *> rules: [1985-GR-VII.3.3.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5300. §1985:VII.3.3.3 GR5: "all BLOCK CONTAINS clauses in
      *> the run unit which are associated with that file connector must have
      *> the same value for integer-1 and integer-2". BLOCK CONTAINS 5 against
      *> BLOCK CONTAINS 6: refused (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5300X2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           BLOCK CONTAINS 5 RECORDS.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5300X2S"
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5300X2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5300X2S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           BLOCK CONTAINS 6 RECORDS.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5300X2S.
