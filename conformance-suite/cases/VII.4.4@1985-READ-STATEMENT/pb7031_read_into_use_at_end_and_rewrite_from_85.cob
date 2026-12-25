      *>--- conformance-case
      *> id: pb7031_read_into_use_at_end_and_rewrite_from_85
      *> rules: [1985-SR-VII.4.4.3-1, 1985-SR-VII.4.4.3-2,
      *>     1985-SR-VII.4.5.3-1, 1985-SR-VII.4.6.3-1,
      *>     1985-SR-VII.4.7.3-1, 1985-GR-VII.4.7.4-3,
      *>     1985-GR-VII.4.7.4-4, 1985-GR-VII.4.4.4-7,
      *>    1985-FMT-VII.4.4.2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.4.3 SR1, SR2, §1985:VII.4.5.3 SR1,
      *> §1985:VII.4.6.3 SR1 and §1985:VII.4.7.3 SR1, the legal forms.
      *>   VII.4.6.3 SR1: the USE statement immediately follows the
      *>   section header in the declaratives, in a sentence by itself,
      *>   and procedural paragraphs follow it (S-ERR-1 and S-ERR-2).
      *>   VII.4.4.3 SR1: the READ INTO receiver WS-IN is not the record
      *>   area of S. VII.4.4.3 SR2: AT END may be omitted when a USE
      *>   AFTER STANDARD EXCEPTION procedure applies to S, as it does.
      *>   VII.4.5.3 SR1: the REWRITE FROM sender WS-NEW is not the
      *>   record area S-REC.
      *>   VII.4.7.3 SR1: the WRITE FROM sender WS-A is not the record
      *>   area S-REC. VII.4.7.4 GR3 and GR4: WRITE S-REC FROM WS-A is
      *>   a MOVE of WS-A to S-REC and then the WRITE, and WS-A still
      *>   holds its data afterwards.
      *> The file is written from WS-A (AAAA, then BBBB through WS-A
      *> again) and then holds AAAA and BBBB. Opened I-O: read AAAA with an AT
      *> END phrase, REWRITE it FROM WS-NEW (NEWA), read BBBB with no AT
      *> END phrase (the USE procedure applies), then read again with no
      *> AT END phrase: the at end condition (status 10) with no AT END
      *> phrase runs the USE procedure and "Return from that procedure
      *> is to the next executable statement following the end of the
      *> READ statement" (§1985:VII.4.4.4 GR10c). The file is then read
      *> back to show NEWA replaced AAAA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb7031i.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  S-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  S-ST PIC XX.
       01  WS-IN PIC X(4).
       01  WS-NEW PIC X(4) VALUE "NEWA".
       01  WS-A PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       S-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " S-ST.
       S-ERR-2.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT S.
           MOVE "AAAA" TO WS-A.
           WRITE S-REC FROM WS-A.
           DISPLAY "FROM 1 " WS-A.
           MOVE "BBBB" TO WS-A.
           WRITE S-REC FROM WS-A.
           DISPLAY "FROM 2 " WS-A.
           CLOSE S.
           OPEN I-O S.
           READ S INTO WS-IN
               AT END DISPLAY "EARLY END"
           END-READ.
           DISPLAY "READ 1 " WS-IN " " S-ST.
           REWRITE S-REC FROM WS-NEW.
           DISPLAY "REWRITE " S-ST " " WS-NEW.
           READ S INTO WS-IN.
           DISPLAY "READ 2 " WS-IN " " S-ST.
           READ S INTO WS-IN.
           DISPLAY "READ 3 " S-ST.
           CLOSE S.
           OPEN INPUT S.
           READ S INTO WS-IN.
           DISPLAY "AGAIN 1 " WS-IN.
           READ S INTO WS-IN.
           DISPLAY "AGAIN 2 " WS-IN.
           CLOSE S.
           STOP RUN.
