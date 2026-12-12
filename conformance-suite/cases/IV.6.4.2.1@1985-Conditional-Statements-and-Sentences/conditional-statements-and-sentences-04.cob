      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_x31
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a SUBTRACT statement with the NOT ON SIZE ERROR phrase
      *> (a conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 10 of the program below writes a
      *> SUBTRACT statement with the NOT ON SIZE ERROR phrase without
      *> its scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 10 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               SUBTRACT 1 FROM N NOT ON SIZE ERROR DISPLAY "S"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x40
      *> rules: [1985-GR-IV.6.4.2.1.1-5, 1985-GR-IV.6.4.2.1.1.1-4]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR5 (1985-GR-IV.6.4.2.1.1-5) and
      *> §1985:IV.6.4.2.1.1.1 GR4 (1985-GR-IV.6.4.2.1.1.1-4). An output
      *> test, the accepted half: ADD, COMPUTE, DIVIDE, MULTIPLY and
      *> SUBTRACT, each with ON SIZE ERROR and with NOT ON SIZE ERROR
      *> and delimited by END-<verb>, stand as imperative-statement-1
      *> of an inline PERFORM. Derived from §1985:VI.6.4.2 (N PIC 9):
      *> 9+1, 2*5, a divisor of zero, 1*10 and 3-20 (absolute value 17)
      *> are size errors that leave N unchanged; 1+1=2, 2+1=3, 3/3=1,
      *> 1*4=4, 4-1=3 are not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X40.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               ADD 1 TO N ON SIZE ERROR
               MOVE N TO N-E
               DISPLAY "ADD SIZE ERROR " N-E
               END-ADD
               MOVE 1 TO N
               ADD 1 TO N
                   NOT ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "ADD NOT SIZE ERROR " N-E
               END-ADD
               COMPUTE N = N * 5
                   ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "COMPUTE SIZE ERROR " N-E
               END-COMPUTE
               COMPUTE N = N + 1
                   NOT ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "COMPUTE NOT SIZE ERROR " N-E
               END-COMPUTE
               DIVIDE 0 INTO N
                   ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "DIVIDE SIZE ERROR " N-E
               END-DIVIDE
               DIVIDE 3 INTO N
                   NOT ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "DIVIDE NOT SIZE ERROR " N-E
               END-DIVIDE
               MULTIPLY 10 BY N
                   ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "MULTIPLY SIZE ERROR " N-E
               END-MULTIPLY
               MULTIPLY 4 BY N
                   NOT ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "MULTIPLY NOT SIZE ERROR " N-E
               END-MULTIPLY
               SUBTRACT 1 FROM N
                   NOT ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "SUBTRACT NOT SIZE ERROR " N-E
               END-SUBTRACT
               SUBTRACT 20 FROM N
                   ON SIZE ERROR
                       MOVE N TO N-E
                       DISPLAY "SUBTRACT SIZE ERROR " N-E
               END-SUBTRACT
           END-PERFORM.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM G85X40.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-6
      *> rules: [1985-GR-IV.6.4.2.1.1-6]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR6 (Conditional Statements and Sentences).
      *> A refusal: the rule forbids line 13 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2796 there; a compiler that
      *> accepts it fails. Placed from written and run by the triage of
      *> the drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(80).
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-IN-AREA PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               RECEIVE CD-IN MESSAGE INTO WS-MSG NO DATA CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-7
      *> rules: [1985-GR-IV.6.4.2.1.1-7]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR7 (Conditional Statements and Sentences).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC X(3).
       01  E PIC X(5).
       PROCEDURE DIVISION.
       P1.
           STRING "ABCDE" DELIMITED BY SIZE INTO D
               ON OVERFLOW DISPLAY "OVF"
               NOT ON OVERFLOW DISPLAY "NOOVF".
           DISPLAY D.
           STRING "XY" DELIMITED BY SIZE INTO E
               ON OVERFLOW DISPLAY "OVF2"
               NOT ON OVERFLOW DISPLAY "NOOVF2".
           EXIT PROGRAM.
       END PROGRAM STRCOND.
      *>--- test
      *> id: g85_x32
      *> rules: [1985-GR-IV.6.4.2.1.1-7, 1985-GR-IV.6.4.2.1.1.1-6]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR7 (1985-GR-IV.6.4.2.1.1-7) and
      *> §1985:IV.6.4.2.1.1.1 GR6 (1985-GR-IV.6.4.2.1.1.1-6). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a STRING statement with the ON OVERFLOW phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 11 of the program below writes a
      *> STRING statement with the ON OVERFLOW phrase without its scope
      *> terminator as imperative-statement-1 of an inline PERFORM
      *> (§1985:VI.6.21.2), where only imperative statements may stand;
      *> that is the program's only fault. WiseOwl refuses line 11 at
      *> 85 with COBOL2796; a compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X32.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(4) VALUE "ABCD".
       01  S2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               STRING S1 DELIMITED BY SIZE INTO S2
                   ON OVERFLOW DISPLAY "O"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x33
      *> rules: [1985-GR-IV.6.4.2.1.1-7, 1985-GR-IV.6.4.2.1.1.1-6]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR7 (1985-GR-IV.6.4.2.1.1-7) and
      *> §1985:IV.6.4.2.1.1.1 GR6 (1985-GR-IV.6.4.2.1.1.1-6). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists a STRING statement with the NOT ON OVERFLOW phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 11 of the program below writes a
      *> STRING statement with the NOT ON OVERFLOW phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 11 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X33.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(4) VALUE "ABCD".
       01  S2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               STRING S1 DELIMITED BY SIZE INTO S2
                   NOT ON OVERFLOW DISPLAY "O"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x34
      *> rules: [1985-GR-IV.6.4.2.1.1-7, 1985-GR-IV.6.4.2.1.1.1-6]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR7 (1985-GR-IV.6.4.2.1.1-7) and
      *> §1985:IV.6.4.2.1.1.1 GR6 (1985-GR-IV.6.4.2.1.1.1-6). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists an UNSTRING statement with the ON OVERFLOW phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 11 of the program below writes an
      *> UNSTRING statement with the ON OVERFLOW phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 11 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X34.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(4) VALUE "ABCD".
       01  S2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               UNSTRING S1 INTO S2
                   ON OVERFLOW DISPLAY "O"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x35
      *> rules: [1985-GR-IV.6.4.2.1.1-7, 1985-GR-IV.6.4.2.1.1.1-6]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR7 (1985-GR-IV.6.4.2.1.1-7) and
      *> §1985:IV.6.4.2.1.1.1 GR6 (1985-GR-IV.6.4.2.1.1.1-6). A
      *> refusal. 'A conditional statement is one of the following'
      *> lists an UNSTRING statement with the NOT ON OVERFLOW phrase (a
      *> conditional phrase is one of the listed phrases), and an
      *> imperative statement 'is a conditional statement that is
      *> delimited by its explicit scope terminator'
      *> (§1985:IV.6.4.2.3.1). Line 11 of the program below writes an
      *> UNSTRING statement with the NOT ON OVERFLOW phrase without its
      *> scope terminator as imperative-statement-1 of an inline
      *> PERFORM (§1985:VI.6.21.2), where only imperative statements
      *> may stand; that is the program's only fault. WiseOwl refuses
      *> line 11 at 85 with COBOL2796; a compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X35.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(4) VALUE "ABCD".
       01  S2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               UNSTRING S1 INTO S2
                   NOT ON OVERFLOW DISPLAY "O"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: g85_x41
      *> rules: [1985-GR-IV.6.4.2.1.1-7, 1985-GR-IV.6.4.2.1.1.1-6]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 GR7 (1985-GR-IV.6.4.2.1.1-7) and
      *> §1985:IV.6.4.2.1.1.1 GR6 (1985-GR-IV.6.4.2.1.1.1-6). An output
      *> test, the accepted half: STRING and UNSTRING, each with ON
      *> OVERFLOW and with NOT ON OVERFLOW and delimited by END-STRING
      *> / END-UNSTRING, stand as imperative-statement-1 of an inline
      *> PERFORM. Derived: ABCD into 2 positions overflows before the
      *> third character (§1985:VI.6.25.4 GR9), into 4 positions does
      *> not; UNSTRING without DELIMITED BY examines as many characters
      *> as the receiving area holds, so one 2-character receiver
      *> leaves CD unexamined (§1985:VI.6.27.4 GR13b; overflow, GR17b)
      *> and two receivers examine all four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(4) VALUE "ABCD".
       01  S2 PIC X(2) VALUE SPACES.
       01  S4 PIC X(4) VALUE SPACES.
       01  U1 PIC X(2).
       01  U2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM
               STRING S1 DELIMITED BY SIZE INTO S2
                   ON OVERFLOW
                       DISPLAY "STRING OVERFLOW " S2
               END-STRING
               STRING S1 DELIMITED BY SIZE INTO S4
                   NOT ON OVERFLOW
                       DISPLAY "STRING NOT OVERFLOW " S4
               END-STRING
               UNSTRING S1 INTO U1
                   ON OVERFLOW
                       DISPLAY "UNSTRING OVERFLOW " U1
               END-UNSTRING
               UNSTRING S1 INTO U1 U2
                   NOT ON OVERFLOW
                       DISPLAY "UNSTRING NOT OVERFLOW " U1 U2
               END-UNSTRING
           END-PERFORM.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM G85X41.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-8
      *> rules: [1985-GR-IV.6.4.2.1.1-8]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1 GR8 (Conditional Statements and Sentences).
      *> A refusal: the rule forbids line 9 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2796 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO X ON SIZE ERROR
               CALL "SUB" ON EXCEPTION DISPLAY "E"
           END-ADD.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1-p1
      *> rules: [1985-GR-IV.6.4.2.1.1-p1, 1985-GR-IV.6.4.2.1.1.1-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1 p1; §1985:IV.6.4.2.1.1.1 p1 (Conditional
      *> Statements and Sentences). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-06.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.6.4.2.1.1-p1 / -IV.6.4.2.1.1.1-p1: a conditional
      * statement determines a truth value and the subsequent action
      * depends on it; a conditional phrase names the action taken on
      * that truth value.
      * Expect: IF-T / IF-F / SZ-ERR 99 / SZ-OK 50 / EOF / COND OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S06CND.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(4).
       WORKING-STORAGE SECTION.
       77  N   PIC 99 VALUE 99.
       77  K   PIC 99 VALUE 1.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           IF K = 1
           DISPLAY "IF-T" ELSE
           DISPLAY "IF-X".
           IF K = 2
           DISPLAY "IF-X" ELSE
           DISPLAY "IF-F".
           ADD 1 TO N ON SIZE ERROR
           MOVE N TO N-E
           DISPLAY "SZ-ERR " N-E
               NOT ON SIZE ERROR
               MOVE N TO N-E
               DISPLAY "SZ-NOT " N-E.
           MOVE 49 TO N.
           ADD 1 TO N ON SIZE ERROR
           MOVE N TO N-E
           DISPLAY "SZ-ERR " N-E
               NOT ON SIZE ERROR
               MOVE N TO N-E
               DISPLAY "SZ-OK " N-E.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END
           DISPLAY "EOF"
               NOT AT END
               DISPLAY "REC".
           CLOSE F1.
           DISPLAY "COND OK".
           EXIT PROGRAM.
       END PROGRAM CONDST.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_2-p1
      *> rules: [1985-GR-IV.6.4.2.1.2-p1, 1985-SR-IV.6.4.2.3.2-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.2 p1; §1985:IV.6.4.2.3.2 p1 (Conditional
      *> Statements and Sentences). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-07.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P01SENT.
      * 1985 IV.6.4.2: conditional, imperative and delimited scope
      * statements and sentences, self-checking.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9 VALUE 0.
       01 B    PIC 9 VALUE 0.
       01 C    PIC 9 VALUE 0.
       01 N    PIC 9 VALUE 0.
       01 S1   PIC X(4) VALUE "ABCD".
       01 S2   PIC X(2) VALUE SPACES.
       01  A-E PIC X.
       01  B-E PIC X.
       01  C-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      * Conditional sentence: an imperative statement, then a
      * conditional statement, ended by the separator period.
           MOVE 1 TO A IF A = 1
           DISPLAY "C1 THEN" ELSE
           DISPLAY "C1 X".
      * Imperative sentence: a sequence of imperative statements,
      * separated by a space, a comma and a semicolon.
           MOVE 2 TO A, MOVE 3 TO B; MOVE 4 TO C
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "I1 " A-E B-E C-E.
      * Delimited scope statement is imperative: it stands in an
      * imperative-statement position (ON SIZE ERROR of an ADD).
           MOVE 9 TO N.
           ADD 1 TO N ON SIZE ERROR
               ADD 5 TO A ON SIZE ERROR
               DISPLAY "WRONG" END-ADD
               MOVE A TO A-E
               DISPLAY "D1 A=" A-E
           END-ADD.
      * Footnote verbs without their conditional phrases are
      * imperative: STRING, COMPUTE, DIVIDE in SIZE ERROR.
           ADD 1 TO N ON SIZE ERROR
               STRING S1 DELIMITED BY SIZE INTO S2
               COMPUTE B = 7
               DIVIDE 2 INTO C
               MOVE B TO B-E
               MOVE C TO C-E
               DISPLAY "F1 S2=" S2 " B=" B-E " C=" C-E
           NOT ON SIZE ERROR
           DISPLAY "WRONG".
      * The imperative-statement is ended by a phrase of the
      * containing statement (NOT ON SIZE ERROR) or by a period.
           MOVE 0 TO N.
           ADD 1 TO N ON SIZE ERROR
           DISPLAY "WRONG"
           DISPLAY "WRONG"
           NOT ON SIZE ERROR
           DISPLAY "E1 A"
           DISPLAY "E1 B".
           MOVE N TO N-E
           DISPLAY "E2 N=" N-E.
      * Same-verb nesting: each END-ADD ends the most recent ADD.
           MOVE 9 TO N. MOVE 0 TO A.
           ADD 1 TO N ON SIZE ERROR
               ADD 1 TO A ON SIZE ERROR
               DISPLAY "WRONG"
                   NOT ON SIZE ERROR
                   DISPLAY "N1 INNER"
               END-ADD
               DISPLAY "N1 OUTER-SE"
           NOT ON SIZE ERROR
           DISPLAY "WRONG"
           END-ADD
           MOVE A TO A-E
           DISPLAY "N1 AFTER A=" A-E.
           EXIT PROGRAM.
       END PROGRAM P01SENT.
