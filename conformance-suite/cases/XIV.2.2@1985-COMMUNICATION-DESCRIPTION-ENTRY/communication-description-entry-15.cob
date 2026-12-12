      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-27
      *> rules: [1985-GR-XIV.2.2.4-27]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR27 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 2.2.4 general rule 27: the input-output CD's
      * IO-TIME: the RECEIVE sets it; SEND, PURGE, DISABLE, ENABLE do
      * not.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR27.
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
       01  IO-TIME-E PIC ZZZZZZZ9.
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
           MOVE ZERO TO IO-TIME.
           MOVE SPACES TO BUF.
           RECEIVE CIO MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA".
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "RECEIVE " IO-STAT " " IO-TIME-E.
           MOVE 11111111 TO IO-TIME.
           MOVE 5 TO IO-LEN.
           SEND CIO FROM BUF WITH EMI.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "SEND    " IO-STAT " " IO-TIME-E.
           SEND CIO FROM BUF.
           PURGE CIO.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "PURGE   " IO-STAT " " IO-TIME-E.
           DISABLE I-O TERMINAL CIO.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "DISABLE " IO-STAT " " IO-TIME-E.
           ENABLE I-O TERMINAL CIO.
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "ENABLE  " IO-STAT " " IO-TIME-E.
           EXIT PROGRAM.
       END PROGRAM CDGR27.
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-28
      *> rules: [1985-GR-XIV.2.2.4-28]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR28 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 2.2.4 general rule 28: run without the MCS, the
      * INITIAL input-output CD's terminal name is spaces before the
      * first statement, whatever the record's VALUE clause holds;
      * the rest of the area keeps its initial value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IO-DATE-E PIC ZZZZZ9.
       01  IO-TIME-E PIC ZZZZZZZ9.
       COMMUNICATION SECTION.
       CD  IOCD FOR INITIAL I-O.
       01  IOCD-REC.
           02  IO-DATE PIC 9(6)  VALUE 123456.
           02  IO-TIME PIC 9(8)  VALUE 12345678.
           02  IO-TERM PIC X(12) VALUE "TERMINAL".
           02  FILLER  PIC X(7).
       PROCEDURE DIVISION.
       P1.
           IF IO-TERM = SPACES
               DISPLAY "TERMINAL SPACES"
           ELSE
               DISPLAY "TERMINAL NOT SPACES".
           MOVE IO-DATE TO IO-DATE-E
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "DATE " IO-DATE-E " TIME " IO-TIME-E.
           EXIT PROGRAM.
       END PROGRAM CDGR28.
