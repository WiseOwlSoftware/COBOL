      *>--- conformance-case
      *> id: record_key_name_local_to_the_middle_program
      *> rules: [GR-8.4.6.2.4-p1, 2014-GR-8.4.5.1.3-p1,
      *>    2002-GR-8.4.5.1.3-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.4 (§2014:8.4.5.1.3, §2002:8.4.5.1.3): the
      *> record-key-name of a SOURCE phrase is global if the file
      *> description entry has the GLOBAL clause; "otherwise, the
      *> record-key-name is local".
      *> KEYOUT and KEYMID each define a key SKEY, KEYOUT for a
      *> global file and KEYMID for one that is not. In KEYMID the
      *> name is its own key, and in KEYINN, contained in KEYMID, it
      *> is the key of KEYOUT.
      *> Fails if the key-name of KEYMID is seen in KEYINN, or if
      *> that of KEYOUT hides it in KEYMID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AF ASSIGN TO "KEYA.DAT" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS AK
               ALTERNATE RECORD KEY IS SKEY SOURCE IS A1 A2.
       DATA DIVISION.
       FILE SECTION.
       FD  AF GLOBAL.
       01  AR.
           05  AK PIC X(2).
           05  A1 PIC X.
           05  A2 PIC X.
           05  AD PIC X(7).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT AF
           MOVE "01AAA-FIRST" TO AR
           WRITE AR
           MOVE "02BBA-SECND" TO AR
           WRITE AR
           CLOSE AF
           CALL "KEYMID"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYMID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BF ASSIGN TO "KEYB.DAT" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS BK
               ALTERNATE RECORD KEY IS SKEY SOURCE IS B1 B2.
       DATA DIVISION.
       FILE SECTION.
       FD  BF.
       01  BR.
           05  BK PIC X(2).
           05  B1 PIC X.
           05  B2 PIC X.
           05  BD PIC X(7).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT BF
           MOVE "01BBB-FIRST" TO BR
           WRITE BR
           MOVE "02CCB-SECND" TO BR
           WRITE BR
           CLOSE BF
           OPEN INPUT BF
           MOVE "B" TO B1 B2
           READ BF KEY IS SKEY
               INVALID KEY DISPLAY "NO RECORD OF B"
               NOT INVALID KEY DISPLAY "MIDDLE " BD
           END-READ
           CLOSE BF
           CALL "KEYINN"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYINN.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT AF
           MOVE "B" TO A1 A2
           READ AF KEY IS SKEY
               INVALID KEY DISPLAY "NO RECORD OF A"
               NOT INVALID KEY DISPLAY "INNER " AD
           END-READ
           CLOSE AF
           GOBACK.
       END PROGRAM KEYINN.
       END PROGRAM KEYMID.
       END PROGRAM KEYOUT.
