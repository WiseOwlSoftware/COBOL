      *>--- conformance-case
      *> id: w85_pb7024_receive_forms_accepted
      *> rules: [1985-FMT-XIV.3.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7024): every phrase of
      *> the RECEIVE general format (§1985:XIV.3.5.2) is accepted:
      *> MESSAGE and SEGMENT; the NO DATA and WITH DATA phrases each
      *> alone, both, and neither; END-RECEIVE written and omitted;
      *> cd-name-1 an input CD and an input-output CD ("Cd-name-1
      *> must reference an input CD or input-output CD.",
      *> §1985:XIV.3.5.3 SR1).
      *> The RECEIVE statements sit in a paragraph no statement
      *> reaches, so none is executed: the queues and sources "must
      *> have been previously defined to the message control system
      *> (MCS)" (§1985:XIV.2.2.4 GR4) by the implementor's means, and
      *> the program asks nothing of them. The format is kept at
      *> compile time whether or not a statement runs, so the one
      *> line the run shows is the same under every implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7024C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF  PIC X(10).
       01  FLAG PIC X.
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
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RECEIVE FORMS ACCEPTED".
           STOP RUN.
       NEVER-REACHED.
           RECEIVE CIN MESSAGE INTO BUF.
           RECEIVE CIN SEGMENT INTO BUF END-RECEIVE.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA MOVE "N" TO FLAG.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA MOVE "N" TO FLAG
           END-RECEIVE.
           RECEIVE CIN MESSAGE INTO BUF
               WITH DATA MOVE "D" TO FLAG.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA MOVE "N" TO FLAG
               WITH DATA MOVE "D" TO FLAG
           END-RECEIVE.
           RECEIVE CIO MESSAGE INTO BUF.
           RECEIVE CIO SEGMENT INTO BUF
               NO DATA MOVE "N" TO FLAG
               WITH DATA MOVE "D" TO FLAG.
