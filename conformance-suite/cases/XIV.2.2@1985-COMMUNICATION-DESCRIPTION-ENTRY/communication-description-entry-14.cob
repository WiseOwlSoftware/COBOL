      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-24
      *> rules: [1985-GR-XIV.2.2.4-24]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR24 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIO.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  TERM-CD FOR I-O
           MESSAGE DATE IS MD
           MESSAGE TIME IS MT
           SYMBOLIC TERMINAL IS ST
           TEXT LENGTH IS TL
           END KEY IS EK
           STATUS KEY IS SK.
       01  CD-REC PIC X(33).
       PROCEDURE DIVISION.
       P1.
           MOVE 123456 TO MD.
           MOVE 12345678 TO MT.
           MOVE "TERMINAL-ABC" TO ST.
           MOVE 42 TO TL.
           MOVE "E" TO EK.
           MOVE "99" TO SK.
           DISPLAY CD-REC.
           EXIT PROGRAM.
       END PROGRAM CDIO.
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-26
      *> rules: [1985-GR-XIV.2.2.4-26]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR26 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 2.2.4 general rule 26: the input-output CD's
      * IO-DATE: the RECEIVE sets it; SEND, PURGE, DISABLE, ENABLE do
      * not.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR26.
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
       01  IO-DATE-E PIC ZZZZZ9.
       COMMUNICATION SECTION.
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
           MOVE "{""terminals"":[{""name"":""T1"",""enabled"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "true,""messages"":[{""segments"":[""HELLO""],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """date"":""851231"",""time"":""23595999""}]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "T1" TO IO-TERM.
           MOVE ZERO TO IO-DATE.
           MOVE SPACES TO BUF.
           RECEIVE CIO MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA".
           MOVE IO-DATE TO IO-DATE-E
           DISPLAY "RECEIVE " IO-STAT " " IO-DATE-E.
           MOVE 111111 TO IO-DATE.
           MOVE 5 TO IO-LEN.
           SEND CIO FROM BUF WITH EMI.
           MOVE IO-DATE TO IO-DATE-E
           DISPLAY "SEND    " IO-STAT " " IO-DATE-E.
           SEND CIO FROM BUF.
           PURGE CIO.
           MOVE IO-DATE TO IO-DATE-E
           DISPLAY "PURGE   " IO-STAT " " IO-DATE-E.
           DISABLE I-O TERMINAL CIO.
           MOVE IO-DATE TO IO-DATE-E
           DISPLAY "DISABLE " IO-STAT " " IO-DATE-E.
           ENABLE I-O TERMINAL CIO.
           MOVE IO-DATE TO IO-DATE-E
           DISPLAY "ENABLE  " IO-STAT " " IO-DATE-E.
           EXIT PROGRAM.
       END PROGRAM CDGR26.
