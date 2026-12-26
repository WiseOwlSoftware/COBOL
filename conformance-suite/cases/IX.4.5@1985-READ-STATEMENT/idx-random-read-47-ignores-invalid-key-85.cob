      *>--- conformance-case
      *> id: idx-random-read-47-ignores-invalid-key-85
      *> rules: [1985-GR-IX.4.5.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.4 GR11: "If neither an at end nor an invalid key
      *> condition occurs during the execution of a READ statement, the
      *> AT END phrase or the INVALID KEY phrase is ignored, if
      *> specified", and by its item b an exception condition of
      *> another kind goes to the USE procedure of the file.
      *> The random READ of the open file finds K1: status 00 and the
      *> NOT INVALID KEY phrase. The same READ of the closed file has
      *> status 47 (§1985:IX.1.3.4 GRL2.5f), which is no invalid key
      *> condition: the USE procedure runs, and neither phrase. It ends
      *> the run unit, so nothing depends on what the implementor does
      *> after a critical status.
      *> Fails if each unsuccessful random READ goes to the INVALID KEY
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXRD47IK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IXRD47IK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY  PIC X(2).
           05  IX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IXF.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "K1ONE" TO IX-REC.
           WRITE IX-REC.
           CLOSE IXF.
           OPEN INPUT IXF.
           MOVE "K1" TO IX-KEY.
           READ IXF
               INVALID KEY DISPLAY "INVALID KEY " WS-STAT
               NOT INVALID KEY DISPLAY "FOUND " IX-DATA " " WS-STAT
           END-READ.
           CLOSE IXF.
           READ IXF
               INVALID KEY DISPLAY "INVALID KEY " WS-STAT
               NOT INVALID KEY DISPLAY "FOUND " WS-STAT
           END-READ.
           STOP RUN.
