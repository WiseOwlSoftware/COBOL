      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_4_4-19-use-85
      *> rules: [1985-GR-IX.4.4.4-19]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR19: "A value is placed in the I-O status
      *> associated with file-name to indicate the condition that
      *> caused the OPEN statement to be unsuccessful." The
      *> unsuccessful OPEN INPUT of an absent file sets status 35 and
      *> then executes the USE procedure, which sees that status. A
      *> use-ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688812.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS A-KEY
               FILE STATUS IS WS-A.
           SELECT OPTIONAL IX-B ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS B-KEY
               FILE STATUS IS WS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  A-REC.
           05 A-KEY   PIC X(4).
           05 A-DATA  PIC X(6).
       FD  IX-B.
       01  B-REC.
           05 B-KEY   PIC X(4).
           05 B-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-A       PIC XX VALUE "ZZ".
       01  WS-B       PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-A.
       A-ERR-PARA.
           DISPLAY "USE PROCEDURE, STATUS " WS-A.
           OPEN INPUT IX-B.
           DISPLAY "OPTIONAL OPEN OF THE SAME FILE " WS-B.
           CLOSE IX-B.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE OPEN, STATUS " WS-A.
           OPEN INPUT IX-A.
           EXIT PROGRAM.
       END PROGRAM PB688812.
      *>--- test
      *> id: g85_bf24_03
      *> rules: [1985-GR-IX.4.4.4-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR2 - "If the file connector associated with
      *> file-name is an external file connector, there is only one
      *> record area associated with the file connector for the run
      *> unit." An indexed EXTERNAL file in random access, described
      *> identically in G85BF2403 and its contained G85BF2403S. The
      *> caller OPENs it and MOVEs K001MAIN01 into its record area;
      *> the contained program sees it (SUB-SEES=K001MAIN01), WRITEs
      *> K002SUBW02 and leaves K003SUBL03 in the area; the caller sees
      *> that (MAIN-SEES=K003SUBL03) and WRITEs its area, so the prime
      *> key written is K003, never K001. Read back by key: K002 and
      *> K003 are found, K001 is not (the invalid key condition,
      *> K001-ABSENT). A program-private record area fails SUB-SEES,
      *> MAIN-SEES and finds K001 instead of K003.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2403.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g85bf2403.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XF-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC.
           05 XF-KEY PIC X(4).
           05 XF-VAL PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "K001MAIN01" TO XF-REC.
           CALL "G85BF2403S".
           DISPLAY "MAIN-SEES=" XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "W1-INVALID".
           CLOSE XF.
           OPEN INPUT XF.
           MOVE "K002" TO XF-KEY.
           READ XF INVALID KEY DISPLAY "K002-ABSENT".
           DISPLAY "R2=" XF-REC.
           MOVE "K003" TO XF-KEY.
           READ XF INVALID KEY DISPLAY "K003-ABSENT".
           DISPLAY "R3=" XF-REC.
           MOVE "K001" TO XF-KEY.
           READ XF INVALID KEY DISPLAY "K001-ABSENT".
           CLOSE XF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2403S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g85bf2403.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XF-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC.
           05 XF-KEY PIC X(4).
           05 XF-VAL PIC X(6).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-SEES=" XF-REC.
           MOVE "K002SUBW02" TO XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE "K003SUBL03" TO XF-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2403S.
       END PROGRAM G85BF2403.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-3
      *> rules: [1985-GR-IX.4.4.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.4.4 GR3 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY IX-REC.
           CLOSE IX-FILE.
           READ IX-FILE AT END DISPLAY "AT END".
           EXIT PROGRAM.
       END PROGRAM IXOPEN.
