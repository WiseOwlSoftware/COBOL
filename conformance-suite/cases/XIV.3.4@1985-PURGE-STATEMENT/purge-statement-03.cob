      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_3_4_4-3
      *> rules: [1985-GR-XIV.3.4.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.4.4 GR3 (THE PURGE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.4.4 general rule 3: PURGE updates the status
      * key and the error key of the output CD's area.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PURGR3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 3 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""destinations"":[{""name"":""D1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """enabled"":true}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE 5 TO OUT-LEN.
           SEND COUT FROM MSG.
           MOVE "XX" TO OUT-STAT.
           PURGE COUT.
           DISPLAY "PARTIAL " OUT-STAT.
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1).
           PURGE COUT.
           DISPLAY "NONE    " OUT-STAT " " OUT-ERR (1).
           MOVE "NOPE" TO OUT-DEST (1).
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1).
           PURGE COUT.
           DISPLAY "UNKNOWN " OUT-STAT " " OUT-ERR (1).
           MOVE ZERO TO OUT-CNT.
           MOVE "XX" TO OUT-STAT.
           PURGE COUT.
           DISPLAY "COUNT   " OUT-STAT.
           EXIT PROGRAM.
       END PROGRAM PURGR3.
      *>--- test
      *> id: 1985-SR-XIV_3_4_3-1
      *> rules: [1985-SR-XIV.3.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.4.3 SR1 (THE PURGE STATEMENT). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6170 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PRGTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 COMMUNICATION SECTION.
000600 CD IN-CD FOR INPUT SYMBOLIC QUEUE IS IN-Q.
000700 CD OUT-CD FOR OUTPUT STATUS KEY IS OUT-ST.
000800 PROCEDURE DIVISION.
000900 P1.
001000     PURGE IN-CD.
001100     STOP RUN.
