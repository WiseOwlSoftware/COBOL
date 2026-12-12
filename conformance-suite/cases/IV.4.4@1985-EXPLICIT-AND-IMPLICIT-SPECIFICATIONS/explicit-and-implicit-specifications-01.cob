      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_4_1-p1
      *> rules: [1985-GR-IV.4.4.1-p1]
      *> accept: [85]
      *> files: [S05REF.cpy]
      *>---
      *> §1985:IV.4.4.1 p1 (EXPLICIT AND IMPLICIT SPECIFICATIONS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.4.1-p1: X names two items. A name copied into the
      * Procedure Division by COPY is an explicit reference, so the
      * copied text must make it unique; the group MOVE references
      * both X items implicitly, needing no qualification; PERFORM
      * VARYING initializes, modifies and evaluates I implicitly.
      * Run with cpy-ok/S05REF.cpy: accepted (control); with
      * cpy-bad/S05REF.cpy (unqualified X): refused at the copied line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05REFS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X       PIC X VALUE "1".
       01  G2.
           05  X       PIC X VALUE "2".
       77  I           PIC 9.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE G1 TO G2.
           DISPLAY "G2=" G2.
           PERFORM P2 VARYING I FROM 1 BY 1 UNTIL I > 3.
           MOVE I TO I-E
           DISPLAY "I=" I-E.
           COPY S05REF.
           EXIT PROGRAM.
       P2.
           MOVE I TO I-E
           DISPLAY "LOOP " I-E.
       END PROGRAM S05REFS.
      *>--- test
      *> id: 1985-GR-IV_4_4_2-3
      *> rules: [1985-GR-IV.4.4.2-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.4.2 GR3 (EXPLICIT AND IMPLICIT SPECIFICATIONS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XFERTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO XFERF
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  R PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-PARA.
           DISPLAY "IN DECLARATIVE " FS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER READ".
           CLOSE F.
           ALTER P1 TO PROCEED TO P3.
           DISPLAY "A".
       P1.
           GO TO P2.
       P2.
           DISPLAY "B".
           EXIT PROGRAM.
       P3.
           DISPLAY "C".
           EXIT PROGRAM.
       P4.
           DISPLAY "D".
           EXIT PROGRAM.
       END PROGRAM XFERTST.
      *>--- test
      *> id: 1985-GR-IV_4_4_2-L2_2
      *> rules: [1985-GR-IV.4.4.2-L2.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.4.2 GRL2.2 (EXPLICIT AND IMPLICIT SPECIFICATIONS).
      *> An output test. The second READ of P-SEC meets the at end
      *> condition with no AT END phrase, so the declarative D-SEC runs
      *> while PERFORM P-SEC is active: its statements are in that
      *> PERFORM's range (§1985:VI.6.21.4 GR11), and D3 is the last
      *> statement of a declarative section and not the PERFORM's
      *> exit, the state this rule names. What follows it is fixed by
      *> §1985:VII.4.4.4 GR10 c and §1985:VII.4.6.4 GR6: control
      *> returns to the statement after the READ, and the PERFORM ends
      *> at its own exit. A compiler that falls into E-SEC, or that
      *> ends the PERFORM at D3, prints other lines. Written by the
      *> refuter that overturned this row's derivation (kb/Work
      *> PB5791); the expected lines were derived before the run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L22USE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INF ASSIGN TO "L22USEF"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  INF.
       01  IREC PIC X(4).
       WORKING-STORAGE SECTION.
       77  FS  PIC XX.
       77  CNT PIC 9 VALUE 0.
       77  DCNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INF.
       D1.
           ADD 1 TO DCNT.
           IF DCNT > 2
               DISPLAY "D ENTERED TWICE, STOPPED"
               EXIT PROGRAM.
           DISPLAY "D1 STATUS " FS.
           GO TO D3.
       D2.
           DISPLAY "D2 SKIPPED".
       D3.
           DISPLAY "D3 LAST OF D".
       E-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       E1.
           DISPLAY "E1 FELL INTO NEXT DECLARATIVE".
           EXIT PROGRAM.
       END DECLARATIVES.
       M-SEC SECTION.
       M0.
           ADD 1 TO CNT.
           IF CNT > 1
               DISPLAY "M0 REENTERED, STOPPED"
               EXIT PROGRAM.
           OPEN OUTPUT INF.
           MOVE "ABCD" TO IREC.
           WRITE IREC.
           CLOSE INF.
           OPEN INPUT INF.
           PERFORM P-SEC.
           DISPLAY "AFTER PERFORM".
           CLOSE INF.
           EXIT PROGRAM.
       P-SEC SECTION.
       P1.
           READ INF.
           DISPLAY "READ1 " FS " " IREC.
           READ INF.
           DISPLAY "AFTER READ2 " FS.
       P2.
           DISPLAY "P2 EXIT OF PERFORM".
       END PROGRAM L22USE.
      *>--- test
      *> id: 1985-GR-IV_4_4_2-L2_5
      *> rules: [1985-GR-IV.4.4.2-L2.5]
      *> accept: [85]
      *>---
      *> §1985:IV.4.4.2 GRL2.5 (EXPLICIT AND IMPLICIT SPECIFICATIONS).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BEFORE CALL".
           CALL "SUBP".
           DISPLAY "AFTER CALL".
           EXIT PROGRAM.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       S1.
           DISPLAY "IN SUB".
       END PROGRAM SUBP.
      *>--- test
      *> id: 1985-GR-IV_4_4_2-p1
      *> rules: [1985-GR-IV.4.4.2-p1, 1985-GR-IV.4.4.2-p4, 1985-GR-IV.4.4.2-p6]
      *> accept: [85]
      *>---
      *> §1985:IV.4.4.2 p1; §1985:IV.4.4.2 p4; §1985:IV.4.4.2 p6
      *> (EXPLICIT AND IMPLICIT SPECIFICATIONS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.4.2-p1/p4/p6/L2.5/p7: statements run in written
      * order; GO TO and IF transfer explicitly; ALTER by itself does
      * not transfer, the altered GO TO does; EXIT PROGRAM in the
      * main (not called) program transfers nothing; a called program
      * that reaches its end program header, or has no Procedure
      * Division, executes an implicit EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05FLOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  N           PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A1".
           DISPLAY "A2".
           ALTER P2 TO PROCEED TO P4.
           DISPLAY "A3-AFTER-ALTER".
       P2.
           GO TO P3.
       P3.
           DISPLAY "NOT-P3".
       P4.
           DISPLAY "P4".
           IF N = 0 GO TO P5.
           DISPLAY "NOT-IF".
       P5.
           CALL "S05FEND".
           DISPLAY "BACK-FROM-END".
           CALL "S05FNOP".
           DISPLAY "BACK-FROM-NOPD".
           EXIT PROGRAM.
           DISPLAY "AFTER-EXIT-PROGRAM".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05FEND.
       PROCEDURE DIVISION.
       Q1.
           DISPLAY "IN-FEND".
       END PROGRAM S05FEND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05FNOP.
       END PROGRAM S05FNOP.
       END PROGRAM S05FLOW.
      *>--- test
      *> id: 1985-GR-IV_4_4_3-p1
      *> rules: [1985-GR-IV.4.4.3-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.4.3 p1 (EXPLICIT AND IMPLICIT SPECIFICATIONS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.4.3-p1: an attribute not specified explicitly
      * takes its default: N has no USAGE clause, so its usage is
      * DISPLAY, the same as the explicit USAGE DISPLAY of M; the
      * group G shows both stored as display characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05ATTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N       PIC 9(3) VALUE 123.
           05  M       PIC 9(3) USAGE IS DISPLAY VALUE 456.
       01  H REDEFINES G PIC X(6).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "G=" G.
           IF H = "123456" DISPLAY "DISPLAY-USAGE".
           EXIT PROGRAM.
       END PROGRAM S05ATTR.
      *>--- test
      *> id: 1985-GR-IV_4_4_4-T1_1
      *> rules: [1985-GR-IV.4.4.4-T1.1, 1985-GR-IV.4.4.4-T1.2, 1985-GR-IV.4.4.4-T1.3, 1985-GR-IV.4.4.4-T1.4, 1985-GR-IV.4.4.4-T1.5, 1985-GR-IV.4.4.4-T1.6, 1985-GR-IV.4.4.4-T1.7, 1985-GR-IV.4.4.4-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IV.4.4.4 Table 1 row 1; §1985:IV.4.4.4 Table 1 row 2;
      *> §1985:IV.4.4.4 Table 1 row 3; §1985:IV.4.4.4 Table 1 row 4;
      *> §1985:IV.4.4.4 Table 1 row 5; §1985:IV.4.4.4 Table 1 row 6;
      *> §1985:IV.4.4.4 Table 1 row 7; §1985:IV.4.4.4 p1 (EXPLICIT AND
      *> IMPLICIT SPECIFICATIONS). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-05.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.4.4-p1 and -T1.1 to -T1.7: every explicit scope
      * terminator of the 1985 table delimits its statement's scope.
      * Each conditional statement sits inside IF ... END-IF with a
      * DISPLAY after its terminator; the DISPLAY runs only if the
      * terminator ended the conditional phrase (no phrase triggers).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05TERM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "s05ix.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY FILE STATUS IS FS.
           SELECT SF ASSIGN TO "s05sort.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05  IX-KEY  PIC X(2).
           05  IX-VAL  PIC X(2).
       SD  SF.
       01  SF-REC      PIC X(2).
       WORKING-STORAGE SECTION.
       77  FS          PIC XX.
       77  ONE         PIC 9 VALUE 1.
       77  N           PIC 9(4) VALUE 10.
       77  S1          PIC X(6).
       77  S2          PIC X(3).
       77  S3          PIC X(3).
       77  U1          PIC X(4) VALUE "XY,Z".
       01  TB.
           05  TE      PIC X OCCURS 3 TIMES INDEXED BY TX.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           MOVE "ABC" TO TB.
           IF ONE = 1
               ADD 1 TO N ON SIZE ERROR
               DISPLAY "ERR" END-ADD
               MOVE N TO N-E
               DISPLAY "END-ADD " N-E
               MULTIPLY 2 BY N ON SIZE ERROR
               DISPLAY "ERR"
               END-MULTIPLY
               MOVE N TO N-E
               DISPLAY "END-MULTIPLY " N-E
               SET TX TO 1
               SEARCH TE AT END
               DISPLAY "ERR"
                   WHEN TE (TX) = "B" CONTINUE
               END-SEARCH
               DISPLAY "END-SEARCH"
               CALL "S05TSUB" ON OVERFLOW
               DISPLAY "ERR" END-CALL
               DISPLAY "END-CALL"
               PERFORM 2 TIMES ADD 1 TO N END-PERFORM
               MOVE N TO N-E
               DISPLAY "END-PERFORM " N-E
               COMPUTE N = N + 1 ON SIZE ERROR
               DISPLAY "ERR"
               END-COMPUTE
               MOVE N TO N-E
               DISPLAY "END-COMPUTE " N-E
               STRING "AB" "CD" DELIMITED BY SIZE INTO S1
                   ON OVERFLOW
                   DISPLAY "ERR" END-STRING
               DISPLAY "END-STRING " S1
               SUBTRACT 1 FROM N ON SIZE ERROR
               DISPLAY "ERR"
               END-SUBTRACT
               MOVE N TO N-E
               DISPLAY "END-SUBTRACT " N-E
               DIVIDE 2 INTO N ON SIZE ERROR
               DISPLAY "ERR"
               END-DIVIDE
               MOVE N TO N-E
               DISPLAY "END-DIVIDE " N-E
               UNSTRING U1 DELIMITED BY "," INTO S2 S3
                   ON OVERFLOW
                   DISPLAY "ERR" END-UNSTRING
               DISPLAY "END-UNSTRING " S2 S3
               EVALUATE N WHEN 0
               DISPLAY "ERR" END-EVALUATE
               DISPLAY "END-EVALUATE"
               IF N = 0
               DISPLAY "ERR" END-IF
               DISPLAY "END-IF"
           END-IF.
           PERFORM FILES.
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS SIN OUTPUT PROCEDURE IS SOUT.
           EXIT PROGRAM.
       FILES SECTION.
       F1.
           OPEN OUTPUT IX.
           MOVE "K1V1" TO IX-REC.
           IF ONE = 1
               WRITE IX-REC INVALID KEY
               DISPLAY "ERR" END-WRITE
               DISPLAY "END-WRITE " FS
           END-IF.
           CLOSE IX.
           OPEN I-O IX.
           MOVE "K1" TO IX-KEY.
           IF ONE = 1
               START IX KEY = IX-KEY INVALID KEY
               DISPLAY "ERR"
               END-START
               DISPLAY "END-START " FS
               READ IX NEXT AT END
               DISPLAY "ERR" END-READ
               DISPLAY "END-READ " IX-REC
               MOVE "V2" TO IX-VAL
               REWRITE IX-REC INVALID KEY
               DISPLAY "ERR" END-REWRITE
               DISPLAY "END-REWRITE " FS
               DELETE IX INVALID KEY
               DISPLAY "ERR" END-DELETE
               DISPLAY "END-DELETE " FS
           END-IF.
           CLOSE IX.
       SIN SECTION.
       SI1.
           MOVE "BB" TO SF-REC. RELEASE SF-REC.
           MOVE "AA" TO SF-REC. RELEASE SF-REC.
       SOUT SECTION.
       SO1.
           IF ONE = 1
               RETURN SF AT END
               DISPLAY "ERR" END-RETURN
               DISPLAY "END-RETURN " SF-REC
           END-IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05TSUB.
       PROCEDURE DIVISION.
       T1.
           EXIT PROGRAM.
       END PROGRAM S05TSUB.
       END PROGRAM S05TERM.
