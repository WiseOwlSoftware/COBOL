      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-keyword-required-refused-85
      *> rules: [1985-SR-IV.2.1.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.2 (cite.py: OK): "key words and are required"
      *> MOVE written without its key word TO: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KW1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 X.
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: pb5924-spelling-refused-85
      *> rules: [1985-SR-IV.2.1.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.2 (cite.py: OK): "must be spelled correctly"
      *> The optional (not underlined) word THAN misspelled THN in a
      *> relation condition: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KW2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF X GREATER THN 0 DISPLAY "Y".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_2_1_2-p2
      *> rules: [1985-SR-IV.2.1.2-p2]
      *> portable: unverified
      *>---
      *> §1985:IV.2.1.2 p2 (DEFINITION OF A GENERAL FORMAT). A refusal:
      *> the rule forbids line 10 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL5506 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R06OMIT.
      * 1985 IV.2.1.2 p2: a lowercase word is an entry that must be
      * supplied by the user. MOVE omits identifier-1/literal-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       M.
           MOVE TO X.
           DISPLAY "X=" X.
           STOP RUN.
      *>--- test
      *> id: pb5924-level-number-legal-85
      *> rules: [1985-SR-IV.2.1.3-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.3 (cite.py: OK): "those specific level-numbers are required"
      *> A RENAMES entry with the level-number 66 its format prints:
      *> accepted; R spans A through B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC XX.
          05 B PIC XX.
       66 R RENAMES A THRU B.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO G.
           DISPLAY R.
           EXIT PROGRAM.
       END PROGRAM LV1.
      *>--- test
      *> id: pb5924-level-number-refused-85
      *> rules: [1985-SR-IV.2.1.3-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.3 (cite.py: OK): "those specific level-numbers are required"
      *> A RENAMES entry written with level-number 01 instead of the
      *> 66 its format prints: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC XX.
          05 B PIC XX.
       01 R RENAMES A THRU B.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO G.
           DISPLAY G.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_2_1_4-p1
      *> rules: [1985-SR-IV.2.1.4-p1, 1985-SR-IV.2.1.5-p2, 1985-SR-IV.2.1.5-p3, 1985-SR-IV.4.1-p1, 1985-SR-IV.4.2.1-p2, 1985-SR-IV.4.2.1-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.2.1.4 p1; §1985:IV.2.1.5 p2; §1985:IV.2.1.5 p3;
      *> §1985:IV.4.1 p1; §1985:IV.4.2.1 p2; §1985:IV.4.2.1 p3
      *> (DEFINITION OF A GENERAL FORMAT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-01.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * PB5453 pilot s-01: brackets omitted/specified, ellipsis repetition
      * of a single operand and of a bracketed group, characters outside
      * the COBOL set in literals, comment lines and comment-entries,
      * PICTURE and numeric-literal punctuation, separators in literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P01NOT.
       AUTHOR. A,B;C. D ~ @ # $ lower case & | ^ { } [ ].
      * comment line with ~ @ # lower case ! ? ` ^ { } [ ] \ |
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9(3) VALUE 1.
       01  B   PIC 9(3) VALUE 2.
       01  C   PIC 9(3) VALUE 3.
       01  E   PIC Z,ZZ9.99.
       01  F   PIC 9(3)V99.
       01  A-E PIC ZZ9.
       01  B-E PIC ZZ9.
       01  C-E PIC ZZ9.
       01  F-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO A.
           ADD 1 TO A ROUNDED.
           ADD 10 TO A B C.
           ADD 1.5 TO A ROUNDED B C ROUNDED.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY A-E " " B-E " " C-E.
           MOVE 1234.5 TO E.
           DISPLAY E.
           MOVE 1.25 TO F.
           MOVE F TO F-E
           DISPLAY F-E.
           DISPLAY "a,b;c. d ~@#{}[]|^".
           DISPLAY "X" " " "Y".
           EXIT PROGRAM.
       END PROGRAM P01NOT.
      *>--- test
      *> id: pb5924-braces-legal-85
      *> rules: [1985-SR-IV.2.1.4-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.4 (cite.py: OK): "must be either explicitly specified"
      *> INSPECT REPLACING with ALL chosen from the braces: ABA
      *> becomes BBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC XXX VALUE "ABA".
       PROCEDURE DIVISION.
       P1.
           INSPECT X REPLACING ALL "A" BY "B".
           DISPLAY X.
           EXIT PROGRAM.
       END PROGRAM BR1.
      *>--- test
      *> id: pb5924-braces-refused-85
      *> rules: [1985-SR-IV.2.1.4-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.4 (cite.py: OK): "must be either explicitly specified"
      *> INSPECT REPLACING with none of ALL, LEADING, FIRST (no option
      *> of the braces is a default): refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC XXX VALUE "ABA".
       PROCEDURE DIVISION.
       P1.
           INSPECT X REPLACING "A" BY "B".
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_2_1_4-p3
      *> rules: [1985-SR-IV.2.1.4-p3, 1985-SR-IV.2.1.4-p4]
      *> accept: [85]
      *>---
      *> §1985:IV.2.1.4 p3; §1985:IV.2.1.4 p4 (DEFINITION OF A GENERAL
      *> FORMAT). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-99.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R04OUTER.
      * 1985 IV.2.1.4 p3, p4: PROGRAM-ID (V-2) encloses COMMON and
      * INITIAL in choice indicators: one or both, in any order.
       PROCEDURE DIVISION.
       M.
           CALL "R04BOTH".
           CALL "R04BOTH".
           CALL "R04REV".
           CALL "R04ONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R04BOTH IS COMMON INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       B.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "BOTH N=" N-E.
           EXIT PROGRAM.
       END PROGRAM R04BOTH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R04REV IS INITIAL COMMON PROGRAM.
       PROCEDURE DIVISION.
       R.
           DISPLAY "REV".
           EXIT PROGRAM.
       END PROGRAM R04REV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R04ONE IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       O.
           DISPLAY "ONE".
           EXIT PROGRAM.
       END PROGRAM R04ONE.
       END PROGRAM R04OUTER.
      *>--- test
      *> id: 1985-SR-IV_2_1_6-p2
      *> rules: [1985-SR-IV.2.1.6-p2]
      *> portable: unverified
      *>---
      *> §1985:IV.2.1.6 p2 (DEFINITION OF A GENERAL FORMAT). A refusal:
      *> the rule forbids line 3 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0307 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * PB5453 pilot s-01: the separator period of a format is required
       IDENTIFICATION DIVISION.
       PROGRAM-ID P02PER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb5924-special-char-word-legal-85
      *> rules: [1985-SR-IV.2.1.7-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.7 (cite.py: OK): "are required when such portions"
      *> COMPUTE with its = and the relation > written: X is 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01  X-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE X = 1 + 2.
           IF X > 2
           MOVE X TO X-E
           DISPLAY X-E.
           EXIT PROGRAM.
       END PROGRAM SC1.
      *>--- test
      *> id: pb5924-special-char-word-refused-85
      *> rules: [1985-SR-IV.2.1.7-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.2.1.7 (cite.py: OK): "are required when such portions"
      *> COMPUTE without the special character word =: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE X 1 + 2.
           DISPLAY X.
           STOP RUN.
