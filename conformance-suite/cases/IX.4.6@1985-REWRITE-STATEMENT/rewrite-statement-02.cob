      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f25_04-use-85
      *> rules: [1985-GR-IX.4.6.4-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR2: "the last input-output statement executed
      *> for the associated file prior to the execution of the REWRITE
      *> statement must have been a successfully executed READ
      *> statement." §1985:IX.1.3.4 p3: "any that begin with the digit
      *> 3 or 4" In the sequential access mode a REWRITE after two
      *> READs replaces the record the second READ made available
      *> (K002, read back later); a REWRITE straight after a REWRITE
      *> has no successful READ before it and ends with status 43
      *> (§1985:IX.1.3.4 GRL2.5c). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688821.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO F2504IX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY. MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K002" TO IX-KEY. MOVE "BRAVO2" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K003" TO IX-KEY. MOVE "CHARL3" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           READ IX-FILE AT END DISPLAY "EOF".
           MOVE "DELTA4" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "RW1 IK".
           DISPLAY "RW1 " WS-STAT.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IX-FILE
                   AT END DISPLAY "EOF"
                          MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "REC " IX-REC
               END-READ
           END-PERFORM.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           MOVE "ECHO55" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "RW2 IK".
           DISPLAY "RW2 " WS-STAT.
           MOVE "FOXTR6" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "RW3 IK".
           EXIT PROGRAM.
       END PROGRAM PB688821.
      *>--- test
      *> id: 1985-GR-IX_4_6_4-3
      *> rules: [1985-GR-IX.4.6.4-3]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR3 (THE REWRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 10 TO 14 CHARACTERS
               DEPENDING ON WS-LEN.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       01  IX-LONG.
           05 IX-LKEY  PIC X(4).
           05 IX-LDATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE 10 TO WS-LEN.
           MOVE "K001" TO IX-KEY.
           MOVE "OLDVAL" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "K002" TO IX-KEY.
           MOVE "SECOND" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           MOVE "NEWVAL" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "REWRITE FAILED".
           READ IX-FILE AT END DISPLAY "NO RECORD".
           MOVE "LONGERDATA" TO IX-LDATA.
           MOVE 14 TO WS-LEN.
           REWRITE IX-LONG INVALID KEY DISPLAY "REWRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY IX-KEY IX-DATA " " WS-LEN-E.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY IX-LKEY IX-LDATA " " WS-LEN-E.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM RWLEN.
      *>--- test
      *> id: g85_bf07_09
      *> rules: [1985-GR-IX.4.6.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR4 (Indexed I-O REWRITE) - "The logical record
      *> released by a successful execution of the REWRITE statement is
      *> no longer available in the record area unless the file-name
      *> associated with record-name-1 is specified in a SAME RECORD
      *> AREA clause. The logical record is available to the program as
      *> a record of other files referenced in the SAME RECORD AREA
      *> clause as the associated I-O file, as well as the file
      *> associated with record-name-1."
      *> XA (indexed, random access, open I-O, prime key the first 3
      *> characters) and SB (sequential) share a SAME RECORD AREA (the
      *> files need not have one organization: §1985:VII.2.13.3 SR4).
      *> XA holds K01OLD01; REWRITE XA-REC FROM WS-NEW (K01NEW01, the
      *> same key).
      *> ST  - the REWRITE succeeds: status 00.
      *> RWA - XA-REC still holds K01NEW01.
      *> RWB - SB's record (fields of 3 + 5) holds K01/NEW01.
      *> FIL - XA read back by key K01: K01NEW01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0709.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XA ASSIGN TO "BF0709XA"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XA-KEY
               FILE STATUS IS ST-A.
           SELECT SB ASSIGN TO "BF0709SB".
       I-O-CONTROL.
           SAME RECORD AREA FOR XA SB.
       DATA DIVISION.
       FILE SECTION.
       FD  XA.
       01  XA-REC.
           05  XA-KEY PIC X(3).
           05  XA-DATA PIC X(5).
       FD  SB.
       01  SB-REC.
           05  SB-1 PIC X(3).
           05  SB-2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       01  WS-NEW PIC X(8) VALUE "K01NEW01".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XA.
           MOVE "K01OLD01" TO XA-REC.
           WRITE XA-REC INVALID KEY DISPLAY "W INVALID".
           CLOSE XA.
           OPEN I-O XA.
           OPEN OUTPUT SB.
           REWRITE XA-REC FROM WS-NEW
               INVALID KEY DISPLAY "RW INVALID".
           DISPLAY "ST=" ST-A.
           DISPLAY "RWA=" XA-REC.
           DISPLAY "RWB=" SB-1 "/" SB-2.
           CLOSE XA SB.
           OPEN INPUT XA.
           MOVE "K01" TO XA-KEY.
           READ XA INVALID KEY DISPLAY "R INVALID".
           DISPLAY "FIL=" XA-REC.
           CLOSE XA.
           EXIT PROGRAM.
       END PROGRAM G85BF0709.
      *>--- test
      *> id: 1985-GR-IX_4_6_4-5
      *> rules: [1985-GR-IX.4.6.4-5]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR5 (THE REWRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXREWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "IXREWR.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(8).
       01  IX-NUM-REC.
           05 FILLER   PIC X(4).
           05 IX-NUM   PIC 9(4).
           05 FILLER   PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS       PIC XX VALUE "ZZ".
       01  WS-SHORT    PIC X(7) VALUE "0002NEW".
       01  WS-LONG     PIC X(16) VALUE "0001LONGDATAXXXX".
       01  WS-GROUP.
           05 WS-G-KEY PIC X(4) VALUE "0003".
           05 WS-G-NUM PIC 9(4) VALUE 42.
           05 WS-G-TXT PIC X(4) VALUE "GRP ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001OLD-ONE-" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID KEY".
           MOVE "0002OLD-TWO-" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W2 INVALID KEY".
           MOVE "0003OLD-THR-" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W3 INVALID KEY".
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           MOVE ALL "?" TO IX-REC.
           REWRITE IX-REC FROM WS-SHORT
               INVALID KEY DISPLAY "RW2 INVALID KEY".
           DISPLAY "REWRITE FROM SHORT " WS-FS " " WS-SHORT "|".
           MOVE ALL "?" TO IX-REC.
           REWRITE IX-REC FROM WS-LONG
               INVALID KEY DISPLAY "RW1 INVALID KEY".
           DISPLAY "REWRITE FROM LONG " WS-FS " " WS-LONG "|".
           MOVE ALL "?" TO IX-REC.
           REWRITE IX-NUM-REC FROM WS-GROUP
               INVALID KEY DISPLAY "RW3 INVALID KEY".
           DISPLAY "REWRITE FROM GROUP " WS-FS.
           MOVE ALL "?" TO IX-REC.
           MOVE "0009" TO WS-G-KEY.
           REWRITE IX-REC FROM WS-GROUP
               INVALID KEY DISPLAY "REWRITE 0009 INVALID KEY " WS-FS.
           DISPLAY "RECORD AREA " IX-REC "|".
           MOVE "0001" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "R1 INVALID KEY".
           DISPLAY "0001 IS " IX-REC "|".
           MOVE "0002" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "R2 INVALID KEY".
           DISPLAY "0002 IS " IX-REC "|".
           MOVE "0003" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "R3 INVALID KEY".
           DISPLAY "0003 IS " IX-REC "|".
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM IXREWR.
      *>--- test
      *> id: 1985-GR-IX_4_6_4-6
      *> rules: [1985-GR-IX.4.6.4-6]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR6 (THE REWRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-KEY  PIC X(4).
           05  WS-DATA PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "OLDVAL" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           MOVE "K001" TO WS-KEY.
           MOVE "NEWVAL" TO WS-DATA.
           REWRITE IX-REC FROM WS-REC
               INVALID KEY DISPLAY "REWRITE FAILED".
           DISPLAY WS-REC.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           DISPLAY IX-KEY " " IX-DATA.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM RWTEST.
      *>--- test
      *> id: g85_bf26_07
      *> rules: [1985-GR-IX.4.6.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.6.4 GR8 - every REWRITE of an indexed file updates
      *> its I-O status. A 99 planted before each leg becomes 00 for a
      *> successful random REWRITE (RW1), 23 for the REWRITE of an
      *> absent key (RW2; §1985:IX.1.3.4, I-O Status = 23) and 49 for
      *> a REWRITE while the file is open INPUT (RW3; §1985:IX.1.3.4,
      *> I-O Status = 49), which also runs the USE procedure; WiseOwl
      *> COBOL continues after the critical status
      *> (docs/conformance/3.5, kb/Work PB5591). RD1 shows the
      *> successful REWRITE replaced the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2607.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "bf2607.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-FILE.
       IX-ERR-1.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "DATA01" TO IX-DATA.
           WRITE IX-REC.
           MOVE "K002" TO IX-KEY.
           MOVE "DATA02" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "NEW-01" TO IX-DATA.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW1 INV " WS-STAT.
           DISPLAY "RW1 " WS-STAT.
           MOVE "K005" TO IX-KEY.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW2 INV " WS-STAT.
           DISPLAY "RW2 " WS-STAT.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "RD1 INV " WS-STAT.
           DISPLAY "RD1 " IX-DATA.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW3 INV " WS-STAT.
           DISPLAY "RW3 " WS-STAT.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2607.
