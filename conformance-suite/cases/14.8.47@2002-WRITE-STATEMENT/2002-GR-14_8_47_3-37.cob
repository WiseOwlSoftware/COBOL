      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-37
      *> rules: [2002-GR-14.8.47.3-37]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR37 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRALT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "WRALT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY  PIC X(2).
           05 IX-ALT  PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "K1A1" TO IX-REC
           WRITE IX-REC
               INVALID KEY DISPLAY "W1 INVALID " FS
               NOT INVALID KEY DISPLAY "W1 OK " FS
           END-WRITE
           MOVE "K2A1" TO IX-REC
           WRITE IX-REC
               INVALID KEY DISPLAY "W2 INVALID " FS
               NOT INVALID KEY DISPLAY "W2 OK " FS
           END-WRITE
           MOVE "K3A3" TO IX-REC
           WRITE IX-REC
               INVALID KEY DISPLAY "W3 INVALID " FS
               NOT INVALID KEY DISPLAY "W3 OK " FS
           END-WRITE
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "K2" TO IX-KEY
           READ IXF KEY IS IX-KEY
               INVALID KEY DISPLAY "R2 INVALID " FS
               NOT INVALID KEY DISPLAY "R2 OK " FS
           END-READ
           CLOSE IXF
           STOP RUN.
