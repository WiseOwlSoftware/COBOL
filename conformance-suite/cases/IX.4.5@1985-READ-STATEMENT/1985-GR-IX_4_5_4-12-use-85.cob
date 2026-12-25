      *>--- conformance-case
      *> id: 1985-GR-IX_4_5_4-12-use-85
      *> rules: [1985-GR-IX.4.5.4-12, 1985-GR-IX.4.5.4-3,
      *>     1985-GR-IX.1.3.4-L2.5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.4 GR12: "the file position indicator is set to
      *> indicate that no valid next record has been established"
      *> §1985:IX.4.5.4 GR3: "The execution of the READ statement
      *> causes the value of the I-O status associated with file-name-1
      *> to be updated." Each READ sets the I-O status (00, then 23 for
      *> the missing key). After that unsuccessful READ no valid next
      *> record is established, so a sequential READ ends with status
      *> 46 (§1985:IX.1.3.4 GRL2.5e). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688816.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "IXREAD.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS       PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-FILE.
       IX-ERR-PARA.
           DISPLAY "USE PROCEDURE, STATUS " WS-FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001FIRST" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID KEY".
           MOVE "0003THIRD" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W3 INVALID KEY".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE NEXT AT END DISPLAY "N1 AT END".
           DISPLAY "READ NEXT " IX-KEY " " WS-FS.
           MOVE "0002" TO IX-KEY.
           READ IX-FILE
               INVALID KEY DISPLAY "READ 0002 INVALID KEY " WS-FS.
           READ IX-FILE NEXT
               AT END DISPLAY "N2 AT END " WS-FS
               NOT AT END DISPLAY "N2 READ " IX-KEY " " WS-FS.
           STOP RUN.
