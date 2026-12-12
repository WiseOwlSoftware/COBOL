      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-20
      *> rules: [1985-GR-XIV.2.2.4-20]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR20 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDDEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEF-FILE ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  DEF-FILE.
       01  DEF-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10).
       01  OUT-MSG PIC X(10) VALUE "HELLOWORLD".
       01  IN-COUNT-E PIC ZZZZZ9.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC PIC X(87).
       CD  OUTCD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DEF-FILE.
           MOVE
           "{""queues"":[{""name"":""Q1""}],""destinations"":["
               TO DEF-REC.
           WRITE DEF-REC.
           MOVE
           "{""name"":""D1"",""deliverTo"":""Q1""}]}"
               TO DEF-REC.
           WRITE DEF-REC.
           CLOSE DEF-FILE.
           MOVE 5 TO OUT-LEN.
           MOVE 1 TO OUT-COUNT.
           MOVE "D1" TO OUT-DEST (1).
           SEND OUTCD FROM OUT-MSG WITH EMI.
           DISPLAY "KNOWN " OUT-STATUS.
           MOVE "NOPE" TO OUT-DEST (1).
           SEND OUTCD FROM OUT-MSG WITH EMI.
           DISPLAY "UNKNOWN " OUT-STATUS " " OUT-ERR (1).
           MOVE 2 TO OUT-COUNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE "NOPE" TO OUT-DEST (2).
           SEND OUTCD FROM OUT-MSG WITH EMI.
           DISPLAY "MIXED " OUT-STATUS " " OUT-ERR (1) OUT-ERR (2).
           MOVE SPACES TO CDIN-REC.
           MOVE "Q1" TO IN-QUEUE.
           ACCEPT CDIN MESSAGE COUNT.
           MOVE IN-COUNT TO IN-COUNT-E
           DISPLAY "DELIVERED " IN-COUNT-E.
           EXIT PROGRAM.
       END PROGRAM CDDEST.
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-21
      *> rules: [1985-GR-XIV.2.2.4-21]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR21 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR21TST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA                PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC.
           02  OUT-COUNT           PIC 9(4).
           02  OUT-LEN             PIC 9(4).
           02  OUT-STATUS          PIC XX.
           02  OUT-ERR             PIC X.
           02  OUT-DEST            PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO OUT-COUNT.
           MOVE 5 TO OUT-LEN.
           MOVE "TERM1" TO OUT-DEST.
           SEND OUT-CD FROM MSG-AREA WITH EMI.
           DISPLAY OUT-STATUS.
           EXIT PROGRAM.
       END PROGRAM GR21TST.
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-22
      *> rules: [1985-GR-XIV.2.2.4-22]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR22 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR22T.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO DC.
           MOVE 5 TO TL.
           MOVE "XX" TO SK.
           MOVE "X" TO EK.
           MOVE "NOSUCHDEST" TO SYM-DEST.
           SEND OUT-CD FROM MSG WITH EMI.
           DISPLAY "SEND DONE".
           DISPLAY SK.
           DISPLAY EK.
           EXIT PROGRAM.
       END PROGRAM GR22T.
