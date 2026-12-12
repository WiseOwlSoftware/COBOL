      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VIII_4_7_3-2
      *> rules: [1985-SR-VIII.4.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.7.3 SR2 (THE START STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELSTQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY OF KEY-GROUP.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  KEY-GROUP.
           05  REL-KEY PIC 9(4).
       01  OTHER-GROUP.
           05  REL-KEY PIC 9(4) VALUE 3.
       01  REL-KEY-E1 PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "REC01" TO REL-REC.
           WRITE REL-REC INVALID KEY
           DISPLAY "BAD KEY 1".
           MOVE "REC02" TO REL-REC.
           WRITE REL-REC INVALID KEY
           DISPLAY "BAD KEY 2".
           MOVE "REC03" TO REL-REC.
           WRITE REL-REC INVALID KEY
           DISPLAY "BAD KEY 3".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 2 TO REL-KEY OF KEY-GROUP.
           START REL-FILE KEY IS EQUAL TO REL-KEY OF KEY-GROUP
               INVALID KEY
               DISPLAY "START FAILED"
           END-START.
           READ REL-FILE
               AT END
               DISPLAY "EOF"
               NOT AT END
               DISPLAY REL-REC
           END-READ.
           MOVE REL-KEY OF OTHER-GROUP TO REL-KEY-E1
           DISPLAY REL-KEY-E1.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RELSTQ.
      *>--- test
      *> id: g85_bf10_09
      *> rules: [1985-SR-VIII.4.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.7.3 SR2 - "Data-name-1 may be qualified." START RELF KEY IS
      *> ... RK OF KEYS-A, the RELATIVE KEY (itself qualified, §1985:VIII.2.4.3
      *> SR1); KEYS-B holds another RK (value 1) that START must not use.
      *> Derivation: §1985:VIII.4.7.4 GR4 a - the file position indicator is set
      *> to the first record whose key satisfies the comparison; READ NEXT then
      *> returns it and moves its number to the relative key (§1985:VIII.4.5.4
      *> GR14).
      *>   NLT 2 -> R2 RK=2 : the START from RK OF KEYS-A = 2 (KEYS-B's 1 -> R1).
      *>   EQ 3  -> R3 RK=3
      *>   GT 3  -> INVALID : no record 4 or above (GR4 b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1009.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "bf1009.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK OF KEYS-A
               FILE STATUS IS RELF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF
           LABEL RECORDS ARE STANDARD.
       01  RELF-REC                  PIC X(2).
       WORKING-STORAGE SECTION.
       01  KEYS-A.
           05  RK                  PIC 99.
       01  KEYS-B.
           05  RK                  PIC 99 VALUE 1.
       01  RELF-ST                   PIC XX.
       01  RK-E1 PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RELF.
           MOVE 1 TO RK OF KEYS-A.
           MOVE "R1" TO RELF-REC.
           WRITE RELF-REC INVALID KEY
           DISPLAY "W-ERR".
           MOVE 2 TO RK OF KEYS-A.
           MOVE "R2" TO RELF-REC.
           WRITE RELF-REC INVALID KEY
           DISPLAY "W-ERR".
           MOVE 3 TO RK OF KEYS-A.
           MOVE "R3" TO RELF-REC.
           WRITE RELF-REC INVALID KEY
           DISPLAY "W-ERR".
           CLOSE RELF.
           OPEN INPUT RELF.
           MOVE 2 TO RK OF KEYS-A.
           START RELF KEY IS NOT LESS THAN RK OF KEYS-A
               INVALID KEY
               DISPLAY "INVALID".
           MOVE 0 TO RK OF KEYS-A.
           READ RELF NEXT RECORD AT END
           DISPLAY "EOF".
           MOVE RK OF KEYS-A TO RK-E1
           DISPLAY "NLT 2 -> " RELF-REC " RK=" RK-E1.
           MOVE 3 TO RK OF KEYS-A.
           START RELF KEY IS EQUAL TO RK OF KEYS-A
               INVALID KEY
               DISPLAY "INVALID".
           MOVE 0 TO RK OF KEYS-A.
           READ RELF NEXT RECORD AT END
           DISPLAY "EOF".
           MOVE RK OF KEYS-A TO RK-E1
           DISPLAY "EQ 3  -> " RELF-REC " RK=" RK-E1.
           MOVE 3 TO RK OF KEYS-A.
           START RELF KEY IS GREATER THAN RK OF KEYS-A
               INVALID KEY
               DISPLAY "GT 3  -> INVALID".
           CLOSE RELF.
           EXIT PROGRAM.
       END PROGRAM G85BF1009.
      *>--- test
      *> id: 1985-SR-VIII_4_7_3-3
      *> rules: [1985-SR-VIII.4.7.3-3]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.7.3 SR3 (THE START STATEMENT). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6826 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTCHK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-KEY.
           OPEN INPUT REL-FILE.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           CLOSE REL-FILE.
           STOP RUN.
