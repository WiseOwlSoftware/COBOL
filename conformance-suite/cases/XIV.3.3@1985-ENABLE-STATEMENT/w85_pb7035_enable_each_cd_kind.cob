      *>--- conformance-case
      *> id: w85_pb7035_enable_each_cd_kind
      *> rules: [1985-FMT-XIV.3.3.2, 1985-SR-XIV.3.3.3-1,
      *>    1985-SR-XIV.3.3.3-2, 1985-SR-XIV.3.3.3-3]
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
      *> 85-only witness (kb/Work PB7035): every phrase of the ENABLE
      *> general format (§1985:XIV.3.3.2), each with the kind of CD
      *> its syntax rule requires: "Cd-name-1 must reference an input
      *> CD when the INPUT phrase is specified.", "Cd-name-1 must
      *> reference an input-output CD when the I-O TERMINAL phrase is
      *> specified." and "Cd-name-1 must reference an output CD when
      *> the OUTPUT phrase is specified." INPUT and INPUT TERMINAL
      *> name the input CD CIN, I-O TERMINAL the input-output CDs CIO
      *> and CIO2, OUTPUT the output CD COUT; the WITH KEY phrase
      *> takes an identifier once and a literal once.
      *> Each path is closed in the MCS definitions the program
      *> writes first (the file mcs.json of this implementation's
      *> message control system), so each ENABLE makes a connection
      *> that was not there, and the status key it names is 00, the
      *> successful completion, as §1985:XIV.3.3.4 GR1 distinguishes
      *> it from the connection that "is already connected".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  GOOD-KEY PIC X VALUE "K".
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
       CD  CIO2 FOR I-O
           MESSAGE DATE IS I2-DATE
           MESSAGE TIME IS I2-TIME
           SYMBOLIC TERMINAL IS I2-TERM
           TEXT LENGTH IS I2-LEN
           END KEY IS I2-END
           STATUS KEY IS I2-STAT.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 3 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""subQueues"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "[{""name"":""S1"",""enabled"":false}]}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """sources"":[{""name"":""T1"",""enabled"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "true},{""name"":""T2"",""enabled"":false}]"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE ",""terminals"":[{""name"":""TM"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """enabled"":false},{""name"":""TK"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """enabled"":false,""key"":""K""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""D1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """enabled"":false,""deliverTo"":""Q1/S1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """source"":""T1""},{""name"":""D3"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """enabled"":false,""key"":""K"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""Q1"",""source"":""T2""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE "S1" TO IN-S1.
           MOVE "XX" TO IN-STAT.
           ENABLE INPUT CIN.
           DISPLAY "INPUT          " IN-STAT.
           MOVE "T2" TO IN-SRC.
           MOVE "XX" TO IN-STAT.
           ENABLE INPUT TERMINAL CIN.
           DISPLAY "INPUT TERMINAL " IN-STAT.
           MOVE "TM" TO IO-TERM.
           MOVE "XX" TO IO-STAT.
           ENABLE I-O TERMINAL CIO.
           DISPLAY "I-O TERMINAL   " IO-STAT.
           MOVE "TK" TO I2-TERM.
           MOVE "XX" TO I2-STAT.
           ENABLE I-O TERMINAL CIO2 WITH KEY GOOD-KEY.
           DISPLAY "I-O WITH KEY   " I2-STAT.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE "XX" TO OUT-STAT.
           ENABLE OUTPUT COUT.
           DISPLAY "OUTPUT         " OUT-STAT.
           MOVE "D3" TO OUT-DEST (1).
           MOVE "XX" TO OUT-STAT.
           ENABLE OUTPUT COUT WITH KEY "K".
           DISPLAY "OUTPUT WITH KEY" OUT-STAT.
           STOP RUN.
