      *>--- conformance-case
      *> id: w85_pb7175_accept_message_count_forms
      *> rules: [1985-FMT-XIV.3.1.2, 1985-SR-XIV.3.1.3-1,
      *>    1985-GR-XIV.1.2-p1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7175): the ACCEPT MESSAGE
      *> COUNT statement (§1985:XIV.3.1.2, ACCEPT cd-name-1 MESSAGE
      *> COUNT) is accepted with an input CD ("Cd-name-1 must
      *> reference an input CD.", §1985:XIV.3.1.3 SR1). The CD entries
      *> are the level 1 forms: an input CD and an output CD, none
      *> with a destination table, beside a RECEIVE, a SEND and the
      *> ACCEPT MESSAGE COUNT statement, the capabilities
      *> "Communication level 1 provides" (§1985:XIV.1.2 p1).
      *> The statements sit in a paragraph no statement reaches, so
      *> none is executed: the queues "must have been previously
      *> defined to the message control system (MCS)"
      *> (§1985:XIV.2.2.4 GR4) by the implementor's means, and the
      *> program asks nothing of them. The format is kept at compile
      *> time whether or not a statement runs, so the one line the
      *> run shows is the same under every implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPT MESSAGE COUNT ACCEPTED".
           STOP RUN.
       NEVER-REACHED.
           ACCEPT CIN MESSAGE COUNT.
           RECEIVE CIN MESSAGE INTO BUF.
           SEND COUT FROM BUF.
