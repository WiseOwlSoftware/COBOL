      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_2_1-2
      *> rules: [1985-SR-IV.4.2.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.1 SR2 (LANGUAGE STRUCTURE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(3) VALUE 5.
       01  B PIC 9(3) VALUE 7.
       01  B-E PIC ZZ9.
       01  A-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           ADD A, B GIVING B;
           MOVE B TO B-E
           DISPLAY "SUM", " ", B-E.
           MOVE 1 TO A;
           MOVE A TO A-E
           DISPLAY "A="; A-E.
           EXIT PROGRAM.
       END PROGRAM SEPTEST.
      *>--- test
      *> id: pb5867_picture_separator_85
      *> rules: [1985-SR-IV.4.2.1-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5867 - §1985:IV.4.2.1 SR2: "the punctuation
      *> characters comma and semicolon, immediately followed by a
      *> space, are separators that may be used anywhere the
      *> separator space is used". The word PICTURE (PIC, and its IS)
      *> and the character-string are separated by the separator
      *> space, so a comma or semicolon and a space may stand there.
      *> The test is the space after it: in PIC ,999 the comma is the
      *> string's first character, the comma insertion symbol.
      *>   A  PIC, X(3)          X(3)   "ABC"            A=ABC
      *>   B  PICTURE; 9(3)      9(3)   12               B=012
      *>   C  PICTURE IS, X(2)   X(2)   "CD"             C=CD
      *>   D  PIC IS; 99         99     7                D=07
      *>   E  PIC ,999           ,999   MOVE 5: ",005"   E=,005
      *>   F  PICTURE , 9(2)     9(2)   4                F=04
      *>   G  PIC 9,999;         9,999  MOVE 1234        G=1,234
      *>   I  PIC, at line end   9(2)   55               I=55
      *> The defect refused A to D, F and I (COBOL0001 or COBOL2419).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5867A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC, X(3) VALUE "ABC".
       01  B PICTURE; 9(3) VALUE 12.
       01  C PICTURE IS, X(2) VALUE "CD".
       01  D PIC IS; 99 VALUE 7.
       01  E PIC ,999.
       01  F PICTURE , 9(2) VALUE 4.
       01  G PIC 9,999; USAGE DISPLAY.
       01  I PIC,
               9(2) VALUE 55.
       01  B-E PIC ZZ9.
       01  D-E PIC Z9.
       01  F-E PIC Z9.
       01  I-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO E.
           MOVE 1234 TO G.
           MOVE B TO B-E
           MOVE D TO D-E
           DISPLAY "A=" A " B=" B-E " C=" C " D=" D-E.
           MOVE F TO F-E
           DISPLAY "E=" E " F=" F-E " G=" G.
           MOVE I TO I-E
           DISPLAY "I=" I-E.
           EXIT PROGRAM.
       END PROGRAM PB5867A.
      *>--- test
      *> id: pb5793_list_separator_where_space
      *> rules: [1985-SR-IV.4.2.1-2, 1985-SR-IV.2.1.6-p1, SR-8.3.5-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5793 - §1985:IV.4.2.1 SR2: "the punctuation
      *> characters comma and semicolon, immediately followed by a
      *> space, are separators that may be used anywhere the
      *> separator space is used". A space may follow '(' (SR9) and
      *> precede ')' (SR8), and surrounds an arithmetic operator, so
      *> each comma or semicolon below stands for a space, inside a
      *> subscript list, a reference modifier and an argument list.
      *> W-T = "XYZ", I = 1, J = 2, A = 4, E (2) = 7:
      *> S1 W-E (I +, 1) is W-E (I + 1)            = Y
      *> S2 W-E (, J)                              = Y
      *> S3 W-E (J, )                              = Y
      *> S4 W-E (I; )                              = X
      *> F1 FUNCTION MAX (, A I)        MAX (4 1)   = 04
      *> F2 FUNCTION MAX (A, )          MAX (4)     = 04
      *> F3 FUNCTION MAX (A +, 1; I)    MAX (5 1)   = 05
      *> F4 FUNCTION MAX (A, , J)       MAX (4 2)   = 04
      *> F5 FUNCTION MAX (A, -1)        MAX (4 -1)  = 04
      *> F6 FUNCTION MAX (A, (J))       MAX (4 2)   = 04
      *> R1 W-T (2:, 2)                             = YZ
      *> R2 W-T (, 1 :2)                            = XY
      *> Q1 E OF, G (J)                             = 7
      *> and before or after a qualifier connective inside a list,
      *> H = K (3):
      *> Q2 W-E (K OF, H)                           = Z
      *> Q3 W-E (K, OF H)                           = Z
      *> Q4 W-E (K; IN H)                           = Z
      *> Q5 FUNCTION MIN (A, K, IN H)   MIN (4 3)   = 03
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5793A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T VALUE "XYZ".
          05 W-E OCCURS 3 TIMES PIC X.
       01 G.
          05 E PIC 9 OCCURS 3 TIMES.
       01 H.
          05 K PIC 9 VALUE 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 2.
       01 A PIC 9 VALUE 4.
       01 R PIC 99.
       01 R-A PIC XX.
       01 E-A PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 7 TO E (2).
           DISPLAY "S1=" W-E (I +, 1).
           DISPLAY "S2=" W-E (, J).
           DISPLAY "S3=" W-E (J, ).
           DISPLAY "S4=" W-E (I; ).
           COMPUTE R = FUNCTION MAX (, A I).
           MOVE R TO R-A
           DISPLAY "F1=" R-A.
           COMPUTE R = FUNCTION MAX (A, ).
           MOVE R TO R-A
           DISPLAY "F2=" R-A.
           COMPUTE R = FUNCTION MAX (A +, 1; I).
           MOVE R TO R-A
           DISPLAY "F3=" R-A.
           COMPUTE R = FUNCTION MAX (A, , J).
           MOVE R TO R-A
           DISPLAY "F4=" R-A.
           COMPUTE R = FUNCTION MAX (A, -1).
           MOVE R TO R-A
           DISPLAY "F5=" R-A.
           COMPUTE R = FUNCTION MAX (A, (J)).
           MOVE R TO R-A
           DISPLAY "F6=" R-A.
           DISPLAY "R1=" W-T (2:, 2).
           DISPLAY "R2=" W-T (, 1 :2).
           MOVE E OF, G (J) TO E-A.
           DISPLAY "Q1=" E-A.
           DISPLAY "Q2=" W-E (K OF, H).
           DISPLAY "Q3=" W-E (K, OF H).
           DISPLAY "Q4=" W-E (K; IN H).
           COMPUTE R = FUNCTION MIN (A, K, IN H).
           MOVE R TO R-A
           DISPLAY "Q5=" R-A.
           EXIT PROGRAM.
       END PROGRAM PB5793A.
      *>--- test
      *> id: 1985-SR-IV_4_2_1-4
      *> rules: [1985-SR-IV.4.2.1-4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.1 SR4 (LANGUAGE STRUCTURE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC 9 OCCURS 3 TIMES.
       01  N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO E (1).
           MOVE 2 TO E (2).
           MOVE 3 TO E (3).
           COMPUTE N = (E (1) + E (2)) * E (3).
           IF (N = 9)
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           EXIT PROGRAM.
       END PROGRAM PARENS.
      *>--- test
      *> id: 1985-SR-IV_4_2_1-5
      *> rules: [1985-SR-IV.4.2.1-5]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.1 SR5 (LANGUAGE STRUCTURE). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2633 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY"HI".
           STOP RUN.
      *>--- test
      *> id: g85_f03_01
      *> rules: [1985-SR-IV.4.2.1-6, 1985-SR-IV.4.2.1-8, 1985-SR-IV.4.2.1-9]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.1 SR6 - pseudo-text delimiters as separators: each
      *> opening == is preceded by a space, each closing == is followed by
      *> a space, a comma, a semicolon or a period, all in balanced pairs.
      *> Lines 1-3 (AAA BBB CCC) fail if any of those REPLACE operands is
      *> refused or left unreplaced.
      *> §1985:IV.4.2.1 SR8 - a space may precede the separators comma,
      *> semicolon, period and parentheses (lines 4-5); a space before
      *> the closing quotation mark is part of the literal (line 6).
      *> §1985:IV.4.2.1 SR9 - a space after the opening quotation mark is
      *> part of the literal (line 7); a period, comma or parenthesis in a
      *> PICTURE character-string or numeric literal is a PICTURE symbol
      *> or decimal point, and a PICTURE ends at a semicolon (lines 8-9);
      *> separator characters inside a literal or a comment line are not
      *> separators (line 10, and the comment line below).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0301.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AAA PIC X(3) VALUE "AAA".
       01  BBB PIC X(3) VALUE "BBB".
       01  CCC PIC X(3) VALUE "CCC".
       01  TBL.
           05  T-ELT PIC X OCCURS 3 TIMES.
       01  ED-N PIC ZZ,ZZ9.99.
       01  SEMI-N PIC 9(3); VALUE 7.
       01  SEMI-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
      * a comment line: "unpaired == , ;. ( are not separators here
           REPLACE ==XX1== BY ==AAA==, ==XX2== BY ==BBB==;
                   ==XX3== BY ==CCC==.
           DISPLAY XX1.
           DISPLAY XX2.
           DISPLAY XX3.
           MOVE "P" TO T-ELT ( 1 ) .
           MOVE "Q" TO T-ELT ( 2 ) .
           MOVE "R" TO T-ELT (3) .
           DISPLAY T-ELT ( 1 ) , T-ELT ( 2 ) ; T-ELT (3) .
           DISPLAY TBL .
           DISPLAY "[" "AB  " "]".
           DISPLAY "[" "  CD" "]".
           MOVE 1234.5 TO ED-N.
           DISPLAY ED-N.
           MOVE SEMI-N TO SEMI-N-E
           DISPLAY SEMI-N-E.
           DISPLAY "A,B.C;D(E)F==G".
           EXIT PROGRAM.
       END PROGRAM G85F0301.
      *>--- test
      *> id: 1985-SR-IV_4_2_1-8
      *> rules: [1985-SR-IV.4.2.1-8]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.1 SR8 (LANGUAGE STRUCTURE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPTST.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A " "B" .
           DISPLAY "C" , "D " , "E" .
           EXIT PROGRAM .
       END PROGRAM SEPTST.
