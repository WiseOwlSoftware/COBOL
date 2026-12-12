      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5286_disable_input_structure
      *> rules: [1985-GR-XIV.3.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.2.4 GR3 (THE DISABLE STATEMENT). An output test.
      * X3.23-1985 XIV 3.2.4 general rule 3: DISABLE INPUT of a queue
      * named with no sub-queue deactivates the logical paths between
      * the queue and its sub-queues, so a message the MCS would deliver
      * to a sub-queue is not delivered, and a DISABLE INPUT of the sub-
      * queue then finds it already disabled.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISSTR.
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
       01  KEYX PIC X(10) VALUE SPACES.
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
           MOVE "{""queues"":[{""name"":""Q1"",""subQueues"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "[{""name"":""S1""}]}],""sources"":[{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""T1""}],""destinations"":[{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""D1"",""deliverTo"":""Q1/S1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """source"":""T1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           DISABLE INPUT CIN.
           DISPLAY "DISABLE Q1 " IN-STAT.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE 5 TO OUT-LEN.
           SEND COUT FROM MSG WITH EMI.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "Q1 COUNT   " IN-CNT-E.
           MOVE "S1" TO IN-S1.
           DISABLE INPUT CIN.
           DISPLAY "DISABLE Q1/S1 " IN-STAT.
           EXIT PROGRAM.
       END PROGRAM DISSTR.
      *>--- test
      *> id: 1985-GR-XIV_3_2_4-3-known-prefix-unknown-level
      *> rules: [1985-GR-XIV.3.2.4-3, 1985-GR-XIV.3.3.4-2, 1985-GR-XIV.2.2.4-34]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:B.2.2: "The new communication status key value of 80 is
      *> also returned in the case of an ENABLE or DISABLE statement where
      *> new communication status key condition 15 and communication
      *> status key condition 20 both apply". Table 1 (§1985:XIV.2.2.5)
      *> marks 80 possible for ENABLE INPUT and DISABLE INPUT. Q1 is
      *> enabled and so is Q1/S2, so ENABLE INPUT of Q1/SX (SX unknown)
      *> finds condition 15 for the levels it knows and 20 for SX: 80.
      *> After DISABLE INPUT of Q1 (every level and path below it
      *> disabled), DISABLE INPUT of Q1/SX and of Q1/S2/S9 is 80 again;
      *> ENABLE INPUT of Q1/SX is then only 20: Q1 is not already enabled.
      *> No action is taken for 15, 20 or 80 (§1985:XIV.3.2.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3243K80.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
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
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""subQueues"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "[{""name"":""S1""},{""name"":""S2""}]},"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "{""name"":""Q2""}],""sources"":[{""name"":""T1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE "Q1" TO IN-Q.
           MOVE "SX" TO IN-S1.
           ENABLE INPUT CIN.
           DISPLAY "ENA Q1/SX       " IN-STAT.
           MOVE "S1" TO IN-S1.
           ENABLE INPUT CIN.
           DISPLAY "ENA Q1/S1       " IN-STAT.
           MOVE "QZ" TO IN-Q.
           MOVE SPACES TO IN-S1.
           ENABLE INPUT CIN.
           DISPLAY "ENA QZ          " IN-STAT.
           MOVE "Q1" TO IN-Q.
           DISABLE INPUT CIN.
           DISPLAY "DIS Q1          " IN-STAT.
           MOVE "SX" TO IN-S1.
           DISABLE INPUT CIN.
           DISPLAY "DIS Q1/SX       " IN-STAT.
           MOVE "S2" TO IN-S1.
           MOVE "S9" TO IN-S2.
           DISABLE INPUT CIN.
           DISPLAY "DIS Q1/S2/S9    " IN-STAT.
           MOVE "SX" TO IN-S1.
           MOVE SPACES TO IN-S2.
           ENABLE INPUT CIN.
           DISPLAY "ENA Q1/SX AFTER " IN-STAT.
           MOVE "S2" TO IN-S1.
           DISABLE INPUT CIN.
           DISPLAY "DIS Q1/S2       " IN-STAT.
           STOP RUN.
