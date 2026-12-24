      *>--- conformance-case
      *> id: 2002-FMT-A_1_2_1-2
      *> rules: [2002-FMT-A.1.2.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LEN-E PIC ZZZ9.
       01  CNT-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  CIN FOR INITIAL INPUT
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
       CD  CIN2 FOR INPUT
           I2-Q FILLER FILLER FILLER FILLER FILLER I2-SRC FILLER
           FILLER I2-STAT FILLER.
       CD  CBARE FOR INPUT.
       01  CBARE-REC PIC X(87).
       CD  COUT1 FOR OUTPUT.
       01  O1-REC-A.
           05 O1-COUNT PIC 9(4) VALUE 1.
           05 O1-LEN   PIC 9(4).
           05 O1-STAT  PIC XX.
           05 O1-ERR   PIC X.
           05 O1-DEST  PIC X(12).
       01  O1-REC-B.
           05 O1-ALL   PIC X(23).
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       CD  COUT2 FOR OUTPUT
           DESTINATION COUNT IS O2-COUNT
           TEXT LENGTH IS O2-LEN
           STATUS KEY IS O2-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS O2-ERR
           SYMBOLIC DESTINATION IS O2-DEST.
       PROCEDURE DIVISION.
       P1.
           MOVE "QQ" TO IN-Q.
           MOVE "SRC1" TO IN-SRC.
           MOVE "ST" TO IN-STAT.
           MOVE 7 TO IN-LEN.
           MOVE IN-LEN TO LEN-E.
           DISPLAY "CIN " IN-Q (1:2) " " IN-SRC (1:4) " " IN-STAT
               " " LEN-E.
           MOVE "RQ" TO I2-Q.
           MOVE "SRC2" TO I2-SRC.
           MOVE "SU" TO I2-STAT.
           DISPLAY "CIN2 " I2-Q (1:2) " " I2-SRC (1:4) " "
               I2-STAT.
           MOVE SPACES TO CBARE-REC.
           DISPLAY "CBARE [" CBARE-REC (1:3) "]".
           MOVE "TERM1" TO O1-DEST.
           MOVE "E" TO O1-ERR.
           DISPLAY "COUT1 " O1-DEST (1:5) " " O1-ERR " " O1-ALL (1:4).
           MOVE "TERM2" TO O2-DEST (2).
           MOVE "F" TO O2-ERR (1).
           MOVE 2 TO O2-COUNT.
           MOVE O2-COUNT TO CNT-E.
           DISPLAY "COUT2 " O2-DEST (2) (1:5) " " O2-ERR (1) " "
               CNT-E.
           MOVE "TM" TO IO-TERM.
           MOVE "XX" TO IO-STAT.
           DISPLAY "CIO " IO-TERM (1:2) " " IO-STAT.
           STOP RUN.
