      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2goto01_cd_depending_integer
      *> rules: [2002-SR-14.8.16.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR1 - "Identifier-1 shall reference a numeric
      *> elementary data item that is an integer." Permitted operands
      *> from the COMMUNICATION SECTION: the output CD's DESTINATION
      *> COUNT DC, "a data item whose implicit description is that of an
      *> integer" (§2002:A.1.2.3 GR16a), and RN PIC 9 in the input CD's
      *> record. §2002:14.8.16.3 GR2: "control is transferred to
      *> procedure-name-1, etc., depending on the value of identifier-1
      *> being 1, 2" ...; for any other value "then no transfer occurs
      *> and control passes to the next statement in the normal
      *> sequence for execution".
      *>  G1 DC = 2 -> the second name, P2           -> G1 P2
      *>  G2 RN = 3 -> the third name, Q3            -> G2 Q3
      *>  G3 DC = 0 -> no transfer, the next statement -> G3 FELL
      *> The refusals beside it (g2goto02..g2goto04) name an
      *> alphanumeric, a non-integer and a group CD operand. Each line
      *> fails if a CD integer is refused or read with the wrong value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOT01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 RN     PIC 9.
          05 RX     PIC 9V9.
          05 FILLER PIC X(84).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 2 TO DC.
           GO TO P1 P2 P3 DEPENDING ON DC.
           DISPLAY "G1 FELL". GO TO T2.
       P1. DISPLAY "G1 P1". GO TO T2.
       P2. DISPLAY "G1 P2". GO TO T2.
       P3. DISPLAY "G1 P3". GO TO T2.
       T2.
           MOVE 3 TO RN.
           GO TO Q1 Q2 Q3 DEPENDING ON RN.
           DISPLAY "G2 FELL". GO TO T3.
       Q1. DISPLAY "G2 Q1". GO TO T3.
       Q2. DISPLAY "G2 Q2". GO TO T3.
       Q3. DISPLAY "G2 Q3". GO TO T3.
       T3.
           MOVE 0 TO DC.
           GO TO R1 R2 DEPENDING ON DC.
           DISPLAY "G3 FELL".
           GOBACK.
       R1. DISPLAY "G3 R1". GOBACK.
       R2. DISPLAY "G3 R2". GOBACK.
       END PROGRAM G2GOT01.
      *>--- test
      *> id: g2goto02_cd_depending_status_key
      *> rules: [2002-SR-14.8.16.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR1 - "Identifier-1 shall reference a numeric
      *> elementary data item that is an integer."
      *> SK, an output CD STATUS KEY, is "an elementary alphanumeric
      *> data item of 2 characters" (§2002:A.1.2.3 GR16c), so DEPENDING
      *> ON SK is refused at the GO TO line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOT02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 RN     PIC 9.
          05 RX     PIC 9V9.
          05 FILLER PIC X(84).
       PROCEDURE DIVISION.
       MAIN.
           GO TO P1 P2 DEPENDING ON SK.
       P1. STOP RUN.
       P2. STOP RUN.
       END PROGRAM G2GOT02.
      *>--- test
      *> id: g2goto03_cd_depending_noninteger
      *> rules: [2002-SR-14.8.16.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR1 - "Identifier-1 shall reference a numeric
      *> elementary data item that is an integer."
      *> RX PIC 9V9 in the input CD record is numeric but not an
      *> integer, so DEPENDING ON RX is refused at the GO TO line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOT03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 RN     PIC 9.
          05 RX     PIC 9V9.
          05 FILLER PIC X(84).
       PROCEDURE DIVISION.
       MAIN.
           GO TO P1 P2 DEPENDING ON RX.
       P1. STOP RUN.
       P2. STOP RUN.
       END PROGRAM G2GOT03.
      *>--- test
      *> id: g2goto04_cd_depending_group
      *> rules: [2002-SR-14.8.16.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR1 - "Identifier-1 shall reference a numeric
      *> elementary data item that is an integer."
      *> INREC, the record under an input CD, is a group item, not a
      *> numeric elementary item, so DEPENDING ON INREC is refused at
      *> the GO TO line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOT04.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 RN     PIC 9.
          05 RX     PIC 9V9.
          05 FILLER PIC X(84).
       PROCEDURE DIVISION.
       MAIN.
           GO TO P1 P2 DEPENDING ON INREC.
       P1. STOP RUN.
       P2. STOP RUN.
       END PROGRAM G2GOT04.
      *>--- test
      *> id: g2-goto-last-before-conditional
      *> rules: [2002-SR-14.8.16.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR2 - "If a GO TO statement represented by
      *>   format 1 appears in a consecutive sequence of imperative
      *>   statements within a sentence, it shall appear as the last
      *>   statement in that sequence."
      *> §2002:14.4 - "Any statement with a conditional phrase that is
      *>   not terminated by its explicit scope terminator is a
      *>   conditional statement"; table 13 gives CALL the conditional
      *>   phrase ON OVERFLOW and RECEIVE the phrase NO DATA (both
      *>   2002-only forms). A conditional statement ends the imperative
      *>   sequence, so each GO TO below is the LAST statement of its
      *>   sequence and the sentence is legal.
      *> P0: DISPLAY, GO TO, then CALL ... ON OVERFLOW (conditional).
      *> P1: DISPLAY, GO TO, then RECEIVE ... NO DATA (conditional; a CD
      *>     FOR INPUT, obsolete at 2002 - COBOL0903 warnings expected).
      *> P2: DISPLAY, GO TO, then IF without END-IF (conditional).
      *> P3: DISPLAY, MOVE, GO TO last in the sentence.
      *> DERIVATION (§2002:14.8.16.3 GR1, "control is transferred to
      *>   procedure-name-1"): each GO TO runs after the statements before
      *>   it and the conditional statement after it never runs: L1 P1 P2
      *>   P3, then "P4 2" (the MOVE before the P3 GO TO ran).
      *> CAN FAIL: a compiler that ends the sequence only at a period, or
      *>   that treats CALL ON OVERFLOW or RECEIVE NO DATA as imperative,
      *>   refuses this program (COBOL2967); OVF, ND or IF in the output
      *>   means a GO TO did not transfer control. The refused sides are
      *>   g2-goto-not-last-send, -exit-function and -scope-terminated-call.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOTO01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X     PIC X(4) VALUE SPACES.
       01  WS-N  PIC 9    VALUE 1.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "L1" GO TO P1 CALL "NOSUCHPGM" ON OVERFLOW
               DISPLAY "OVF".
       P1.
           DISPLAY "P1" GO TO P2 RECEIVE CDIN MESSAGE INTO X
               NO DATA DISPLAY "ND".
       P2.
           DISPLAY "P2" GO TO P3 IF WS-N = 1 DISPLAY "IF".
       P3.
           DISPLAY "P3" MOVE 2 TO WS-N GO TO P4.
       P4.
           DISPLAY "P4 " WS-N.
           GOBACK.
       END PROGRAM G2GOTO01.
      *>--- test
      *> id: g2-goto-not-last-exit-function
      *> rules: [2002-SR-14.8.16.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR2 - EXIT FUNCTION (2002-only, table 13: EXIT
      *>   has no conditional phrase) is imperative (§2002:14.4), so
      *>   GO TO P1 EXIT FUNCTION puts the GO TO before another
      *>   imperative statement in its sequence: refused.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2GOTO04.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-R     PIC 9.
       PROCEDURE DIVISION RETURNING P-R.
       MAIN-P.
           MOVE 1 TO P-R.
           GO TO P1 EXIT FUNCTION.
       P1.
           GOBACK.
       END FUNCTION G2GOTO04.
      *>--- test
      *> id: g2-goto-not-last-scope-terminated-call
      *> rules: [2002-SR-14.8.16.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR2 with §2002:14.4: "An imperative statement
      *>   ... is a conditional statement that is delimited by its
      *>   explicit scope terminator". CALL ... ON OVERFLOW ... END-CALL
      *>   is therefore imperative, the GO TO before it is not last in
      *>   its sequence, and the sentence is refused (contrast P0 of
      *>   g2-goto-last-before-conditional, where no END-CALL is written).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOTO03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC X(4) VALUE "MSG1".
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P1 CALL "NOSUCHPGM" ON OVERFLOW DISPLAY "OVF" END-CALL.
       P1.
           DISPLAY "P1" STOP RUN.
      *>--- test
      *> id: g2-goto-not-last-send
      *> rules: [2002-SR-14.8.16.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.16.2 SR2 - a format 1 GO TO "shall appear as the last
      *>   statement in that sequence". SEND (2002-only, communication
      *>   facility, table 13: no conditional phrase) is imperative
      *>   (§2002:14.4), so GO TO P1 SEND CDOUT FROM X puts the GO TO
      *>   before another imperative statement in its sequence: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GOTO02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC X(4) VALUE "MSG1".
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P1 SEND CDOUT FROM X.
       P1.
           DISPLAY "P1" STOP RUN.
