      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5579-write-file-at-85
      *> rules: [FMT-14.9.51.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - the edition half of pb5579_write_file_sequential. §1985:VII.4.7.2 prints WRITE record-name-1
      *> [FROM identifier-1] with no FILE alternative; the 2002 format (14.8.47.1) adds it. Expected: COBOL0900 at 85, at FILE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N01.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE FILE F FROM W10.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5270_from_into_own_record_area_2014
      *> rules: [GR-14.9.30.4-4, GR-14.9.51.4-5, GR-14.9.35.4-7, GR-14.9.32.4-4, GR-14.9.34.4-5]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB5270 - ISO/IEC 1989:2014 lifts the 1985 and 2002 syntax rules that a FROM or INTO operand shall not be the
      *>   file's record area: 2014:E.3 lists each of the five phrases as no longer prohibited (item 21 READ INTO, 24 RELEASE
      *>   FROM, 25 RETURN INTO, 26 REWRITE FROM, 38 WRITE FROM: "Identifier-1 may now reference the same storage area as
      *>   record-name-1"), and 2023 keeps the model (2023:14.6.10, overlapping operands). The record's content after each
      *>   statement is undefined, so the program prints only what IS defined: each statement's I-O status, and that the
      *>   SORT returned its one record. 1985 and 2002 refuse each phrase (conformance:negative/pb5077-*-own-record-area).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5270P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5270P1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT TF ASSIGN TO "PB5270P1.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC PIC X(4).
       SD  TF.
       01  TR.
           05  TK PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  N  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ABCD" TO SREC.
           WRITE SREC FROM SREC.
           DISPLAY "WRITE FROM " FS.
           CLOSE SF.
           OPEN I-O SF.
           READ SF INTO SREC AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ INTO " FS.
           REWRITE SREC FROM SREC.
           DISPLAY "REWRITE FROM " FS.
           CLOSE SF.
           SORT TF ASCENDING KEY TK
               INPUT PROCEDURE IS IN-SECT
               OUTPUT PROCEDURE IS OUT-SECT.
           DISPLAY "RETURNED " N.
           GOBACK.
       IN-SECT SECTION.
       IN-PARA.
           MOVE "BBBB" TO TK.
           RELEASE TR FROM TR.
       OUT-SECT SECTION.
       OUT-PARA.
           RETURN TF INTO TR AT END GO TO OUT-EXIT.
           ADD 1 TO N.
           GO TO OUT-PARA.
       OUT-EXIT.
           EXIT.
       END PROGRAM PB5270P1.
      *>--- test
      *> id: pb1907_write_past_record
      *> rules: [GR-14.9.51.4-13]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1907 - ISO 14.9.51.4 GR13 (Annex A.2 item 64): when the
      *> number of bytes to be written to the file is greater than the
      *> number of bytes in record-name-1, "the content of the bytes that
      *> extend outside the end of record-name-1 are undefined", and 4.4 2)
      *> makes a run unit that allows it a conforming one.
      *>
      *> The NUMBER of bytes is the standard's, not a choice: 13.18.43.4
      *> GR13 a) takes it from data-name-1 of RECORD VARYING ... DEPENDING
      *> ON, and GR6 makes every record of a RECORD CONTAINS integer-1 file
      *> integer-1 bytes long. Each READ below reports that length.
      *>
      *> The CONTENT past record-name-1 is WiseOwl COBOL's documented
      *> determination (docs/CONFORMANCE.md 3, D-WRT1): the bytes come from
      *> the record area at those positions - the storage every record
      *> description of the file shares (13.18.33.4 GR3) - and a position
      *> that no record description of the file occupies is a space. It is
      *> pinned here so the determination cannot drift silently. Each WRITE
      *> refills the long record first, so no line depends on what a WRITE
      *> leaves behind in the area (14.9.51.4 GR4).
      *>
      *> EXPECTED VALUES (derived from the rule, not from a run):
      *>   V1  12 bytes (GR13 a): ABCDE, then positions 6-12 of the area,
      *>       which VF-LONG filled with Z.
      *>   V2  WRITE FROM: GR5 a) MOVEs WS-SRC into VF-SHORT (5 bytes,
      *>       01234), then GR5 b) the same WRITE: 9 bytes, 01234 then
      *>       positions 6-9 of the area, which VF-LONG filled with Y.
      *>   F1  20 bytes (GR6): ABCDE then positions 6-20, Z.
      *>   F2  20 bytes: 01234 then Y.
      *>   G1  20 bytes, but no record description of GF covers positions
      *>       6-20: they are spaces.
      *>   I1  no RECORD clause: 13.18.43.4 GR5 a) makes the implied Format 1
      *>       integer-1 the largest record description, 20, so the record
      *>       is 20 bytes: ABCDE then Z.
      *> COBOL-2002 states the same rules: §2002:14.8.47.3 GR12 (WRITE)
      *> and §2002:14.8.33.3 GR15 (REWRITE), 2002 Annex B.2 items 68, 48.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907WP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "pb1907wp-v.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS VF-ST.
           SELECT FF ASSIGN TO "pb1907wp-f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FF-ST.
           SELECT GF ASSIGN TO "pb1907wp-g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GF-ST.
           SELECT IF1 ASSIGN TO "pb1907wp-i.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON VF-LEN.
       01  VF-SHORT          PIC X(5).
       01  VF-LONG           PIC X(20).
       FD  FF
           RECORD CONTAINS 20 CHARACTERS.
       01  FF-SHORT          PIC X(5).
       01  FF-LONG           PIC X(20).
       FD  GF
           RECORD CONTAINS 20 CHARACTERS.
       01  GF-ONLY           PIC X(5).
       FD  IF1.
       01  IF-SHORT          PIC X(5).
       01  IF-LONG           PIC X(20).
       WORKING-STORAGE SECTION.
       01  VF-ST             PIC XX.
       01  FF-ST             PIC XX.
       01  GF-ST             PIC XX.
       01  IF-ST             PIC XX.
       01  VF-LEN            PIC 99.
       01  WS-SRC            PIC X(20) VALUE "0123456789ABCDEFGHIJ".
       01  WS-GF             PIC X(20).
       01  VF-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT VF FF GF IF1.
      *> V1 - variable: DEPENDING ON asks for 12 bytes, VF-SHORT has 5.
           MOVE ALL "Z" TO VF-LONG
           MOVE "ABCDE" TO VF-SHORT
           MOVE 12 TO VF-LEN
           WRITE VF-SHORT
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 WRITE=" VF-ST " VF-LEN=" VF-LEN-E
      *> V2 - WRITE FROM: GR5 a) MOVEs WS-SRC into VF-SHORT (5 bytes).
           MOVE ALL "Y" TO VF-LONG
           MOVE 9 TO VF-LEN
           WRITE VF-SHORT FROM WS-SRC
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V2 WRITE=" VF-ST " VF-LEN=" VF-LEN-E
      *> F1 - fixed: every record is 20 bytes, FF-SHORT has 5.
           MOVE ALL "Z" TO FF-LONG
           MOVE "ABCDE" TO FF-SHORT
           WRITE FF-SHORT
           DISPLAY "F1 WRITE=" FF-ST
      *> F2 - fixed, WRITE FROM.
           MOVE ALL "Y" TO FF-LONG
           WRITE FF-SHORT FROM WS-SRC
           DISPLAY "F2 WRITE=" FF-ST
      *> G1 - fixed, and no record description covers bytes 6-20.
           MOVE "QRSTU" TO GF-ONLY
           WRITE GF-ONLY
           DISPLAY "G1 WRITE=" GF-ST
      *> I1 - no RECORD clause: the implied Format 1 is 20 bytes.
           MOVE ALL "Z" TO IF-LONG
           MOVE "ABCDE" TO IF-SHORT
           WRITE IF-SHORT
           DISPLAY "I1 WRITE=" IF-ST
           CLOSE VF FF GF IF1
           OPEN INPUT VF FF GF IF1
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 READ=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:VF-LEN) "]"
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V2 READ=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:VF-LEN) "]"
           READ FF AT END CONTINUE END-READ
           DISPLAY "F1 READ=" FF-ST " [" FF-LONG "]"
           READ FF AT END CONTINUE END-READ
           DISPLAY "F2 READ=" FF-ST " [" FF-LONG "]"
           READ GF INTO WS-GF AT END CONTINUE END-READ
           DISPLAY "G1 READ=" GF-ST " [" WS-GF "]"
           READ IF1 AT END CONTINUE END-READ
           DISPLAY "I1 READ=" IF-ST " [" IF-LONG "]"
           CLOSE VF FF GF IF1
           EXIT PROGRAM.
       END PROGRAM PB1907WP.
      *>--- test
      *> id: pb5217_write_beside_odo_record
      *> rules: [GR-14.9.51.4-13, GR-14.9.35.4-15, GR-14.9.51.4-42]
      *> accept: [85]
      *>---
      *> kb/Work PB5217 - a WRITE or REWRITE in a file one of whose record
      *> descriptions holds an OCCURS DEPENDING ON table. Every level-1
      *> entry of an FD redefines the same area (13.18.33.4 GR3), so the
      *> record that table's DEPENDING item sizes is that record alone:
      *> its current extent is not the area's, nor another record's.
      *> Each file below has R (4 characters and 1 to 6 table elements,
      *> DEPENDING ON N) and shorter records; N is 1 at every statement,
      *> so R's current extent is 5 of the area's 10 positions.
      *>
      *> No file here has a RECORD clause except VF, so each is fixed
      *> length 10, the largest record (13.18.43.4 GR5 a), docs/CONFORMANCE
      *> DOC-A.1-147; at COBOL-85 the implementor's choice, 1985 II.2.1.4.3).
      *> A WRITE or REWRITE of a record shorter than that transfers 10
      *> bytes, and the content past record-name-1 (14.9.51.4 GR13,
      *> 14.9.35.4 GR15: undefined) is the record area's at those
      *> positions (docs/CONFORMANCE.md 3, D-WRT1). For R itself at one
      *> element that is positions 6-10 of the area (13.18.43.4 GR13 c)
      *> makes R 5 bytes there).
      *>
      *> EXPECTED VALUES (derived from the rules, not from a run). Before
      *> each WRITE the area is filled with N = 6, then N is set to 1:
      *>   S1  WRITE R3 (7): ABCDEFG then area positions 8-10, ZZZ.
      *>   S2  WRITE R3 FROM WS-SRC: 0123456 then ZZZ.
      *>   S3  WRITE R at one element: abcde then area positions 6-10,
      *>       fghij, which the MOVE at six elements left there.
      *>   S4  REWRITE R of record 1 after its READ, R(1:1) set to Q:
      *>       QBCDEFGZZZ - the record read, not QBCDE and spaces.
      *>   RL  relative: WRITE R3 then REWRITE R3 after R3A = WXYZ:
      *>       ABCDEFGZZZ, then WXYZEFGZZZ.
      *>   IX  indexed, RECORD KEY K at positions 5-8 of R4, past R's
      *>       current extent: the WRITE, the WRITE FROM, a keyed READ, a
      *>       REWRITE, a START and a DELETE each find the key the record
      *>       holds (status 00); the deleted key then reads 23.
      *>       Then the abnormal paths, N still 1: a WRITE of zzzzKEY1
      *>       finds KEY1 in the file, so INVALID KEY, 22 (14.9.51.4
      *>       GR42 b), and the record is not written (GR15): KEY1
      *>       still reads ABCDKEY1. KEY9 is in no record: START EQUAL
      *>       (14.9.41.4 GR17 e 2), DELETE (14.9.10.4 GR3) and REWRITE
      *>       (14.9.35.4 GR23) each take INVALID KEY with status 23.
      *>   VF  RECORD VARYING 1 TO 10 DEPENDING ON L, L = 9: WRITE R3
      *>       writes 9 bytes (13.18.43.4 GR13 a): ABCDEFG then area
      *>       positions 8-9, YY; read back through R9 (9 positions).
      *> COBOL-2002 states the same rules: §2002:14.8.47.3 GR12 (WRITE)
      *> and §2002:14.8.33.3 GR15 (REWRITE), 2002 Annex B.2 items 68, 48.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5217WO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "pb5217wo-s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT LF1 ASSIGN TO "pb5217wo-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT XF1 ASSIGN TO "pb5217wo-x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               FILE STATUS IS FS.
           SELECT VF1 ASSIGN TO "pb5217wo-v.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SF1.
       01  S-R.
           05 S-RK PIC X(4).
           05 S-RT PIC X OCCURS 1 TO 6 DEPENDING ON N.
       01  S-R3 PIC X(7).
       FD  LF1.
       01  R-R.
           05 R-RK PIC X(4).
           05 R-RT PIC X OCCURS 1 TO 6 DEPENDING ON N.
       01  R-R3.
           05 R-R3A PIC X(4).
           05 FILLER PIC X(3).
       FD  XF1.
       01  X-R.
           05 X-RK PIC X(4).
           05 X-RT PIC X OCCURS 1 TO 6 DEPENDING ON N.
       01  X-R4.
           05 X-R4A PIC X(4).
           05 K     PIC X(4).
       FD  VF1
           RECORD IS VARYING IN SIZE FROM 1 TO 10 DEPENDING ON L.
       01  V-R.
           05 V-RK PIC X(4).
           05 V-RT PIC X OCCURS 1 TO 6 DEPENDING ON N.
       01  V-R3 PIC X(7).
       01  V-R9 PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  N PIC 9 VALUE 1.
       01  L PIC 99 VALUE 10.
       01  WS-SRC PIC X(7) VALUE "0123456".
       01  WS-X8 PIC X(8) VALUE "wxyzKEY2".
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF1.
           MOVE 6 TO N.
           MOVE ALL "Z" TO S-R.
           MOVE 1 TO N.
           MOVE "ABCDEFG" TO S-R3.
           WRITE S-R3.
           DISPLAY "S1 W " FS.
           WRITE S-R3 FROM WS-SRC.
           DISPLAY "S2 W " FS.
           MOVE 6 TO N.
           MOVE "abcdefghij" TO S-R.
           MOVE 1 TO N.
           WRITE S-R.
           DISPLAY "S3 W " FS.
           CLOSE SF1.
           OPEN I-O SF1.
           READ SF1 AT END DISPLAY "S4 EOF".
           MOVE 1 TO N.
           MOVE "Q" TO S-RK (1:1).
           REWRITE S-R.
           DISPLAY "S4 RW " FS.
           CLOSE SF1.
           OPEN INPUT SF1.
           MOVE 6 TO N.
           PERFORM 4 TIMES
               READ SF1 AT END DISPLAY "S EOF"
                   NOT AT END DISPLAY "S [" S-R "]"
               END-READ
           END-PERFORM.
           CLOSE SF1.
      *> relative
           OPEN OUTPUT LF1.
           MOVE 6 TO N.
           MOVE ALL "Z" TO R-R.
           MOVE 1 TO N.
           MOVE "ABCDEFG" TO R-R3.
           WRITE R-R3 INVALID KEY DISPLAY "RL IK".
           DISPLAY "RL W " FS.
           CLOSE LF1.
           OPEN I-O LF1.
           READ LF1 AT END DISPLAY "RL EOF".
           MOVE 6 TO N.
           DISPLAY "RL [" R-R "]".
           MOVE 1 TO N.
           MOVE "WXYZ" TO R-R3A.
           REWRITE R-R3.
           DISPLAY "RL RW " FS.
           CLOSE LF1.
           OPEN INPUT LF1.
           READ LF1 AT END DISPLAY "RL EOF".
           MOVE 6 TO N.
           DISPLAY "RL [" R-R "]".
           CLOSE LF1.
      *> indexed, the key past R's current extent
           OPEN OUTPUT XF1.
           MOVE 1 TO N.
           MOVE "abcdKEY1" TO X-R4.
           WRITE X-R4 INVALID KEY DISPLAY "IX IK1".
           DISPLAY "IX W1 " FS.
           WRITE X-R4 FROM WS-X8 INVALID KEY DISPLAY "IX IK2".
           DISPLAY "IX W2 " FS.
           CLOSE XF1.
           OPEN I-O XF1.
           MOVE "KEY1" TO K.
           READ XF1 INVALID KEY DISPLAY "IX RK1".
           DISPLAY "IX R1 " FS " [" X-R4 "]".
           MOVE "ABCD" TO X-R4A.
           REWRITE X-R4 INVALID KEY DISPLAY "IX RWK".
           DISPLAY "IX RW " FS.
           MOVE "KEY2" TO K.
           START XF1 KEY IS EQUAL TO K INVALID KEY DISPLAY "IX STK".
           DISPLAY "IX ST " FS.
           READ XF1 NEXT RECORD AT END DISPLAY "IX EOF".
           DISPLAY "IX R2 " FS " [" X-R4 "]".
           MOVE "KEY2" TO K.
           DELETE XF1 RECORD INVALID KEY DISPLAY "IX DLK".
           DISPLAY "IX DL " FS.
           MOVE "KEY1" TO K.
           READ XF1 INVALID KEY DISPLAY "IX RK3".
           DISPLAY "IX R3 " FS " [" X-R4 "]".
           MOVE "KEY2" TO K.
           READ XF1 INVALID KEY DISPLAY "IX RK4 " FS.
      *> the abnormal paths, each key past R's current extent
           MOVE 1 TO N.
           MOVE "zzzzKEY1" TO X-R4.
           WRITE X-R4 INVALID KEY DISPLAY "IX IK5 " FS
               NOT INVALID KEY DISPLAY "IX W5 " FS
           END-WRITE.
           MOVE "KEY1" TO K.
           READ XF1 INVALID KEY DISPLAY "IX RK6".
           DISPLAY "IX R6 " FS " [" X-R4 "]".
           MOVE "KEY9" TO K.
           START XF1 KEY IS EQUAL TO K
               INVALID KEY DISPLAY "IX STK7 " FS
               NOT INVALID KEY DISPLAY "IX ST7 " FS
           END-START.
           MOVE "KEY9" TO K.
           DELETE XF1 RECORD
               INVALID KEY DISPLAY "IX DLK8 " FS
               NOT INVALID KEY DISPLAY "IX DL8 " FS
           END-DELETE.
           MOVE "yyyyKEY9" TO X-R4.
           REWRITE X-R4
               INVALID KEY DISPLAY "IX RWK9 " FS
               NOT INVALID KEY DISPLAY "IX RW9 " FS
           END-REWRITE.
           CLOSE XF1.
      *> variable length, DEPENDING ON L
           OPEN OUTPUT VF1.
           MOVE 6 TO N.
           MOVE ALL "Y" TO V-R.
           MOVE 1 TO N.
           MOVE "ABCDEFG" TO V-R3.
           MOVE 9 TO L.
           WRITE V-R3.
           DISPLAY "VF W " FS.
           CLOSE VF1.
           OPEN INPUT VF1.
           MOVE 0 TO L.
           READ VF1 AT END DISPLAY "VF EOF".
           MOVE L TO L-E
           DISPLAY "VF " FS " " L-E " [" V-R9 "]".
           CLOSE VF1.
           EXIT PROGRAM.
       END PROGRAM PB5217WO.
      *>--- test
      *> id: l1c37_write_keeps_fpi
      *> rules: [GR-14.9.51.4-2, 1985-GR-VII.4.7.4-5, 1985-GR-VIII.4.9.4-5, 1985-GR-IX.4.9.4-5]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.51.4 GR2 — WRITE does not affect the file position
      *>   indicator (relative file, dynamic access, I-O mode)
      *> Rule: "The file position indicator is not affected by the
      *>   execution of a WRITE statement."
      *>   cite.py --check 14.9.51.4 "The file position indicator is
      *>   not affected by the execution of a WRITE statement"
      *>   -> OK  §2023:14.9.51.4 GR2  (General rules)
      *>   cite.py --check 14.9.30.4 "If the file position indicator
      *>   was established by a prior successful READ statement, the
      *>   first existing record in the physical file whose relative
      *>   key number is greater than the file position indicator"
      *>   -> OK  §2023:14.9.30.4 GR21 (relative-file list, item c); cite.py
      *>   cannot tell the relative and sequential items apart, PB1554)
      *> DERIVATION. The file is loaded with records 1,2,3, reopened
      *> I-O, and a random READ of key 1 establishes the file position
      *> indicator at 1. A WRITE of the HIGHER key 10 succeeds ('00',
      *> GR29 b)). Because GR2 leaves the indicator at 1, the READ
      *> NEXTs select the first record whose number is greater than
      *> it: 2, then 3, then the newly written 10, then AT END. An
      *> implementation that moved the indicator to the written record
      *> would print REL END first.
      *>   REL W 00 / REL N    2 R02 / REL N    3 R03 / REL N   10 R10 /
      *>   REL END
      *> No indexed leg: §2023:14.9.30.4's indexed READ NEXT rules key on
      *> "the previous operation on the file", which the intervening
      *> WRITE is, so the indexed successor is not decided by GR2 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "L1C37B.REL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS RFS.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC.
           05 RDATA PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 RFS PIC XX.
       01 N PIC 9.
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT RELF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 3
               MOVE N TO RK
               MOVE "R0" TO RDATA(1:2)
               MOVE N TO RDATA(3:1)
               WRITE RREC INVALID KEY CONTINUE END-WRITE
           END-PERFORM
           CLOSE RELF
           OPEN I-O RELF
           MOVE 1 TO RK
           READ RELF INVALID KEY CONTINUE END-READ
           MOVE 10 TO RK
           MOVE "R10" TO RDATA
           WRITE RREC INVALID KEY DISPLAY "REL W INVALID"
           END-WRITE
           DISPLAY "REL W " RFS
           PERFORM 4 TIMES
               READ RELF NEXT RECORD
                   AT END DISPLAY "REL END"
                   NOT AT END
                   MOVE RK TO RK-E
                   DISPLAY "REL N " RK-E " " RDATA
               END-READ
           END-PERFORM
           CLOSE RELF
           EXIT PROGRAM.
       END PROGRAM L1C37B.
      *>--- test
      *> id: pb1027_plain_write_is_after_advancing_85
      *> rules: [GR-14.9.51.4-25]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1027 -- a WRITE with no ADVANCING phrase acts as
      *> AFTER ADVANCING 1 LINE in EVERY state of the device, not only
      *> after an AFTER write.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   ADVANCING phrase is not used, automatic advancing shall be
      *>   provided by the implementor to act as if the user has
      *>   specified AFTER ADVANCING 1 LINE"      -> OK  §2023:14.9.51.4 GR25
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the BEFORE
      *>   phrase is used, the line is presented before the
      *>   representation of the printed page is advanced"
      *>                                          -> OK  §2023:14.9.51.4 GR25e
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the AFTER
      *>   phrase is specified or implied, the device is repositioned to
      *>   the first line that may be written on the next logical page"
      *>                                          -> OK  §2023:14.9.51.4 GR26
      *>   python scripts/spec/cite.py --check 13.18.34.4 "When the
      *>   ADVANCING phrase of the WRITE statement is not specified, the
      *>   LINAGE-COUNTER is incremented by the value one"
      *>                                          -> OK  §2023:13.18.34.4 GR7c 3
      *> Four record sequential files, each written twice over: once
      *> with the plain WRITE and once with the phrase spelled out,
      *> and the two must hold the same bytes.
      *>
      *>   A  no LINAGE, "BEFORE 1" then plain: BEFORE presents AAA and
      *>      then advances (GR25 e), ending its line. The plain WRITE
      *>      is AFTER 1 (GR25): it advances AGAIN (one empty line),
      *>      then presents BBB (GR25 f) on a line it leaves open. The
      *>      next AFTER 1 ends that line, CCC follows, and the plain
      *>      WRITE after it ends CCC's line and presents DDD.
      *>      CLOSE ends the open line.
      *>        AAA LF | LF BBB | LF CCC | LF DDD | LF
      *>        => AAA//BBB/CCC/DDD/       (a line end shows as "/")
      *>      This is a print stream, not a LINAGE file, so its line
      *>      end is LF on every host (DOC-A.1-146 (c'), kb/Work PB1664).
      *>   B  the same, with every plain WRITE spelled AFTER ADVANCING
      *>      1 LINE. => AAA//BBB/CCC/DDD/
      *>
      *>   C  LINAGE IS 3 LINES, TOP 1, BOTTOM 1: the logical page is
      *>      1 + 3 + 1 = 5 lines (GR1), physical lines 1-5, the next
      *>      page 6-10. OPEN sets LINAGE-COUNTER to 1 (GR7 d): the
      *>      device is on body line 1. Three plain WRITEs, AAA BBB CCC:
      *>        AAA: AFTER 1, counter 1 -> 2: top margin (line 1), one
      *>             advance past body line 1 (line 2), AAA on body
      *>             line 2 = physical line 3.
      *>        BBB: counter 3 = the page size, no overflow (PB686):
      *>             BBB on body line 3 = physical line 4.
      *>        CCC: counter 4 would pass the page size: page overflow
      *>             (GR26 a) with the AFTER phrase IMPLIED -- the device
      *>             is repositioned to the first line that may be
      *>             written on the next page = physical line 7 (line 5
      *>             is the bottom margin, line 6 the next top margin)
      *>             and CCC is presented ON it; the counter is 1.
      *>      The file is seven physical lines, each ended: "" "" AAA
      *>      BBB "" "" CCC (lines 5 and 6 are the bottom margin and the
      *>      next top margin, GR4/GR5 and GR8's contiguous pages).
      *>        => //AAA/BBB///CCC/
      *>      The line end of a LINAGE file is the host newline (CR LF
      *>      on Windows, LF on Linux), so the reader below drops a CR:
      *>      it is the LF that ends a line on every host.
      *>   D  the same with every WRITE spelled AFTER ADVANCING 1 LINE.
      *>        => //AAA/BBB///CCC/
      *> The bytes are read back through a ONE-character record
      *> sequential record, so a welded or misplaced line shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1027A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0D SYM-X0A
               ARE 14 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb1027a-a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PB ASSIGN TO "pb1027a-b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PC ASSIGN TO "pb1027a-c.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PD ASSIGN TO "pb1027a-d.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT QA ASSIGN TO "pb1027a-a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT QB ASSIGN TO "pb1027a-b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT QC ASSIGN TO "pb1027a-c.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT QD ASSIGN TO "pb1027a-d.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PA.
       01 PA-REC PIC X(3).
       FD PB.
       01 PB-REC PIC X(3).
       FD PC LINAGE IS 3 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
       01 PC-REC PIC X(3).
       FD PD LINAGE IS 3 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
       01 PD-REC PIC X(3).
       FD QA.
       01 QA-REC PIC X.
       FD QB.
       01 QB-REC PIC X.
       FD QC.
       01 QC-REC PIC X.
       FD QD.
       01 QD-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF   PIC X.
       01 WS-LINE  PIC X(40).
       01 WS-PTR   PIC 99.
       01 WS-BYTE  PIC X.
       01 WS-CH    PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PA
           MOVE "AAA" TO PA-REC
           WRITE PA-REC BEFORE ADVANCING 1 LINE
           MOVE "BBB" TO PA-REC
           WRITE PA-REC
           MOVE "CCC" TO PA-REC
           WRITE PA-REC AFTER ADVANCING 1 LINE
           MOVE "DDD" TO PA-REC
           WRITE PA-REC
           CLOSE PA
           OPEN OUTPUT PB
           MOVE "AAA" TO PB-REC
           WRITE PB-REC BEFORE ADVANCING 1 LINE
           MOVE "BBB" TO PB-REC
           WRITE PB-REC AFTER ADVANCING 1 LINE
           MOVE "CCC" TO PB-REC
           WRITE PB-REC AFTER ADVANCING 1 LINE
           MOVE "DDD" TO PB-REC
           WRITE PB-REC AFTER ADVANCING 1 LINE
           CLOSE PB
           OPEN OUTPUT PC
           MOVE "AAA" TO PC-REC
           WRITE PC-REC
           MOVE "BBB" TO PC-REC
           WRITE PC-REC
           MOVE "CCC" TO PC-REC
           WRITE PC-REC
           CLOSE PC
           OPEN OUTPUT PD
           MOVE "AAA" TO PD-REC
           WRITE PD-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO PD-REC
           WRITE PD-REC AFTER ADVANCING 1 LINE
           MOVE "CCC" TO PD-REC
           WRITE PD-REC AFTER ADVANCING 1 LINE
           CLOSE PD
           PERFORM SHOW-A
           DISPLAY "A=" WS-LINE
           PERFORM SHOW-B
           DISPLAY "B=" WS-LINE
           PERFORM SHOW-C
           DISPLAY "C=" WS-LINE
           PERFORM SHOW-D
           DISPLAY "D=" WS-LINE
           EXIT PROGRAM.
       SHOW-A.
           PERFORM START-LINE
           OPEN INPUT QA
           PERFORM UNTIL WS-EOF = "Y"
               READ QA
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE QA-REC TO WS-BYTE
                       PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE QA.
       SHOW-B.
           PERFORM START-LINE
           OPEN INPUT QB
           PERFORM UNTIL WS-EOF = "Y"
               READ QB
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE QB-REC TO WS-BYTE
                       PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE QB.
       SHOW-C.
           PERFORM START-LINE
           OPEN INPUT QC
           PERFORM UNTIL WS-EOF = "Y"
               READ QC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE QC-REC TO WS-BYTE
                       PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE QC.
       SHOW-D.
           PERFORM START-LINE
           OPEN INPUT QD
           PERFORM UNTIL WS-EOF = "Y"
               READ QD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE QD-REC TO WS-BYTE
                       PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE QD.
       START-LINE.
           MOVE SPACES TO WS-LINE
           MOVE 1 TO WS-PTR
           MOVE "N" TO WS-EOF.
       SHOW-BYTE.
           EVALUATE WS-BYTE
               WHEN SYM-X0D CONTINUE
               WHEN SYM-X0A MOVE "/" TO WS-CH
                            PERFORM APPEND-CH
               WHEN OTHER MOVE WS-BYTE TO WS-CH
                          PERFORM APPEND-CH
           END-EVALUATE.
       APPEND-CH.
           STRING WS-CH DELIMITED BY SIZE INTO WS-LINE
               WITH POINTER WS-PTR
           END-STRING.
       END PROGRAM PB1027A.
      *>--- test
      *> id: pb1840_before_after_open_line
      *> rules: [GR-14.9.51.4-25]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB1840 -- a line presented while an earlier write's
      *> line is still open is presented at the SAME vertical position
      *> as that line: an overprint from column 1, never a continuation
      *> of its text.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the BEFORE
      *>   phrase is used, the line is presented before the
      *>   representation of the printed page is advanced"
      *>                                      -> OK  14.9.51.4 25) e)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the AFTER
      *>   phrase is used and the BEFORE phrase is not used, the line
      *>   is presented after the representation of the printed page
      *>   is advanced"                          -> OK  14.9.51.4 25) f)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If integer-1
      *>   or the value of the data item referenced by identifier-2 is
      *>   zero, no repositioning of the representation of the printed
      *>   page is performed"                    -> OK  14.9.51.4 25) c)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the record is
      *>   presented on the logical page before or after (depending on
      *>   the phrase used) the device is repositioned to the next
      *>   logical page"                         -> OK  14.9.51.4 25) g)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the record is
      *>   presented on the physical page before or after (depending
      *>   on the phrase used) the device is repositioned to the next
      *>   physical page"                        -> OK  14.9.51.4 25) h)
      *> DERIVATION. An AFTER write (or a plain one, which GR25 makes
      *> an AFTER ADVANCING 1 LINE) advances and THEN presents (GR25
      *> f)), so the device stands on its line. A BEFORE write presents
      *> first (GR25 e)): no advance lies between the two lines, so the
      *> second is at the same vertical position as the first, exactly
      *> as an advance of zero puts it (GR25 c)). The device
      *> representation is the implementor's; WiseOwl COBOL writes the
      *> bare carriage return of ADVANCING 0 (docs/CONFORMANCE.md
      *> "ADVANCING 0", owner decision R54). PAGE changes only the
      *> advance, not the presentation's place (GR25 g) and h)). A
      *> device already returned to the line start by an earlier zero
      *> advance writes no second return.
      *> The bytes are read back through a one-character record
      *> sequential FD over the same file. CR shows as "<", LF as "/"
      *> and FF as "^". A record sequential print stream without a
      *> LINAGE clause ends its lines with a line feed on every host,
      *> so its bytes are read as they are; the line end of a LINAGE
      *> file is the HOST newline (CR LF on Windows, LF elsewhere), so
      *> those are read with WS-FOLD = "Y", which folds a CR followed
      *> by LF into the one "/".
      *>   A  AFTER 1 "ABC"            LF, ABC               line open
      *>      BEFORE 1 "XYZ"           CR, XYZ, LF
      *>      plain "PQR"              LF, PQR  (AFTER 1)
      *>      BEFORE 1 "STU"           CR, STU, LF
      *>      => /ABC<XYZ//PQR<STU/
      *>   B  AFTER 1 "AAA"            LF, AAA
      *>      BEFORE PAGE "BBB"        CR, BBB, FF
      *>      => /AAA<BBB^
      *>   C  AFTER 1 "AAA"            LF, AAA
      *>      BEFORE 0 "BBB"           CR, BBB, CR (the zero advance)
      *>      BEFORE 1 "CCC"           CCC, LF: the device is already
      *>                               at the line start, no 2nd CR
      *>      => /AAA<BBB<CCC/
      *>   D  AFTER 1 "AAA"            LF, AAA
      *>      AFTER ZN (ZN = 0) "BBB"  CR, BBB  (identifier-2)
      *>      BEFORE 1 "CCC"           CR, CCC, LF
      *>      => /AAA<BBB<CCC/
      *>   E  nothing is open, so nothing overprints (the controls):
      *>      BEFORE 1 "AAA", BEFORE 1 "BBB", AFTER 1 "CCC"
      *>      => AAA/BBB//CCC/
      *>   F  LINAGE IS 5 LINES: OPEN sets LINAGE-COUNTER to 1
      *>      (13.18.34.4 GR7); AFTER 1 "AAA" -> counter 2 (line 2);
      *>      BEFORE 1 "BBB" presents on line 2 over AAA, then travels
      *>      one line -> counter 3
      *>      => /AAA<BBB/ and F1 = 3
      *>   G  LINAGE IS 5 LINES: AFTER 1 "AAA" (line 2), BEFORE PAGE
      *>      "BBB": BBB over AAA on line 2, then the device goes to the
      *>      first line of the next logical page, line 6: four line
      *>      ends, and the counter is 1 there (13.18.34.4 GR7 c) 1)
      *>      => /AAA<BBB//// and G1 = 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1840OL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF SYM-FF
               ARE 14 11 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "pb1840o-p.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PL ASSIGN TO "pb1840o-l.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT Q ASSIGN TO "pb1840o-p.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT QL ASSIGN TO "pb1840o-l.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD P.
       01 P-REC PIC X(3).
       FD PL LINAGE IS 5 LINES.
       01 PL-REC PIC X(3).
       FD Q.
       01 Q-REC PIC X.
       FD QL.
       01 QL-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF   PIC X.
       01 WS-LINE  PIC X(40).
       01 WS-PTR   PIC 99.
       01 WS-BYTE  PIC X.
       01 WS-CH    PIC X.
       01 WS-CR    PIC X.
       01 WS-FOLD  PIC X VALUE "N".
       01 ZN       PIC 9 VALUE 0.
       01  LINAGE-COUNTER-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P
           MOVE "ABC" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
           MOVE "XYZ" TO P-REC
           WRITE P-REC BEFORE ADVANCING 1 LINE
           MOVE "PQR" TO P-REC
           WRITE P-REC
           MOVE "STU" TO P-REC
           WRITE P-REC BEFORE ADVANCING 1 LINE
           CLOSE P
           PERFORM SHOW-P
           DISPLAY "A=" WS-LINE
           OPEN OUTPUT P
           MOVE "AAA" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO P-REC
           WRITE P-REC BEFORE ADVANCING PAGE
           CLOSE P
           PERFORM SHOW-P
           DISPLAY "B=" WS-LINE
           OPEN OUTPUT P
           MOVE "AAA" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO P-REC
           WRITE P-REC BEFORE ADVANCING 0 LINES
           MOVE "CCC" TO P-REC
           WRITE P-REC BEFORE ADVANCING 1 LINE
           CLOSE P
           PERFORM SHOW-P
           DISPLAY "C=" WS-LINE
           OPEN OUTPUT P
           MOVE "AAA" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO P-REC
           WRITE P-REC AFTER ADVANCING ZN LINES
           MOVE "CCC" TO P-REC
           WRITE P-REC BEFORE ADVANCING 1 LINE
           CLOSE P
           PERFORM SHOW-P
           DISPLAY "D=" WS-LINE
           OPEN OUTPUT P
           MOVE "AAA" TO P-REC
           WRITE P-REC BEFORE ADVANCING 1 LINE
           MOVE "BBB" TO P-REC
           WRITE P-REC BEFORE ADVANCING 1 LINE
           MOVE "CCC" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
           CLOSE P
           PERFORM SHOW-P
           DISPLAY "E=" WS-LINE
           MOVE "Y" TO WS-FOLD
           OPEN OUTPUT PL
           MOVE "AAA" TO PL-REC
           WRITE PL-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO PL-REC
           WRITE PL-REC BEFORE ADVANCING 1 LINE
           MOVE LINAGE-COUNTER OF PL TO LINAGE-COUNTER-E1
           DISPLAY "F1=" LINAGE-COUNTER-E1
           CLOSE PL
           PERFORM SHOW-L
           DISPLAY "F=" WS-LINE
           OPEN OUTPUT PL
           MOVE "AAA" TO PL-REC
           WRITE PL-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO PL-REC
           WRITE PL-REC BEFORE ADVANCING PAGE
           MOVE LINAGE-COUNTER OF PL TO LINAGE-COUNTER-E1
           DISPLAY "G1=" LINAGE-COUNTER-E1
           CLOSE PL
           PERFORM SHOW-L
           DISPLAY "G=" WS-LINE
           EXIT PROGRAM.
       SHOW-P.
           PERFORM START-LINE
           OPEN INPUT Q
           PERFORM UNTIL WS-EOF = "Y"
               READ Q
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE Q-REC TO WS-BYTE
                       PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE Q
           PERFORM END-LINE.
       SHOW-L.
           PERFORM START-LINE
           OPEN INPUT QL
           PERFORM UNTIL WS-EOF = "Y"
               READ QL
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE QL-REC TO WS-BYTE
                       PERFORM SHOW-BYTE
               END-READ
           END-PERFORM
           CLOSE QL
           PERFORM END-LINE.
       START-LINE.
           MOVE SPACES TO WS-LINE
           MOVE 1 TO WS-PTR
           MOVE "N" TO WS-EOF
           MOVE "N" TO WS-CR.
       END-LINE.
           IF WS-CR = "Y"
               MOVE "<" TO WS-CH
               PERFORM APPEND-CH
           END-IF.
       SHOW-BYTE.
           IF WS-CR = "Y"
               MOVE "N" TO WS-CR
               IF WS-BYTE NOT = SYM-LF
                   MOVE "<" TO WS-CH
                   PERFORM APPEND-CH
               END-IF
           END-IF
           EVALUATE WS-BYTE
               WHEN SYM-CR
                   IF WS-FOLD = "Y"
                       MOVE "Y" TO WS-CR
                   ELSE
                       MOVE "<" TO WS-CH
                       PERFORM APPEND-CH
                   END-IF
               WHEN SYM-LF MOVE "/" TO WS-CH
                           PERFORM APPEND-CH
               WHEN SYM-FF MOVE "^" TO WS-CH
                           PERFORM APPEND-CH
               WHEN OTHER MOVE WS-BYTE TO WS-CH
                          PERFORM APPEND-CH
           END-EVALUATE.
       APPEND-CH.
           STRING WS-CH DELIMITED BY SIZE INTO WS-LINE
               WITH POINTER WS-PTR
           END-STRING.
       END PROGRAM PB1840OL.
      *>--- test
      *> id: pb5570_external_advancing_in_class_object
      *> rules: [GR-14.9.51.4-25]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5570 -- §1985:VII.4.7.4 GR16: a WRITE without the
      *> ADVANCING phrase acts as AFTER ADVANCING 1 LINE, also for an
      *> EXTERNAL file whose ADVANCING WRITE is in ANOTHER program of
      *> the run unit (one connector per run unit, so one print file).
      *>   (the 1985 text of the rule, GR16, is the same: see 1985-GR-VII_4_7_4-16-external)
      *>   "If the ADVANCING phrase is not used, automatic advancing
      *>   will be provided by the implementor to act as if the user
      *>   had specified AFTER ADVANCING 1 LINE."        -> OK
      *> the program writes P1 and P2 plain, an EXTERNAL OBJECT file of a class writes A2 AFTER ADVANCING 2
      *> LINES, the program writes P3 plain. Each record is preceded by its
      *> advance (1, 1, 2, 1 lines) and CLOSE ends the last line, so
      *> the file is LF P1 LF P2 LF LF A2 LF P3 LF: lines "", P1, P2,
      *> "", A2, P3. A file whose P1 and P2 share a line fails GR16.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5570C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF
               ARE 14 11.
       REPOSITORY.
           CLASS PB5570CLS.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "pb5570c.prt".
           SELECT RD-FILE ASSIGN TO "pb5570c.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  P-FILE IS EXTERNAL.
       01  P-REC PIC X(4).
       FD  RD-FILE.
       01  RD-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-OBJ USAGE OBJECT REFERENCE PB5570CLS.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(4) VALUE SPACES.
       01  WS-PTR PIC 99 VALUE 1.
       01  WS-LINE-NO PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       P-PRINT.
           OPEN OUTPUT P-FILE.
           MOVE "P1" TO P-REC.
           WRITE P-REC.
           MOVE "P2" TO P-REC.
           WRITE P-REC.
           INVOKE PB5570CLS "NEW" RETURNING WS-OBJ.
           INVOKE WS-OBJ "PUTREC".
           MOVE "P3" TO P-REC.
           WRITE P-REC.
           CLOSE P-FILE.
       P-SHOW.
           OPEN INPUT RD-FILE.
           PERFORM P-SHOW-CHAR UNTIL WS-EOF = "Y".
           CLOSE RD-FILE.
           IF WS-PTR > 1
               PERFORM P-SHOW-LINE.
           GOBACK.
       P-SHOW-CHAR.
           READ RD-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ.
           IF WS-EOF = "N"
               IF RD-REC = SYM-LF
                   PERFORM P-SHOW-LINE
               ELSE
                   IF RD-REC NOT = SYM-CR
                       STRING RD-REC DELIMITED BY SIZE INTO WS-LINE
                           WITH POINTER WS-PTR.
       P-SHOW-LINE.
           DISPLAY "PRINT LINE " WS-LINE-NO " [" WS-LINE "]".
           ADD 1 TO WS-LINE-NO.
           MOVE SPACES TO WS-LINE.
           MOVE 1 TO WS-PTR.
              END PROGRAM PB5570C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB5570CLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "pb5570c.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P-FILE IS EXTERNAL.
       01  O-REC PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. PUTREC.
       PROCEDURE DIVISION.
       B-PARA.
           MOVE "A2" TO O-REC.
           WRITE O-REC AFTER ADVANCING 2 LINES.
       END METHOD PUTREC.
       END OBJECT.
       END CLASS PB5570CLS.
      *>--- test
      *> id: pb2509_record_sequential_print_stream_form
      *> rules: [GR-14.9.51.4-25, GR-13.18.43.4-6, DOC-A.1-146, DOC-A.1-151]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB2509 -- the FORM A RECORD HAS ON THE MEDIUM when it is written
      *> to a RECORD SEQUENTIAL file with an ADVANCING phrase (no LINAGE clause,
      *> not a report file).
      *>
      *> RULES (each run through scripts/spec/cite.py --check) --
      *>   9.1.7.2         "In record sequential files the length of each record
      *>                   is determined by any information the implementor may
      *>                   add to the record on the physical storage medium" --
      *>                   the on-medium form is the implementor's, so CLAUDE.md
      *>                   rule 1's precedence takes GnuCOBOL's.
      *>   14.9.51.4 GR21  the trailing-space strip is stated for "a line
      *>                   sequential file" alone: a record sequential record is
      *>                   not stripped.
      *>   13.18.43.4 GR6  "Integer-1 specifies the number of bytes contained in
      *>                   each record in the file" -- an FD with no RECORD
      *>                   clause is the implied Format 1 of its 8-byte record.
      *>   docs/CONFORMANCE.md DOC-A.1-151 (a): a variable-length record
      *>                   sequential record is framed by a 4-byte little-endian
      *>                   length prefix.
      *>
      *> DERIVATION (the print controls are 14.9.51.4 GR25: AFTER ADVANCING 1
      *> LINE puts a line feed before the record, and CLOSE ends the open line) --
      *>   FIXED   LF, "AA" + 6 spaces, LF, "BB" + 6 spaces, LF -- 19 bytes:
      *>           010 065 065 032 032 032 032 032 032 010
      *>           066 066 032 032 032 032 032 032 010
      *>   VARYING LF, length word 3 (03 00 00 00), "AAA", LF, length word 2
      *>           (02 00 00 00), "BB", LF -- 16 bytes:
      *>           010 003 000 000 000 065 065 065 010
      *>           002 000 000 000 066 066 010
      *>   Each file is read back one byte per record and every byte shown as
      *>   its value (000-255), so the stream's exact bytes are the expected
      *>   output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2509FM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFIX ASSIGN TO "pb2509-fixed.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-PFIX.
           SELECT PVAR ASSIGN TO "pb2509-varying.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-PVAR.
           SELECT BFIX ASSIGN TO "pb2509-fixed.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-BFIX.
           SELECT BVAR ASSIGN TO "pb2509-varying.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-BVAR.
       DATA DIVISION.
       FILE SECTION.
       FD  PFIX.
       01  PFIX-REC PIC X(8).
       FD  PVAR RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON PVAR-LEN.
       01  PVAR-REC PIC X(8).
       FD  BFIX.
       01  BFIX-REC PIC X.
       FD  BVAR.
       01  BVAR-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FS-PFIX PIC XX.
       01  FS-PVAR PIC XX.
       01  FS-BFIX PIC XX.
       01  FS-BVAR PIC XX.
       01  PVAR-LEN PIC 9(4) COMP.
       01  BYTE-X PIC X.
       01  BYTE-N REDEFINES BYTE-X BINARY-CHAR UNSIGNED.
       01  BYTE-SHOW PIC 999.
       01  TAB-FIX.
           05  FIX-V OCCURS 19 PIC 999.
       01  TAB-VAR.
           05  VAR-V OCCURS 16 PIC 999.
       01  COUNT-FIX PIC 99 VALUE 0.
       01  COUNT-VAR PIC 99 VALUE 0.
       01  MORE-SW PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFIX
           MOVE "AA" TO PFIX-REC
           WRITE PFIX-REC AFTER ADVANCING 1 LINE
           MOVE "BB" TO PFIX-REC
           WRITE PFIX-REC AFTER ADVANCING 1 LINE
           CLOSE PFIX
           DISPLAY "FIXED-WRITE=" FS-PFIX
           OPEN OUTPUT PVAR
           MOVE "AAA" TO PVAR-REC
           MOVE 3 TO PVAR-LEN
           WRITE PVAR-REC AFTER ADVANCING 1 LINE
           MOVE "BB" TO PVAR-REC
           MOVE 2 TO PVAR-LEN
           WRITE PVAR-REC AFTER ADVANCING 1 LINE
           CLOSE PVAR
           DISPLAY "VARYING-WRITE=" FS-PVAR
           OPEN INPUT BFIX
           MOVE "Y" TO MORE-SW
           PERFORM UNTIL MORE-SW = "N"
               READ BFIX
                   AT END MOVE "N" TO MORE-SW
                   NOT AT END
                       ADD 1 TO COUNT-FIX
                       MOVE BFIX-REC TO BYTE-X
                       MOVE BYTE-N TO BYTE-SHOW
                       IF COUNT-FIX NOT > 19
                           MOVE BYTE-SHOW TO FIX-V (COUNT-FIX)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE BFIX
           DISPLAY "FIXED-BYTES=" COUNT-FIX
           DISPLAY "FIXED=" TAB-FIX
           OPEN INPUT BVAR
           MOVE "Y" TO MORE-SW
           PERFORM UNTIL MORE-SW = "N"
               READ BVAR
                   AT END MOVE "N" TO MORE-SW
                   NOT AT END
                       ADD 1 TO COUNT-VAR
                       MOVE BVAR-REC TO BYTE-X
                       MOVE BYTE-N TO BYTE-SHOW
                       IF COUNT-VAR NOT > 16
                           MOVE BYTE-SHOW TO VAR-V (COUNT-VAR)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE BVAR
           DISPLAY "VARYING-BYTES=" COUNT-VAR
           DISPLAY "VARYING=" TAB-VAR
           GOBACK.
       END PROGRAM PB2509FM.
      *>--- test
      *> id: pb854-eop-use-name-below-2002
      *> rules: [GR-14.9.51.4-27]
      *> portable: unverified
      *>---
      *> The REJECT half of conformance:2002/pb854_write_eop_exception_
      *> conditions. EC-I-O-EOP is the exception-name ISO §2023:14.9.51.4
      *> GR27 a) sets to exist for a GR26 b) end-of-page condition; it
      *> belongs to the exception-condition facility ISO/IEC 1989:2002
      *> introduced, so naming it in a declarative below COBOL-2002 is
      *> refused with the introduction-band diagnostic COBOL0878. No
      *> >>TURN directive, for the reason pb368-flow-use-name-below-2002
      *> gives: the directive's own gate (COBOL0900) would answer
      *> first and the case would pin the directive instead of the NAME.
      *> At COBOL-85 the end-of-page condition still reaches the program
      *> through the AT END-OF-PAGE phrase, which is COBOL-85 syntax.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB854N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb854n1.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF LINAGE IS 3 LINES WITH FOOTING AT 2.
       01  PREC     PIC X(8).
       WORKING-STORAGE SECTION.
       01  W-LINE   PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DEOP SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP.
       DEOP-P.
           DISPLAY "EOP-HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRTF.
           WRITE PREC FROM W-LINE.
           CLOSE PRTF.
           STOP RUN.
      *>--- test
      *> id: pb5076-write-without-invalid-key-85
      *> rules: [GR-14.9.51.4-29]
      *> portable: unverified
      *>---
      *> kb/Work PB5076 - 1985:IX.4.9.3 SR3: "The INVALID KEY phrase must be specified if an applicable USE AFTER STANDARD EXCEPTION
      *>   procedure is not specified for the associated file-name." (cite.py: OK). The WRITE to the indexed file XF names no INVALID KEY
      *>   and the program has no declaratives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5076N3.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "AAAA" TO XREC.
           WRITE XREC.
           CLOSE XF.
           STOP RUN.
      *>--- test
      *> id: pb5125_relative_write_key_range
      *> rules: [GR-14.9.51.4-29, DOC-A.1-107]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5125 - a random or dynamic WRITE of a relative file whose key is outside the file's boundaries, from 2014:
      *> I-O status 34, a permanent error, so neither the INVALID KEY nor the NOT INVALID KEY phrase runs.
      *>
      *> §2023:14.9.51.4 GR29b (cite.py --check): "If the relative key data item contains a value that is less than 1 or
      *> greater than the highest relative record number permitted for the file, the execution of the WRITE statement is
      *> unsuccessful, and the I O status for the write file connector is set to '34'." The 2014 text carries the same
      *> sentence (§2014:14.9.47.3 GR26b. The earlier editions answer 24
      *> and the invalid key condition for the same attempt: see pb5125_relative_write_key_range_pre2014.
      *>
      *> The highest permitted number is WiseOwl's 2 147 483 647 (docs/CONFORMANCE.md DOC-A.1-107).  K3 is inside the range:
      *> 00, NOT INVALID KEY.  ABOVE (2 147 483 648) and ZERO are outside: 34, and BR stays NONE.  The record area is
      *> unaffected (GR15).  The permanent error stays in effect until the CLOSE (§2023:9.1.13.1), which completes normally
      *> and ends it.  Neither key is released: the READ walk finds record 3 and then the at-end 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5125B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "pb5125b.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RV.
       01  RVR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(10).
       01  BR PIC X(7).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RV.
           MOVE 3 TO RK.
           MOVE "THRE" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K3=" FS " " BR.
           MOVE 2147483648 TO RK.
           MOVE "HIGH" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "ABOVE=" FS " " BR " " RVR.
           CLOSE RV.
           DISPLAY "CLOSE1=" FS.
           OPEN I-O RV.
           MOVE 0 TO RK.
           MOVE "ZERO" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "ZERO=" FS " " BR " " RVR.
           CLOSE RV.
           DISPLAY "CLOSE2=" FS.
           OPEN INPUT RV.
           MOVE SPACES TO RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ1 AT END".
           DISPLAY "READ1=" FS " " RK " " RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ2 AT END".
           DISPLAY "READ2=" FS.
           CLOSE RV.
           GOBACK.
       END PROGRAM PB5125B.
