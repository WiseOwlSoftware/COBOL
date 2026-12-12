      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_3_2_2
      *> rules: [1985-FMT-IX.3.2.2]
      *> accept: [85]
      *>---
      *> §1985:IX.3.2.2 (THE FILE DESCRIPTION ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FDTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IX-FILE ASSIGN TO IXDISK
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS SEQUENTIAL
000900         RECORD KEY IS IX-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IX-FILE
001300     BLOCK CONTAINS 2 RECORDS
001400     RECORD CONTAINS 10 CHARACTERS
001500     LABEL RECORDS ARE STANDARD
001600     DATA RECORD IS IX-REC.
001700 01  IX-REC.
001800     05 IX-KEY  PIC X(4).
001900     05 IX-DATA PIC X(6).
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT IX-FILE.
002300     MOVE "0001" TO IX-KEY.
002400     MOVE "ALPHAB" TO IX-DATA.
002500     WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
002600     CLOSE IX-FILE.
002700     OPEN INPUT IX-FILE.
002800     READ IX-FILE AT END DISPLAY "EOF".
002900     DISPLAY IX-KEY IX-DATA.
003000     CLOSE IX-FILE.
003100     EXIT PROGRAM.
       END PROGRAM FDTEST.
      *>--- test
      *> id: g85_f17_08
      *> rules: [1985-GR-IX.3.2.4-1, 1985-GR-IX.3.2.4-2, 1985-GR-IX.3.2.4-5]
      *> accept: [85]
      *>---
      *> Two indexed files. §1985:IX.3.2.4 GR1 - each FD associates its
      *> file-name with its own connector: line READ XA K001 shows XA's
      *> record after XB wrote its own K001. §1985:IX.3.2.4 GR2 - the
      *> Sequential I-O BLOCK CONTAINS clause: XA states 2 RECORDS, XB
      *> 20 TO 400 CHARACTERS (§1985:VII.3.3.3 GR4). §1985:IX.3.2.4 GR5 -
      *> the Sequential I-O RECORD clause: XA format 1 (CONTAINS 10
      *> CHARACTERS), XB format 2 (VARYING IN SIZE FROM 4 TO 12 DEPENDING
      *> ON XB-LEN): after each READ XB-LEN holds the length of the
      *> record read (§1985:VII.3.8.4 GR11), 12 and 04. XB-LEN is set to
      *> 99 before each READ, so a length not stored shows 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1708.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XA ASSIGN TO "G85F17XA.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XA-KEY.
           SELECT XB ASSIGN TO "G85F17XB.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XB-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XA
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 10 CHARACTERS.
       01  XA-REC.
           05  XA-KEY PIC X(4).
           05  XA-DATA PIC X(6).
       FD  XB
           BLOCK CONTAINS 20 TO 400 CHARACTERS
           RECORD IS VARYING IN SIZE FROM 4 TO 12 CHARACTERS
               DEPENDING ON XB-LEN.
       01  XB-SHORT.
           05  XB-KEY PIC X(4).
       01  XB-LONG.
           05  XB-LKEY PIC X(4).
           05  XB-LDATA PIC X(8).
       WORKING-STORAGE SECTION.
       01  XB-LEN PIC 99.
       01  XB-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT XA XB.
           MOVE "K001" TO XA-KEY.
           MOVE "XA-ONE" TO XA-DATA.
           WRITE XA-REC INVALID KEY DISPLAY "XA WRITE FAILED".
           MOVE 4 TO XB-LEN.
           MOVE "K001" TO XB-KEY.
           WRITE XB-SHORT INVALID KEY DISPLAY "XB WRITE 1 FAILED".
           MOVE 12 TO XB-LEN.
           MOVE "K002" TO XB-LKEY.
           MOVE "XB-LONG2" TO XB-LDATA.
           WRITE XB-LONG INVALID KEY DISPLAY "XB WRITE 2 FAILED".
           CLOSE XA XB.
           OPEN INPUT XA XB.
           MOVE "K001" TO XA-KEY.
           READ XA INVALID KEY DISPLAY "XA READ FAILED".
           DISPLAY "READ XA K001 " XA-REC.
           MOVE "K002" TO XB-KEY.
           MOVE 99 TO XB-LEN.
           READ XB INVALID KEY DISPLAY "XB READ 2 FAILED".
           MOVE XB-LEN TO XB-LEN-E
           DISPLAY "READ XB K002 " XB-LONG " LEN " XB-LEN-E.
           MOVE "K001" TO XB-KEY.
           MOVE 99 TO XB-LEN.
           READ XB INVALID KEY DISPLAY "XB READ 1 FAILED".
           MOVE XB-LEN TO XB-LEN-E
           DISPLAY "READ XB K001 " XB-SHORT " LEN " XB-LEN-E.
           CLOSE XA XB.
           EXIT PROGRAM.
       END PROGRAM G85F1708.
      *>--- test
      *> id: 1985-GR-IX_3_2_4-3
      *> rules: [1985-GR-IX.3.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:IX.3.2.4 GR3 (THE FILE DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO DISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD
           DATA RECORD IS IREC.
       01  IREC.
           05  IKEY PIC X(4).
           05  IVAL PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IFILE.
           MOVE "K001" TO IKEY.
           MOVE "ABCD" TO IVAL.
           WRITE IREC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           READ IFILE AT END DISPLAY "EOF".
           DISPLAY IKEY " " IVAL.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM DRIDX.
      *>--- test
      *> id: 1985-GR-IX_3_2_4-4
      *> rules: [1985-GR-IX.3.2.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.3.2.4 GR4 (THE FILE DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LBLIDX.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IDX-FILE ASSIGN TO IDXFILE
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS SEQUENTIAL
000900         RECORD KEY IS IDX-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IDX-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  IDX-REC.
001500     05 IDX-KEY  PIC X(4).
001600     05 IDX-DATA PIC X(10).
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT IDX-FILE.
002000     MOVE "0001" TO IDX-KEY.
002100     MOVE "LABEL TEST" TO IDX-DATA.
002200     WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED".
002300     CLOSE IDX-FILE.
002400     DISPLAY "LABEL RECORDS OK".
002500     EXIT PROGRAM.
       END PROGRAM LBLIDX.
