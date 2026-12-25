      *>--- conformance-case
      *> id: w85_pb7024_receive_forms_accepted
      *> rules: [1985-FMT-XIV.3.5.2, 1985-GR-IV.4.4.4-T1.4,
      *>    1985-SR-XIV.3.5.3-1, 1985-GR-XIV.3.5.4-11, 2002-FMT-A.2.5.1,
      *>    1985-FMT-IV.6.3.2.2.1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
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
      *> The WITH DATA phrase is written with WITH and with WITH
      *> omitted (WITH is an optional word of the format). Table 1 of
      *> §1985:IV.4.4.4 (row 4) is witnessed for END-RECEIVE: a
      *> conditional statement "delimited by its explicit scope
      *> terminator" is an imperative statement (§1985:III.2 p125),
      *> so a RECEIVE with NO DATA closed by END-RECEIVE stands in the
      *> ON SIZE ERROR phrase of an ADD, and the NOT ON SIZE ERROR
      *> phrase after END-RECEIVE belongs to the ADD; were END-RECEIVE
      *> not the end of the RECEIVE, that phrase would fall inside the
      *> NO DATA phrase, where it is not a statement. That is the
      *> rule "The END-RECEIVE phrase delimits the scope of the
      *> RECEIVE statement." (§1985:XIV.3.5.4 GR11).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7024C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF  PIC X(10).
       01  FLAG PIC X.
       01  N    PIC 9 VALUE 0.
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
               DATA MOVE "D" TO FLAG.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA MOVE "N" TO FLAG
               DATA MOVE "D" TO FLAG
           END-RECEIVE.
           ADD 1 TO N
               ON SIZE ERROR
                   RECEIVE CIN MESSAGE INTO BUF
                       NO DATA MOVE "N" TO FLAG
                   END-RECEIVE
               NOT ON SIZE ERROR
                   MOVE "S" TO FLAG
           END-ADD.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA MOVE "N" TO FLAG
               WITH DATA MOVE "D" TO FLAG
           END-RECEIVE.
           RECEIVE CIO MESSAGE INTO BUF.
           RECEIVE CIO SEGMENT INTO BUF
               NO DATA MOVE "N" TO FLAG
               WITH DATA MOVE "D" TO FLAG.
