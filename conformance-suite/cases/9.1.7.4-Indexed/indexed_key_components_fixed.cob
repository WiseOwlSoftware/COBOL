      *>--- conformance-case
      *> id: indexed_key_components_fixed
      *> rules: [GR-9.1.7.4-p4]
      *> accept: {from: 2023}
      *> requires: [A.3-40]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: which fixed file attributes OPEN validates is the
      *> implementor's (§2023:14.9.27.4 GR10).
      *> ISO/IEC 1989:2023 §2023:9.1.7.4 p4 (GR-9.1.7.4-p4): "Both the
      *> prime record and any alternate record keys are made up from one
      *> or more portions of the record area associated with the file."
      *> The file is created with a key of two components. ONE-PART,
      *> SWAPPED and MOVED open it describing another number, order or
      *> position of components and get 39; SAME repeats the description
      *> and gets 00. A compiler that recorded only the key length would
      *> open all of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYPORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "keyport.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS A-KEY SOURCE IS A-P1 A-P2
               FILE STATUS IS ST.
           SELECT B ASSIGN TO "keyport.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS B-KEY
               FILE STATUS IS ST.
           SELECT C ASSIGN TO "keyport.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS C-KEY SOURCE IS C-P2 C-P1
               FILE STATUS IS ST.
           SELECT D ASSIGN TO "keyport.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS D-KEY SOURCE IS D-P1 D-P2
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 A-REC.
          05 A-P1 PIC XX.
          05 A-P2 PIC XX.
          05 FILLER PIC X(4).
       FD B.
       01 B-REC.
          05 B-KEY PIC X(4).
          05 FILLER PIC X(4).
       FD C.
       01 C-REC.
          05 C-P1 PIC XX.
          05 C-P2 PIC XX.
          05 FILLER PIC X(4).
       FD D.
       01 D-REC.
          05 D-P1 PIC XX.
          05 FILLER PIC XX.
          05 D-P2 PIC XX.
          05 FILLER PIC XX.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT A
           MOVE "AABBdata" TO A-REC
           WRITE A-REC
           DISPLAY "W=" ST
           CLOSE A
           OPEN INPUT B
           DISPLAY "ONE-PART=" ST
           OPEN INPUT C
           DISPLAY "SWAPPED=" ST
           OPEN INPUT D
           DISPLAY "MOVED=" ST
           OPEN INPUT A
           DISPLAY "SAME=" ST
           CLOSE A
           STOP RUN.
