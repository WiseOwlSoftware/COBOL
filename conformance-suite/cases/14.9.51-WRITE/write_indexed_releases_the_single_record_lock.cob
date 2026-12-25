      *>--- conformance-case
      *> id: write_indexed_releases_the_single_record_lock
      *> rules: [GR-14.9.51.4-10, 2014-GR-14.9.47.3-8,
      *>    2002-GR-14.8.47.3-7]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR10 (§2014:14.9.47.3 GR8 and §2002:14.8.47.3
      *> GR7 the same): "If the locking mode of the write file
      *> connector is single record locking, any record lock associated
      *> with that file connector is released by the execution of the
      *> WRITE statement."
      *> The rule stands for all files; this one is indexed. The lock
      *> mode of LA is automatic with no ON MULTIPLE RECORDS phrase,
      *> single record locking (§2023:12.4.5.9.4 GR6). Its READ locks
      *> record A, and LB is refused it, status 51. After LA has
      *> written record E, LB reads record A. Fails when the WRITE of
      *> an indexed file keeps the earlier lock.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRLOCKX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LA ASSIGN TO "wrlockx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS LA-K
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-LA.
           SELECT LB ASSIGN TO "wrlockx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS LB-K
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-LB.
       DATA DIVISION.
       FILE SECTION.
       FD  LA.
       01  LA-REC.
           05 LA-K PIC X.
           05 LA-V PIC X(4).
       FD  LB.
       01  LB-REC.
           05 LB-K PIC X.
           05 LB-V PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-LA PIC XX.
       01  FS-LB PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LA
           MOVE "AFIRS" TO LA-REC
           WRITE LA-REC
           CLOSE LA
           OPEN I-O LA
           OPEN I-O LB
           DISPLAY "OPEN " FS-LA " " FS-LB
           MOVE "A" TO LA-K
           READ LA
           DISPLAY "LA " LA-REC " " FS-LA
           MOVE "A" TO LB-K
           READ LB
           DISPLAY "LB BEFORE THE WRITE " FS-LB
           MOVE "EFIVE" TO LA-REC
           WRITE LA-REC
           DISPLAY "WRITE " FS-LA
           MOVE "A" TO LB-REC
           READ LB
           DISPLAY "LB AFTER THE WRITE " LB-REC " " FS-LB
           CLOSE LA LB
           STOP RUN.
