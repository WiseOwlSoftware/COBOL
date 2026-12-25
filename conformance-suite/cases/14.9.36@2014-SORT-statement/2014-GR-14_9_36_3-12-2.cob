      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-12-2
      *> rules: [2014-GR-14.9.36.3-12, 2002-GR-14.8.36.3-11,
      *>    GR-14.9.40.4-12]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR12 b) (§2002:14.8.36.3 GR11 b),
      *> §2023:14.9.40.4 GR12 b)): "Each record is obtained as if a READ
      *> statement with the NEXT phrase, the IGNORING LOCK phrase, and
      *> the AT END phrase had been executed."
      *> LK holds the first record locked. A READ of it through another
      *> file connector, P, meets the lock: status 51. The SORT reads it
      *> through U all the same, and returns both records.
      *> Fails if the implicit READ honors the lock.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR12L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "GR12LW.TMP".
           SELECT LK ASSIGN TO "GR12L.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS S1.
           SELECT P ASSIGN TO "GR12L.DAT"
               ORGANIZATION IS RELATIVE
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS S2.
           SELECT U ASSIGN TO "GR12L.DAT"
               ORGANIZATION IS RELATIVE
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9.
       FD LK.
       01 LR PIC 9.
       FD P.
       01 PR PIC 9.
       FD U.
       01 UR PIC 9.
       WORKING-STORAGE SECTION.
       01 RK PIC 9.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT LK
           MOVE 1 TO RK
           MOVE 2 TO LR
           WRITE LR
           MOVE 2 TO RK
           MOVE 1 TO LR
           WRITE LR
           CLOSE LK
           OPEN INPUT LK
           MOVE 1 TO RK
           READ LK WITH LOCK
           DISPLAY "LOCK=" S1
           OPEN INPUT P
           READ P
           DISPLAY "PEER=" S2
           CLOSE P
           SORT SW ON ASCENDING KEY SK
               USING U
               OUTPUT PROCEDURE IS SHOW
           DISPLAY "U=" S3
           CLOSE LK
           STOP RUN.
       SHOW SECTION.
       SHOW-P.
           PERFORM 2 TIMES
               RETURN SW
                   AT END DISPLAY "NO RECORD"
                   NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
