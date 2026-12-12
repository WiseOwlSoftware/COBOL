      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-rel-usage-index-alnum-85
      *> rules: [1985-SR-VI.6.3.1.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.1 (cite.py: OK): "for all other
      *> comparisons, the operands must have the same usage"
      *> An index data item (usage INDEX) compared with an alphanumeric
      *> item (usage DISPLAY): refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX INDEX.
       01  A4 PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       P0.
           IF IX = A4 DISPLAY "Y" ELSE DISPLAY "N".
           STOP RUN.
      *>--- test
      *> id: pb5924-rel-usage-same-85
      *> rules: [1985-SR-VI.6.3.1.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.1 (cite.py: OK): "for all other
      *> comparisons, the operands must have the same usage"
      *> Two numeric operands of different usage (permitted regardless
      *> of USAGE), and a numeric and a nonnumeric operand both of usage
      *> DISPLAY: compile and compare.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC PIC 99 COMP VALUE 12.
       01  ND PIC 99 VALUE 12.
       01  AX PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P0.
           IF NC = ND DISPLAY "T1 Y" ELSE DISPLAY "T1 N".
           IF ND = AX DISPLAY "T2 Y" ELSE DISPLAY "T2 N".
           IF AX = "12" DISPLAY "T3 Y" ELSE DISPLAY "T3 N".
           EXIT PROGRAM.
       END PROGRAM PB5924L.
      *>--- test
      *> id: pb5924-rel-op-paren-85
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.1 (cite.py: OK): "A space must
      *> precede and follow each reserved word comprising the relational
      *> operator"
      *> A parenthesis does not stand in for the space: GREATER followed
      *> by '(' with no space: refused. DEFECT today: it compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       01  M  PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P0.
           IF N GREATER(M) DISPLAY "Y" ELSE DISPLAY "N".
           STOP RUN.
      *>--- test
      *> id: pb5924-rel-op-spaced-85
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.1 (cite.py: OK): "A space must
      *> precede and follow each reserved word comprising the relational
      *> operator"
      *> Each relational operator, words and relation characters, with a
      *> space before and after: compiles and compares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       01  M  PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P0.
           IF N > M DISPLAY "T1 Y" ELSE DISPLAY "T1 N".
           IF N NOT = M DISPLAY "T2 Y" ELSE DISPLAY "T2 N".
           IF N >= ( M ) DISPLAY "T3 Y" ELSE DISPLAY "T3 N".
           IF N IS NOT GREATER THAN M DISPLAY "T4 Y"
               ELSE DISPLAY "T4 N".
           IF N LESS M DISPLAY "T5 Y" ELSE DISPLAY "T5 N".
           EXIT PROGRAM.
       END PROGRAM PB5924Q.
      *>--- test
      *> id: pb5924-rel-op-unspaced-85
      *> rules: [1985-SR-VI.6.3.1.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.1 (cite.py: OK): "A space must
      *> precede and follow each reserved word comprising the relational
      *> operator"
      *> '=' is a relation character, a special character word and so a
      *> reserved word (IV.4.2.2.1.3.1): N=M has no space around it:
      *> refused. DEFECT today: it compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       01  M  PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       P0.
           IF N=M DISPLAY "Y" ELSE DISPLAY "N".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_3_1_2-p9
      *> rules: [1985-SR-VI.6.3.1.2-p9]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.1.2 p9 (Simple Conditions). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6916 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10Y.
      * VI.6.3.1.2 p9: class-name test not on numeric
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U3       PIC 9(3) VALUE 123.
       01  X3       PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P0.
           IF U3 IS HEXD DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
      *>--- test
      *> id: pb5924-switch-mnemonic-85
      *> rules: [1985-SR-VI.6.3.1.4-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.4 (cite.py: OK): "must be named
      *> in the SPECIAL-NAMES paragraph"
      *> The switch is named but no on or off value is: its mnemonic-
      *> name is no switch-status condition: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1.
       PROCEDURE DIVISION.
       P0.
           IF SW1 DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
      *>--- test
      *> id: pb5924-switch-status-85
      *> rules: [1985-SR-VI.6.3.1.4-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.1.4 (cite.py: OK): "must be named
      *> in the SPECIAL-NAMES paragraph"
      *> Condition-names the SPECIAL-NAMES paragraph names for a
      *> switch's on and off status: compiles; exactly one of the pair
      *> is true, and each follows a SET of the switch (VI.6.23 format
      *> 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
       PROCEDURE DIVISION.
       P0.
           IF SW1-ON AND NOT SW1-OFF OR SW1-OFF AND NOT SW1-ON
               DISPLAY "T1 OK" ELSE DISPLAY "T1 BAD".
           SET SW1 TO ON.
           IF SW1-ON DISPLAY "T2 ON" ELSE DISPLAY "T2 OFF".
           SET SW1 TO OFF.
           IF SW1-OFF DISPLAY "T3 OFF" ELSE DISPLAY "T3 ON".
           EXIT PROGRAM.
       END PROGRAM PB5924R.
