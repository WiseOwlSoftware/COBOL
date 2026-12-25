      *>--- conformance-case
      *> id: suite14_indexed_delete_by_key
      *> rules: [GR-14.9.10.4-3, 2014-GR-14.9.9.3-3, 2002-GR-14.8.9.3-3,
      *>    1985-GR-IX.4.3.4-3, 2002-GR-14.8.9.3-2,
      *>    2002-SR-12.3.4.4.2-2, 2014-SR-12.4.4.4.2-2,
      *>    SR-12.4.5.5.2-2]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2014:14.9.9.3 GR3: "If the file is indexed and the access
      *> mode is random or dynamic, the mass storage control system
      *> logically removes from the physical file the record identified
      *> by the content of the prime record key data item associated
      *> with file-name-1. If the physical file does not contain the
      *> record specified by the key, the invalid key condition
      *> exists."
      *> FA (random access) and FB (dynamic access) are two files with
      *> the records 10, 20 and 30. In each the record 20 is deleted
      *> with no READ before it, while the rest of the record area
      *> holds the data of record 30, which must not matter. The key 25
      *> is in neither file: the INVALID KEY phrase is executed, with
      *> I-O status 23. Then the keys are read: 20 is gone, 10 and 30
      *> are there. A second DELETE of 20 is an invalid key as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DELKY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "s14delfa.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS FA-KEY
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "s14delfb.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FB-KEY
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC.
           05  FA-KEY PIC X(2).
           05  FA-DAT PIC X(4).
       FD  FB.
       01  FB-REC.
           05  FB-KEY PIC X(2).
           05  FB-DAT PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-A PIC X(2).
       01  ST-B PIC X(2).
       01  W-KEY PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA FB.
           MOVE "10AAAA" TO FA-REC.
           PERFORM WRITE-P.
           MOVE "20BBBB" TO FA-REC.
           PERFORM WRITE-P.
           MOVE "30CCCC" TO FA-REC.
           PERFORM WRITE-P.
           CLOSE FA FB.
           OPEN I-O FA FB.
           MOVE "20" TO W-KEY.
           PERFORM DELETE-P.
           MOVE "25" TO W-KEY.
           PERFORM DELETE-P.
           MOVE "20" TO W-KEY.
           PERFORM DELETE-P.
           MOVE "10" TO W-KEY.
           PERFORM READ-P.
           MOVE "20" TO W-KEY.
           PERFORM READ-P.
           MOVE "30" TO W-KEY.
           PERFORM READ-P.
           CLOSE FA FB.
           STOP RUN.
       WRITE-P.
           MOVE FA-REC TO FB-REC.
           WRITE FA-REC INVALID KEY DISPLAY "FA ?".
           WRITE FB-REC INVALID KEY DISPLAY "FB ?".
       DELETE-P.
           MOVE "30CCCC" TO FA-REC.
           MOVE "30CCCC" TO FB-REC.
           MOVE W-KEY TO FA-KEY.
           MOVE W-KEY TO FB-KEY.
           DELETE FA RECORD
               INVALID KEY DISPLAY "FA NO " W-KEY.
           DELETE FB RECORD
               INVALID KEY DISPLAY "FB NO " W-KEY.
           DISPLAY "DELETE " W-KEY " " ST-A " " ST-B.
       READ-P.
           MOVE W-KEY TO FA-KEY.
           MOVE W-KEY TO FB-KEY.
           MOVE "????" TO FA-DAT.
           MOVE "????" TO FB-DAT.
           READ FA INVALID KEY MOVE "GONE" TO FA-DAT.
           READ FB INVALID KEY MOVE "GONE" TO FB-DAT.
           DISPLAY "READ " W-KEY " " FA-DAT " " FB-DAT.
