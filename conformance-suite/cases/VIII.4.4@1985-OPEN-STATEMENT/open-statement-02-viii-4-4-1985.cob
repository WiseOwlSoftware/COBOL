      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-18
      *> rules: [1985-GR-VIII.4.4.4-18]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR18 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RELDISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           RECORD CONTAINS 10 CHARACTERS.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       77  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE "FIRSTREC01" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "SECONDRC02" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           READ RFILE AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY RREC.
           READ RFILE AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY RREC.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM RELOPN.
      *>--- test
      *> id: g85_bf25_02
      *> rules: [1985-GR-VIII.4.4.4-18]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.4.4 GR18 - the record sizes of a relative file are
      *> established when the file is created and are not changed by a
      *> later OPEN through a description of another size.
      *  GR18: "The minimum and maximum record sizes for a file are
      *  established at the time the file is created and must not
      *  subsequently be changed." GR15: "The successful execution of
      *  an OPEN statement with the OUTPUT phrase creates the file.
      *  After the successful creation of a file, that file contains
      *  no data records." GR8: a file attribute conflict makes the
      *  OPEN unsuccessful, and "The implementor defines which of the
      *  fixed file attributes are validated"; WiseOwl COBOL validates
      *  a relative file's minimum and maximum record size
      *  (docs/conformance/7/DOC-A.1-129.md), so such a conflict is
      *  status 39 (§1985:VIII.1.3.4). GR19: an unsuccessful OPEN
      *  leaves "the physical file is not affected".
      *  S1  OPEN OUTPUT F-MAKE creates the file: sizes 20/20. 00.
      *  S2  OPEN I-O F-BIG (30-character records) over that file:
      *      the sizes would change, so 39 and the OPEN fails.
      *  S3  The file still has its creation sizes and records: F-MAKE
      *      opens 00 and reads ALPHA and BRAVO 00, then 10.
      *  S4  OPEN OUTPUT F-BIG is a new creation: sizes 30/30. 00.
      *  S5  Now the 20-character description conflicts: 39.
      *  S6  F-BIG reads its one record 00, then 10.
      *  A leg fails if a status differs, if the failed S2 OPEN
      *  altered the file, or if a re-creation kept the old sizes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2502.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-MAKE ASSIGN TO "g85bf2502.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS MK-ST.
           SELECT F-BIG ASSIGN TO "g85bf2502.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS BG-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F-MAKE
           RECORD CONTAINS 20 CHARACTERS.
       01  MK-REC PIC X(20).
       FD  F-BIG
           RECORD CONTAINS 30 CHARACTERS.
       01  BG-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  BG-ST PIC XX.
       01  N     PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F-MAKE.
           DISPLAY "S1-CREATE=" MK-ST.
           MOVE "ALPHA" TO MK-REC.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           MOVE "BRAVO" TO MK-REC.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           CLOSE F-MAKE.
           OPEN I-O F-BIG.
           DISPLAY "S2-IO-30=" BG-ST.
           IF BG-ST = "00"
               CLOSE F-BIG.
           OPEN INPUT F-MAKE.
           DISPLAY "S3-OPEN-20=" MK-ST.
           PERFORM READ-MAKE 3 TIMES.
           CLOSE F-MAKE.
           OPEN OUTPUT F-BIG.
           DISPLAY "S4-RECREATE=" BG-ST.
           MOVE "CHARLIE" TO BG-REC.
           WRITE BG-REC INVALID KEY DISPLAY "S4-W-INVALID".
           CLOSE F-BIG.
           OPEN INPUT F-MAKE.
           DISPLAY "S5-OPEN-20=" MK-ST.
           IF MK-ST = "00"
               CLOSE F-MAKE.
           OPEN INPUT F-BIG.
           DISPLAY "S6-OPEN-30=" BG-ST.
           MOVE ALL "*" TO BG-REC.
           READ F-BIG AT END DISPLAY "S6-UNEXPECTED-END".
           DISPLAY "S6-READ=" BG-ST " [" BG-REC "]".
           READ F-BIG AT END DISPLAY "S6-END=" BG-ST.
           CLOSE F-BIG.
           EXIT PROGRAM.
       READ-MAKE.
           ADD 1 TO N.
           MOVE ALL "*" TO MK-REC.
           READ F-MAKE AT END DISPLAY "S3-END=" MK-ST.
           IF MK-ST = "00"
               MOVE N TO N-E
               DISPLAY "S3-READ" N-E "=" MK-ST " [" MK-REC "]".
       END PROGRAM G85BF2502.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-19
      *> rules: [1985-GR-VIII.4.4.4-19]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.4.4 GR19 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA-FILE ASSIGN TO "w85c8-a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS A-STATUS.
           SELECT RB-FILE ASSIGN TO "w85c8-b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RA-FILE.
       01  RA-REC PIC X(8).
       FD  RB-FILE.
       01  RB-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  A-STATUS PIC XX VALUE "??".
       01  B-STATUS PIC XX VALUE "??".
       01  B-KEY PIC 9(4) VALUE 1.
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RA-FILE.
       A-ERR-1.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE ON RA-FILE STATUS " A-STATUS.
       IO-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       IO-ERR-1.
           DISPLAY "USE ON I-O STATUS " B-STATUS.
       IN-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       IN-ERR-1.
           DISPLAY "USE ON INPUT STATUS " B-STATUS.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-ABSENT.
           MOVE "??" TO A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA ABSENT STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN I-O RA-FILE.
           DISPLAY "OPEN I-O RA ABSENT STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA AGAIN STATUS " A-STATUS.
           MOVE "??" TO B-STATUS.
           OPEN I-O RB-FILE.
           DISPLAY "OPEN I-O RB ABSENT STATUS " B-STATUS.
           MOVE "??" TO B-STATUS.
           OPEN INPUT RB-FILE.
           DISPLAY "OPEN INPUT RB ABSENT STATUS " B-STATUS.
       P-CREATE.
           OPEN OUTPUT RA-FILE.
           DISPLAY "OPEN OUTPUT RA STATUS " A-STATUS.
           MOVE "REC-0001" TO RA-REC.
           WRITE RA-REC.
           MOVE "REC-0002" TO RA-REC.
           WRITE RA-REC.
           CLOSE RA-FILE.
       P-OPEN-TWICE.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN OUTPUT RA-FILE.
           DISPLAY "OPEN OUTPUT RA WHILE OPEN STATUS " A-STATUS.
           READ RA-FILE.
           DISPLAY "READ 1 " RA-REC " STATUS " A-STATUS.
           READ RA-FILE.
           DISPLAY "READ 2 " RA-REC " STATUS " A-STATUS.
       P-LOCKED.
           CLOSE RA-FILE WITH LOCK.
           DISPLAY "CLOSE WITH LOCK STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA LOCKED STATUS " A-STATUS.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE ON RA-FILE RAN " USE-COUNT-E " TIMES".
           EXIT PROGRAM.
       END PROGRAM W85C8.
