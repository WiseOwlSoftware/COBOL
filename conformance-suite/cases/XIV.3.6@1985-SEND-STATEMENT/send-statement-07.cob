      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5378-send-group-size-standard-data-format
      *> rules: [1985-GR-XIV.3.6.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5378. §1985:XIV.3.6.4 GR3: a text length "outside the
      *> range of zero through the size of the data item referenced by
      *> identifier-1 inclusive" is an error (status 50, nothing sent),
      *> and "the size of an elementary data item or a group item is the
      *> number of characters in standard data format of the item"
      *> (§1985:IV.4.3.4): a binary or packed decimal item counts its
      *> digits, not the bytes it occupies. BIN (PIC 9(4) BINARY) is four
      *> characters, so text length 4 is accepted and 5 is not. GC holds
      *> "AB" and BIN2 (9(4) BINARY, 12): six characters, so 6 is
      *> accepted and sends AB0012, 4 sends AB00 and 7 is refused. GD
      *> holds PK (PIC 9(3) PACKED-DECIMAL, 123) and a table of two
      *> PIC 99 COMP items (5 and 7): 3 + 2 + 2 = 7 characters, 1230507.
      *> A signed item is measured the same way: the S is "not counted
      *> in determining the size" (§1985:VI.5.9.4 GR8d), so BS (PIC S9(4)
      *> BINARY, -12) is four characters (the sign is carried by its
      *> last, whose character the implementor defines) and GS (XX and
      *> an S9(4) BINARY holding -12) is six: 6 is accepted, 7 refused,
      *> and 3 and 2 send the characters 001 and AB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5378A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  BIN PIC 9(4) BINARY VALUE 12.
       01  GC.
           05  GX   PIC XX VALUE "AB".
           05  BIN2 PIC 9(4) BINARY VALUE 12.
       01  GD.
           05  PK   PIC 9(3) PACKED-DECIMAL VALUE 123.
           05  GT   PIC 99 COMP OCCURS 2 TIMES.
       01  BS PIC S9(4) BINARY VALUE -12.
       01  GS.
           05  GSX  PIC XX VALUE "AB".
           05  GSB  PIC S9(4) BINARY VALUE -12.
       01  BUF PIC X(20).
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
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""HOLD""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""LOOP"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""HOLD""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE "HOLD" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           MOVE 1 TO OUT-CNT.
           MOVE "LOOP" TO OUT-DEST (1).
           MOVE 5 TO GT (1).
           MOVE 7 TO GT (2).
           MOVE 4 TO OUT-LEN.
           SEND COUT FROM BIN WITH EMI.
           DISPLAY "BIN 4 " OUT-STAT.
           PERFORM RCV-PARA.
           MOVE 5 TO OUT-LEN.
           SEND COUT FROM BIN WITH EMI.
           DISPLAY "BIN 5 " OUT-STAT.
           MOVE 6 TO OUT-LEN.
           SEND COUT FROM GC WITH EMI.
           DISPLAY "GC 6 " OUT-STAT.
           PERFORM RCV-PARA.
           MOVE 4 TO OUT-LEN.
           SEND COUT FROM GC WITH EMI.
           DISPLAY "GC 4 " OUT-STAT.
           PERFORM RCV-PARA.
           MOVE 7 TO OUT-LEN.
           SEND COUT FROM GC WITH EMI.
           DISPLAY "GC 7 " OUT-STAT.
           MOVE 7 TO OUT-LEN.
           SEND COUT FROM GD WITH EMI.
           DISPLAY "GD 7 " OUT-STAT.
           PERFORM RCV-PARA.
           MOVE 4 TO OUT-LEN.
           SEND COUT FROM BS WITH EMI.
           DISPLAY "BS 4 " OUT-STAT.
           PERFORM RCV3-PARA.
           MOVE 5 TO OUT-LEN.
           SEND COUT FROM BS WITH EMI.
           DISPLAY "BS 5 " OUT-STAT.
           MOVE 6 TO OUT-LEN.
           SEND COUT FROM GS WITH EMI.
           DISPLAY "GS 6 " OUT-STAT.
           PERFORM RCV3-PARA.
           MOVE 7 TO OUT-LEN.
           SEND COUT FROM GS WITH EMI.
           DISPLAY "GS 7 " OUT-STAT.
           MOVE 2 TO OUT-LEN.
           SEND COUT FROM GS WITH EMI.
           DISPLAY "GS 2 " OUT-STAT.
           PERFORM RCV3-PARA.
           EXIT PROGRAM.
       RCV-PARA.
           MOVE SPACES TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA".
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "MSG " IN-LEN-E " [" BUF "]".
       RCV3-PARA.
           MOVE SPACES TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA".
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "MSG " IN-LEN-E " [" BUF (1:3) "]".
       END PROGRAM PB5378A.
      *>--- test
      *> id: 1985-GR-XIV_3_6_4-4
      *> rules: [1985-GR-XIV.3.6.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.6.4 GR4 (THE SEND STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO DEST-CNT.
           MOVE 5 TO TXT-LEN.
           MOVE "TERM1" TO SYM-DEST.
           MOVE "XX" TO STAT-KEY.
           SEND OUT-CD FROM MSG WITH EMI.
           IF STAT-KEY = "XX"
               DISPLAY "NOT UPDATED"
           ELSE
               DISPLAY "UPDATED".
           EXIT PROGRAM.
       END PROGRAM SENDST.
