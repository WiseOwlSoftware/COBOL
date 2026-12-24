      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-14-2
      *> rules: [2002-GR-A.2.6.3-14]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR14: "On a device where vertical positioning is
      *> applicable and the ADVANCING phrase is not specified,
      *> automatic advancing will be provided by the implementor to act
      *> as if the user had specified AFTER ADVANCING 1 LINE." A
      *> destination that delivers to no queue is a device: a file of
      *> lines, for messages of variable length, without vertical
      *> positioning. Which queues and destinations exist is the
      *> implementor's; WiseOwl COBOL's message control system reads
      *> them from mcs.json (docs/conformance/3.3/index.md), which the
      *> program writes first. Two messages go to D1 without ADVANCING
      *> and to D2 with AFTER ADVANCING 1 LINE. Each message is a line
      *> of its own in both files, and the files are identical. The row
      *> is ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDGR14.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS LF-CH IS 11 CR-CH IS 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
           SELECT DEV-1 ASSIGN TO "D1.out".
           SELECT DEV-2 ASSIGN TO "D2.out".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC.
           05 DEFS-1 PIC X(31).
           05 DEFS-2 PIC X(29).
       FD  DEV-1.
       01  D1-CH PIC X.
       FD  DEV-2.
       01  D2-CH PIC X.
       WORKING-STORAGE SECTION.
       01  T-A PIC X(5) VALUE "AAAAA".
       01  T-B PIC X(5) VALUE "BBBBB".
       01  D1-EOF PIC X.
       01  D2-EOF PIC X.
       01  SAME-FLAG PIC X.
       01  DEV-LINE PIC X(10).
       01  DEV-POS PIC 99.
       01  DEV-POS-E PIC Z9.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""destinations"":[{""name"":""D1""},"
               TO DEFS-1.
           MOVE "{""name"":""D2""}]}" TO DEFS-2.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 1 TO OUT-CNT.
           MOVE 5 TO OUT-LEN.
           MOVE "D1" TO OUT-DEST (1).
           SEND COUT FROM T-A WITH EMI.
           DISPLAY "D1 A " OUT-STAT.
           SEND COUT FROM T-B WITH EMI.
           DISPLAY "D1 B " OUT-STAT.
           MOVE "D2" TO OUT-DEST (1).
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING 1 LINE.
           DISPLAY "D2 A " OUT-STAT.
           SEND COUT FROM T-B WITH EMI AFTER ADVANCING 1 LINE.
           DISPLAY "D2 B " OUT-STAT.
           PERFORM COMPARE-DEVICES.
           PERFORM SHOW-D1.
           STOP RUN.
       COMPARE-DEVICES.
           OPEN INPUT DEV-1 DEV-2.
           MOVE "N" TO D1-EOF D2-EOF.
           MOVE "Y" TO SAME-FLAG.
           PERFORM COMPARE-BYTE UNTIL D1-EOF = "Y" OR D2-EOF = "Y".
           IF D1-EOF NOT = D2-EOF
               MOVE "N" TO SAME-FLAG.
           CLOSE DEV-1 DEV-2.
           IF SAME-FLAG = "Y"
               DISPLAY "D1 D2 IDENTICAL"
           ELSE
               DISPLAY "D1 D2 DIFFER".
       COMPARE-BYTE.
           READ DEV-1 AT END MOVE "Y" TO D1-EOF.
           READ DEV-2 AT END MOVE "Y" TO D2-EOF.
           IF D1-EOF = "N" AND D2-EOF = "N"
               IF D1-CH NOT = D2-CH
                   MOVE "N" TO SAME-FLAG.
       SHOW-D1.
           OPEN INPUT DEV-1.
           MOVE SPACES TO DEV-LINE.
           MOVE 0 TO DEV-POS.
           MOVE "N" TO D1-EOF.
           PERFORM SHOW-CHAR UNTIL D1-EOF = "Y".
           CLOSE DEV-1.
       SHOW-CHAR.
           READ DEV-1 AT END MOVE "Y" TO D1-EOF.
           IF D1-EOF = "N"
               IF D1-CH = LF-CH
                   MOVE DEV-POS TO DEV-POS-E
                   DISPLAY "D1 " DEV-POS-E " [" DEV-LINE "]"
                   MOVE SPACES TO DEV-LINE
                   MOVE 0 TO DEV-POS
               ELSE
                   IF D1-CH NOT = CR-CH
                       ADD 1 TO DEV-POS
                       MOVE D1-CH TO DEV-LINE (DEV-POS:1).
