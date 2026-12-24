      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-27-2
      *> rules: [2002-GR-A.1.2.3-27]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR27 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR27.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       01  IO-TIME-E PIC ZZZZZZZ9.
       COMMUNICATION SECTION.
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""terminals"":[{""name"":""T1"",""enabled"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "true,""messages"":[{""segments"":[""HELLO""],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """date"":""851231"",""time"":""23595999""}]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "T1" TO IO-TERM.
           MOVE ZERO TO IO-TIME.
           MOVE SPACES TO BUF.
           RECEIVE CIO MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA".
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "RECEIVE " IO-STAT " " IO-TIME-E.
           MOVE 11111111 TO IO-TIME.
           MOVE 5 TO IO-LEN.
           SEND CIO FROM BUF WITH EMI.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "SEND    " IO-STAT " " IO-TIME-E.
           SEND CIO FROM BUF.
           PURGE CIO.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "PURGE   " IO-STAT " " IO-TIME-E.
           DISABLE I-O TERMINAL CIO.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "DISABLE " IO-STAT " " IO-TIME-E.
           ENABLE I-O TERMINAL CIO.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "ENABLE  " IO-STAT " " IO-TIME-E.
           STOP RUN.
