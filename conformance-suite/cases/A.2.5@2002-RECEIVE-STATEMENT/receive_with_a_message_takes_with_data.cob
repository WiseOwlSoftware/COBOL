      *>--- conformance-case
      *> id: receive_with_a_message_takes_with_data
      *> rules: [2002-GR-A.2.5.3-4]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the message is put in the queue by the
      *> implementor's
      *>   means, a file that describes the message control system.
      *> §2002:A.2.5.3 GR4: when "the MCS makes data available in the
      *> data item referenced by identifier-1, the NO DATA phrase, if
      *> specified, is ignored and control is transferred to the end of
      *> the RECEIVE statement or, if the WITH DATA phrase is
      *> specified, to imperative-statement-2". The queue holds HELLO
      *> and WORLD. The first RECEIVE has both phrases: only the
      *> statement of WITH DATA runs, and then the next statement. The
      *> second has NO DATA alone: it is ignored. The third finds the
      *> queue empty and runs NO DATA alone (GR5a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVDATA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEF-FILE ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  DEF-FILE.
       01  DEF-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF PIC X(5).
       COMMUNICATION SECTION.
       CD  ICD FOR INPUT
           SYMBOLIC QUEUE IS I-Q
           SYMBOLIC SUB-QUEUE-1 IS I-Q1
           SYMBOLIC SUB-QUEUE-2 IS I-Q2
           SYMBOLIC SUB-QUEUE-3 IS I-Q3
           MESSAGE DATE IS I-DATE
           MESSAGE TIME IS I-TIME
           SYMBOLIC SOURCE IS I-SRC
           TEXT LENGTH IS I-LEN
           END KEY IS I-END
           STATUS KEY IS I-STAT
           MESSAGE COUNT IS I-CNT.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT DEF-FILE.
           MOVE "{""queues"":[{""name"":""Q1"",""messages"":["
               TO DEF-REC.
           WRITE DEF-REC.
           MOVE """HELLO"",""WORLD""]}]}" TO DEF-REC.
           WRITE DEF-REC.
           CLOSE DEF-FILE.
       MAIN-PARA.
           MOVE "Q1" TO I-Q.
           MOVE SPACES TO I-Q1 I-Q2 I-Q3 BUF.
           RECEIVE ICD MESSAGE INTO BUF
               NO DATA DISPLAY "FIRST: NO DATA"
               WITH DATA DISPLAY "FIRST: WITH DATA " BUF
           END-RECEIVE.
           DISPLAY "NEXT STATEMENT " I-STAT.
           MOVE SPACES TO I-Q1 I-Q2 I-Q3 BUF.
           RECEIVE ICD MESSAGE INTO BUF
               NO DATA DISPLAY "SECOND: NO DATA"
           END-RECEIVE.
           DISPLAY "SECOND " BUF.
           MOVE SPACES TO I-Q1 I-Q2 I-Q3 BUF.
           RECEIVE ICD MESSAGE INTO BUF
               NO DATA DISPLAY "THIRD: NO DATA"
               WITH DATA DISPLAY "THIRD: WITH DATA " BUF
           END-RECEIVE.
           DISPLAY "END".
           STOP RUN.
