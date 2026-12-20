      *>--- conformance-case
      *> id: 1985-GR-XIV_3_6_4-10
      *> rules: [1985-GR-XIV.3.6.4-10, 1985-GR-III.2-p172,
      *>    1985-GR-III.2-p173, 1985-GR-III.2-p175, 1985-GR-III.2-p176]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it executes a message control statement against
      *>   queues, destinations or terminals that "must have been previously
      *>   defined to the message control system" (§1985:XIV.2.2.4 GR4), which
      *>   the implementor defines, so a run unit elsewhere finds none of them.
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
           STOP RUN.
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
