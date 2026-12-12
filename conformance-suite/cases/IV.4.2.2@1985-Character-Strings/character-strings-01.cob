      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_2_2_2-p1
      *> rules: [1985-GR-IV.4.2.2.2-p1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.2 p1 (Character-Strings). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.2.2.2-p1: only nonnumeric and numeric literals:
      * a hexadecimal literal X"41" is refused at 85 (control: "A").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P13HEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X"41".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1-1
      *> rules: [1985-SR-IV.4.2.2.1-1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1 SR1 (Character-Strings). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MAX        PIC 9(2) VALUE 4.
       01  MIN        PIC 9(2) VALUE 9.
       01  UPPER-CASE PIC X(5) VALUE "hello".
       01  REVERSE    PIC X(3) VALUE "ABC".
       01  INTEGER.
           02  NUMVAL PIC 9(2) VALUE 0.
       01  NUMVAL-E1 PIC Z9.
       01  NUMVAL-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-1.
           COMPUTE NUMVAL = FUNCTION MAX (MAX MIN).
           MOVE NUMVAL OF INTEGER TO NUMVAL-E1
           DISPLAY NUMVAL-E1.
           COMPUTE NUMVAL = FUNCTION MIN (MAX MIN).
           MOVE NUMVAL TO NUMVAL-E
           DISPLAY NUMVAL-E.
           DISPLAY FUNCTION UPPER-CASE (UPPER-CASE).
           DISPLAY FUNCTION REVERSE (REVERSE).
           DISPLAY UPPER-CASE REVERSE.
           PERFORM MOD.
           COMPUTE NUMVAL = FUNCTION INTEGER (MAX / 3 + MIN).
           MOVE NUMVAL TO NUMVAL-E
           DISPLAY NUMVAL-E.
           EXIT PROGRAM.
       MOD.
           COMPUTE NUMVAL = FUNCTION MOD (MIN MAX) + MAX.
           MOVE NUMVAL TO NUMVAL-E
           DISPLAY NUMVAL-E.
       END PROGRAM FNWORD.
      *>--- test
      *> id: g85_f03_02
      *> rules: [1985-SR-IV.4.2.2.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1 SR2 - LENGTH, RANDOM and SUM are each a
      *> function-name; RANDOM is also the reserved word of ACCESS MODE
      *> IS RANDOM in the same program, its class decided by context.
      *> Fails if FUNCTION LENGTH, SUM or RANDOM is refused or misvalued,
      *> or if ACCESS MODE IS RANDOM beside FUNCTION RANDOM is refused.
      *> Each numeric function is used in an arithmetic expression
      *> (COMPUTE), as §1985:IV.4.3.8.3.3 SR4 requires.
      *> The 1985 text states no value for RANDOM, only its bounds, so
      *> only the bounds are displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0302.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "g85f0302.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS R-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  R-KEY PIC 9(4).
       01  W-STR PIC X(7) VALUE "ABCDEFG".
       01  W-LEN PIC 9(4).
       01  W-SUM PIC 9(4).
       01  W-RND PIC 9V9(8).
       01  W-LEN-E PIC ZZZ9.
       01  W-SUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W-LEN = FUNCTION LENGTH (W-STR).
           MOVE W-LEN TO W-LEN-E
           DISPLAY W-LEN-E.
           COMPUTE W-SUM = FUNCTION SUM (10 20 30).
           MOVE W-SUM TO W-SUM-E
           DISPLAY W-SUM-E.
           COMPUTE W-RND = FUNCTION RANDOM (5).
           IF W-RND NOT < 0 AND W-RND < 1
               DISPLAY "RANDOM IN RANGE"
           ELSE
               DISPLAY "RANDOM OUT OF RANGE"
           END-IF.
           OPEN OUTPUT RFILE.
           MOVE 3 TO R-KEY.
           MOVE "REC3" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           MOVE SPACES TO R-REC.
           MOVE 3 TO R-KEY.
           READ RFILE INVALID KEY DISPLAY "READ INVALID".
           DISPLAY R-REC.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM G85F0302.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1-p1
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1 p1 (Character-Strings). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1567 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-SR-IV.4.2.2.1-p1 a COBOL word of 31 characters
      * exceeds "not more than 30 characters" (§1985:IV.4.2.2.1 p1).
      * CONTROL: w30_legal.cob, the same name one character shorter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W31REF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A23456789-123456789-123456789AB PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       P0.
           DISPLAY A23456789-123456789-123456789AB.
           STOP RUN.
      *>--- test
      *> id: pb5924-word-hyphen-legal-85
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1 (cite.py: OK): "the hyphen may not appear as the first"
      *> A word of letters, digits and inner hyphens: accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-1-B PIC 9 VALUE 7.
       01  A-1-B-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE A-1-B TO A-1-B-E
           DISPLAY A-1-B-E.
           EXIT PROGRAM.
       END PROGRAM WD1.
      *>--- test
      *> id: pb5924-word-trailing-hyphen-refused-85
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1 (cite.py: OK): "the hyphen may not appear as the first"
      *> A data-name ending with a hyphen: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WD2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX- PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       P1.
           DISPLAY WX-.
           STOP RUN.
      *>--- test
      *> id: pb5924-word-underscore-refused-85
      *> rules: [1985-SR-IV.4.2.2.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1 (cite.py: OK): "selected from the set of letters"
      *> A data-name with an underscore, a character outside letters,
      *> digits and the hyphen: refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WD3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W_X PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       P1.
           DISPLAY W_X.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1-p2
      *> rules: [1985-SR-IV.4.2.2.1-p2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1 p2 (Character-Strings). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * PB5453 s-99: 1985-SR-IV.4.2.2.1-p2, within one source program
      * a COBOL word may be a user-defined word and a function-name
      * (item 1b), and the context classifies each occurrence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1WORDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MAX     PIC 9(2) VALUE 5.
       01  RESULT  PIC 9(2) VALUE 0.
       01  RESULT-E PIC Z9.
       01  MAX-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE RESULT = FUNCTION MAX (MAX 9 2).
           IF RESULT = 9 AND MAX = 5
               DISPLAY "WORDS-OK"
           ELSE
               MOVE RESULT TO RESULT-E
               MOVE MAX TO MAX-E
               DISPLAY "WORDS-BAD " RESULT-E " " MAX-E.
           EXIT PROGRAM.
       END PROGRAM G1WORDS.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_4-p1
      *> rules: [1985-SR-IV.4.2.2.4-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.4 p1 (Character-Strings). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.4-p1: a comment-entry may be any combination
      * of characters from the computer's character set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTENT.
       AUTHOR. o'Brien "unbalanced {braces} ~ ^ | \ @ # $ % & ; ,
           lower case, digits 0123 and a period. PROCEDURE DIVISION.
       INSTALLATION. any < > = + - * / ( ) : ! ? _ text.
       DATE-WRITTEN. 21/11/2026 -- "quoted" and 'single'.
       DATE-COMPILED. whatever.
       SECURITY. NONE; COPY REPLACE END-PROGRAM words.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMMENT-ENTRIES ACCEPTED".
           EXIT PROGRAM.
       END PROGRAM CMTENT.
