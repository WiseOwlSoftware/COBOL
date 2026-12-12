      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_3_8_2_4-1
      *> rules: [1985-GR-IV.4.3.8.2.4-1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.2.4 GR1 (Subscripting). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 3 TIMES.
       01  I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO TBL.
           DISPLAY ELT (1).
           MOVE 3 TO I.
           DISPLAY ELT (I).
           MOVE 2 TO I.
           DISPLAY ELT (I).
           EXIT PROGRAM.
       END PROGRAM SUBTST.
      *>--- test
      *> id: g85_f04_07
      *> rules: [1985-GR-IV.4.3.8.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.2.4 GR3 - "The value of the index referenced by
      *> index-name-1 must be initialized before it is used as a subscript.
      *> An index may be given an initial value by either a PERFORM
      *> statement with the VARYING phrase, a SEARCH statement with the ALL
      *> phrase, or a SET statement. An index may be modified only by the
      *> PERFORM, SEARCH, and SET statements." The table holds A..E. Every
      *> use of IX as a subscript follows one of the three initializers.
      *> S: SET IX TO 3 gives C; SET IX UP BY 1 (a modification by SET)
      *> gives D. P: PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 5 visits
      *> ABCDE. A: SEARCH ALL for key B leaves IX at occurrence 2, shown
      *> through SET N TO IX (02). Q: a serial SEARCH from SET IX TO 1
      *> modifies IX until key E matches (05). A compiler that did not
      *> store into the index from any of the three fails a line.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0407.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TV  PIC X(5) VALUE "ABCDE".
       01  T REDEFINES TV.
           05  E OCCURS 5 TIMES ASCENDING KEY IS EK INDEXED BY IX.
               10  EK  PIC X.
       01  BUF PIC X(5) VALUE SPACES.
       01  N   PIC 99 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           DISPLAY "S " EK (IX).
           SET IX UP BY 1.
           DISPLAY "S " EK (IX).
           MOVE 0 TO N.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 5
               ADD 1 TO N
               MOVE EK (IX) TO BUF (N:1)
           END-PERFORM.
           DISPLAY "P " BUF.
           SEARCH ALL E
               AT END DISPLAY "A NOT FOUND"
               WHEN EK (IX) = "B"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "A " EK (IX) " " N-E
           END-SEARCH.
           SET IX TO 1.
           SEARCH E
               AT END DISPLAY "Q NOT FOUND"
               WHEN EK (IX) = "E"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "Q " EK (IX) " " N-E
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM G85F0407.
      *>--- test
      *> id: w85_1985-SR-IV_4_3_8_2_3
      *> rules: [1985-SR-IV.4.3.8.2.3-1, 1985-SR-IV.4.3.8.2.3-2, 1985-SR-IV.4.3.8.2.3-3, 1985-SR-IV.4.3.8.2.3-4, 1985-SR-IV.4.3.8.2.3-6, 1985-SR-IV.4.3.8.2.3-7]
      *> accept: [85]
      *>---
      *> Rows 1985-SR-IV.4.3.8.2.3-1, -2, -3, -4, -6 and -7
      *>   (subscripting): one program of the legal forms,
      *>   each leg using the form a rule governs.
      *> SR1 §1985:IV.4.3.8.2.3 SR1: "The data description
      *>   entry containing data-name-1 or the data-name
      *>   associated with condition-name-1 must contain an
      *>   OCCURS clause or must be subordinate to a data
      *>   description entry which contains an OCCURS clause."
      *>   COL is subordinate to ROW, whose OCCURS clause
      *>   makes it a table element, and the condition-name
      *>   IS-G is associated with COL. SR2 §1985:IV.4.3.8.2.3
      *>   SR2: "When more than one subscript is required, the
      *>   subscripts are written in the order of successively
      *>   less inclusive dimensions of the table." COL (2, 3)
      *>   names ROW 2 then COL 3, two subscripts for two
      *>   OCCURS clauses. SR3 §1985:IV.4.3.8.2.3 SR3: "Index-
      *>   name-1 must correspond to a data description entry
      *>   in the hierarchy of the table being referenced
      *>   which contains an INDEXED BY phrase specifying that
      *>   index-name." RX is named in INDEXED BY of ROW and
      *>   CX of COL. SR6 §1985:IV.4.3.8.2.3 SR6: "Integer-1
      *>   may be signed and, if signed, it must be positive."
      *>   COL (+2, +2) uses positive signed integers. SR4
      *>   §1985:IV.4.3.8.2.3 SR4: "Each table element
      *>   reference must be subscripted except when such
      *>   reference appears:" the subject of a SEARCH (b) and
      *>   the KEY IS phrase (d) name the table element EL and
      *>   the key EK without subscripts. SR7
      *>   §1985:IV.4.3.8.2.3 SR7: "The subscript ALL may be
      *>   used only when the subscripted identifier is used
      *>   as a function argument" NV (ALL) is the argument of
      *>   FUNCTION MAX.
      *> Derivation. The table RAW holds the twelve letters A
      *>   to L as three rows of four: ABCD EFGH IJKL. A: COL
      *>   (2, 3) is the third letter of row 2, G. B: N is 2,
      *>   so COL (3, 1) is I. C: RX is 1 and CX is 2, so COL
      *>   (RX + 1, CX - 1) is COL (2, 1), E. D: COL (+2, +2)
      *>   is F. E: COL (2, 3) is G, so the condition IS-G (2,
      *>   3) is true. F: COL (1, 1) is A, so it is false. G:
      *>   the serial SEARCH starts at RX 1 and finds J, the
      *>   second letter of row 3, at RX 3. H: the keys of TB2
      *>   are 1 2 3 with values A B C; the key 2 gives B. I:
      *>   the largest of 4 8 3 is 8, shown in PIC ZZ9 as two
      *>   spaces and 8.
      *> How it can fail: a compiler that refuses a form
      *>   above, mis-orders the subscripts, or misapplies the
      *>   relative subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RAW   PIC X(12) VALUE "ABCDEFGHIJKL".
       01  TBL REDEFINES RAW.
           05  ROW OCCURS 3 TIMES INDEXED BY RX.
               10  COL PIC X OCCURS 4 TIMES INDEXED BY CX.
                   88  IS-G VALUE "G".
       01  RAWK  PIC X(6) VALUE "1A2B3C".
       01  TB2 REDEFINES RAWK.
           05  EL OCCURS 3 TIMES ASCENDING KEY IS EK INDEXED BY EX.
               10  EK PIC 9.
               10  EV PIC X.
       01  RAWN  PIC X(3) VALUE "483".
       01  TB3 REDEFINES RAWN.
           05  NV PIC 9 OCCURS 3 TIMES.
       01  N     PIC 9 VALUE 2.
       01  E-NU  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " COL (2, 3).
           DISPLAY "B " COL (N + 1, N - 1).
           SET RX TO 1.
           SET CX TO 2.
           DISPLAY "C " COL (RX + 1, CX - 1).
           DISPLAY "D " COL (+2, +2).
           IF IS-G (2, 3)
               DISPLAY "E TRUE"
           ELSE
               DISPLAY "E FALSE".
           IF IS-G (1, 1)
               DISPLAY "F TRUE"
           ELSE
               DISPLAY "F FALSE".
           SET RX TO 1.
           SEARCH ROW
               AT END DISPLAY "G NOT FOUND"
               WHEN COL (RX, 2) = "J" DISPLAY "G FOUND"
           END-SEARCH.
           SET EX TO 1.
           SEARCH ALL EL
               AT END DISPLAY "H NOT FOUND"
               WHEN EK (EX) = 2 DISPLAY "H " EV (EX)
           END-SEARCH.
           COMPUTE E-NU = FUNCTION MAX (NV (ALL)).
           DISPLAY "I " E-NU.
           EXIT PROGRAM.
       END PROGRAM W85SUBS.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_2_3-4
      *> rules: [1985-SR-IV.4.3.8.2.3-4]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.2.3 SR4 (Subscripting). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2270 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 3 TIMES.
       01  X PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE ELEM TO X.
           STOP RUN.
      *>--- test
      *> id: pb5627-linage-occurs-85
      *> rules: [1985-SR-IV.4.3.8.2.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5627. §1985:IV.4.3.8.2.3 SR4 (cite.py: OK): "Each table
      *> element reference must be subscripted except when such reference
      *> appears" in a USE FOR DEBUGGING statement, as the subject of a
      *> SEARCH, in a REDEFINES clause or in the KEY IS phrase of an
      *> OCCURS clause. The LINAGE clause is none of them, so LINAGE IS
      *> T-LINES, a table element named without a subscript, is refused
      *> at COBOL-85 under that rule. COBOL-85 has no rule that an operand
      *> "shall not be subject to any OCCURS clauses" (that is
      *> §2023:13.18.34.3 SR1), so the refusal must name the 1985 rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "pb5627a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE LINAGE IS T-LINES LINES.
       01  PREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-T.
           05  T-LINES PIC 99 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_2_3-5
      *> rules: [1985-SR-IV.4.3.8.2.3-5]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.2.3 SR5 (Subscripting). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 3 TIMES.
       01  IDX PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO ELT (IDX).
           DISPLAY ELT (1).
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_2_3-5-renames-alias
      *> rules: [1985-SR-IV.4.3.8.2.3-5]
      *> accept: [85]
      *>---
      *> kb/Work PB5477 - A LEVEL-66 RENAMES OF ONE NUMERIC INTEGER ITEM AS A SUBSCRIPT.
      *> §1985:IV.4.3.8.2.3 SR5: "Data-name-2 may be qualified and must be a numeric
      *> elementary item representing an integer." §1985:VI.5.11.4 GR2: "all of the
      *> data attributes of data-name-2 become the data attributes for data-name-1",
      *> so RN (RENAMES GA, GA PIC 9) is a numeric elementary integer item and a legal
      *> subscript and reference-modification position (§1985:IV.4.3.8.4).
      *>   GA = 3: ELT (RN) is ELT (3) = "C"; ADD 1 TO RN makes GA 4, so ELT (RN) is
      *>   "D", ELT (RN - 1) is "C", and TBL (RN:2) is positions 4-5 = "DE".
      *> Each DISPLAY fails if the alias is read as anything but GA: the generated
      *> program did not compile before this fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBRNAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 5 TIMES.
       01  GR.
           05 GA PIC 9 VALUE 3.
           05 GB PIC 9 VALUE 4.
       66  RN RENAMES GA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO TBL.
           DISPLAY "J1 " ELT (RN).
           ADD 1 TO RN.
           DISPLAY "J2 " ELT (RN).
           DISPLAY "J3 " ELT (RN - 1).
           DISPLAY "J4 " TBL (RN:2).
           EXIT PROGRAM.
       END PROGRAM SUBRNAL.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_2_3-6
      *> rules: [1985-SR-IV.4.3.8.2.3-6]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.2.3 SR6 (Subscripting). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X(3) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO ELEM (-1).
           DISPLAY ELEM (1).
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_2_3-7
      *> rules: [1985-SR-IV.4.3.8.2.3-7]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.2.3 SR7 (Subscripting). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2363 there; a compiler that accepts it fails.
      *> Placed from written and run by the witness-drafting pass (a
      *> rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1.
           02  E1 OCCURS 3 TIMES PIC 9 VALUE 2.
       01  W1 PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-1.
           COMPUTE W1 = FUNCTION SUM (E1 (ALL)).
           DISPLAY W1.
           MOVE E1 (ALL) TO W1.
           DISPLAY W1.
           STOP RUN.
