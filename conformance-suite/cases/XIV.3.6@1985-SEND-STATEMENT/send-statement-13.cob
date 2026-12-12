      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5289_send_integer_operands_85
      *> rules: [1985-SR-XIV.3.6.3-2, 1985-SR-XIV.3.6.3-3, 1985-SR-XIV.3.6.3-5]
      *> accept: [85]
      *>---
      * X3.23-1985 XIV 3.6.3 SR2: identifier-2 "must reference a
      * one-character integer without an operational sign"; SR3:
      * identifier-3 "must reference an integer data item"; SR5:
      * "Integer-1 ... may be zero." An integer item has no digit
      * position right of the point (III 2), and "the scaling position
      * character P is not counted in the size of the data item"
      * (VI 5.9.4), so PIC 9P is a one-character integer and PIC 9PP
      * an integer; ALL ZERO is the figurative ZERO (kb/Work PB5289).
      * Each leg can fail: a refusal fails the translation; I-9P
      * holds 20, whose one digit 2 is EMI (XIV 3.6.4 GR9), so the
      * received end key is 2 only if the indicator was read; the
      * ADVANCING phrases are ignored by this MCS (docs/CONFORMANCE.md)
      * and each message must still arrive whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5289A.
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
       01  MSG PIC X(5) VALUE "HELLO".
       01  I-9P PIC 9P VALUE 20.
       01  ADVPP PIC 9PP VALUE 100.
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
           MOVE 5 TO OUT-LEN.
           SEND COUT FROM MSG WITH I-9P.
           PERFORM RCV-MSG.
           SEND COUT FROM MSG WITH EMI AFTER ADVANCING ADVPP LINES.
           PERFORM RCV-MSG.
           SEND COUT FROM MSG WITH EMI
               BEFORE ADVANCING ALL ZERO LINES.
           PERFORM RCV-MSG.
           EXIT PROGRAM.
       RCV-MSG.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO IN-LEN-E
               DISPLAY "MESSAGE " IN-LEN-E " " IN-END
                   " [" BUF "]".
       END PROGRAM PB5289A.
      *>--- test
      *> id: 1985-SR-XIV_3_6_3-3
      *> rules: [1985-SR-XIV.3.6.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.6.3 SR3 (THE SEND STATEMENT). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6171 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDADV.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       01  ADVN PIC 9V9 VALUE 1.0.
       01  ADVI PIC 9 VALUE 1.
       COMMUNICATION SECTION.
       CD  OUTCD FOR OUTPUT
           DESTINATION COUNT IS OUTCNT
           TEXT LENGTH IS OUTLEN
           STATUS KEY IS OUTSTAT
           ERROR KEY IS OUTERR
           SYMBOLIC DESTINATION IS OUTDEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUTCNT.
           MOVE "TERM1" TO OUTDEST.
           MOVE 5 TO OUTLEN.
           SEND OUTCD FROM MSG WITH EMI AFTER ADVANCING ADVN LINES.
           STOP RUN.
      *>--- test
      *> id: pb5289-send-advancing-index-item
      *> rules: [1985-SR-XIV.3.6.3-3]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.6.3 SR3: "Identifier-3 must reference an
      * integer data item." An index data item is no integer data
      * item: it "can be referenced explicitly only in a SEARCH or SET
      * statement, a relation condition, the USING phrase" (VI 5.14.3
      * SR5). A-IDX was accepted because its storage profile is
      * numeric at scale zero (kb/Work PB5289); it is refused with
      * COBOL6171.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5289X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       01  A-IDX USAGE INDEX.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-PARA.
           SEND OUT-CD FROM MSG WITH EMI AFTER ADVANCING A-IDX LINES.
           STOP RUN.
      *>--- test
      *> id: pb5384-send-advancing-refmod
      *> rules: [1985-SR-XIV.3.6.3-3]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.6.3 SR3: "Identifier-3 must reference an
      * integer data item." N2 (2:1) is no integer data item:
      * reference modification makes "the categories numeric,
      * numeric edited, and alphanumeric edited ... class and
      * category alphanumeric" (IV 4.3.8.4.4 GR5). It was accepted
      * because the screen read the base item's PICTURE through the
      * reference modification (kb/Work PB5384); it is refused with
      * COBOL6171. ISO 2002 A.2.6.2 SR4 is the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5384B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       01  N2 PIC 99 VALUE 12.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-PARA.
           SEND OUT-CD FROM MSG WITH EMI
               BEFORE ADVANCING N2 (2:1) LINES.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_6_3-4
      *> rules: [1985-SR-XIV.3.6.3-4]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.6.3 SR4 (THE SEND STATEMENT). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SNDMN.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     C01 IS TOP-PAGE.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  MSG PIC X(10) VALUE "HELLO".
