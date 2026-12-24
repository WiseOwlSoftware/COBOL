      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-9-2
      *> rules: [2002-GR-A.2.5.3-9]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.3 GR9: "If a segment is the same size as the area
      *> referenced by identifier-1, the segment is stored in the area
      *> referenced by identifier-1." The rule goes on with a smaller
      *> segment, which leaves the other positions unchanged, and a
      *> larger one, whose rest the next RECEIVE takes. Which queues
      *> and destinations exist is the implementor's; WiseOwl COBOL's
      *> message control system reads them from mcs.json
      *> (docs/conformance/3.3/index.md), which the program writes
      *> first. A segment of 12 characters is received in two parts,
      *> with end key 0 for the first, and shorter ones leave the rest
      *> of the area as it was. The row is ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCV9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF  PIC X(10).
       01  M12  PIC X(12) VALUE "ABCDEFGHIJKL".
       01  M3   PIC X(3)  VALUE "XYZ".
       01  M10  PIC X(10) VALUE "0123456789".
       01  M3B  PIC X(3)  VALUE "QRS".
       01  LEN-E PIC ZZZ9.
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
           MOVE 12 TO OUT-LEN.
           SEND COUT FROM M12 WITH ESI.
           MOVE 3 TO OUT-LEN.
           SEND COUT FROM M3 WITH ESI.
           MOVE 10 TO OUT-LEN.
           SEND COUT FROM M10 WITH ESI.
           MOVE 3 TO OUT-LEN.
           SEND COUT FROM M3 WITH EMI.
           SEND COUT FROM M3B WITH EGI.
           MOVE ALL "*" TO BUF.
           PERFORM RCV-SEG 6 TIMES.
           STOP RUN.
       RCV-SEG.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO LEN-E
               DISPLAY "SEG " LEN-E " " IN-END " " IN-STAT
                   " [" BUF "]"
           END-RECEIVE.
