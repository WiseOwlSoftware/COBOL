      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_3_5_4-5
      *> rules: [1985-GR-XIV.3.5.4-5]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.5.4 GR5 (THE RECEIVE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.5.4 general rule 5: no data and a NO DATA
      * phrase (a); a queue unknown to the MCS (c).
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVGR5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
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
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE "XX" TO IN-STAT.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "EMPTY QUEUE: NO DATA"
               WITH DATA DISPLAY "EMPTY QUEUE: WITH DATA"
           END-RECEIVE.
           DISPLAY "EMPTY QUEUE: STATUS " IN-STAT.
           MOVE "NOQUEUE" TO IN-Q.
           MOVE "XX" TO IN-STAT.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "UNKNOWN QUEUE: NO DATA"
               WITH DATA DISPLAY "UNKNOWN QUEUE: WITH DATA"
           END-RECEIVE.
           DISPLAY "UNKNOWN QUEUE: STATUS " IN-STAT.
           MOVE "XX" TO IN-STAT.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "UNKNOWN QUEUE: NO DATA".
           DISPLAY "UNKNOWN QUEUE: STATUS " IN-STAT.
           EXIT PROGRAM.
       END PROGRAM RCVGR5.
      *>--- test
      *> id: pb5363-mcs-seeded-message-disabled-terminal-85
      *> rules: [1985-GR-XIV.3.5.4-5]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5363. "The conditions under which data is not made
      *> available are defined by the implementor" (§1985:XIV.3.5.4 GR5,
      *> cite.py: OK). WiseOwl's choice (docs/conformance, the PB5363
      *> entry): a message mcs.json seeds for a terminal it defines
      *> enabled:false is one the MCS already holds when the run starts,
      *> so the first RECEIVE takes HELLO (status 00) though the terminal
      *> was never enabled; ENABLE then answers 00 and the second RECEIVE
      *> finds no data. The program writes its own mcs.json first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5363S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEF-FILE ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  DEF-FILE.
       01  DEF-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01 BUF PIC X(10).
       COMMUNICATION SECTION.
       CD C FOR I-O
           MESSAGE DATE IS MD
           MESSAGE TIME IS MT
           SYMBOLIC TERMINAL IS ST
           TEXT LENGTH IS TL
           END KEY IS EK
           STATUS KEY IS SK.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT DEF-FILE.
           MOVE "{""terminals"":[{""name"":""T2"",""enabled"":false,"
               TO DEF-REC.
           WRITE DEF-REC.
           MOVE """messages"":[""HELLO""]}]}" TO DEF-REC.
           WRITE DEF-REC.
           CLOSE DEF-FILE.
           MOVE "T2" TO ST.
           MOVE SPACES TO BUF.
           RECEIVE C MESSAGE INTO BUF NO DATA DISPLAY "NODATA-1".
           DISPLAY "R1 SK=" SK " BUF=[" BUF "]".
           ENABLE I-O TERMINAL C.
           DISPLAY "EN SK=" SK.
           MOVE SPACES TO BUF.
           RECEIVE C MESSAGE INTO BUF NO DATA DISPLAY "NODATA-2".
           DISPLAY "R2 SK=" SK " BUF=[" BUF "]".
           STOP RUN.
