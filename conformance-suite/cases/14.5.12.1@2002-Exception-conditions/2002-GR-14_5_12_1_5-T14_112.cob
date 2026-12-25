      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_112
      *> rules: [2002-GR-14.5.12.1.5-T14.112,
      *>    2014-GR-14.6.12.1.5-T14.123, GR-14.6.13.1.6-T13.148]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14: EC-SORT-MERGE-SEQUENCE | Fatal |
      *> Sequence error on MERGE USING file. IN1 holds 2 then 1 and
      *> the MERGE is on an ascending key, so with checking enabled
      *> that condition is raised and its USE procedure runs; the
      *> procedure ends the run unit. A compiler that merges the
      *> unordered file prints END.
       >>TURN EC-SORT-MERGE-SEQUENCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1.DAT" ORGANIZATION SEQUENTIAL.
           SELECT IN2 ASSIGN TO "IN2.DAT" ORGANIZATION SEQUENTIAL.
           SELECT OUT1 ASSIGN TO "OUT1.DAT" ORGANIZATION SEQUENTIAL.
           SELECT MW ASSIGN TO "MW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X.
       FD  IN2.
       01  IN2-REC PIC X.
       FD  OUT1.
       01  OUT1-REC PIC X.
       SD  MW.
       01  MW-REC.
           05  MW-KEY PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SEQ-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       SEQ-ERR-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "2" TO IN1-REC
           WRITE IN1-REC
           MOVE "1" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "3" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           DISPLAY "START"
           MERGE MW ON ASCENDING KEY MW-KEY
               USING IN1 IN2 GIVING OUT1
           DISPLAY "END"
           STOP RUN.
