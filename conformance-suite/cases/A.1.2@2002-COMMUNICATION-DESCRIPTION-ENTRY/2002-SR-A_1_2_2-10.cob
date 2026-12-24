      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-10
      *> rules: [2002-SR-A.1.2.2-10]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR10: "Data-name-1, data-name-2, data-name-3,
      *> data-name-4, and data-name-5 shall be unique within a CD
      *> entry." The legal side: the five data-names of an output CD
      *> are different, and each keeps the value moved to it. A
      *> compiler that gives two of them the same storage prints
      *> another line. The test 2002-SR-A_1_2_2-10-2 holds the refusal:
      *> one data-name in two clauses of the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDUNIQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-CNT PIC Z(3)9.
       01 ED-LEN PIC Z(3)9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-CNT
           MOVE 25 TO TXT-LEN
           MOVE "00" TO STAT-KEY
           MOVE "0" TO ERR-KEY
           MOVE "TERM1" TO SYM-DEST
           MOVE DEST-CNT TO ED-CNT
           MOVE TXT-LEN TO ED-LEN
           DISPLAY "[" ED-CNT "]"
           DISPLAY "[" ED-LEN "]"
           DISPLAY STAT-KEY
           DISPLAY ERR-KEY
           DISPLAY "[" SYM-DEST "]"
           STOP RUN.
