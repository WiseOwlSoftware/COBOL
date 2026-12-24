      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-12-3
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
      *> 2014:14.9.36.3 GR12 a): a nonfatal exception of the implicit
      *> OPEN and no applicable USE procedure: the SORT continues as if
      *> the exception did not exist, so the READ replaces status 61.
      *> An absent OPTIONAL file is skipped, the next file is sorted.
      *> portable: unverified (runs past a critical I-O status)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR12U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT H ASSIGN TO "U.DAT" SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS S1.
           SELECT U ASSIGN TO "U.DAT" SHARING WITH NO OTHER
               FILE STATUS S2.
           SELECT OPTIONAL ABS1 ASSIGN TO "ABSENT.DAT"
               FILE STATUS S3.
           SELECT K ASSIGN TO "K.DAT" FILE STATUS S4.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       FD H.
       01 HR PIC X.
       FD U.
       01 UR PIC X.
       FD ABS1.
       01 AR PIC X.
       FD K.
       01 KR PIC X.
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       01 S4 PIC XX.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT H. MOVE "B" TO HR. WRITE HR. CLOSE H.
           OPEN OUTPUT K. MOVE "K" TO KR. WRITE KR. CLOSE K.
           OPEN INPUT H.
           SORT SW ASCENDING KEY SR USING U OUTPUT PROCEDURE SHOW.
           IF S2 = "61" DISPLAY "STOPPED AT OPEN"
           ELSE DISPLAY "WENT ON PAST OPEN" END-IF.
           CLOSE H.
           SORT SW ASCENDING KEY SR USING ABS1 K
               OUTPUT PROCEDURE SHOW.
           STOP RUN.
       SHOW.
           DISPLAY "OUT-P".
           MOVE "N" TO E.
           PERFORM UNTIL E = "Y"
             RETURN SW AT END MOVE "Y" TO E
             NOT AT END DISPLAY SR
             END-RETURN
           END-PERFORM.
