      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-4
      *> rules: [2002-GR-9.1.12.6-4, 2014-GR-9.1.12.6-4]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.6 GR4 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
      *> GR4a: records of 5 to 10 characters are allowed. A WRITE of 3
      *> and one of 11, and a REWRITE of 3 and one of 11, each
      *> after a successful READ, get 44; a WRITE of 10 gets 00.
      *> GR4b alone, a REWRITE of another allowed length, is in
      *> 2002-GR-9_1_12_6-4-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T44.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "T44.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-LEN PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           DISPLAY WS-FS
           MOVE ALL "A" TO F-REC
           MOVE 3 TO WS-LEN
           WRITE F-REC
           DISPLAY "WRITE 3 " WS-FS
           MOVE 11 TO WS-LEN
           WRITE F-REC
           DISPLAY "WRITE 11 " WS-FS
           MOVE 10 TO WS-LEN
           WRITE F-REC
           DISPLAY "WRITE 10 " WS-FS
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           MOVE 3 TO WS-LEN
           REWRITE F-REC
           DISPLAY "REWRITE 3 " WS-FS
           READ F
           DISPLAY "READ " WS-FS
           MOVE 11 TO WS-LEN
           REWRITE F-REC
           DISPLAY "REWRITE 11 " WS-FS
           CLOSE F
           STOP RUN.
