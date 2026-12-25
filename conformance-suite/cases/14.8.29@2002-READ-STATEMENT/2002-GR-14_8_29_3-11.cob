      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-11
      *> rules: [GR-14.9.30.4-12, 2002-GR-14.8.29.3-11,
      *>    2002-SR-8.10-T1.21, FMT-14.9.30.2, SR-8.10-T2.10]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR12 is the same rule in 2023. Fails if the
      *> READ with IGNORING LOCK has status 51 or no record.
      *> §2002:14.8.29.3 GR11: "If the IGNORING LOCK phrase is
      *> specified on the READ statement, the requested record is
      *> made available, even if it is locked." LA reads record 1
      *> WITH LOCK. A READ of it through LB finds it locked, status
      *> 51 (§2002:9.1.12), and gives no record; the same READ with
      *> IGNORING LOCK gives it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LA ASSIGN TO "rdign.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KA
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-LA.
           SELECT LB ASSIGN TO "rdign.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-LB.
       DATA DIVISION.
       FILE SECTION.
       FD LA.
       01 LA-REC PIC X(4).
       FD LB.
       01 LB-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 KA PIC 9(4).
       01 KB PIC 9(4).
       01 FS-LA PIC XX.
       01 FS-LB PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LA
           MOVE 1 TO KA
           MOVE "ONE" TO LA-REC
           WRITE LA-REC
           CLOSE LA
           OPEN I-O LA
           OPEN I-O LB
           DISPLAY "OPEN " FS-LA " " FS-LB
           MOVE 1 TO KA
           MOVE 1 TO KB
           READ LA WITH LOCK
           DISPLAY "LA " LA-REC " " FS-LA
           MOVE SPACES TO LB-REC
           READ LB
           DISPLAY "LB LOCKED " FS-LB
           READ LB IGNORING LOCK
           DISPLAY "LB IGNORING " LB-REC " " FS-LB
           CLOSE LA LB
           STOP RUN.
