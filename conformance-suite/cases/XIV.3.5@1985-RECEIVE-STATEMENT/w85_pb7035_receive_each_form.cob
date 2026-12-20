      *>--- conformance-case
      *> id: w85_pb7035_receive_each_form
      *> rules: [1985-FMT-XIV.3.5.2]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The program writes the MCS
      *> definitions in WiseOwl's own format (the file mcs.json), and
      *> the queues and terminals its CDs name "must have been
      *> previously defined to the message control system (MCS)"
      *> (§1985:XIV.2.2.4 GR4) by means the standard leaves to the
      *> implementor: no other implementation reads that file.
      *>
      *> 85-only witness (kb/Work PB7035): each alternative of the
      *> RECEIVE general format (§1985:XIV.3.5.2) once: the MESSAGE
      *> and the SEGMENT phrase, the INTO phrase, the NO DATA and the
      *> WITH DATA phrases and END-RECEIVE, each on a CD its syntax
      *> rule allows ("Cd-name-1 must reference an input CD or
      *> input-output CD."): the input CD CIN and the input-output CD
      *> CIO. The MCS definitions the program writes first (the file
      *> mcs.json of this implementation's message control system)
      *> hold the queue Q1 with the messages ONE and TWO, the queue Q2
      *> with THREE, and the terminal TM with IO. BUF is filled with
      *> asterisks before each RECEIVE, so §1985:XIV.3.5.4 GR3 "The
      *> message, message segment, or portion of a message or segment
      *> is transferred to the receiving character positions of the
      *> area referenced by identifier-1 aligned to the left without
      *> space fill." shows as ONE**, TWO**, THREE and IO***.
      *> RECEIVE MESSAGE and RECEIVE SEGMENT each take the
      *> first message of Q1 (a message of one segment); the third
      *> RECEIVE finds Q1 empty, so §1985:XIV.3.5.4 GR5a transfers
      *> control to the NO DATA imperative statement; the fourth makes
      *> data available, so GR4 transfers control to the WITH DATA
      *> imperative statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BUF PIC X(5).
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
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""messages"":["
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """ONE"",""TWO""]},{""name"":""Q2"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """messages"":[""THREE""]}],""terminals"":["
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "{""name"":""TM"",""messages"":[""IO""]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF.
           DISPLAY "MESSAGE [" BUF "]".
           MOVE ALL "*" TO BUF.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA DISPLAY "NO DATA"
           END-RECEIVE.
           DISPLAY "SEGMENT [" BUF "]".
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA"
               WITH DATA DISPLAY "WITH DATA".
           DISPLAY "EMPTY   [" BUF "]".
           MOVE "Q2" TO IN-Q.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA"
               WITH DATA DISPLAY "WITH DATA"
           END-RECEIVE.
           DISPLAY "Q2      [" BUF "]".
           MOVE "TM" TO IO-TERM.
           MOVE ALL "*" TO BUF.
           RECEIVE CIO MESSAGE INTO BUF.
           DISPLAY "I-O     [" BUF "]".
           STOP RUN.
