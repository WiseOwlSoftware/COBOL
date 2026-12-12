      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIV_3_3_4-6
      *> rules: [1985-GR-XIV.3.3.4-6]
      *> accept: [85]
      *>---
      *> §1985:XIV.3.3.4 GR6 (THE ENABLE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 3.3.4 general rule 6: ENABLE is honored only
      * with the system password, of one to ten characters; else
      * status.
      * The program first defines its queues, sources and
      * destinations to this implementation's message control
      * system (the file mcs.json of the MCS directory).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENAGR6.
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
       01  GOOD-KEY PIC X VALUE "K".
       01  BAD-KEY PIC X VALUE "Z".
       COMMUNICATION SECTION.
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
           MOVE "{""destinations"":[{""name"":""D1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """enabled"":false,""key"":""ABCDEFGHIJ""},{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """name"":""D2"",""enabled"":false,""key"":"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """K""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE 5 TO OUT-LEN.
           MOVE "XX" TO OUT-STAT.
           ENABLE OUTPUT COUT WITH KEY "ABCDEFGHIX".
           DISPLAY "D1 BAD  " OUT-STAT.
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "D1 SEND " OUT-STAT " " OUT-ERR (1).
           ENABLE OUTPUT COUT WITH KEY "ABCDEFGHIJ".
           DISPLAY "D1 GOOD " OUT-STAT.
           SEND COUT FROM MSG WITH EMI.
           DISPLAY "D1 SEND " OUT-STAT.
           MOVE "D2" TO OUT-DEST (1).
           ENABLE OUTPUT COUT WITH KEY BAD-KEY.
           DISPLAY "D2 BAD  " OUT-STAT.
           ENABLE OUTPUT COUT WITH KEY GOOD-KEY.
           DISPLAY "D2 GOOD " OUT-STAT.
           ENABLE OUTPUT COUT WITH KEY GOOD-KEY.
           DISPLAY "D2 GOOD " OUT-STAT.
           EXIT PROGRAM.
       END PROGRAM ENAGR6.
      *>--- test
      *> id: pb5240_key_function_identifier
      *> rules: [1985-SR-IV.4.3.8.3.3-3, 1985-SR-XIV.3.3.3-4, 1985-SR-XIV.3.2.3-4]
      *> accept: [85]
      *>---
      * X3.23-1985 (Amendment 1) IV 4.3.8.3.3 SR3: "A function-
      * identifier which references an alphanumeric function may be
      * specified anywhere in the general formats that an identifier
      * is permitted". The KEY phrase of ENABLE (XIV 3.3.2) and
      * DISABLE (XIV 3.2.2) prints identifier-1 or literal-1, and
      * SR4 of each asks only that it "be defined as alphanumeric"
      * (kb/Work PB5240, PB5082). Each statement below is legal at
      * 85, so the program translates; it fails if any KEY operand is
      * refused. No MCS definitions exist, so the statements only set
      * their status keys; the program displays nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5240K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-K PIC X(8) VALUE "password".
       01 WS-G.
          05 WS-G1 PIC X(4) VALUE "PASS".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
            SYMBOLIC QUEUE IS IQ
            STATUS KEY IS IST.
       CD CD-OUT FOR OUTPUT
            DESTINATION COUNT IS ODC
            STATUS KEY IS OST
            SYMBOLIC DESTINATION IS ODS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           MOVE "QUEUEA" TO IQ.
           ENABLE INPUT CD-IN WITH KEY FUNCTION UPPER-CASE (WS-K).
           DISABLE INPUT CD-IN KEY FUNCTION REVERSE (WS-K).
           ENABLE OUTPUT CD-OUT KEY WS-K.
           DISABLE OUTPUT CD-OUT WITH KEY WS-G.
           ENABLE OUTPUT CD-OUT KEY "PASSWORD".
           EXIT PROGRAM.
       END PROGRAM PB5240K.
      *>--- test
      *> id: 1985-SR-XIV_3_3_3-1
      *> rules: [1985-SR-XIV.3.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.3.3 SR1 (THE ENABLE STATEMENT). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6170 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ENBTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 COMMUNICATION SECTION.
000600 CD  CDOUT FOR OUTPUT.
000700 01  CDOUT-REC PIC X(23).
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     ENABLE INPUT CDOUT WITH KEY "PASSWORD".
001100     STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_3_3-2
      *> rules: [1985-SR-XIV.3.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.3.3 SR2 (THE ENABLE STATEMENT). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6170 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE.
       CD  IO-CD FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ENABLE I-O TERMINAL IN-CD WITH KEY "KEY1".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_3_3-3
      *> rules: [1985-SR-XIV.3.3.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIV.3.3.3 SR3 (THE ENABLE STATEMENT). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6170 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ENBTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 COMMUNICATION SECTION.
000600 CD IN-CD FOR INPUT SYMBOLIC QUEUE IS IN-Q.
000700 CD OUT-CD FOR OUTPUT STATUS KEY IS OUT-ST.
000800 PROCEDURE DIVISION.
000900 P1.
001000     ENABLE OUTPUT IN-CD WITH KEY "PASSWORD".
001100     STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_3_3_3-4
      *> rules: [1985-SR-XIV.3.3.3-4]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.3.3 SR4: "Literal-1 or the content of the
      * data item referenced by identifier-1 must be defined as
      * alphanumeric." NUM-KEY is a numeric data item, so the ENABLE
      * below is refused at 85 with COBOL6171 (kb/Work PB5082); it
      * compiled clean before. The accepted KEY forms are
      * pb5240_key_function_identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENA85SR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-KEY PIC 9(5) VALUE 12345.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           STATUS KEY IS STAT-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       P1.
           ENABLE OUTPUT CD-OUT WITH KEY NUM-KEY.
           STOP RUN.
      *>--- test
      *> id: pb6150_enable_key_alphanumeric_edited
      *> rules: [1985-SR-XIV.3.3.3-4]
      *> portable: unverified
      *>---
      * X3.23-1985 XIV 3.3.3 SR4: "Literal-1 or the content of the
      * data item referenced by identifier-1 must be defined as
      * alphanumeric." KEY-EDT is PIC XXBXX, category alphanumeric
      * edited. IV 4.3.3 names alphanumeric and alphanumeric edited
      * as two of the five categories, and INSPECT treats an
      * "alphanumeric edited, numeric edited, or unsigned numeric"
      * item as alphanumeric only "as though it had been redefined"
      * (VI 6.18.4 GR3b), so an alphanumeric edited item is not
      * defined as alphanumeric. The ENABLE below is refused at 85
      * with COBOL6171 (kb/Work PB6150, PB5722); a plain PIC X(8) key
      * is accepted (pb6150_key_alphanumeric_85). The KEY phrase is
      * absent from 2002 on (pb4677-key-phrase-removed-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6150E.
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
           ENABLE OUTPUT CD-OUT WITH KEY KEY-EDT.
           STOP RUN.
      *>--- test
      *> id: pb5384_key_refmod_85
      *> rules: [1985-SR-XIV.3.3.3-4, 1985-SR-XIV.3.2.3-4]
      *> accept: [85]
      *>---
      * X3.23-1985 XIV 3.3.3 SR4 (ENABLE) and XIV 3.2.3 SR4 (DISABLE):
      * "Literal-1 or the content of the data item referenced by
      * identifier-1 must be defined as alphanumeric." A reference
      * modification of a numeric or numeric edited item is: "the
      * categories numeric, numeric edited, and alphanumeric edited
      * are considered class and category alphanumeric"
      * (IV 4.3.8.4.4 GR5). Each KEY below was refused because the
      * screen read the base item through the reference modification
      * (kb/Work PB5384); the program fails if any is refused. No MCS
      * definitions exist, so the statements only set their status
      * keys; the program displays nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5384F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-NUM PIC 9(4) VALUE 1234.
       01 K-EDT PIC ZZ9.99 VALUE " 12.50".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
            SYMBOLIC QUEUE IS IQ
            STATUS KEY IS IST.
       CD CD-OUT FOR OUTPUT
            DESTINATION COUNT IS ODC
            STATUS KEY IS OST
            SYMBOLIC DESTINATION IS ODS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           MOVE "QUEUEA" TO IQ.
           ENABLE INPUT CD-IN WITH KEY K-NUM (1:2).
           DISABLE INPUT CD-IN KEY K-NUM (3:).
           ENABLE OUTPUT CD-OUT KEY K-EDT (1:3).
           DISABLE OUTPUT CD-OUT WITH KEY K-EDT (2:2).
           EXIT PROGRAM.
       END PROGRAM PB5384F.
      *>--- test
      *> id: pb6150_key_alphanumeric_85
      *> rules: [1985-SR-XIV.3.3.3-4, 1985-SR-XIV.3.2.3-4]
      *> accept: [85]
      *>---
      * X3.23-1985 XIV 3.3.3 SR4 (ENABLE) and XIV 3.2.3 SR4
      * (DISABLE): "Literal-1 or the content of the data item
      * referenced by identifier-1 must be defined as alphanumeric."
      * KEY-PLAIN is PIC X(8), category alphanumeric, so both
      * statements are accepted; the program fails if either is
      * refused. The alphanumeric edited counterpart is refused
      * (pb6150_enable_key_alphanumeric_edited). No MCS definitions
      * exist, so the statements only set their status keys.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6150A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KEY-PLAIN PIC X(8) VALUE "PASSWORD".
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           STATUS KEY IS STAT-KEY
           SYMBOLIC DESTINATION IS DEST-NAME.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK"
           ENABLE OUTPUT CD-OUT WITH KEY KEY-PLAIN.
           DISABLE OUTPUT CD-OUT WITH KEY KEY-PLAIN.
           EXIT PROGRAM.
       END PROGRAM PB6150A.
