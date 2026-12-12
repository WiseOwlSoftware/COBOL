      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf15_03
      *> rules: [1985-GR-VI.6.4.3-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.3 GR5 - "The name of each data item which
      *> satisfies the above conditions must be unique after
      *> application of the implied qualifiers." QQ occurs twice in G1,
      *> but QQ IN S1 IN G1 and QQ IN S2 IN G1 are each unique once
      *> the implied qualifiers (S1, S2 up to G1) are applied, so each
      *> pairs only with its namesake under the same qualifier in G2
      *> (condition 1: "the same qualifiers up to, but not including,
      *> D1 and D2"). S1 and S2 are groups on both sides and are no
      *> pair (condition 2); ZZ and DD have no partner.
      *> MOVE CORRESPONDING G1 TO G2: G2 = BB QQ(S2) RR(S1) QQ(S1) AA ZZ
      *>   = 5 4 3 2 1 0 -> 543210.
      *> ADD CORRESPONDING G1 TO G3: QQ IN S1 IN G3 = 10 + 2 = 12; QQ
      *>   IN G3 has no partner (G1 has no QQ directly under it) and
      *>   stays 20; AA = 10 + 1 = 11 -> 122011.
      *> A compiler that mixes the two QQ, or treats them as ambiguous
      *> and moves neither, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1503.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  AA  PIC 9 VALUE 1.
           05  S1.
               10  QQ  PIC 9 VALUE 2.
               10  RR  PIC 9 VALUE 3.
           05  S2.
               10  QQ  PIC 9 VALUE 4.
           05  BB  PIC 9 VALUE 5.
           05  DD  PIC 9 VALUE 6.
       01  G2.
           05  BB  PIC 9 VALUE 0.
           05  S2.
               10  QQ  PIC 9 VALUE 0.
           05  S1.
               10  RR  PIC 9 VALUE 0.
               10  QQ  PIC 9 VALUE 0.
           05  AA  PIC 9 VALUE 0.
           05  ZZ  PIC 9 VALUE 0.
       01  G3.
           05  S1.
               10  QQ  PIC 99 VALUE 10.
           05  QQ  PIC 99 VALUE 20.
           05  AA  PIC 99 VALUE 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "MOVE " G2.
           ADD CORRESPONDING G1 TO G3.
           DISPLAY "ADD " G3.
           EXIT PROGRAM.
       END PROGRAM G85BF1503.
      *>--- test
      *> id: 1985-GR-VI_6_4_6-p1
      *> rules: [1985-GR-VI.6.4.6-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.6 p1 (COMMON OPTIONS AND RULES FOR STATEMENTS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P01MULT.
      * 1985 VI.6.4.6 p1: ADD, COMPUTE, DIVIDE, MULTIPLY, SUBTRACT
      * may have multiple results; each receiver gets its own result.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9(3) VALUE 10.
       01  B   PIC 9(3) VALUE 20.
       01  C   PIC 9(3) VALUE 30.
       01  A-E PIC ZZ9.
       01  B-E PIC ZZ9.
       01  C-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "ADD " A-E " " B-E " " C-E.
           SUBTRACT 1 FROM A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "SUB " A-E " " B-E " " C-E.
           MULTIPLY 2 BY A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "MUL " A-E " " B-E " " C-E.
           DIVIDE 2 INTO A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "DIV " A-E " " B-E " " C-E.
           DIVIDE 5 INTO 100 GIVING A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "DVG " A-E " " B-E " " C-E.
           SUBTRACT 1 FROM 50 GIVING A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "SBG " A-E " " B-E " " C-E.
           COMPUTE A B C = 7 * 3.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "CMP " A-E " " B-E " " C-E.
           EXIT PROGRAM.
       END PROGRAM P01MULT.
      *>--- test
      *> id: 1985-GR-VI_6_4_7-p1
      *> rules: [1985-GR-VI.6.4.7-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.7 p1 (COMMON OPTIONS AND RULES FOR STATEMENTS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P02CLS.
      * 1985 VI.6.4.7 p1: "Except for the class condition" - a class
      * condition on content not compatible with the PICTURE is
      * defined: the NUMERIC test answers false.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N   PIC 9(3).
       01  GX REDEFINES G PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE "A1B" TO GX.
           IF N NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF.
           MOVE "123" TO GX.
           IF N NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P02CLS.
      *>--- test
      *> id: 1985-SR-VI_6_4_4-2
      *> rules: [1985-SR-VI.6.4.4-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.4.4 SR2 (COMMON OPTIONS AND RULES FOR STATEMENTS). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL0805 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985
      *> audit's drafts pass (a draft that mismatched on an older build,
      *> re-run to MATCH with its expectation unchanged, witnesses-85g)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(18) VALUE 1.
       01 B PIC V9 VALUE 0.
       01 C PIC 9(18) VALUE 2.
       PROCEDURE DIVISION.
       P1.
           ADD A TO B.
           DISPLAY "DONE".
           STOP RUN.
