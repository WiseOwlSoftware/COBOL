      *>--- conformance-case
      *> id: GR-14_9_10_4-5
      *> rules: [GR-14.9.10.4-5, GR-9.1.7.4-p1, GR-9.1.7.4-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR5 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "DELTST.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "0001" TO IKEY
           MOVE "FIRST" TO IDATA
           WRITE IREC
           MOVE "0002" TO IKEY
           MOVE "SECOND" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN I-O IFILE
           MOVE "0001" TO IKEY
           DELETE IFILE RECORD
               INVALID KEY DISPLAY "DELETE FAILED"
               NOT INVALID KEY DISPLAY "DELETED"
           END-DELETE
           MOVE "0001" TO IKEY
           READ IFILE
               INVALID KEY DISPLAY "0001 NOT FOUND"
               NOT INVALID KEY DISPLAY "0001 FOUND"
           END-READ
           DISPLAY FS
           MOVE LOW-VALUES TO IKEY
           START IFILE KEY IS NOT LESS THAN IKEY
               INVALID KEY DISPLAY "START FAILED"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY IKEY "-" IDATA
           END-READ
           CLOSE IFILE
           STOP RUN.
