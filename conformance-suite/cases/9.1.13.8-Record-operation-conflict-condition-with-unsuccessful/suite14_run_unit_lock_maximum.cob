      *>--- conformance-case
      *> id: suite14_run_unit_lock_maximum
      *> rules: [GR-9.1.13.8-3, 2014-GR-9.1.12.7-3,
      *>    2014-GR-12.4.4.8.3-7]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2002:9.1.15, NOTE).
      *> The I-O status 53 says that the run unit holds the maximum
      *> number of record locks the implementation allows (§2014:9.1.12.7
      *> GR3, §2023:9.1.13.8 GR3). The maximum is the implementor's, so
      *> the READ of record 256, which no connector has locked, is
      *> granted (00) or refused with 53, and with no other status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RULM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEEDF ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT C01 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K01
               FILE STATUS IS S01
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C02 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K02
               FILE STATUS IS S02
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C03 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K03
               FILE STATUS IS S03
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C04 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K04
               FILE STATUS IS S04
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C05 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K05
               FILE STATUS IS S05
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C06 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K06
               FILE STATUS IS S06
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C07 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K07
               FILE STATUS IS S07
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C08 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K08
               FILE STATUS IS S08
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C09 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K09
               FILE STATUS IS S09
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C10 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K10
               FILE STATUS IS S10
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C11 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K11
               FILE STATUS IS S11
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C12 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K12
               FILE STATUS IS S12
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C13 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K13
               FILE STATUS IS S13
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C14 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K14
               FILE STATUS IS S14
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C15 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K15
               FILE STATUS IS S15
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C16 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K16
               FILE STATUS IS S16
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C17 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K17
               FILE STATUS IS S17
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT C18 ASSIGN TO "S14RULM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K18
               FILE STATUS IS S18
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD SEEDF BLOCK CONTAINS 1 RECORDS.
       01 SEED-REC PIC X(4).
       FD C01 BLOCK CONTAINS 1 RECORDS.
       01 R01 PIC X(4).
       FD C02 BLOCK CONTAINS 1 RECORDS.
       01 R02 PIC X(4).
       FD C03 BLOCK CONTAINS 1 RECORDS.
       01 R03 PIC X(4).
       FD C04 BLOCK CONTAINS 1 RECORDS.
       01 R04 PIC X(4).
       FD C05 BLOCK CONTAINS 1 RECORDS.
       01 R05 PIC X(4).
       FD C06 BLOCK CONTAINS 1 RECORDS.
       01 R06 PIC X(4).
       FD C07 BLOCK CONTAINS 1 RECORDS.
       01 R07 PIC X(4).
       FD C08 BLOCK CONTAINS 1 RECORDS.
       01 R08 PIC X(4).
       FD C09 BLOCK CONTAINS 1 RECORDS.
       01 R09 PIC X(4).
       FD C10 BLOCK CONTAINS 1 RECORDS.
       01 R10 PIC X(4).
       FD C11 BLOCK CONTAINS 1 RECORDS.
       01 R11 PIC X(4).
       FD C12 BLOCK CONTAINS 1 RECORDS.
       01 R12 PIC X(4).
       FD C13 BLOCK CONTAINS 1 RECORDS.
       01 R13 PIC X(4).
       FD C14 BLOCK CONTAINS 1 RECORDS.
       01 R14 PIC X(4).
       FD C15 BLOCK CONTAINS 1 RECORDS.
       01 R15 PIC X(4).
       FD C16 BLOCK CONTAINS 1 RECORDS.
       01 R16 PIC X(4).
       FD C17 BLOCK CONTAINS 1 RECORDS.
       01 R17 PIC X(4).
       FD C18 BLOCK CONTAINS 1 RECORDS.
       01 R18 PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 N   PIC 9(4).
       01 J   PIC 9(4).
       01 GRANTED PIC 9(4) VALUE 0.
       01 K01 PIC 9(4).
       01 S01 PIC XX.
       01 K02 PIC 9(4).
       01 S02 PIC XX.
       01 K03 PIC 9(4).
       01 S03 PIC XX.
       01 K04 PIC 9(4).
       01 S04 PIC XX.
       01 K05 PIC 9(4).
       01 S05 PIC XX.
       01 K06 PIC 9(4).
       01 S06 PIC XX.
       01 K07 PIC 9(4).
       01 S07 PIC XX.
       01 K08 PIC 9(4).
       01 S08 PIC XX.
       01 K09 PIC 9(4).
       01 S09 PIC XX.
       01 K10 PIC 9(4).
       01 S10 PIC XX.
       01 K11 PIC 9(4).
       01 S11 PIC XX.
       01 K12 PIC 9(4).
       01 S12 PIC XX.
       01 K13 PIC 9(4).
       01 S13 PIC XX.
       01 K14 PIC 9(4).
       01 S14 PIC XX.
       01 K15 PIC 9(4).
       01 S15 PIC XX.
       01 K16 PIC 9(4).
       01 S16 PIC XX.
       01 K17 PIC 9(4).
       01 S17 PIC XX.
       01 K18 PIC 9(4).
       01 S18 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SEEDF.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 256
               MOVE N TO SEED-REC
               WRITE SEED-REC
           END-PERFORM.
           CLOSE SEEDF.
           OPEN I-O C01 C02 C03 C04 C05 C06 C07 C08 C09.
           OPEN I-O C10 C11 C12 C13 C14 C15 C16 C17 C18.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K01 = (1 - 1) * 15 + J
               READ C01 WITH LOCK
               IF S01 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K02 = (2 - 1) * 15 + J
               READ C02 WITH LOCK
               IF S02 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K03 = (3 - 1) * 15 + J
               READ C03 WITH LOCK
               IF S03 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K04 = (4 - 1) * 15 + J
               READ C04 WITH LOCK
               IF S04 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K05 = (5 - 1) * 15 + J
               READ C05 WITH LOCK
               IF S05 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K06 = (6 - 1) * 15 + J
               READ C06 WITH LOCK
               IF S06 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K07 = (7 - 1) * 15 + J
               READ C07 WITH LOCK
               IF S07 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K08 = (8 - 1) * 15 + J
               READ C08 WITH LOCK
               IF S08 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K09 = (9 - 1) * 15 + J
               READ C09 WITH LOCK
               IF S09 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K10 = (10 - 1) * 15 + J
               READ C10 WITH LOCK
               IF S10 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K11 = (11 - 1) * 15 + J
               READ C11 WITH LOCK
               IF S11 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K12 = (12 - 1) * 15 + J
               READ C12 WITH LOCK
               IF S12 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K13 = (13 - 1) * 15 + J
               READ C13 WITH LOCK
               IF S13 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K14 = (14 - 1) * 15 + J
               READ C14 WITH LOCK
               IF S14 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K15 = (15 - 1) * 15 + J
               READ C15 WITH LOCK
               IF S15 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K16 = (16 - 1) * 15 + J
               READ C16 WITH LOCK
               IF S16 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 15
               COMPUTE K17 = (17 - 1) * 15 + J
               READ C17 WITH LOCK
               IF S17 = "00" ADD 1 TO GRANTED END-IF
           END-PERFORM.
           IF GRANTED > 0
               DISPLAY "LOCKS GRANTED"
           END-IF.
           MOVE 256 TO K18.
           READ C18 WITH LOCK.
           IF S18 = "00" OR S18 = "53"
               DISPLAY "C18 00 OR 53"
           ELSE
               DISPLAY "C18 " S18
           END-IF.
           CLOSE C01 C02 C03 C04 C05 C06 C07 C08 C09.
           CLOSE C10 C11 C12 C13 C14 C15 C16 C17 C18.
           STOP RUN.
