      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-5
      *> rules: [1985-GR-XIV.2.2.4-5]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR5 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 2.2.4 general rule 5: RECEIVE returns the next
      * message of the queue named, and the names of all its levels.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR5.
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
           MOVE "{""queues"":[{""name"":""A"",""subQueues"":[{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""B"",""messages"":[""FIRST"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """SECOND""]}]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "A" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE SPACES TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY IN-STAT " [" BUF "] [" IN-Q "] [" IN-S1 "]".
           MOVE SPACES TO IN-S1 BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY IN-STAT " [" BUF "] [" IN-Q "] [" IN-S1 "]".
           MOVE SPACES TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
           DISPLAY "[" IN-Q "] [" IN-S1 "]".
           EXIT PROGRAM.
       END PROGRAM CDGR5.
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-6
      *> rules: [1985-GR-XIV.2.2.4-6]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR6 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 2.2.4 general rule 6: run without the MCS, the
      * INITIAL input CD's four queue names are spaces before the
      * first statement, whatever the record's VALUE clauses hold;
      * the rest of the area keeps its initial value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CD-DATE-E PIC ZZZZZ9.
       COMMUNICATION SECTION.
       CD  CDIN FOR INITIAL INPUT.
       01  CDIN-REC.
           02  CD-Q    PIC X(12) VALUE "QUEUE".
           02  CD-S1   PIC X(12) VALUE "SUB1".
           02  CD-S2   PIC X(12) VALUE "SUB2".
           02  CD-S3   PIC X(12) VALUE "SUB3".
           02  CD-DATE PIC 9(6)  VALUE 123456.
           02  FILLER  PIC X(33).
       PROCEDURE DIVISION.
       P1.
           IF CD-Q = SPACES AND CD-S1 = SPACES
              AND CD-S2 = SPACES AND CD-S3 = SPACES
               DISPLAY "QUEUE NAMES SPACES"
           ELSE
               DISPLAY "QUEUE NAMES NOT SPACES".
           MOVE CD-DATE TO CD-DATE-E
           DISPLAY "DATE " CD-DATE-E.
           EXIT PROGRAM.
       END PROGRAM CDGR6.
