      *>--- conformance-case
      *> id: r85-status-key-of-unknown-names
      *> rules: [1985-GR-XIV.2.2.5-T1, 1985-GR-XIV.2.2.5-p1,
      *>    1985-GR-XIV.3.6.4-4, 1985-GR-XIV.2.2.4-17]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.5, Table 1: status key value 20, "One or more
      *> destinations unknown" and "One or more queues or subqueues
      *> unknown", and 21, "Symbolic source is unknown", each for the
      *> statements whose column has an X. The status key is data-name-10
      *> of the input CD, data-name-3 of the output CD and data-name-6 of
      *> the input-output CD.
      *> The run unit has no queue, source or destination that the
      *> message control system knows. The status item is ZZ before each
      *> statement. A RECEIVE statement of an unknown queue does not
      *> wait: "control is then transferred as if data had been made
      *> available" (§1985:XIV.3.5.4 GR5 c). A line fails on ZZ (no
      *> status is stored) or on the other value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESKU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       01  MSG PIC X(10) VALUE "HELLO".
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
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       CD  IOCD FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       P1.
           MOVE "NOQUEUE" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE "NOSOURCE" TO IN-SRC.
           MOVE "NOTERM" TO IO-TERM.
           MOVE 5 TO IO-LEN.
           MOVE 1 TO OUT-CNT.
           MOVE 5 TO OUT-LEN.
           MOVE "NODEST" TO OUT-DEST.
           MOVE "ZZ" TO IN-STAT.
           RECEIVE CIN MESSAGE INTO BUF.
           DISPLAY "RECEIVE QUEUE           " IN-STAT.
           MOVE "ZZ" TO IN-STAT.
           ACCEPT CIN MESSAGE COUNT.
           DISPLAY "ACCEPT MESSAGE COUNT    " IN-STAT.
           MOVE "ZZ" TO IN-STAT.
           ENABLE INPUT CIN.
           DISPLAY "ENABLE INPUT            " IN-STAT.
           MOVE "ZZ" TO IN-STAT.
           DISABLE INPUT CIN.
           DISPLAY "DISABLE INPUT           " IN-STAT.
           MOVE "ZZ" TO IN-STAT.
           MOVE "NOSOURCE" TO IN-SRC.
           ENABLE INPUT TERMINAL CIN.
           DISPLAY "ENABLE INPUT TERMINAL   " IN-STAT.
           MOVE "ZZ" TO IN-STAT.
           MOVE "NOSOURCE" TO IN-SRC.
           DISABLE INPUT TERMINAL CIN.
           DISPLAY "DISABLE INPUT TERMINAL  " IN-STAT.
           MOVE "ZZ" TO IO-STAT.
           RECEIVE IOCD MESSAGE INTO BUF.
           DISPLAY "RECEIVE TERMINAL        " IO-STAT.
           MOVE "ZZ" TO IO-STAT.
           ENABLE I-O TERMINAL IOCD.
           DISPLAY "ENABLE I-O TERMINAL     " IO-STAT.
           MOVE "ZZ" TO IO-STAT.
           DISABLE I-O TERMINAL IOCD.
           DISPLAY "DISABLE I-O TERMINAL    " IO-STAT.
           MOVE "ZZ" TO IO-STAT.
           SEND IOCD FROM MSG WITH EMI.
           DISPLAY "SEND TERMINAL           " IO-STAT.
           MOVE "ZZ" TO OUT-STAT.
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "SEND DESTINATION        " OUT-STAT.
           MOVE "ZZ" TO OUT-STAT.
           PURGE COUT.
           DISPLAY "PURGE                   " OUT-STAT.
           MOVE "ZZ" TO OUT-STAT.
           ENABLE OUTPUT COUT.
           DISPLAY "ENABLE OUTPUT           " OUT-STAT.
           MOVE "ZZ" TO OUT-STAT.
           DISABLE OUTPUT COUT.
           DISPLAY "DISABLE OUTPUT          " OUT-STAT.
           STOP RUN.
