      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-33-only-receive
      *> rules: [2002-GR-A.1.2.3-33]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR33: "The content of the data item referenced by
      *> data-name-5 is set only by the MCS as part of the execution of a
      *> RECEIVE statement" (the END KEY of an input-output CD). The
      *> program presets the END KEY and runs a SEND, a PURGE, a DISABLE
      *> and an ENABLE I-O TERMINAL of terminal T1, a SEND that changes
      *> the SYMBOLIC TERMINAL (§2002:A.1.2.3 GR31), and a SEND of a text
      *> longer than its sending item (§2002:A.2.6.3). Whatever the MCS
      *> holds of the terminals (GR4), none is a RECEIVE, so the END KEY
      *> keeps its preset X; an implementation that sets it in another
      *> statement prints another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GR33.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  IOCD FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "T1" TO IO-TERM.
           MOVE "X" TO IO-END.
           MOVE 5 TO IO-LEN.
           SEND IOCD FROM MSG WITH EMI.
           DISPLAY "AFTER SEND " IO-END.
           PURGE IOCD.
           DISPLAY "AFTER PURGE " IO-END.
           DISABLE I-O TERMINAL IOCD.
           DISPLAY "AFTER DISABLE " IO-END.
           ENABLE I-O TERMINAL IOCD.
           DISPLAY "AFTER ENABLE " IO-END.
           MOVE "T2" TO IO-TERM.
           SEND IOCD FROM MSG WITH EMI.
           DISPLAY "AFTER CHANGED TERMINAL " IO-END.
           MOVE 9 TO IO-LEN.
           SEND IOCD FROM MSG WITH EMI.
           DISPLAY "AFTER LONG SEND " IO-END.
           STOP RUN.
