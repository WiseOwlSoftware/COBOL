      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_3_6_4-9
      *> rules: [1985-GR-XIV.3.6.4-9]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.6.4 GR9 (THE SEND STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.6.4 general rule 9: identifier-2 is 1 (ESI),
      * 2 (EMI), 3 (EGI); any other character is 0, no indicator;
      * without identifier-1 only the indicator is sent, and then a
      * value other than 1, 2 or 3 is an error and nothing is
      * transferred.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDGR9.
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
       01  T-A PIC X(2) VALUE "AA".
       01  T-B PIC X(2) VALUE "BB".
       01  T-C PIC X(2) VALUE "CC".
       01  T-D PIC X(2) VALUE "DD".
       01  T-E PIC X(2) VALUE "EE".
       01  T-F PIC X(2) VALUE "FF".
       01  T-G PIC X(2) VALUE "GG".
       01  T-H PIC X(2) VALUE "HH".
       01  IND PIC 9.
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
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 3 TIMES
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
           MOVE 2 TO OUT-LEN.
           MOVE 1 TO IND.
           SEND COUT FROM T-A WITH IND.
           MOVE 2 TO IND.
           SEND COUT FROM T-B WITH IND.
           MOVE 3 TO IND.
           SEND COUT FROM T-C WITH IND.
           MOVE 0 TO IND.
           SEND COUT FROM T-D WITH IND.
           MOVE 2 TO IND.
           SEND COUT FROM T-E WITH IND.
           MOVE 7 TO IND.
           SEND COUT FROM T-F WITH IND.
           MOVE 2 TO IND.
           SEND COUT FROM T-G WITH IND.
           SEND COUT FROM T-H.
           SEND COUT WITH IND.
           DISPLAY "INDICATOR ONLY " OUT-STAT.
           PERFORM RCV-SEG 6 TIMES.
           MOVE 0 TO IND.
           SEND COUT WITH IND.
           DISPLAY "NO IDENTIFIER-1, 0 " OUT-STAT.
           MOVE 7 TO IND.
           SEND COUT WITH IND.
           DISPLAY "NO IDENTIFIER-1, 7 " OUT-STAT.
           ACCEPT CIN MESSAGE COUNT.
           MOVE IN-CNT TO IN-CNT-E
           DISPLAY "MESSAGES " IN-CNT-E.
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
       RCV-SEG.
           MOVE ALL "*" TO BUF.
           RECEIVE CIN SEGMENT INTO BUF
               NO DATA
               DISPLAY "NO DATA"
               WITH DATA
               MOVE IN-LEN TO IN-LEN-E
               DISPLAY "SEGMENT " IN-LEN-E " " IN-END
                   " [" BUF "]".
       END PROGRAM SNDGR9.
      *>--- test
      *> id: 1985-SR-XIV_3_6_3-1
      *> rules: [1985-SR-XIV.3.6.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.6.3 SR1 (THE SEND STATEMENT). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6170 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT
           STATUS KEY IS IN-STATUS.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEND IN-CD FROM MSG-AREA WITH EMI.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_6_3-2
      *> rules: [1985-SR-XIV.3.6.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.6.3 SR2 (THE SEND STATEMENT). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6171 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       01  IND-OK PIC 9 VALUE 1.
       01  IND-BAD PIC S9 VALUE 1.
       COMMUNICATION SECTION.
       CD  COM-OUT FOR OUTPUT
           DESTINATION COUNT IS DEST-COUNT
           TEXT LENGTH IS TEXT-LEN
           STATUS KEY IS STAT-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-COUNT.
           MOVE 5 TO TEXT-LEN.
           MOVE "TERM1" TO SYM-DEST.
           SEND COM-OUT FROM MSG WITH IND-BAD.
           STOP RUN.
      *>--- test
      *> id: pb5384-send-with-linage-counter
      *> rules: [1985-SR-XIV.3.6.3-2]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.6.3 SR2: "Identifier-2 must reference a
      * one-character integer without an operational sign." The
      * LINAGE-COUNTER of a LINAGE IS 60 file is two characters: its
      * implicit description "is that of an unsigned integer whose
      * size is equal to the size of integer-1" (VII 1.3.7). It was
      * accepted because every special register passed the screen
      * whatever its size (kb/Work PB5384); it is refused with
      * COBOL6171. ISO 2002 A.2.6.2 SR3 is the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5384C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "PFILE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE LINAGE IS 60 LINES.
       01  PREC PIC X(80).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-PARA.
           OPEN OUTPUT PFILE.
           SEND OUT-CD FROM MSG WITH LINAGE-COUNTER.
           CLOSE PFILE.
           STOP RUN.
      *>--- test
      *> id: pb5384-send-with-refmod
      *> rules: [1985-SR-XIV.3.6.3-2]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.6.3 SR2: "Identifier-2 must reference a
      * one-character integer without an operational sign." I9 (1:1)
      * is no integer: reference modification makes "the categories
      * numeric, numeric edited, and alphanumeric edited ... class
      * and category alphanumeric" (IV 4.3.8.4.4 GR5). It was
      * accepted because the screen read the base item's PICTURE
      * through the reference modification (kb/Work PB5384); it is
      * refused with COBOL6171. ISO 2002 A.2.6.2 SR3 is the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5384A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       01  I9 PIC 9 VALUE 2.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-PARA.
           SEND OUT-CD FROM MSG WITH I9 (1:1).
           STOP RUN.
