      *>--- conformance-case
      *> id: w85_pb7175_purge_forms
      *> rules: [1985-FMT-XIV.3.4.2, 1985-SR-XIV.3.4.3-1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7175): the PURGE
      *> statement (§1985:XIV.3.4.2, PURGE cd-name-1) is accepted with
      *> an output CD and with an input-output CD ("Cd-name-1 must
      *> reference an output CD or input-output CD.", §1985:XIV.3.4.3
      *> SR1).
      *> The statements sit in a paragraph no statement reaches, so
      *> none is executed: the destinations "must have been
      *> previously defined to the message control system (MCS)"
      *> (§1985:XIV.2.2.4 GR4) by the implementor's means, and the
      *> program asks nothing of them. The format is kept at compile
      *> time whether or not a statement runs, so the one line the
      *> run shows is the same under every implementor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PURGE FORMS ACCEPTED".
           STOP RUN.
       NEVER-REACHED.
           PURGE COUT.
           PURGE CIO.
