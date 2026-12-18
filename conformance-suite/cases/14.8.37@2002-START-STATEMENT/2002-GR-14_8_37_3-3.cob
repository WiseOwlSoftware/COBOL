      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-3
      *> rules: [2002-GR-14.8.37.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.3 GR3 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * START DOES NOT DETECT A RECORD LOCK HELD BY ANOTHER CONNECTOR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLOCK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STFILE2"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F1-KEY
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "STFILE2"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F2-KEY
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05 F1-KEY  PIC X.
           05 F1-DATA PIC X.
       FD  F2.
       01  F2-REC.
           05 F2-KEY  PIC X.
           05 F2-DATA PIC X.
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A1" TO F1-REC
           WRITE F1-REC
           MOVE "B2" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE "B" TO F1-KEY
           READ F1 WITH LOCK
           DISPLAY "READ " FS1
           MOVE "B" TO F2-KEY
           START F2 KEY IS EQUAL TO F2-KEY
           DISPLAY "START " FS2
           CLOSE F2
           CLOSE F1
           STOP RUN.
