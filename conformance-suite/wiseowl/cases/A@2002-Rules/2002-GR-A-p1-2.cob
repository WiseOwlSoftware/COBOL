      *>--- conformance-case
      *> id: 2002-GR-A-p1-2
      *> rules: [2002-GR-A-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A: "It provides the ability to communicate through a
      *> message control system (MCS) with communication devices".
      *> Which queues and destinations exist is the implementor's;
      *> WiseOwl COBOL's message control system reads them from
      *> mcs.json (docs/conformance/3.3/index.md), which the program
      *> writes first. The queue Q1 holds two messages, and ACCEPT
      *> MESSAGE COUNT returns the count with status 00. The row is
      *> ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  CIN-CNT-E PIC ZZZZZ9.
       01  IN-CNT-E PIC ZZZZZ9.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       01  CIN-REC.
           02  CIN-QUEUES.
               03  CIN-Q       PIC X(12).
               03  CIN-SUBS.
                   04  CIN-SUB PIC X(12) OCCURS 3 TIMES.
           02  FILLER          PIC X(30).
           02  CIN-TAIL.
               03  CIN-END     PIC X.
               03  CIN-ST      PIC XX.
               03  CIN-CNT     PIC 9(6).
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """messages"":[""ONE"",""TWO""]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE SPACES TO CIN-QUEUES.
           MOVE "Q1" TO CIN-Q.
           MOVE "XX" TO IN-STAT.
           ACCEPT CIN MESSAGE COUNT.
           MOVE CIN-CNT TO CIN-CNT-E
           DISPLAY "REC " CIN-ST " " CIN-CNT-E.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "CD  " IN-STAT " " IN-CNT-E.
           STOP RUN.
