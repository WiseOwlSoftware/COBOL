      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIV_3_1_2
      *> rules: [1985-FMT-XIV.3.1.2]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.1.2 (THE ACCEPT MESSAGE COUNT STATEMENT). A
      *> refusal: the rule forbids line 22 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL5506 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACMC.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-IN-AREA.
           02 IN-QUEUE   PIC X(12).
           02 IN-SUB1    PIC X(12).
           02 IN-SUB2    PIC X(12).
           02 IN-SUB3    PIC X(12).
           02 IN-DATE    PIC 9(6).
           02 IN-TIME    PIC 9(8).
           02 IN-SOURCE  PIC X(12).
           02 IN-LENGTH  PIC 9(4).
           02 IN-END-KEY PIC X.
           02 IN-STATUS  PIC XX.
           02 IN-COUNT   PIC 9(6).
       PROCEDURE DIVISION.
       P1.
           MOVE "QUEUEA" TO IN-QUEUE.
           ACCEPT CD-IN MESSAGE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIV_3_1_4-1-partly-received
      *> rules: [1985-GR-XIV.3.1.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.1.4 GR1 (THE ACCEPT MESSAGE COUNT STATEMENT): the count is
      *> "the number of complete messages that exist in the queue structure".
      *> The MCS removes a message from the queue only when it is complete
      *> (§1985:II.7.5) and a message partly received by the run unit is still
      *> there: STOP RUN must "eliminate from the queue any message partially
      *> received by that run unit" (§1985:VI.6.24.4 GR3). Q1 holds the
      *> messages ABCDEFGHIJ and SECND; the 5-character item takes the first
      *> in two RECEIVEs, so the count stays 2 between the portions and
      *> drops to 1 with the RECEIVE that returns the last portion.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACC1PART.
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
       01  IN-CNT-E PIC ZZZZZ9.
       01  IN-LEN-E PIC ZZZ9.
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
           MOVE "{""queues"":[{""name"":""Q1"",""messages"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "[""ABCDEFGHIJ"",""SECND""]}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "CNT0 " IN-STAT " " IN-CNT-E.
           PERFORM RCV-ONE.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "CNT1 " IN-STAT " " IN-CNT-E.
           PERFORM RCV-ONE.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "CNT2 " IN-STAT " " IN-CNT-E.
           PERFORM RCV-ONE.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "CNT3 " IN-STAT " " IN-CNT-E.
           EXIT PROGRAM.
       RCV-ONE.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO IN-LEN-E
               DISPLAY "RCV " IN-STAT " " BUF " " IN-END
                   " " IN-LEN-E.
       END PROGRAM ACC1PART.
