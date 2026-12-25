      *>--- conformance-case
      *> id: pb5125_relative_write_key_range
      *> rules: [GR-14.9.51.4-29, 2014-DOC-A.1-98, 2014-GR-14.9.47.3-14,
      *>    2014-GR-14.9.47.3-26]
      *> accept: {from: 2014}
      *> requires: [A.3-32, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB5125 - a random or dynamic WRITE of a relative file whose key is outside the file's boundaries, from 2014:
      *> I-O status 34, a permanent error, so neither the INVALID KEY nor the NOT INVALID KEY phrase runs.
      *>
      *> §2023:14.9.51.4 GR29b (cite.py --check): "If the relative key data item contains a value that is less than 1 or
      *> greater than the highest relative record number permitted for the file, the execution of the WRITE statement is
      *> unsuccessful, and the I O status for the write file connector is set to '34'." The 2014 text carries the same
      *> sentence (§2014:14.9.47.3 GR26b. The earlier editions answer 24
      *> and the invalid key condition for the same attempt: see pb5125_relative_write_key_range_pre2014.
      *>
      *> K3 is inside the range: 00, NOT INVALID KEY.  ZERO is below 1
      *> (the highest number is implementor-defined, A.1, so no key
      *> above it is tried): 34, and BR stays NONE.  The record area is
      *> unaffected (GR15).  The permanent error stays in effect until the CLOSE (§2023:9.1.13.1), which completes normally
      *> and ends it.  Neither key is released: the READ walk finds record 3 and then the at-end 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5125B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "pb5125b.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RV.
       01  RVR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(10).
       01  BR PIC X(7).
       01  RK-E PIC ZZZZZZZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RV.
       IO-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       IO-MAIN SECTION.
       MAIN.
           OPEN OUTPUT RV.
           MOVE 3 TO RK.
           MOVE "THRE" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "K3=" FS " " BR.
           CLOSE RV.
           DISPLAY "CLOSE1=" FS.
           OPEN I-O RV.
           MOVE 0 TO RK.
           MOVE "ZERO" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "ZERO=" FS " " BR " " RVR.
           CLOSE RV.
           DISPLAY "CLOSE2=" FS.
           OPEN INPUT RV.
           MOVE SPACES TO RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ1 AT END".
           MOVE RK TO RK-E
           DISPLAY "READ1=" FS " " RK-E " " RVR.
           READ RV NEXT RECORD AT END DISPLAY "READ2 AT END".
           DISPLAY "READ2=" FS.
           CLOSE RV.
           STOP RUN.
