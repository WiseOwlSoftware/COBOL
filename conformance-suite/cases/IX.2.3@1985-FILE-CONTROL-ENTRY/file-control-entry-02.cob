      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf19_03-use-85
      *> rules: [1985-GR-IX.2.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.2.3.4 GR4: "The OPTIONAL phrase applies only to files
      *> opened in the input, I-O, or extend mode." Absent OPTIONAL
      *> files open with status 05 in the input, I-O and extend modes
      *> (§1985:IX.1.3.4 GRL2.1d), the first sequential READ of the
      *> input one is at end (§1985:IX.1.3.4 GRL2.2a.2), and the I-O
      *> and extend ones were created. OPEN OUTPUT is the ordinary
      *> create. No status here is critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688803.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OPT-IN
               ASSIGN TO "BF1903I.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-IN-KEY
               FILE STATUS IS ST-IN.
           SELECT OPTIONAL OPT-IO
               ASSIGN TO "BF1903U.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-IO-KEY
               FILE STATUS IS ST-IO.
           SELECT OPTIONAL OPT-EX
               ASSIGN TO "BF1903E.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-EX-KEY
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL OPT-OU
               ASSIGN TO "BF1903O.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-OU-KEY
               FILE STATUS IS ST-OU.
       DATA DIVISION.
       FILE SECTION.
       FD  OPT-IN.
       01  OPT-IN-REC.
           05  OPT-IN-KEY PIC X(4).
       FD  OPT-IO.
       01  OPT-IO-REC.
           05  OPT-IO-KEY PIC X(4).
       FD  OPT-EX.
       01  OPT-EX-REC.
           05  OPT-EX-KEY PIC X(4).
       FD  OPT-OU.
       01  OPT-OU-REC.
           05  OPT-OU-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-IN PIC XX VALUE "ZZ".
       01  ST-IO PIC XX VALUE "ZZ".
       01  ST-EX PIC XX VALUE "ZZ".
       01  ST-OU PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN-LINE SECTION.
       MAIN-PARA.
      * INPUT on an absent OPTIONAL file: 05, first READ 10.
           OPEN INPUT OPT-IN.
           DISPLAY "OPT OPEN INPUT " ST-IN.
           READ OPT-IN AT END
               DISPLAY "OPT READ AT END " ST-IN.
           CLOSE OPT-IN.
      * I-O on an absent OPTIONAL file: 05 and the file is created.
           OPEN I-O OPT-IO.
           DISPLAY "OPT OPEN I-O " ST-IO.
           CLOSE OPT-IO.
           OPEN INPUT OPT-IO.
           DISPLAY "OPT I-O REOPEN " ST-IO.
           READ OPT-IO AT END
               DISPLAY "OPT I-O FILE EMPTY " ST-IO.
           CLOSE OPT-IO.
      * EXTEND on an absent OPTIONAL file: 05, created, written.
           OPEN EXTEND OPT-EX.
           DISPLAY "OPT OPEN EXTEND " ST-EX.
           MOVE "EX01" TO OPT-EX-KEY.
           WRITE OPT-EX-REC
               INVALID KEY DISPLAY "BAD WRITE".
           CLOSE OPT-EX.
           MOVE SPACES TO OPT-EX-KEY.
           OPEN INPUT OPT-EX.
           DISPLAY "OPT EXTEND REOPEN " ST-EX.
           READ OPT-EX AT END
               DISPLAY "OPT EXTEND NO RECORD".
           DISPLAY "OPT EXTEND RECORD " OPT-EX-KEY.
           CLOSE OPT-EX.
      * OUTPUT: the OPTIONAL phrase does not apply; normal create.
           OPEN OUTPUT OPT-OU.
           DISPLAY "OPT OPEN OUTPUT " ST-OU.
           CLOSE OPT-OU.
           EXIT PROGRAM.
       END PROGRAM PB688803.
      *>--- test
      *> id: 1985-GR-IX_2_3_4-5
      *> rules: [1985-GR-IX.2.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:IX.2.3.4 GR5 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OUT-KEY.
           SELECT IN-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IN-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC.
           05 OUT-KEY  PIC X(4).
           05 OUT-DATA PIC X(5).
       FD  IN-FILE
           LABEL RECORDS ARE STANDARD.
       01  IN-REC.
           05 IN-KEY   PIC X(4).
           05 IN-DATA  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE.
           MOVE "A001" TO OUT-KEY.
           MOVE "HELLO" TO OUT-DATA.
           WRITE OUT-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE OUT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE AT END DISPLAY "READ FAILED".
           DISPLAY IN-KEY " " IN-DATA.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       END PROGRAM ASGTST.
      *>--- test
      *> id: g85_f17_06
      *> rules: [1985-GR-IX.2.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:IX.2.3.4 GR7 - the FILE STATUS clause of an indexed file is
      *> the Sequential I-O clause, its content the indexed I-O status
      *> (§1985:IX.1.3.4): OPEN 00; WRITE 00; WRITE making a duplicate
      *> alternate key that has WITH DUPLICATES 02; WRITE of a duplicate
      *> prime key 22; READ of an absent key 23; READ of a present key 00;
      *> READ NEXT 00 then 10 at the end. Each status item is set to XX
      *> first, so an item the statement did not update shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1706.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85F17XS.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XF-KEY
               ALTERNATE RECORD KEY IS XF-ALT WITH DUPLICATES
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XF-REC.
           05  XF-KEY PIC X(4).
           05  XF-ALT PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           MOVE "XX" TO ST.
           OPEN OUTPUT XF.
           DISPLAY "OPEN OUTPUT " ST.
           MOVE "K001ALTA" TO XF-REC.
           MOVE "XX" TO ST.
           WRITE XF-REC INVALID KEY DISPLAY "INVALID K001".
           DISPLAY "WRITE K001 " ST.
           MOVE "K002ALTA" TO XF-REC.
           MOVE "XX" TO ST.
           WRITE XF-REC INVALID KEY DISPLAY "INVALID K002".
           DISPLAY "WRITE K002 " ST.
           MOVE "K001ALTB" TO XF-REC.
           MOVE "XX" TO ST.
           WRITE XF-REC INVALID KEY DISPLAY "INVALID DUP".
           DISPLAY "WRITE DUP " ST.
           MOVE "XX" TO ST.
           CLOSE XF.
           DISPLAY "CLOSE " ST.
           MOVE "XX" TO ST.
           OPEN INPUT XF.
           DISPLAY "OPEN INPUT " ST.
           MOVE "K009" TO XF-KEY.
           MOVE "XX" TO ST.
           READ XF INVALID KEY DISPLAY "INVALID K009".
           DISPLAY "READ K009 " ST.
           MOVE "K001" TO XF-KEY.
           MOVE "XX" TO ST.
           READ XF INVALID KEY DISPLAY "INVALID K001".
           DISPLAY "READ K001 " ST " " XF-REC.
           MOVE "XX" TO ST.
           READ XF NEXT AT END DISPLAY "AT END 1".
           DISPLAY "NEXT " ST " " XF-REC.
           MOVE "XX" TO ST.
           READ XF NEXT AT END DISPLAY "AT END 2".
           DISPLAY "NEXT " ST.
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM G85F1706.
      *>--- test
      *> id: 1985-GR-IX_2_3_4-8
      *> rules: [1985-GR-IX.2.3.4-8]
      *> accept: [85]
      *>---
      *> §1985:IX.2.3.4 GR8 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IXGR8.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IX-FILE ASSIGN TO "IXGR8"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS SEQUENTIAL
000900         RECORD KEY IS IX-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IX-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  IX-REC.
001500     05  IX-KEY  PIC X(4).
001600     05  IX-DATA PIC X(5).
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT IX-FILE.
002000     MOVE "0001" TO IX-KEY.
002100     MOVE "ALPHA" TO IX-DATA.
002200     WRITE IX-REC
002300         INVALID KEY DISPLAY "WRITE FAILED".
002400     CLOSE IX-FILE.
002500     OPEN INPUT IX-FILE.
002600     READ IX-FILE
002700         AT END DISPLAY "NO RECORD".
002800     DISPLAY IX-REC.
002900     CLOSE IX-FILE.
003000     EXIT PROGRAM.
       END PROGRAM IXGR8.
      *>--- test
      *> id: g85_bf21_07
      *> rules: [1985-GR-IX.2.3.4-8]
      *> accept: [85]
      *>---
      *> §1985:IX.2.3.4 GR8 - the ACCESS MODE, ALTERNATE RECORD KEY,
      *> ORGANIZATION IS INDEXED and RECORD KEY clauses of the indexed
      *> file control entry, in the forms the following pages present:
      *> ORGANIZATION IS INDEXED and the bare INDEXED; ACCESS MODE IS
      *> RANDOM, DYNAMIC (IS and MODE omitted) and the clause omitted;
      *> RECORD KEY with and without IS; two ALTERNATE RECORD KEY
      *> clauses, one WITH DUPLICATES. One physical file is written in
      *> random mode out of key order and read back through each entry:
      *> §1985:IX.2.4.4 GR1, GR2 (omitted clause: sequential, ascending
      *> prime key: "SEQ" lines); §1985:IX.4.5.4 GR15, GR17, GR4e
      *> (dynamic, alternate key with duplicates: first duplicate
      *> released, then the next duplicate, then the next key: "DYN"
      *> lines); GR15, GR16, GR17 (random: by the unique alternate key,
      *> by the prime key, and a missing key: "RND" lines). A refused
      *> form, a wrong default access mode or a key bound to the wrong
      *> positions changes the output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2107.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-RND ASSIGN TO "BF2107.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT WITH DUPLICATES
               ALTERNATE RECORD KEY IS R-ALT2.
           SELECT F-SEQ ASSIGN TO "BF2107.DAT"
               INDEXED
               RECORD S-KEY
               ALTERNATE RECORD S-ALT DUPLICATES
               ALTERNATE RECORD KEY S-ALT2.
           SELECT F-DYN ASSIGN TO "BF2107.DAT"
               ALTERNATE RECORD KEY IS D-ALT WITH DUPLICATES
               ACCESS DYNAMIC
               ALTERNATE RECORD KEY IS D-ALT2
               RECORD KEY IS D-KEY
               ORGANIZATION INDEXED.
       DATA DIVISION.
       FILE SECTION.
       FD  F-RND.
       01  R-REC.
           05  R-KEY            PIC X(3).
           05  R-ALT            PIC XX.
           05  R-ALT2           PIC X(3).
           05  R-DATA           PIC X(5).
       FD  F-SEQ.
       01  S-REC.
           05  S-KEY            PIC X(3).
           05  S-ALT            PIC XX.
           05  S-ALT2           PIC X(3).
           05  S-DATA           PIC X(5).
       FD  F-DYN.
       01  D-REC.
           05  D-KEY            PIC X(3).
           05  D-ALT            PIC XX.
           05  D-ALT2           PIC X(3).
           05  D-DATA           PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-RND.
           MOVE "C03XX333CHAR" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WC INVALID".
           MOVE "A01YY111ALF" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WA INVALID".
           MOVE "B02XX222BRAV" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WB INVALID".
           CLOSE F-RND.
           OPEN INPUT F-SEQ.
           PERFORM READ-SEQ UNTIL WS-EOF = "Y".
           CLOSE F-SEQ.
           OPEN INPUT F-DYN.
           MOVE "XX" TO D-ALT.
           READ F-DYN KEY IS D-ALT
               INVALID KEY DISPLAY "DYN ALT XX INVALID".
           DISPLAY "DYN ALT " D-KEY " [" D-DATA "]".
           MOVE "N" TO WS-EOF.
           PERFORM READ-DYN UNTIL WS-EOF = "Y".
           CLOSE F-DYN.
           OPEN INPUT F-RND.
           MOVE "222" TO R-ALT2.
           READ F-RND KEY IS R-ALT2
               INVALID KEY DISPLAY "RND ALT2 INVALID".
           DISPLAY "RND ALT2 " R-KEY " [" R-DATA "]".
           MOVE "C03" TO R-KEY.
           READ F-RND INVALID KEY DISPLAY "RND C03 INVALID".
           DISPLAY "RND KEY " R-KEY " [" R-DATA "]".
           MOVE "Z99" TO R-KEY.
           READ F-RND
               INVALID KEY DISPLAY "RND Z99 INVALID"
           END-READ.
           CLOSE F-RND.
           EXIT PROGRAM.
       READ-SEQ.
           READ F-SEQ
               AT END
                   MOVE "Y" TO WS-EOF
                   DISPLAY "SEQ END"
               NOT AT END
                   DISPLAY "SEQ " S-KEY " [" S-DATA "]"
           END-READ.
       READ-DYN.
           READ F-DYN NEXT
               AT END
                   MOVE "Y" TO WS-EOF
                   DISPLAY "DYN END"
               NOT AT END
                   DISPLAY "DYN NEXT " D-KEY " " D-ALT " [" D-DATA "]"
           END-READ.
       END PROGRAM G85BF2107.
