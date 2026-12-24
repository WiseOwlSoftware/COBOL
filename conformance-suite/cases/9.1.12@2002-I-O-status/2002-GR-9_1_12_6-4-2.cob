      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-4-2
      *> rules: [2002-GR-9.1.12.6-4, 2014-GR-9.1.12.6-4]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR4 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.6 GR4 b): REWRITE to a sequential file with a record not
      *> the size of the record replaced -> 44; a same-size REWRITE -> 00.
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr91264.dat"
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
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE ALL "A" TO F-REC
           MOVE 7 TO WS-LEN
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           MOVE ALL "B" TO F-REC
           MOVE 9 TO WS-LEN
           REWRITE F-REC
           DISPLAY "DIFF=" WS-FS
           CLOSE F
           OPEN I-O F
           READ F
           MOVE ALL "C" TO F-REC
           MOVE 7 TO WS-LEN
           REWRITE F-REC
           DISPLAY "SAME=" WS-FS
           CLOSE F
           STOP RUN.
