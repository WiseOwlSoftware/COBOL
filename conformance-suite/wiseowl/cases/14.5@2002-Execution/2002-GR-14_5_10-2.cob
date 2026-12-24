*>--- conformance-case
*> id: 2002-GR-14_5_10-2
*> rules: [2002-GR-14.5.10-2]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.10 GR2: "If the run unit has been accessing messages with the message control system (MCS), remaining
*> portions of any partially-received messages are eliminated from the queue. Any portions of messages transferred from
*> the run unit by a SEND statement, and not terminated by an EMI or EGI, are purged from the system." §2002:A.1.2.3
*> GR4: "shall have been previously defined to the message control system (MCS)". WiseOwl COBOL's choice: the queues are
*> those of a definition file of the host, and a portion that no end indicator follows leaves nothing for the next run
*> unit; the test ThePortionsOfMessagesARunUnitLeaves_AreGoneForTheNextRunUnit reads the queue from a second run unit,
*> which one program cannot start. Here the program defines a queue, sends a portion without an end indicator, finds no
*> message in the queue, and ends. The row is ruled implementor-only (conformance-suite/implementor-only.json); this
*> test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. MCSEND.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT MCS-DEFS ASSIGN TO "mcs.json".
DATA DIVISION.
FILE SECTION.
FD  MCS-DEFS.
01  DEFS-REC PIC X(60).
WORKING-STORAGE SECTION.
01  PART1 PIC X(5) VALUE "HELLO".
COMMUNICATION SECTION.
CD  CIN FOR INPUT
    SYMBOLIC QUEUE IS IN-Q
    SYMBOLIC SUB-QUEUE-1 IS IN-S1
    SYMBOLIC SUB-QUEUE-2 IS IN-S2
    SYMBOLIC SUB-QUEUE-3 IS IN-S3
    STATUS KEY IS IN-STAT
    MESSAGE COUNT IS IN-CNT.
CD  COUT FOR OUTPUT
    DESTINATION COUNT IS OUT-CNT
    TEXT LENGTH IS OUT-LEN
    STATUS KEY IS OUT-STAT
    SYMBOLIC DESTINATION IS OUT-DEST.
PROCEDURE DIVISION.
SEED-MCS.
    OPEN OUTPUT MCS-DEFS
    MOVE "{""queues"":[{""name"":""Q1""}],""destinations"":[" TO DEFS-REC
    WRITE DEFS-REC
    MOVE "{""name"":""D1"",""deliverTo"":""Q1""}]}" TO DEFS-REC
    WRITE DEFS-REC
    CLOSE MCS-DEFS.
MAIN-PARA.
    MOVE "Q1" TO IN-Q
    MOVE SPACES TO IN-S1 IN-S2 IN-S3
    MOVE 1 TO OUT-CNT
    MOVE "D1" TO OUT-DEST
    MOVE 5 TO OUT-LEN
    SEND COUT FROM PART1
    DISPLAY "SEND PORTION " OUT-STAT
    ACCEPT CIN MESSAGE COUNT
    IF IN-CNT = 0 DISPLAY "NO MESSAGE" ELSE DISPLAY "A MESSAGE" END-IF
    STOP RUN.
