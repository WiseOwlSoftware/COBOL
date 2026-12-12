      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIV_2_2_2
      *> rules: [1985-FMT-XIV.2.2.2]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.2 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 11 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC QUEUE IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-1
      *> rules: [1985-GR-XIV.2.2.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR1 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINFO.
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
       01  IN-LEN-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC PIC X(87).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT DEF-FILE.
           MOVE
           "{""queues"":[{""name"":""ORDERS"",""messages"":["
               TO DEF-REC.
           WRITE DEF-REC.
           MOVE
           "{""segments"":[""HELLO""],""source"":""TERM1""}]}],"
               TO DEF-REC.
           WRITE DEF-REC.
           MOVE
           """sources"":[{""name"":""TERM1""}]}"
               TO DEF-REC.
           WRITE DEF-REC.
           CLOSE DEF-FILE.
           MOVE SPACES TO CDIN-REC.
           MOVE "ORDERS" TO IN-QUEUE.
           MOVE ALL "*" TO MSG.
           RECEIVE CDIN MESSAGE INTO MSG
               NO DATA
               DISPLAY "NO DATA".
           DISPLAY "MESSAGE [" MSG "]".
           DISPLAY "QUEUE  [" IN-QUEUE "]".
           DISPLAY "SOURCE [" IN-SOURCE "]".
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "LENGTH " IN-LEN-E " END " IN-END " STATUS "
               IN-STATUS.
           EXIT PROGRAM.
       END PROGRAM CDINFO.
      *>--- test
      *> id: 1985-GR-XIV_2_2_4-10
      *> rules: [1985-GR-XIV.2.2.4-10]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.4 GR10 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR10SRC.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA PIC X(80).
       COMMUNICATION SECTION.
       CD  INCD FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SUB-QUEUE-1 IS IN-SUB-1
           SYMBOLIC SUB-QUEUE-2 IS IN-SUB-2
           SYMBOLIC SUB-QUEUE-3 IS IN-SUB-3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-ENDKEY
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       P1.
           MOVE "INQ" TO IN-QUEUE.
           MOVE SPACES TO IN-SUB-1 IN-SUB-2 IN-SUB-3 IN-SOURCE.
           RECEIVE INCD MESSAGE INTO MSG-AREA
               NO DATA GO TO P-NODATA.
           IF IN-SOURCE = SPACES OR IN-SOURCE (1:1) NOT = SPACE
               DISPLAY "CHECKED"
           ELSE
               DISPLAY "BAD".
           EXIT PROGRAM.
       P-NODATA.
           DISPLAY "CHECKED".
           EXIT PROGRAM.
       END PROGRAM GR10SRC.
