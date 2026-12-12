      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_3_8_4-2
      *> rules: [1985-GR-VII.3.8.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.8.4 GR2 (THE RECORD CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SHFILE ASSIGN TO "SHAREDF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SHFILE IS EXTERNAL
           RECORD CONTAINS 20 CHARACTERS.
       01  SH-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SHFILE.
           MOVE "RECORD-OF-20-CHARS!!" TO SH-REC.
           WRITE SH-REC.
           CLOSE SHFILE.
           CALL "SUBPG".
           EXIT PROGRAM.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SHFILE ASSIGN TO "SHAREDF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SHFILE IS EXTERNAL
           RECORD CONTAINS 20 CHARACTERS.
       01  SH-REC PIC X(20).
       PROCEDURE DIVISION.
       SUB-PARA.
           OPEN INPUT SHFILE.
           READ SHFILE
               AT END DISPLAY "EOF".
           DISPLAY SH-REC.
           CLOSE SHFILE.
           EXIT PROGRAM.
       END PROGRAM SUBPG.
      *>--- test
      *> id: pb5387-external-record-contains-differ
      *> rules: [1985-GR-VII.3.8.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5387. §1985:VII.3.8.4 GR2: the file description entries
      *> associated with an external file connector "must specify the same
      *> values for integer-1". RECORD CONTAINS 4 against RECORD CONTAINS 6:
      *> refused (COBOL6847), as the BLOCK CONTAINS and LABEL RECORDS
      *> disagreements are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5387A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5387a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           RECORD CONTAINS 4 CHARACTERS.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5387AS"
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5387A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5387AS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5387a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           RECORD CONTAINS 6 CHARACTERS.
       01  SF-REC PIC X(6).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5387AS.
      *>--- test
      *> id: pb5387-external-record-lengths-differ
      *> rules: [1985-GR-VII.3.8.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5387. §1985:VII.3.8.4 GR2: "If the RECORD clause is not
      *> specified, all record description entries associated with this file
      *> connector must be the same length." Neither entry writes a RECORD
      *> clause; one describes a record of 4 character positions and the
      *> other a record of 6: refused (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5387C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5387c.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5387CS"
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5387C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5387CS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5387c.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL.
       01  SF-REC PIC X(6).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5387CS.
      *>--- test
      *> id: pb5387-external-record-own-lengths-differ
      *> rules: [1985-GR-VII.3.8.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5387. §1985:VII.3.8.4 GR2: "If the RECORD clause is not
      *> specified, all record description entries associated with this file
      *> connector must be the same length." The one external entry writes
      *> no RECORD clause and describes records of 4 and 6 character
      *> positions: refused (COBOL6847), though no other entry exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5387D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5387d.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL.
       01  SF-REC PIC X(4).
       01  SF-R2 PIC X(6).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5387D.
      *>--- test
      *> id: pb5387-external-record-varying-agree
      *> rules: [1985-GR-VII.3.8.4-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5387. §1985:VII.3.8.4 GR2: the entries of an external file
      *> connector "must specify the same values for integer-1 or integer-2
      *> and integer-3". MAIN writes RECORD IS VARYING IN SIZE FROM 2 TO 6 and
      *> the called program writes the same pair as RECORD CONTAINS 2 TO 6
      *> (Format 3, integer-4 and integer-5): the same values, so they agree
      *> and the program runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5387B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5387b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01  SF-REC PIC X(6).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCDEF" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5387BS"
           CLOSE SF
           DISPLAY "DONE"
           EXIT PROGRAM.
       END PROGRAM MP5387B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5387BS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5387b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           RECORD CONTAINS 2 TO 6 CHARACTERS.
       01  SF-REC PIC X(6).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5387BS.
      *>--- test
      *> id: pb6966_rewrite_fixed_file_shorter_description
      *> rules: [1985-GR-VII.3.8.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB6966 - a sequential REWRITE through a record
      *> description shorter than integer-1 of a Format 1 RECORD clause.
      *> §1985:VII.3.8.4 GR3 (cite.py: OK): "Integer-1 specifies the
      *> number of character positions contained in each record in the
      *> file", and §1985:II.2.1.4.1 (cite.py: OK): "All input-output
      *> operations on the file can process only this one record size".
      *> So at 85 the record REWRITE B1 releases is 10 positions, equal
      *> to the record replaced, and §1985:VII.4.5.4 GR10's size test
      *> (cite.py: OK) is met.
      *> §2002:14.8.33.3 GR16 (cite.py: OK; §2023:14.9.35.4 GR16 the
      *> same) counts the bytes of "the record referenced by
      *> record-name-1", the description's own size (kb/Work PB1168): a
      *> 7 or 4 byte description is not the 10 bytes replaced, '44'.
      *> Derivation, 85: W1, W2 00 (two 10-position records).  R1 00
      *> reads "AAAA      "; B1 = "XYZ" pads to "XYZ    ", the area
      *> "XYZ       "; RW1 00.  R2 00 reads "BBBBBBB   "; A1 = "QQQQ"
      *> leaves bytes 5-10 "BBB   ": RW2 00, area "QQQQBBB   ".  The
      *> final reads show both rewritten records.
      *> Derivation, 2002 and later: RW1 and RW2 are 44, the updating
      *> operation does not take place, the records read back as written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6966RW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB6966RW.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 10 CHARACTERS.
       01  A1 PIC X(4).
       01  B1 PIC X(7).
       01  C1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "AAAA" TO A1
           WRITE A1
           DISPLAY "W1 " ST
           MOVE "BBBBBBB" TO B1
           WRITE B1
           DISPLAY "W2 " ST
           CLOSE F1
           OPEN I-O F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "R1 " ST
           MOVE "XYZ" TO B1
           REWRITE B1
           DISPLAY "RW1 " ST
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "R2 " ST
           MOVE "QQQQ" TO A1
           REWRITE A1
           DISPLAY "RW2 " ST
           CLOSE F1
           OPEN INPUT F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "[" C1 "]"
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "[" C1 "]"
           CLOSE F1
           EXIT PROGRAM.
       END PROGRAM PB6966RW.
      *>--- test
      *> id: g85_f18_02-fa05-use-85
      *> rules: [1985-GR-VII.3.8.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR5: "The minimum number of table elements
      *> described in the record is used in the summation above"
      *> §1985:VII.3.8.4 GR10: "the output statement is unsuccessful"
      *> The record size of a table record counts the minimum
      *> (maximum) number of elements: with OCCURS 1 TO 4 of two
      *> characters the sizes are 6 and 12, so a record of 05
      *> characters, smaller than the minimum 6 (one table element),
      *> is refused 44.
      *> Sibling of the withdrawn g85_f18_02 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F180205.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g85f1802u05.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           RECORD IS VARYING IN SIZE DEPENDING ON LA.
       01  RA.
           05 RA-A PIC X(3).
           05 RA-B REDEFINES RA-A PIC 9(3).
           05 RA-N PIC 9.
           05 RA-T PIC X(2) OCCURS 1 TO 4 TIMES DEPENDING ON RA-N.
       66  RA-R RENAMES RA-A THRU RA-N.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LA PIC 99.
       01  K  PIC 9.
       01  K-E PIC X.
       01  LA-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       D1-P.
           DISPLAY "USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FA.
           MOVE "ABC" TO RA-A.
           MOVE 4 TO RA-N.
           MOVE "11" TO RA-T (1).
           MOVE "22" TO RA-T (2).
           MOVE "33" TO RA-T (3).
           MOVE "44" TO RA-T (4).
           MOVE 6 TO LA.
           WRITE RA.
           DISPLAY "FA 06 " FS.
           MOVE 12 TO LA.
           WRITE RA.
           DISPLAY "FA 12 " FS.
           CLOSE FA.
           OPEN INPUT FA.
           MOVE 0 TO K.
       P1.
           READ FA AT END GO TO P2.
           ADD 1 TO K.
           MOVE K TO K-E
           MOVE LA TO LA-E
           DISPLAY "A" K-E " " LA-E " " RA (1:LA).
           GO TO P1.
       P2.
           MOVE K TO K-E
           DISPLAY "FA END " K-E.
           CLOSE FA.
           OPEN OUTPUT FA.
           MOVE 05 TO LA.
           WRITE RA.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM G85F180205.
      *>--- test
      *> id: g85_f18_02-fa13-use-85
      *> rules: [1985-GR-VII.3.8.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR5: "The minimum number of table elements
      *> described in the record is used in the summation above"
      *> §1985:VII.3.8.4 GR10: "the output statement is unsuccessful"
      *> The record size of a table record counts the minimum
      *> (maximum) number of elements: with OCCURS 1 TO 4 of two
      *> characters the sizes are 6 and 12, so a record of 13
      *> characters, larger than the maximum 12 (four table
      *> elements), is refused 44.
      *> Sibling of the withdrawn g85_f18_02 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F180213.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g85f1802u13.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           RECORD IS VARYING IN SIZE DEPENDING ON LA.
       01  RA.
           05 RA-A PIC X(3).
           05 RA-B REDEFINES RA-A PIC 9(3).
           05 RA-N PIC 9.
           05 RA-T PIC X(2) OCCURS 1 TO 4 TIMES DEPENDING ON RA-N.
       66  RA-R RENAMES RA-A THRU RA-N.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LA PIC 99.
       01  K  PIC 9.
       01  K-E PIC X.
       01  LA-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       D1-P.
           DISPLAY "USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FA.
           MOVE "ABC" TO RA-A.
           MOVE 4 TO RA-N.
           MOVE "11" TO RA-T (1).
           MOVE "22" TO RA-T (2).
           MOVE "33" TO RA-T (3).
           MOVE "44" TO RA-T (4).
           MOVE 6 TO LA.
           WRITE RA.
           DISPLAY "FA 06 " FS.
           MOVE 12 TO LA.
           WRITE RA.
           DISPLAY "FA 12 " FS.
           CLOSE FA.
           OPEN INPUT FA.
           MOVE 0 TO K.
       P1.
           READ FA AT END GO TO P2.
           ADD 1 TO K.
           MOVE K TO K-E
           MOVE LA TO LA-E
           DISPLAY "A" K-E " " LA-E " " RA (1:LA).
           GO TO P1.
       P2.
           MOVE K TO K-E
           DISPLAY "FA END " K-E.
           CLOSE FA.
           OPEN OUTPUT FA.
           MOVE 13 TO LA.
           WRITE RA.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM G85F180213.
      *>--- test
      *> id: g85_f18_02
      *> rules: [1985-GR-VII.3.8.4-5, 1985-GR-VII.3.8.4-6, 1985-GR-VII.3.8.4-7, 1985-GR-VII.3.8.4-10]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.3.8.4 GR5 - a record description's size is the
      *> sum of its elementary items "excluding redefinitions and
      *> renamings"; a table counts its minimum elements for the
      *> minimum size (a) and its maximum elements for the maximum
      *> size (b). §1985:VII.3.8.4 GR6 and GR7 - with no integer-2
      *> (integer-3) the file's minimum (maximum) is the least
      *> (greatest) size described for a record in the file.
      *> §1985:VII.3.8.4 GR10 - the record written is LA (LB) long,
      *> and outside [minimum, maximum] the WRITE is unsuccessful;
      *> §1985:VII.1.3.5 - that boundary violation is I-O status 44.
      *> DERIVATION.
      *>   RA = RA-A X(3) + RA-N 9 + RA-T X(2) OCCURS 1 TO 4; RA-B
      *>   (REDEFINES) and RA-R (RENAMES) are excluded. Minimum
      *>   3+1+2*1 = 6, maximum 3+1+2*4 = 12 (GR5 a, b): the file's
      *>   bounds (GR6, GR7: its only record).
      *>   LA=5 -> 44, LA=6 -> 00, LA=12 -> 00, LA=13 -> 44.
      *>   Counting RA-B makes the minimum 9 and LA=6 fail; counting
      *>   RA-R, 10; 4 elements for the minimum, 12; 1 element for
      *>   the maximum makes LA=12 fail.
      *>   FB: RB1 X(15) then RB2 X(7), TO 20 with no FROM: the
      *>   minimum is the LEAST record, 7 (GR6), not the first one.
      *>   LB=6 -> 44, LB=7 -> 00.
      *>   Read back, the records written are 6 and 12 long:
      *>   A1 06 ABC411, A2 12 ABC411223344; B1 07 GGGGGGG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1802.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g85f1802a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FB ASSIGN TO "g85f1802b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           RECORD IS VARYING IN SIZE DEPENDING ON LA.
       01  RA.
           05 RA-A PIC X(3).
           05 RA-B REDEFINES RA-A PIC 9(3).
           05 RA-N PIC 9.
           05 RA-T PIC X(2) OCCURS 1 TO 4 TIMES DEPENDING ON RA-N.
       66  RA-R RENAMES RA-A THRU RA-N.
       FD  FB
           RECORD IS VARYING IN SIZE TO 20 CHARACTERS
               DEPENDING ON LB.
       01  RB1 PIC X(15).
       01  RB2 PIC X(7).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LA PIC 99.
       01  LB PIC 99.
       01  K  PIC 9.
       01  K-E PIC X.
       01  LA-E PIC Z9.
       01  LB-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FA.
           MOVE "ABC" TO RA-A.
           MOVE 4 TO RA-N.
           MOVE "11" TO RA-T (1).
           MOVE "22" TO RA-T (2).
           MOVE "33" TO RA-T (3).
           MOVE "44" TO RA-T (4).
           MOVE 5 TO LA.
           WRITE RA.
           DISPLAY "FA 05 " FS.
           MOVE 6 TO LA.
           WRITE RA.
           DISPLAY "FA 06 " FS.
           MOVE 12 TO LA.
           WRITE RA.
           DISPLAY "FA 12 " FS.
           MOVE 13 TO LA.
           WRITE RA.
           DISPLAY "FA 13 " FS.
           CLOSE FA.
           OPEN INPUT FA.
           MOVE 0 TO K.
       P1.
           READ FA AT END GO TO P2.
           ADD 1 TO K.
           MOVE K TO K-E
           MOVE LA TO LA-E
           DISPLAY "A" K-E " " LA-E " " RA (1:LA).
           GO TO P1.
       P2.
           MOVE K TO K-E
           DISPLAY "FA END " K-E.
           CLOSE FA.
           OPEN OUTPUT FB.
           MOVE ALL "G" TO RB1.
           MOVE 6 TO LB.
           WRITE RB1.
           DISPLAY "FB 06 " FS.
           MOVE 7 TO LB.
           WRITE RB1.
           DISPLAY "FB 07 " FS.
           CLOSE FB.
           OPEN INPUT FB.
           MOVE 0 TO K.
       P3.
           READ FB AT END GO TO P4.
           ADD 1 TO K.
           MOVE K TO K-E
           MOVE LB TO LB-E
           DISPLAY "B" K-E " " LB-E " " RB1 (1:LB).
           GO TO P3.
       P4.
           MOVE K TO K-E
           DISPLAY "FB END " K-E.
           CLOSE FB.
           EXIT PROGRAM.
       END PROGRAM G85F1802.
      *>--- test
      *> id: g85_f18_02-fb-use-85
      *> rules: [1985-GR-VII.3.8.4-6]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR6: "the minimum number of character
      *> positions to be contained in any record of the file is equal
      *> to the least number of character positions described for a
      *> record in that file"
      *> §1985:VII.3.8.4 GR10: "the output statement is unsuccessful"
      *> With no integer-2 the minimum record size is the least
      *> number of positions described for a record, here 7; a record
      *> of 6 positions is refused 44.
      *> Sibling of the withdrawn g85_f18_02 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1802B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "g85f1802ub.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FB
           RECORD IS VARYING IN SIZE TO 20 CHARACTERS
               DEPENDING ON LB.
       01  RB1 PIC X(15).
       01  RB2 PIC X(7).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LB PIC 99.
       01  K  PIC 9.
       01  K-E PIC X.
       01  LB-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FB.
       D1-P.
           DISPLAY "USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FB.
           MOVE ALL "G" TO RB1.
           MOVE 7 TO LB.
           WRITE RB1.
           DISPLAY "FB 07 " FS.
           CLOSE FB.
           OPEN INPUT FB.
           MOVE 0 TO K.
       P3.
           READ FB AT END GO TO P4.
           ADD 1 TO K.
           MOVE K TO K-E
           MOVE LB TO LB-E
           DISPLAY "B" K-E " " LB-E " " RB1 (1:LB).
           GO TO P3.
       P4.
           MOVE K TO K-E
           DISPLAY "FB END " K-E.
           CLOSE FB.
           OPEN OUTPUT FB.
           MOVE 6 TO LB.
           WRITE RB1.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM G85F1802B.
      *>--- test
      *> id: g85_bf23_01
      *> rules: [1985-GR-VII.3.8.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.3.8.4 GR7 - "If integer-3 is not specified, the
      *> maximum number of character positions to be contained in any
      *> record of the file is equal to the greatest number of character
      *> positions described for a record in that file."
      * FV is RECORD IS VARYING IN SIZE DEPENDING ON LEN with no
      * integer-3; its record descriptions are 8 (FIRST), 12 (SECOND)
      * and 10 (THIRD) character positions, so GR7 makes the maximum
      * 12 - the greatest description, which is neither the first (8),
      * nor the last (10), nor the record-name of every write.
      * DERIVATION (each citation run through scripts/spec/cite.py):
      *  - §1985:VII.3.8.4 GR10a: WRITE takes its size from LEN.
      *  - LEN=12 is within the maximum: W12=00 (§1985:VII.1.3.5 "The
      *    input-output statement is successfully executed and no
      *    further information is available").
      *  - LEN=13 exceeds the maximum: §1985:VII.4.7.4 GR8 "the
      *    execution of the WRITE statement is unsuccessful, the WRITE
      *    operation does not take place", status 44 (§1985:VII.1.3.5
      *    "A boundary violation exists because"): W13=44.
      *  - LEN=10 and LEN=8 are in range (8 is the least description,
      *    so GR6's minimum is not crossed): W10=00, W08=00.
      *  - The lines after W13=44 rest on the implementor's choice:
      *    44 is critical and "the implementor determines what action
      *    is taken" (§1985:VII.1.3.5); WiseOwl continues when the
      *    file has a FILE STATUS clause (docs/conformance/7/
      *    DOC-A.1-103.md).
      *  - WRITE V-FIRST with LEN=12: GR10a sizes the record by LEN,
      *    not by V-FIRST's own 8; 12 is within GR7's maximum, so
      *    §1985:VII.4.7.4 GR8 is not violated: WF12=00. The area is
      *    set after the previous WRITE (§1985:VII.4.7.4 GR2 leaves it
      *    unavailable); the 01 entries are implicit redefinitions of
      *    one area (§1985:VI.5.3.4 GR3), so its 12 positions hold
      *    abcdefghIJKL.
      *  - Read back, §1985:VII.3.8.4 GR11 sets LEN to each record's
      *    size: 12, 10, 8, 12, then AT END - the 13-position record
      *    was never written.
      * HOW EACH LEG FAILS: a maximum taken from the first description
      * (8) turns W12, W10 and WF12 into 44; one taken from the last
      * description (10) or from the written record-name's own size
      * (8 for V-FIRST) turns WF12 into 44 and drops its record; no
      * upper bound at all turns W13 into 00 and adds a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2301.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FV ASSIGN TO "g85bf2301.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-V.
       DATA DIVISION.
       FILE SECTION.
       FD  FV
           RECORD IS VARYING IN SIZE DEPENDING ON LEN.
       01  V-FIRST  PIC X(8).
       01  V-SECOND PIC X(12).
       01  V-THIRD  PIC X(10).
       WORKING-STORAGE SECTION.
       01  LEN  PIC 99.
       01  ST-V PIC XX.
       01  EOF-SW PIC X VALUE "N".
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FV.
           MOVE "ABCDEFGHIJKL" TO V-SECOND.
           MOVE 12 TO LEN.
           WRITE V-SECOND.
           DISPLAY "W12=" ST-V.
           MOVE "MNOPQRSTUVWX" TO V-SECOND.
           MOVE 13 TO LEN.
           WRITE V-SECOND.
           DISPLAY "W13=" ST-V.
           MOVE "0123456789XX" TO V-SECOND.
           MOVE 10 TO LEN.
           WRITE V-SECOND.
           DISPLAY "W10=" ST-V.
           MOVE "abcdefgh" TO V-FIRST.
           MOVE 8 TO LEN.
           WRITE V-FIRST.
           DISPLAY "W08=" ST-V.
           MOVE "ABCDEFGHIJKL" TO V-SECOND.
           MOVE "abcdefgh" TO V-FIRST.
           MOVE 12 TO LEN.
           WRITE V-FIRST.
           DISPLAY "WF12=" ST-V.
           CLOSE FV.
           OPEN INPUT FV.
           PERFORM READ-ONE 5 TIMES.
           CLOSE FV.
           EXIT PROGRAM.
       READ-ONE.
           IF EOF-SW = "N"
               READ FV
                   AT END MOVE "Y" TO EOF-SW
                          DISPLAY "END-OF-FILE"
               END-READ
               IF EOF-SW = "N"
                   MOVE LEN TO LEN-E
                   DISPLAY "R" LEN-E "=" V-SECOND (1:LEN)
               END-IF
           END-IF.
       END PROGRAM G85BF2301.
      *>--- test
      *> id: g85_bf23_01-use-85
      *> rules: [1985-GR-VII.3.8.4-7]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR7: "the maximum number of character
      *> positions to be contained in any record of the file is equal
      *> to the greatest number of character positions described for
      *> a record in that file"
      *> §1985:VII.3.8.4 GR10: "the output statement is unsuccessful"
      *> With no integer-3 the maximum record size is the greatest
      *> number of positions described for a record, here 12: records
      *> of 12, 10 and 8 are written, a record of 13 is refused 44.
      *> Sibling of the withdrawn g85_bf23_01 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2301U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FV ASSIGN TO "g85bf2301u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-V.
       DATA DIVISION.
       FILE SECTION.
       FD  FV
           RECORD IS VARYING IN SIZE DEPENDING ON LEN.
       01  V-FIRST  PIC X(8).
       01  V-SECOND PIC X(12).
       01  V-THIRD  PIC X(10).
       WORKING-STORAGE SECTION.
       01  LEN  PIC 99.
       01  ST-V PIC XX.
       01  EOF-SW PIC X VALUE "N".
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FV.
       D1-P.
           DISPLAY "USE " ST-V.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT FV.
           MOVE "ABCDEFGHIJKL" TO V-SECOND.
           MOVE 12 TO LEN.
           WRITE V-SECOND.
           DISPLAY "W12=" ST-V.
           MOVE "0123456789XX" TO V-SECOND.
           MOVE 10 TO LEN.
           WRITE V-SECOND.
           DISPLAY "W10=" ST-V.
           MOVE "abcdefgh" TO V-FIRST.
           MOVE 8 TO LEN.
           WRITE V-FIRST.
           DISPLAY "W08=" ST-V.
           MOVE "ABCDEFGHIJKL" TO V-SECOND.
           MOVE "abcdefgh" TO V-FIRST.
           MOVE 12 TO LEN.
           WRITE V-FIRST.
           DISPLAY "WF12=" ST-V.
           CLOSE FV.
           OPEN INPUT FV.
           PERFORM READ-ONE 5 TIMES.
           CLOSE FV.
           OPEN EXTEND FV.
           MOVE "MNOPQRSTUVWX" TO V-SECOND.
           MOVE 13 TO LEN.
           WRITE V-SECOND.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       READ-ONE.
           IF EOF-SW = "N"
               READ FV
                   AT END MOVE "Y" TO EOF-SW
                          DISPLAY "END-OF-FILE"
               END-READ
               IF EOF-SW = "N"
                   MOVE LEN TO LEN-E
                   DISPLAY "R" LEN-E "=" V-SECOND (1:LEN)
               END-IF
           END-IF.
       END PROGRAM G85BF2301U.
