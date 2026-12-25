      *>--- conformance-case
      *> id: l1c26_rewrite_relative_invalid_key-indexed-use-85
      *> rules: [1985-GR-IX.4.6.4-10, 1985-GR-IX.4.6.4-14,
      *>     1985-GR-IX.4.6.4-16]
      *> accept: [85, 2002]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.4 GR10: "Transfer of control following the
      *> successful or unsuccessful execution of the REWRITE operation
      *> depends on the presence or absence of the optional INVALID KEY
      *> and NOT INVALID KEY phrases in the REWRITE statement."
      *> §1985:IX.1.3.5 GR3: "If the INVALID KEY phrase is not
      *> specified in the input-output statement, a USE AFTER EXCEPTION
      *> procedure must be associated with the file connector and that
      *> procedure is executed" Arms: A the INVALID KEY arm ran, N the
      *> NOT INVALID KEY arm ran, - neither. A REWRITE of an absent key
      *> (an invalid key condition) takes INVALID KEY, or with that
      *> phrase missing runs the USE procedure; one that succeeds takes
      *> NOT INVALID KEY, else neither. No status is critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688818.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB688818.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST          PIC XX.
       01  DECL-CNT    PIC 9 VALUE 0.
       01  DECL-E      PIC X.
       01  ARM         PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IXF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IXF.
       IXF-ERR-P.
           ADD 1 TO DECL-CNT.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT IXF.
           MOVE "K001" TO IX-KEY.
           MOVE "AAAAAA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K002" TO IX-KEY.
           MOVE "BBBBBB" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W2 INVALID".
           CLOSE IXF.
           OPEN I-O IXF.
           MOVE "-" TO ARM.
           MOVE "K007" TO IX-KEY.
           MOVE "XXXXXX" TO IX-DATA.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
               NOT INVALID KEY MOVE "N" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C1 DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K001" TO IX-KEY.
           MOVE "CCCCCC" TO IX-DATA.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
               NOT INVALID KEY MOVE "N" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C2 ST=" ST " DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K009" TO IX-KEY.
           REWRITE IX-REC
               NOT INVALID KEY MOVE "N" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C3 DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K002" TO IX-KEY.
           MOVE "DDDDDD" TO IX-DATA.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C4 ST=" ST " DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K005" TO IX-KEY.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C5 DECL=" DECL-E " ARM=" ARM.
           MOVE "K001" TO IX-KEY.
           READ IXF.
           DISPLAY "R1 ST=" ST " " IX-REC.
           MOVE "K002" TO IX-KEY.
           READ IXF.
           DISPLAY "R2 ST=" ST " " IX-REC.
           CLOSE IXF.
           STOP RUN.
