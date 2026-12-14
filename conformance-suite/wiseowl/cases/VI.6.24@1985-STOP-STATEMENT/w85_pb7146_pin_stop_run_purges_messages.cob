      *>--- conformance-case
      *> id: w85_pb7146_pin_stop_run_purges_messages
      *> rules: [1985-GR-VI.6.24.4-3]
      *> accept: [85]
      *> files: [mcs.json, w85_pb7146_stop_run_server.cbl]
      *> servers: {STOPSRV: w85_pb7146_stop_run_server.cbl}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7146: NOT PORTABLE. The row is implementor-only
      *> (kb/Work PB7024's refuter upheld it): "If the run unit has been
      *> accessing messages, the STOP RUN statement causes the message
      *> control system (MCS) to eliminate from the queue any message
      *> partially received by that run unit. Any portion of a message
      *> transferred from the run unit via a SEND statement, but not
      *> terminated by an EMI or EGI, is purged from the system"
      *> (§1985:VI.6.24.4 GR3). The queues are names that "must have
      *> been previously defined to the message control system"
      *> (§1985:XIV.2.2.4 GR4), outside the program, and the effect
      *> shows only to another run unit of the same MCS, after the first
      *> has ended; how a second run unit is started and found is the
      *> implementor's. This test pins WiseOwl's own MCS
      *> (docs/CONFORMANCE.md section 3.3, the rows "The message control
      *> system (E.5.1)" and "ACCEPT MESSAGE COUNT and a message partly
      *> received"; DESIGN-communication-facility.md section 6): the
      *> definitions are mcs.json in the MCS directory, the run
      *> directory here; a message a run unit has begun to receive stays
      *> in the queue, counted by every run unit's ACCEPT MESSAGE COUNT,
      *> until its last portion is returned, and a run unit that ends
      *> takes the remainder with it, so the message is dropped and
      *> never counted again; a portion released and not ended is held
      *> by the run unit that sent it and dies with it. The second run
      *> unit is the servers field's (w85_pb7146_stop_run_server.cbl,
      *> started before this test in the same MCS directory): it
      *> receives the first 4 characters of Q1's one message ABCDEFGHIJ,
      *> sends the complete message TOOK to Q2, sends the portion XYZ to
      *> Q3 with no EMI or EGI, and executes STOP RUN. This program
      *> waits on Q2 for TOOK, then repeats ACCEPT MESSAGE COUNT on Q1
      *> until it reads 0: the partly received message counts 1 while
      *> the server lives, so the count reaches 0 only once the server's
      *> run unit has ended and the MCS has eliminated the message.
      *> EXPECTED, DERIVED: line 1 shows TOOK; line 2 the count of Q1,
      *> 0, after the server ended; line 3 that a RECEIVE of Q1 finds no
      *> data (the remainder EFGHIJ was eliminated, never passed to
      *> another run unit); lines 4 and 5 that Q3 counts 0 and a RECEIVE
      *> of it finds no data (the portion XYZ was purged, never
      *> delivered). Each leg can fail: an MCS that keeps the partly
      *> received message counts 1 forever and the run never ends (the
      *> harness's run budget reports it); one that hands the remainder
      *> on prints it on line 3; one that delivers the unended portion
      *> at STOP RUN prints a count of 1 and XYZ on lines 4 and 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PSRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF       PIC X(10).
       01  CNT-E     PIC ZZZZZ9.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       PROCEDURE DIVISION.
       P0.
           MOVE "Q2" TO IN-Q.
           MOVE SPACES TO BUF.
           RECEIVE CIN MESSAGE INTO BUF.
           DISPLAY "THE SERVER SAYS " BUF.
           MOVE "Q1" TO IN-Q.
           MOVE 1 TO IN-CNT.
           PERFORM COUNT-Q1 UNTIL IN-CNT = 0.
           MOVE IN-CNT TO CNT-E.
           DISPLAY "Q1 COUNT AFTER THE SERVER ENDED" CNT-E.
           MOVE SPACES TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "Q1 NO DATA: THE REMAINDER IS GONE"
               WITH DATA DISPLAY "FAIL Q1 GAVE " BUF.
           MOVE "Q3" TO IN-Q.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO CNT-E.
           DISPLAY "Q3 COUNT" CNT-E.
           MOVE SPACES TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "Q3 NO DATA: THE PORTION WAS PURGED"
               WITH DATA DISPLAY "FAIL Q3 GAVE " BUF.
           STOP RUN.
       COUNT-Q1.
           ACCEPT CIN MESSAGE COUNT.
