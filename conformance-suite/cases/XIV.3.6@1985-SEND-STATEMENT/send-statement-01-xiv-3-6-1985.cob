      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIV_3_6_2
      *> rules: [1985-FMT-XIV.3.6.2]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.6.2 (THE SEND STATEMENT). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there (the SEND statement ends at its period where
      *> its next operand is due); a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEND OUT-CD.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIV_3_6_4-1
      *> rules: [1985-GR-XIV.3.6.4-1, 1985-GR-XIV.1.2-p2]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.6.4 GR1 (THE SEND STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDFIX.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG.
           02  MSG-A       PIC X(100) VALUE ALL "A".
           02  MSG-B       PIC X(50)  VALUE ALL "B".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01  OUT-REC.
           02  OUT-COUNT   PIC 9(4).
           02  OUT-LEN     PIC 9(4).
           02  OUT-STATUS  PIC XX.
           02  OUT-ERR     PIC X.
           02  OUT-DEST    PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-COUNT.
           MOVE 150 TO OUT-LEN.
           MOVE "PRINTER1" TO OUT-DEST.
           SEND OUT-CD FROM MSG WITH EMI.
           DISPLAY "SEND DONE".
           EXIT PROGRAM.
       END PROGRAM SENDFIX.
      *>--- test
      *> id: 1985-GR-XIV_3_6_4-10
      *> rules: [1985-GR-XIV.3.6.4-10, 1985-GR-III.2-p172, 1985-GR-III.2-p173, 1985-GR-III.2-p175, 1985-GR-III.2-p176]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.6.4 GR10 (THE SEND STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.6.4 general rule 10: EGI, EMI and ESI tell
      * the MCS that the group, the message, the segment is complete,
      * and the MCS keeps segment, message and group control.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDGR10.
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
       01  T-A PIC X(2) VALUE "AA".
       01  T-B PIC X(2) VALUE "BB".
       01  T-C PIC X(2) VALUE "CC".
       01  IN-CNT-E PIC ZZZZZ9.
       01  IN-LEN-E PIC ZZZ9.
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
           MOVE "{""queues"":[{""name"":""HOLD""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""LOOP"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""HOLD""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "HOLD" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE 1 TO OUT-CNT.
           MOVE "LOOP" TO OUT-DEST (1).
           MOVE 2 TO OUT-LEN.
           SEND COUT FROM T-A WITH ESI.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "AFTER ESI " OUT-STAT " " IN-CNT-E.
           SEND COUT FROM T-B WITH EMI.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "AFTER EMI " OUT-STAT " " IN-CNT-E.
           SEND COUT FROM T-C WITH EGI.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "AFTER EGI " OUT-STAT " " IN-CNT-E.
           PERFORM RCV-SEG 3 TIMES.
           EXIT PROGRAM.
       RCV-MSG.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO IN-LEN-E
               DISPLAY "MESSAGE " IN-LEN-E " " IN-END
                   " [" BUF "]".
       RCV-SEG.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO IN-LEN-E
               DISPLAY "SEGMENT " IN-LEN-E " " IN-END
                   " [" BUF "]".
       END PROGRAM SNDGR10.
      *>--- test
      *> id: 1985-GR-XIV_3_6_4-11
      *> rules: [1985-GR-XIV.3.6.4-11]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.6.4 GR11 (THE SEND STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDEGI.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO DC.
           MOVE 5 TO TL.
           MOVE "TERM1" TO SYM-DEST.
           SEND OUT-CD FROM MSG WITH EGI.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM SENDEGI.
