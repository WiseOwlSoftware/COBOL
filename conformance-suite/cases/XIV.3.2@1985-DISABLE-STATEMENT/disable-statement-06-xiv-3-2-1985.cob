      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_3_2_4-4
      *> rules: [1985-GR-XIV.3.2.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.2.4 GR4 (THE DISABLE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.2.4 general rule 4: DISABLE INPUT TERMINAL
      * closes the paths between the source named and all of its
      * queues.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISGR4.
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
       01  IN-CNT-E PIC ZZZZZ9.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-S1
           SYMBOLIC SUB-QUEUE-2 IS IN-S2
           SYMBOLIC SUB-QUEUE-3 IS IN-S3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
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
           MOVE "{""queues"":[{""name"":""QA"",""enabled"":true"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "},{""name"":""QB"",""enabled"":true}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """sources"":[{""name"":""T1"",""enabled"":true"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "},{""name"":""T2"",""enabled"":true}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""D1"",""enabled"""
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE ":true,""deliverTo"":""QA"",""source"":""T1""},"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "{""name"":""D2"",""enabled"":true,"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""QB"",""source"":""T1""},{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""D3"",""enabled"":true,""deliverTo"""
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE ":""QA"",""source"":""T2""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE "T1" TO IN-SRC.
           MOVE 3 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE "D2" TO OUT-DEST (2).
           MOVE "D3" TO OUT-DEST (3).
           MOVE 5 TO OUT-LEN.
           MOVE "XX" TO IN-STAT.
           DISABLE INPUT TERMINAL CIN.
           DISPLAY "DISABLE " IN-STAT.
           SEND COUT FROM MSG WITH EMI.
           MOVE "QA" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "QA      " IN-CNT-E.
           MOVE "QB" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "QB      " IN-CNT-E.
           MOVE "XX" TO IN-STAT.
           DISABLE INPUT TERMINAL CIN.
           DISPLAY "DISABLE " IN-STAT.
           ENABLE INPUT TERMINAL CIN.
           DISPLAY "ENABLE  " IN-STAT.
           MOVE "QA" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "QA      " IN-CNT-E.
           MOVE "QB" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "QB      " IN-CNT-E.
           EXIT PROGRAM.
       END PROGRAM DISGR4.
      *>--- test
      *> id: 1985-GR-XIV_3_2_4-5
      *> rules: [1985-GR-XIV.3.2.4-5]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.2.4 GR5 (THE DISABLE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISIOT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  IOCD FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERM01" TO IO-TERM.
           DISABLE I-O TERMINAL IOCD.
           DISPLAY "DISABLED".
           EXIT PROGRAM.
       END PROGRAM DISIOT.
