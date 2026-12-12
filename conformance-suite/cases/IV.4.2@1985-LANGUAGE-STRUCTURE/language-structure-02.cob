      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_2_1-9
      *> rules: [1985-SR-IV.4.2.1-9]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.1 SR9 (LANGUAGE STRUCTURE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(4) VALUE " AB".
       01  WS-N PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           MOVE 1.25 TO WS-N.
           DISPLAY "[" WS-A "]".
           DISPLAY WS-N.
           EXIT PROGRAM.
       END PROGRAM SEPTST.
      *>--- test
      *> id: 1985-SR-IV_4_2_1-p1
      *> rules: [1985-SR-IV.4.2.1-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.1 p1 (LANGUAGE STRUCTURE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * PB5453 s-99: 1985-SR-IV.4.2.1-p1, a separator is one character
      * or two contiguous characters (space; comma, semicolon, period
      * each with a space; parentheses; quotation mark; colon;
      * pseudo-text delimiter ==).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1SEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9(2) VALUE 3.
       01  B   PIC 9(2) VALUE 4.
       01  C   PIC 9(2) VALUE 0.
       01  T   PIC X(5) VALUE "ABCDE".
       01  R   PIC X(2) VALUE SPACES.
       01  TB.
           05  E  PIC 9 OCCURS 3 TIMES.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           REPLACE ==XADD== BY ==ADD==.
           MOVE 1 TO E (1); MOVE 2 TO E (2), MOVE 3 TO E (3).
           XADD A, B GIVING C.
           MOVE T (2:2) TO R.
           REPLACE OFF.
           IF C = 7 AND R = "BC" AND E (3) = 3
               DISPLAY "SEP-OK"
           ELSE
               MOVE C TO C-E
               DISPLAY "SEP-BAD " C-E " " R.
           EXIT PROGRAM.
       END PROGRAM G1SEP.
      *>--- test
      *> id: 1985-SR-IV_4_2_2-p1
      *> rules: [1985-SR-IV.4.2.2-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2 p1 (LANGUAGE STRUCTURE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-SR-IV.4.2.2-p1 character-strings: COBOL
      * words, a literal, a PICTURE character-string and a comment-
      * entry, each delimited by separators (§1985:IV.4.2.2 p1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSTR.
       AUTHOR. A COMMENT-ENTRY; "IS NOT, A LITERAL" 9(5)V99.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-1    PIC S9(3)V99, VALUE -12.5.
       01  EDT-1    PIC ZZ9.99-.
       01  TXT-1    PIC X(5); VALUE "AB,CD".
       PROCEDURE DIVISION.
       P0.
           MOVE NUM-1 TO EDT-1.
           DISPLAY EDT-1 " " TXT-1.
           EXIT PROGRAM.
       END PROGRAM CHARSTR.
