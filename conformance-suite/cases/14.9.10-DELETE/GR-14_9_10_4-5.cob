      *>--- conformance-case
      *> id: GR-14_9_10_4-5
      *> rules: [GR-14.9.10.4-5, GR-9.1.7.4-p1, GR-9.1.7.4-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR5: after a successful DELETE RECORD the
      *> record "can no longer be accessed". Record 0001 is not found
      *> by its prime key nor by its alternate key, and a sequential
      *> READ from the start gives record 0002. Fails if the entry of
      *> one of the two keys is left.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "DELTST.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               ALTERNATE RECORD KEY IS IDATA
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
           MOVE "FIRST" TO IDATA
           READ IFILE KEY IS IDATA
               INVALID KEY DISPLAY "FIRST NOT FOUND"
               NOT INVALID KEY DISPLAY "FIRST FOUND"
           END-READ
           MOVE "SECOND" TO IDATA
           READ IFILE KEY IS IDATA
               INVALID KEY DISPLAY "SECOND NOT FOUND"
               NOT INVALID KEY DISPLAY IKEY " BY ALTERNATE KEY"
           END-READ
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
