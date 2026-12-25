      *>--- conformance-case
      *> id: pb5377-receive-into-group-with-own-odo
      *> rules: [1985-GR-XIV.3.5.4-3, 1985-GR-XIV.3.5.4-8,
      *>     1985-GR-XIV.3.5.4-9]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it executes a message control statement against
      *>   queues, destinations or terminals that "must have been previously
      *>   defined to the message control system" (§1985:XIV.2.2.4 GR4), which
      *>   the implementor defines, so a run unit elsewhere finds none of them.
      *> kb/Work PB5377. §1985:XIV.3.5.4 GR3 transfers the message "to
      *> the receiving character positions of the area referenced by
      *> identifier-1", and §1985:VI.5.8.4 GR3b makes a group that holds
      *> its own OCCURS DEPENDING ON object, as a receiving item, a group
      *> of its MAXIMUM length: GOD is ten positions (GN, then GT up to
      *> nine times) whatever GN holds, GN being 3 before each RECEIVE.
      *> The text begins with its own GN, 9, so the eight elements it
      *> brings are inside the count afterwards. An element above the
      *> count has an undefined content (§1985:VI.5.8.4 GR2b), so the
      *> tenth position, never filled while GN was 9, is not looked at.
      *> GR8b: "If a message size is less than the area referenced by
      *> identifier-1" the message is left aligned and "the contents of
      *> the character positions not occupied by characters of the
      *> message are not changed", and GR9b says the same of a segment:
      *> the nine-character message and segment give TEXT LENGTH 0009
      *> with END KEY 2 and 1, and the four-character message, received
      *> while GN is 9, leaves the asterisks past its text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5377A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  GOD.
           05  GN PIC 9.
           05  GT PIC X OCCURS 1 TO 9 DEPENDING ON GN.
       01  GSAVE PIC X(10).
       01  MSG9 PIC X(9) VALUE "9ABCDEFGH".
       01  MSG4 PIC X(4) VALUE "9ABC".
       01  MSG2 PIC X(2) VALUE "XY".
       01  GN-E PIC X.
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
           DESTINATION TABLE OCCURS 1 TIMES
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
           MOVE 9 TO OUT-LEN.
           SEND COUT FROM MSG9 WITH EMI.
           MOVE 9 TO GN.
           MOVE "9*********" TO GOD.
           MOVE 3 TO GN.
           RECEIVE CIN MESSAGE INTO GOD
               NO DATA
               DISPLAY "NO DATA".
           MOVE GN TO GN-E
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "MESSAGE " IN-LEN-E " " IN-END " " GN-E.
           MOVE GOD TO GSAVE.
           DISPLAY "GOD [" GSAVE(2:8) "]".
           SEND COUT FROM MSG9 WITH ESI.
           MOVE 2 TO OUT-LEN.
           SEND COUT FROM MSG2 WITH EMI.
           MOVE 9 TO GN.
           MOVE "9*********" TO GOD.
           MOVE 3 TO GN.
           RECEIVE CIN SEGMENT INTO GOD
               NO DATA
               DISPLAY "NO DATA".
           MOVE GN TO GN-E
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "SEGMENT " IN-LEN-E " " IN-END " " GN-E.
           MOVE GOD TO GSAVE.
           DISPLAY "GOD [" GSAVE(2:8) "]".
           RECEIVE CIN SEGMENT INTO GSAVE
               NO DATA
               DISPLAY "NO DATA".
           MOVE 4 TO OUT-LEN.
           SEND COUT FROM MSG4 WITH EMI.
           MOVE 9 TO GN.
           MOVE "9*********" TO GOD.
           RECEIVE CIN MESSAGE INTO GOD
               NO DATA
               DISPLAY "NO DATA".
           MOVE GN TO GN-E
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "SHORT " IN-LEN-E " " IN-END " " GN-E.
           MOVE GOD TO GSAVE.
           DISPLAY "GOD [" GSAVE(2:9) "]".
           STOP RUN.
