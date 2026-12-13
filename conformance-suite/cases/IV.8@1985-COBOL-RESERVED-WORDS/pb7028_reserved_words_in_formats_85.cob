      *>--- conformance-case
      *> id: pb7028_reserved_words_in_formats_85
      *> rules: [1985-GR-IV.8-p1, 1985-SR-IV.8-T1, 1985-SR-IV.8-T2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.8 p1 (cite.py: OK): "The following
      *> is a list of COBOL reserved words for the seven required
      *> modules and the five optional modules." Each listed word is
      *> reserved: "A reserved word is a COBOL word that is one of a
      *> specified list of words which may be used in COBOL source
      *> programs, but which must not appear in the programs as
      *> user-defined words or system-names. Reserved words can only
      *> be used as specified in the general formats."
      *> (§1985:IV.4.2.2.1.3 p1, cite.py: OK). The program below uses,
      *> in the places the general formats give them, these words of
      *> the two tables of the list: ADD, ALL, ALPHABETIC, AND,
      *> ASCENDING, BLANK, CONTINUE, CORRESPONDING, DELIMITED, DIVIDE,
      *> ELSE, EVALUATE, GIVING, GREATER, INDEXED, INSPECT, INTO,
      *> JUSTIFIED, KEY, MULTIPLY, NUMERIC, OCCURS, OTHER, PERFORM,
      *> REDEFINES, REMAINDER, REPLACING, SEARCH, SET, SIZE, STRING,
      *> SUBTRACT, TALLYING, THAN, UNSTRING, UNTIL, USAGE, VALUE,
      *> VARYING, WHEN, ZERO.
      *> The data-names (SRC-TEXT, TALLY-N, AMT, ...) are none of them
      *> a listed word, as the rule requires of user-defined words.
      *> Derivation: AMT starts at 10. ADD 5 TO AMT gives 15, SUBTRACT
      *> 3 FROM AMT gives 12, MULTIPLY AMT BY 2 GIVING AMT gives 24,
      *> DIVIDE AMT BY 5 GIVING QUO REMAINDER REM-N gives quotient 4
      *> and remainder 4 (A shows 4 4 through the edited items).
      *> INSPECT SRC-TEXT TALLYING TALLY-N FOR ALL " " counts the
      *> three spaces of AB CD EF GH (B shows 3); INSPECT ...
      *> REPLACING ALL " " BY "-" gives AB-CD-EF-GH (C); UNSTRING it
      *> DELIMITED BY "-" INTO P1 and P2 gives AB and CD (D shows AB
      *> CD), STRING P2 and P1 DELIMITED BY SIZE INTO OUT gives CDAB
      *> (E). EVALUATE with WHEN AMT IS GREATER THAN 20 and WHEN OTHER
      *> takes the first branch for 24 (F BIG). SEARCH of the table
      *> with IX at 1 finds the entry whose key is 3, the third,
      *> WHEN-clause value C (G shows C). PERFORM VARYING IX FROM 1 BY
      *> 1 UNTIL IX GREATER 3 passes the three entries and shows 123
      *> (H shows 3 passes). The class tests NUM-CHECK IS NUMERIC and
      *> TXT IS ALPHABETIC are both true (I). MOVE CORRESPONDING moves
      *> the matching item (J shows A: G-TWO's item CA, a name shared
      *> with G-ONE, receives A).
      *> How it can fail: a compiler that does not know one of these
      *> words in its format (a statement refused or misread), or lets
      *> a user-defined word shadow it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028RSV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AMT PIC 9(3) VALUE 10 USAGE IS DISPLAY.
       01  QUO PIC 9(2).
       01  REM-N PIC 9(2).
       01  ED1 PIC Z9.
       01  ED2 PIC Z9.
       01  SRC-TEXT PIC X(11) VALUE "AB CD EF GH".
       01  TALLY-N PIC 99 VALUE ZERO.
       01  P1 PIC X(2).
       01  P2 PIC X(2).
       01  OUT-TXT PIC X(4).
       01  TBL-V PIC X(6) VALUE "1A2B3C".
       01  TBL REDEFINES TBL-V.
           05  ENT OCCURS 3 TIMES ASCENDING KEY IS EK INDEXED BY IX.
               10  EK PIC 9.
               10  EV PIC X.
       01  PASSES PIC 9 VALUE ZERO.
       01  TXT PIC X(3) VALUE "ABC" JUSTIFIED RIGHT.
       01  NUM-CHECK PIC 9(3) VALUE 123.
       01  BZ PIC 9(3) BLANK WHEN ZERO VALUE ZERO.
       01  G-ONE.
           05  CA PIC X VALUE "A".
           05  CB PIC X VALUE "B".
       01  G-TWO.
           05  CA PIC X VALUE SPACE.
           05  CC PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO AMT.
           SUBTRACT 3 FROM AMT.
           MULTIPLY AMT BY 2 GIVING AMT.
           DIVIDE AMT BY 5 GIVING QUO REMAINDER REM-N.
           MOVE QUO TO ED1.
           MOVE REM-N TO ED2.
           DISPLAY "A " ED1 " " ED2.
           INSPECT SRC-TEXT TALLYING TALLY-N FOR ALL " ".
           MOVE TALLY-N TO ED1.
           DISPLAY "B " ED1.
           INSPECT SRC-TEXT REPLACING ALL " " BY "-".
           DISPLAY "C " SRC-TEXT.
           UNSTRING SRC-TEXT DELIMITED BY "-" INTO P1 P2.
           DISPLAY "D " P1 " " P2.
           STRING P2 DELIMITED BY SIZE P1 DELIMITED BY SIZE
               INTO OUT-TXT.
           DISPLAY "E " OUT-TXT.
           EVALUATE TRUE
               WHEN AMT IS GREATER THAN 20 DISPLAY "F BIG"
               WHEN OTHER DISPLAY "F SMALL"
           END-EVALUATE.
           SET IX TO 1.
           SEARCH ENT
               AT END DISPLAY "G NONE"
               WHEN EK (IX) = 3 DISPLAY "G " EV (IX).
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX GREATER 3
               ADD 1 TO PASSES
           END-PERFORM.
           MOVE PASSES TO ED1.
           DISPLAY "H " ED1 " passes".
           IF NUM-CHECK IS NUMERIC AND TXT IS ALPHABETIC
               DISPLAY "I YES"
           ELSE
               CONTINUE
           END-IF.
           MOVE CORRESPONDING G-ONE TO G-TWO.
           DISPLAY "J " CA OF G-TWO.
           STOP RUN.
