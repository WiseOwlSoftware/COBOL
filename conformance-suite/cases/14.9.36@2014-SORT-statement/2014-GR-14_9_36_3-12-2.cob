      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-12-2
      *> rules: [2014-GR-14.9.36.3-12]
      *> accept: [2014]
      *> requires: [2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.3 GR12 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR12L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT LK ASSIGN TO "LK.DAT" ORGANIZATION RELATIVE
               ACCESS DYNAMIC RELATIVE KEY RK
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS S1.
           SELECT U ASSIGN TO "LK.DAT" ORGANIZATION RELATIVE
               FILE STATUS S2.
           SELECT RD2 ASSIGN TO "LK.DAT" ORGANIZATION RELATIVE
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS S3.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       FD LK.
       01 LR PIC X.
       FD U.
       01 UR PIC X.
       FD RD2.
       01 R2R PIC X.
       WORKING-STORAGE SECTION.
       01 RK PIC 9.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LK.
           MOVE 1 TO RK. MOVE "B" TO LR. WRITE LR.
           MOVE 2 TO RK. MOVE "A" TO LR. WRITE LR.
           CLOSE LK.
           OPEN INPUT LK.
           MOVE 1 TO RK.
           READ LK WITH LOCK.
           DISPLAY "LOCK=" S1.
           OPEN INPUT RD2.
           READ RD2 WITH LOCK.
           DISPLAY "PEER=" S3.
           CLOSE RD2.
           SORT SW ASCENDING KEY SR USING U OUTPUT PROCEDURE SHOW.
           DISPLAY "U=" S2.
           CLOSE LK.
           STOP RUN.
       SHOW.
           PERFORM 2 TIMES
               RETURN SW AT END DISPLAY "EOF" NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