001000 COMMUNICATION SECTION.
001100 CD  OUT-CD FOR OUTPUT
001200     DESTINATION COUNT IS DEST-COUNT
001300     TEXT LENGTH IS TEXT-LEN
001400     STATUS KEY IS STAT-KEY
001500     SYMBOLIC DESTINATION IS DEST-NAME.
001600 PROCEDURE DIVISION.
001700 P1.
001800     MOVE 1 TO DEST-COUNT.
001900     MOVE "TERM1" TO DEST-NAME.
002000     MOVE 5 TO TEXT-LEN.
002100     SEND OUT-CD FROM MSG WITH EMI AFTER ADVANCING NO-SUCH-NAME.
002200     STOP RUN.
      *>--- test
      *> id: pb5289-send-advancing-symbolic-character
      *> rules: [1985-SR-XIV.3.6.3-4]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.6.3 SR4: "The mnemonic-name is defined in
      * the SPECIAL-NAMES paragraph"; SR3: identifier-3 "must
      * reference an integer data item". BEL is a symbolic-character,
      * a figurative constant (IV 4.2.2.2.3), so it is neither, and
      * the SEND below is no SEND format. It was accepted because the
      * symbolic-character fell past both screens (kb/Work PB5289);
      * it is refused with COBOL6171.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5289S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS BEL IS 8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-PARA.
           SEND OUT-CD FROM MSG WITH EMI AFTER ADVANCING BEL.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_6_3-5
      *> rules: [1985-SR-XIV.3.6.3-5]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.6.3 SR5 (THE SEND STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SNDZERO.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  WS-FLAG    PIC 9     VALUE 0.
000700 01  WS-MSG     PIC X(10) VALUE "HELLO".
000800 01  WS-LINES   PIC 9     VALUE 0.
000900 COMMUNICATION SECTION.
001000 CD  OUT-CD FOR OUTPUT
001100     TEXT LENGTH IS OUT-LEN
001200     SYMBOLIC DESTINATION IS OUT-DEST.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     IF WS-FLAG = 1
001600         MOVE "TERM1" TO OUT-DEST
001700         MOVE 5 TO OUT-LEN
001800         SEND OUT-CD FROM WS-MSG WITH EMI
001900             AFTER ADVANCING 0 LINES
002000         SEND OUT-CD FROM WS-MSG WITH EMI
002100             BEFORE ADVANCING WS-LINES LINES
002200     END-IF.
002300     DISPLAY "SEND ZERO OK".
002400     EXIT PROGRAM.
       END PROGRAM SNDZERO.
      *>--- test
      *> id: 1985-SR-XIV_3_6_3-6
      *> rules: [1985-SR-XIV.3.6.3-6]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.6.3 SR6 (THE SEND STATEMENT). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6171 there; a compiler that accepts it fails.
      *> Placed from written and run by the witness-drafting pass (a
      *> rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEND85SR6.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(4) VALUE "abcd".
       COMMUNICATION SECTION.
       CD  CD-OUT FOR OUTPUT
           DESTINATION COUNT IS CD-COUNT
           TEXT LENGTH IS CD-LENGTH
           STATUS KEY IS CD-STATUS
           ERROR KEY IS CD-ERROR
           SYMBOLIC DESTINATION IS CD-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO CD-COUNT.
           MOVE 4 TO CD-LENGTH.
           MOVE "DEST85" TO CD-DEST.
           SEND CD-OUT FROM FUNCTION UPPER-CASE (WS-A) WITH EGI.
           SEND CD-OUT FROM FUNCTION ORD (WS-A (1:1)) WITH EGI.
           DISPLAY "DONE".
           STOP RUN.
