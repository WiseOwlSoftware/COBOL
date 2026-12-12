      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5287_key_matches_password_with_trailing_space
      *> rules: [1985-GR-XIV.3.2.4-7, 1985-GR-XIV.3.3.4-6]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.2.4 GR7 and §1985:XIV.3.3.4 GR6 (THE DISABLE and ENABLE STATEMENTS). An output test.
      * X3.23-1985 XIV 3.2.4 general rule 7 and 3.3.4 general rule 6:
      * the statement is honored only if the KEY phrase matches the
      * system password. A password defined with a trailing space, or of
      * spaces alone, is matched by the same value, and the matching
      * compares alphanumeric operands, so trailing spaces differ in
      * neither.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYSPC.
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
       01  KEYX PIC X(10) VALUE SPACES.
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
           MOVE "{""queues"":[{""name"":""Q1"",""enabled"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE "false,""key"":"" ""}],""destinations"":[{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""D1"",""key"":""AB ""},{""name"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """D3"",""key"":"" ""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE SPACES TO IN-Q IN-S1 IN-S2 IN-S3 IN-SRC.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           DISABLE OUTPUT COUT WITH KEY "AB ".
           DISPLAY "D1 AB+SP " OUT-STAT.
           DISABLE OUTPUT COUT WITH KEY "AB".
           DISPLAY "D1 AB    " OUT-STAT.
           MOVE "D3" TO OUT-DEST (1).
           DISABLE OUTPUT COUT WITH KEY KEYX.
           DISPLAY "D3 KEYX  " OUT-STAT.
           MOVE "Q1" TO IN-Q.
           ENABLE INPUT CIN WITH KEY " ".
           DISPLAY "Q1 SPACE " IN-STAT.
           MOVE "D1" TO OUT-DEST (1).
           DISABLE OUTPUT COUT WITH KEY "XY".
           DISPLAY "D1 XY    " OUT-STAT.
           EXIT PROGRAM.
       END PROGRAM KEYSPC.
      *>--- test
      *> id: 1985-SR-XIV_3_2_3-1
      *> rules: [1985-SR-XIV.3.2.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.2.3 SR1 (THE DISABLE STATEMENT). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6170 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT.
       01  IN-REC PIC X(87).
       CD  CDOUT FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       P1.
           DISABLE INPUT CDOUT WITH KEY "PASSWORD".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_2_3-2
      *> rules: [1985-SR-XIV.3.2.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.2.3 SR2 (THE DISABLE STATEMENT). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6170 there; a compiler that accepts it
      *> fails. Placed from written and run by the triage of the drafts
      *> that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DISTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 COMMUNICATION SECTION.
000600 CD  CD-IN FOR INPUT STATUS KEY IS IN-ST.
000700 CD  CD-IO FOR I-O STATUS KEY IS IO-ST.
000800 PROCEDURE DIVISION.
000900 P1.
001000     DISABLE I-O TERMINAL CD-IN.
001100     STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_2_3-3
      *> rules: [1985-SR-XIV.3.2.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.2.3 SR3 (THE DISABLE STATEMENT). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6170 there; a compiler that accepts it
      *> fails. Placed from written and run by the triage of the drafts
      *> that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DISCHK.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 COMMUNICATION SECTION.
000600 CD  IN-CD FOR INPUT STATUS KEY IS IN-ST.
000700 CD  OUT-CD FOR OUTPUT STATUS KEY IS OUT-ST.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     DISABLE OUTPUT IN-CD.
001100     STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_2_3-4
      *> rules: [1985-SR-XIV.3.2.3-4]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.2.3 SR4: "Literal-1 or the content of the
      * data item referenced by identifier-1 must be defined as
      * alphanumeric." The numeric literal 123 is not, so the DISABLE
      * below is refused at 85 with COBOL6171 (kb/Work PB5082); it
      * compiled clean before. The accepted KEY forms are
      * pb5240_key_function_identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIS85SR4.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       P1.
           DISABLE OUTPUT CD-OUT WITH KEY 123.
           STOP RUN.
      *>--- test
      *> id: pb6150_disable_key_alphanumeric_edited
      *> rules: [1985-SR-XIV.3.2.3-4]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.2.3 SR4: "Literal-1 or the content of the
      * data item referenced by identifier-1 must be defined as
      * alphanumeric." KEY-EDT is PIC XXBXX, category alphanumeric
      * edited. IV 4.3.3 names alphanumeric and alphanumeric edited
      * as two of the five categories, and INSPECT treats an
      * "alphanumeric edited, numeric edited, or unsigned numeric"
      * item as alphanumeric only "as though it had been redefined"
      * (VI 6.18.4 GR3b), so an alphanumeric edited item is not
      * defined as alphanumeric. The DISABLE below is refused at 85
      * with COBOL6171 (kb/Work PB6150, PB5722); a plain PIC X(8) key
      * is accepted (pb6150_key_alphanumeric_85). The KEY phrase is
      * absent from 2002 on (pb4677-key-phrase-removed-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6150D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KEY-EDT PIC XXBXX VALUE "AB CD".
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           STATUS KEY IS STAT-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       P1.
           DISABLE OUTPUT CD-OUT WITH KEY KEY-EDT.
           STOP RUN.
