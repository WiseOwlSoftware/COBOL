      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-15
      *> rules: [GR-14.9.51.4-16, 2002-GR-14.8.47.3-15, 2014-GR-14.9.47.3-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR15: "for the case where resources needed to
      *> write a record are locked by another run unit"
      *> (§2014:14.9.47.3 GR16 likewise). WiseOwl
      *> COBOL's choice: a WRITE waits for the time or the number of
      *> tries of the phrase and then sets status 51; the test
      *> AWriteRetry_WaitsForTheOtherRunUnitsRecord_AndIsStatus51WhenItOutlasts
      *> shows it with two run units, which one program cannot start.
      *> Here no other run unit holds a lock, and the WRITE with RETRY
      *> is successful at once. Both rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
      *> §2023:14.9.51.4 GR16 has the same words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRRETRY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "WRRETRY.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SF
           MOVE "FIRST" TO SF-REC
           WRITE SF-REC RETRY 3 TIMES
           DISPLAY "WRITE " WS-ST
           CLOSE SF
           OPEN INPUT SF
           READ SF
           DISPLAY "READ " WS-ST " " SF-REC
           CLOSE SF
           STOP RUN.
