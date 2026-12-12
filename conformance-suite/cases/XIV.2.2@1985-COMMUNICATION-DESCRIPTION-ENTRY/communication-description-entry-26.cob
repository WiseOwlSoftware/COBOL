      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_2_2_5-T1
      *> rules: [1985-GR-XIV.2.2.5-T1, 1985-GR-XIV.2.2.5-p1, 1985-GR-XIV.2.2.6-T2, 1985-GR-XIV.2.2.6-p1]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.5 Table 1; §1985:XIV.2.2.5 p1; §1985:XIV.2.2.6
      *> Table 1; §1985:XIV.2.2.6 p1 (THE COMMUNICATION DESCRIPTION
      *> ENTRY). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-18.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985 XIV.2.2.5 Table 1 / XIV.2.2.6 Table 2: SEND to a
      * disabled destination is status 10, error key 2 (message held);
      * past the destination's capacity (mcs.json capacity 1) it is
      * status 65, error key 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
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
           MOVE "{""destinations"":[{""name"":""D1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """enabled"":false,""capacity"":1}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE 5 TO OUT-LEN.
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1).
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "SEND 1 " OUT-STAT " " OUT-ERR (1).
           MOVE "XX" TO OUT-STAT.
           MOVE "X" TO OUT-ERR (1).
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "SEND 2 " OUT-STAT " " OUT-ERR (1).
           EXIT PROGRAM.
       END PROGRAM P05.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-1
      *> rules: [1985-SR-XIV.2.2.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR1 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 6 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL0001 there; a compiler that
      *> accepts it fails. Placed from written and run by the triage of
      *> the drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDTEST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 CD  CMI FOR INPUT.
000700 01  CMI-REC PIC X(87).
000800 PROCEDURE DIVISION.
000900 P1.
001000     DISPLAY "OK".
001100     STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-10
      *> rules: [1985-SR-XIV.2.2.3-10]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR10 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 8 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985
      *> audit's drafts pass (a draft that mismatched on an older build,
      *> re-run to MATCH with its expectation unchanged, witnesses-85g)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDTEST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 COMMUNICATION SECTION.
000600 CD  OUT-CD FOR OUTPUT
000700         TEXT LENGTH IS CD-LEN
000800         STATUS KEY IS CD-LEN.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     DISPLAY "OK".
001200     STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-11
      *> rules: [1985-SR-XIV.2.2.3-11]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR11 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2096 there; a compiler that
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
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERM1" TO OUT-DEST (1).
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-12
      *> rules: [1985-SR-XIV.2.2.3-12]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR12 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2270 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERM1" TO OUT-DEST.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-13
      *> rules: [1985-SR-XIV.2.2.3-13]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.3 SR13 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDCNT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(5) VALUE "HELLO".
       01  DEST-CNT-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO DEST-CNT.
           MOVE 5 TO TXT-LEN.
           MOVE "TERM1" TO SYM-DEST (1).
           MOVE "TERM2" TO SYM-DEST (2).
           SEND OUT-CD FROM MSG WITH EMI.
           IF STAT-KEY = "30"
               DISPLAY "COUNT 2 REFUSED"
           ELSE
               DISPLAY "COUNT 2 ACCEPTED".
           MOVE DEST-CNT TO DEST-CNT-E
           DISPLAY DEST-CNT-E.
           EXIT PROGRAM.
       END PROGRAM CDCNT2.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-14
      *> rules: [1985-SR-XIV.2.2.3-14]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR14 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 8 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD IOCD FOR I-O
           SYMBOLIC TERMINAL IS IOTERM.
       01  IOREC PIC X(32).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-15
      *> rules: [1985-SR-XIV.2.2.3-15]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR15 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 7 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985
      *> audit's drafts pass (a draft that mismatched on an older build,
      *> re-run to MATCH with its expectation unchanged, witnesses-85g)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDDUP.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  COMM-IO FOR I-O
           MESSAGE DATE IS CD-DATE
           MESSAGE TIME IS CD-DATE
           SYMBOLIC TERMINAL IS CD-TERM
           TEXT LENGTH IS CD-LEN
           END KEY IS CD-END
           STATUS KEY IS CD-STAT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-2
      *> rules: [1985-SR-XIV.2.2.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR2 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 8 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINIT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CD-A FOR INITIAL INPUT.
       01  CD-A-REC PIC X(87).
       CD  CD-B FOR INITIAL INPUT.
       01  CD-B-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-3
      *> rules: [1985-SR-XIV.2.2.3-3]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.3 SR3 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORDR.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           STATUS KEY IS CD-STAT
           END KEY IS CD-END
           MESSAGE COUNT IS CD-COUNT
           SYMBOLIC QUEUE IS CD-QUEUE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CD CLAUSES ACCEPTED".
           EXIT PROGRAM.
       END PROGRAM CDORDR.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-4
      *> rules: [1985-SR-XIV.2.2.3-4]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR4 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 6 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-5
      *> rules: [1985-SR-XIV.2.2.3-5]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR5 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 7 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-REC PIC X(86).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
