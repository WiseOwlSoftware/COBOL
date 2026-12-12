      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4278-hyphen-inside-a-word
      *> rules: [SR-8.3.5-1, SR-8.3.3.3.2-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4278 - ISO 8.3.5 1): "The COBOL character space is
      *> a separator", and the hyphen is none, so the space alone
      *> splits WS-B - 3 into three character-strings (8.3.1) while
      *> WS-B, A-1-B and MAIN-PARA stay one word each, the hyphen
      *> inside them a word character (8.3.2.1: "The hyphen or
      *> underscore shall not appear as the first or last character
      *> in such words"). Beside its spaces the hyphen is the
      *> arithmetic minus (8.7.1: "preceded by a space and followed
      *> by a space"); touching its digits it is the sign of a
      *> literal (8.3.3.3.2 2): "If a sign is used, it shall appear
      *> as the leftmost character"). None of these is a word's edge;
      *> the refused spellings NAME- and -NAME are the sibling
      *> negatives (cases/8.1.3-COBOL-character-repertoire/pb4278-*).
      *> Expected: 5 - -2 = 7, 5 - 3 = 2, - (-12) = 12, then WORD.
      *> A leg fails if a spaced minus or a sign is read as a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4278P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC S9(3) VALUE -12.
       01 WS-B PIC 9(3) VALUE 5.
       01 WS-C PIC 9(3).
       01 A-1-B PIC X(4) VALUE "WORD".
       01  WS-C-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-C = WS-B - -2.
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E.
           COMPUTE WS-C = WS-B - 3.
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E.
           MOVE -12 TO WS-A.
           COMPUTE WS-C = - WS-A.
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E.
           DISPLAY A-1-B.
           EXIT PROGRAM.
       END PROGRAM PB4278P.
      *>--- test
      *> id: l1c17_separator_spaces
      *> rules: [SR-8.3.5-1, SR-8.3.5-9, 1985-SR-IV.4.2.1-1]
      *> accept: [85]
      *>---
      *> ISO §2023:8.3.5 1) and 9) — space separators; literal delimiters
      *> 1) "The COBOL character space is a separator. Anywhere a space
      *>  is used as a separator or as part of a separator, more than
      *>  one space may be used. All spaces immediately following the
      *>  separators comma, semicolon, or period are considered part of
      *>  that separator and are not considered to be the separator
      *>  space."
      *> 9) "The separator space may optionally immediately follow any
      *>  separator except the opening delimiter of a literal. A space
      *>  following the opening delimiter of a literal is part of the
      *>  literal and not a separator."
      *> cite.py --check 8.3.5 "All spaces immediately following the
      *>   separators comma, semicolon, or period are considered part
      *>   of that separator and are not considered to be the
      *>   separator space." -> OK §2023:8.3.5 SR1
      *> cite.py --check 8.3.5 "A space following the opening
      *>   delimiter of a literal is part of the literal and not a
      *>   separator." -> OK §2023:8.3.5 SR9
      *>
      *> DERIVED OUTPUT (the program is legal only if rules 1) and 9)
      *> hold; each line's value follows from the statements):
      *>   N=  1   2   3  rule 1): runs of spaces as separators, and a
      *>                  comma / semicolon followed by SEVERAL spaces
      *>                  (all part of that one separator) in the MOVE
      *>                  receiving lists.
      *>   D=  4          rule 1): a separator of many spaces between
      *>                  every word of MOVE ... TO.
      *>   P1 / P2        rule 1): a period followed by several spaces
      *>                  ends a sentence and the next begins.
      *>   [ B  ]         rule 9): " B" is a 2-character literal whose
      *>                  first character is the space after the opening
      *>                  quote; moved to PIC X(4) it is " B" + 2 pad
      *>                  spaces.
      *>   [  Z]          rule 9): the literal "  Z" keeps both spaces.
      *>   T=BB           rule 9): a space after "(" (a separator) is a
      *>                  permitted separator space in a subscript.
      *>   RM=B           rule 9): the same inside a reference modifier
      *>                  " B  "(2:1) = "B".
      *>   C= 10          rule 9): spaces after "(" in an arithmetic
      *>                  expression; ( 2 + 3 ) * 2 = 10.
      *>   RP=OK          rule 9): a space after the OPENING pseudo-
      *>                  text delimiter is a separator, so == XXQ ==
      *>                  matches the text-word XXQ; it becomes DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999.
       01 N-C PIC 999.
       01 N-D PIC 999.
       01 N-E PIC 999.
       01 W-A PIC X(4).
       01 W-TV PIC X(6) VALUE "AABBCC".
       01 W-T REDEFINES W-TV.
          05 W-E PIC XX OCCURS 3 TIMES.
       01  N-A-E PIC ZZ9.
       01  N-B-E PIC ZZ9.
       01  N-C-E PIC ZZ9.
       01  N-D-E PIC ZZ9.
       01  N-E-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE   1   TO   N-A,    N-B;    N-C.
           ADD 1 TO N-B,   N-C;   N-C.
           MOVE N-A TO N-A-E
           MOVE N-B TO N-B-E
           MOVE N-C TO N-C-E
           DISPLAY "N=" N-A-E " " N-B-E " " N-C-E.
           MOVE     4     TO     N-D.
           MOVE N-D TO N-D-E
           DISPLAY    "D="    N-D-E.
           DISPLAY "P1".    DISPLAY "P2".
           MOVE " B" TO W-A.
           DISPLAY "[" W-A "]".
           DISPLAY "[" "  Z" "]".
           DISPLAY "T=" W-E( 2 ).
           DISPLAY "RM=" W-A( 2 : 1 ).
           COMPUTE N-E = ( 2 + 3 ) * 2.
           MOVE N-E TO N-E-E
           DISPLAY "C=" N-E-E.
           REPLACE == XXQ == BY == DISPLAY ==.
           XXQ "RP=OK".
           REPLACE OFF.
           EXIT PROGRAM.
       END PROGRAM L1C17F.
      *>--- test
      *> id: pb5793_list_separator_where_space_2023
      *> rules: [SR-8.3.5-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5793 - 8.3.5 SR2: the comma and semicolon followed
      *> by a space "are separators that may be used anywhere the
      *> separator space is used", in the lists COBOL 2002 widened:
      *> an arithmetic-expression subscript, a keyword-omitted
      *> function's argument list (8.4.3.2.3 SR2) and an
      *> exponentiation. I = 1, J = 2, A = 4, EL (2) = 7:
      *> L1 EL (I *, 2)                  EL (2)         = 7
      *> L2 EL (J **, 1 -, 1; )          EL (1)         = 0
      *> L3 MAX (, A J)                 keyword-omitted = 04
      *> L4 MIN (A; , J ; )             MIN (4 2)     = 02
      *> and before a qualifier connective, H = K (3):
      *> L5 MIN (A, K, IN H)             MIN (4 3)     = 03
      *> L6 EL (K, OF H -, 1)             EL (2)         = 7
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5793B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 EL PIC 9 OCCURS 3 TIMES VALUE 0.
       01 H.
          05 K PIC 9 VALUE 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 2.
       01 A PIC 9 VALUE 4.
       01 R PIC 99.
       PROCEDURE DIVISION.
       P1.
           MOVE 7 TO EL (2).
           DISPLAY "L1=" EL (I *, 2).
           DISPLAY "L2=" EL (J **, 1 -, 1; ).
           COMPUTE R = MAX (, A J).
           DISPLAY "L3=" R.
           COMPUTE R = MIN (A; , J ; ).
           DISPLAY "L4=" R.
           COMPUTE R = MIN (A, K, IN H).
           DISPLAY "L5=" R.
           DISPLAY "L6=" EL (K, OF H -, 1).
           GOBACK.
       END PROGRAM PB5793B.
      *>--- test
      *> id: pb5867_picture_separator_2023
      *> rules: [SR-8.3.5-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5867 - §2023:8.3.5 SR2: "The COBOL characters comma
      *> and semicolon, immediately followed by a space, are separators
      *> that may be used anywhere the separator space is used." So a
      *> comma or semicolon and a space may stand between PICTURE (PIC,
      *> PICTURE IS) and the character-string, in the CURRENCY SIGN
      *> clause's PICTURE SYMBOL phrase too, and at the start of a
      *> continuation of the entry on the next line:
      *>   H  picture is, x(2)   X(2)       "HH"            H=HH
      *>   M  PIC; U9(3).99      U = "EUR"  MOVE 12.5       M=EUR012.50
      *>   E  PIC ,999           ,999       VALUE 5         E=,005
      *>   G  PIC 9,999;         9,999      VALUE 1234      G=1,234
      *>   J  PIC / ; 9(2)       9(2)       66              J=66
      *> In PIC ,999 no space follows the comma, so it is the string's
      *> comma insertion symbol and not the separator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5867B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE, SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  H picture is, x(2) VALUE "HH".
       01  M PIC; U9(3).99.
       01  E PIC ,999 VALUE 5.
       01  G PIC 9,999; VALUE 1234.
       01  J PIC
               ; 9(2) VALUE 66.
       PROCEDURE DIVISION.
       P1.
           MOVE 12.5 TO M.
           DISPLAY "H=" H " M=" M.
           DISPLAY "E=" E " G=" G " J=" J.
           GOBACK.
       END PROGRAM PB5867B.
      *>--- test
      *> id: w73a-comma-not-followed-by-space
      *> rules: [SR-8.3.5-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1394 - ISO 8.3.5 rule 2: "The COBOL characters comma
      *>  and semicolon, immediately followed by a space, are
      *>  separators". N,M and N;M therefore hold no separator. Both
      *>  used to compile as two receivers and print 001001.
      *>  COBOL2631 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73ACM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 M PIC 9(3).
       PROCEDURE DIVISION.
           MOVE 1 TO N,M.
           MOVE 1 TO N;M.
           DISPLAY N M.
           STOP RUN.
      *>--- test
      *> id: w73a_separator_context_conforming
      *> rules: [SR-8.3.5-2, SR-8.3.5-3, SR-8.3.5-5, 1985-SR-IV.2.1.6-p1, 1985-SR-IV.4.2.1-3, 1985-SR-XII.3.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB1394 - the conforming separator forms of ISO 8.3.5,
      *>  which the separator screen must admit. Rule 2: a comma or
      *>  semicolon followed by a space is a separator anywhere a space
      *>  is (MOVE 1 TO N, M ; MOVE 2 TO N; M). Rule 3: a period
      *>  followed by a space ends the sentence. Rule 5: a literal
      *>  opening delimiter preceded by a space or '(' and a closing
      *>  delimiter followed by a space, comma, semicolon, period or
      *>  ')'. Expected, derived: N=  1 M=  1, then N=  2 M=  2, then
      *>  the literals ABCDEF, the IF with a parenthesized literal
      *>  comparison is true (Y), and T(2) is set from a literal that
      *>  sits between '(' ... ')' neighbours.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73ASEP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 M PIC 9(3).
       01 A PIC X(2) VALUE "AB".
       01 TT.
          05 T PIC X(2) OCCURS 2.
       01  N-E PIC ZZ9.
       01  M-E PIC ZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 1 TO N, M.
           MOVE N TO N-E
           MOVE M TO M-E
           DISPLAY "N=" N-E " M=" M-E.
           MOVE 2 TO N; M.
           MOVE N TO N-E
           MOVE M TO M-E
           DISPLAY "N=" N-E " M=" M-E.
           DISPLAY "AB", "CD"; "EF".
           IF (A = "AB") DISPLAY "Y" ELSE DISPLAY "N".
           MOVE "XY" TO T (2).
           DISPLAY T (2).
           EXIT PROGRAM.
       END PROGRAM W73ASEP85.
      *>--- test
      *> id: w73a-period-not-followed-by-space
      *> rules: [SR-8.3.5-3]
      *> portable: unverified
      *>---
      *> kb/Work PB1394 - ISO 8.3.5 rule 3: "The COBOL character period,
      *>  when followed by a space, is a separator." N.DISPLAY ends no
      *>  sentence; it used to compile and print 005 then 007.
      *>  COBOL2632 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73APD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       01 M PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY N.DISPLAY M.
           STOP RUN.
      *>--- test
      *> id: l1c17-paren-extra-close
      *> rules: [SR-8.3.5-4]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.5 SR4 — an unmatched right parenthesis
      *> "Except in pseudo-text, parentheses may appear only in
      *>  balanced pairs of left and right parentheses delimiting
      *>  subscripts, a list of function or method arguments, a
      *>  reference modifier, arithmetic or boolean expressions, or
      *>  conditions."
      *> cite.py --check 8.3.5 "Except in pseudo-text, parentheses may
      *>   appear only in balanced pairs of left and right parentheses
      *>   delimiting subscripts, a list of function or method
      *>   arguments, a reference modifier, arithmetic or boolean
      *>   expressions, or conditions." -> OK §2023:8.3.5 SR4
      *> The expression closes one parenthesis more than it opens:
      *> not a balanced pair.  Pure-syntax rule, so the generic parse
      *> code is the diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17H2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       01 W-S PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N-A = (N-B + 1)).
           STOP RUN.
      *>--- test
      *> id: l1c17-paren-not-delimiting
      *> rules: [SR-8.3.5-4]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.5 SR4 — parentheses around a DISPLAY operand
      *> "Except in pseudo-text, parentheses may appear only in
      *>  balanced pairs of left and right parentheses delimiting
      *>  subscripts, a list of function or method arguments, a
      *>  reference modifier, arithmetic or boolean expressions, or
      *>  conditions."
      *> cite.py --check 8.3.5 "Except in pseudo-text, parentheses may
      *>   appear only in balanced pairs of left and right parentheses
      *>   delimiting subscripts, a list of function or method
      *>   arguments, a reference modifier, arithmetic or boolean
      *>   expressions, or conditions." -> OK §2023:8.3.5 SR4
      *> (W-S) as a DISPLAY operand is balanced but delimits none of
      *> the listed constructs (no subscript, argument list, reference
      *> modifier, expression or condition).  Pure-syntax rule, so the
      *> generic parse code is the diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17H3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       01 W-S PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY (W-S).
           STOP RUN.
      *>--- test
      *> id: l1c17-paren-unclosed
      *> rules: [SR-8.3.5-4]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.5 SR4 — an unclosed left parenthesis
      *> "Except in pseudo-text, parentheses may appear only in
      *>  balanced pairs of left and right parentheses delimiting
      *>  subscripts, a list of function or method arguments, a
      *>  reference modifier, arithmetic or boolean expressions, or
      *>  conditions."
      *> cite.py --check 8.3.5 "Except in pseudo-text, parentheses may
      *>   appear only in balanced pairs of left and right parentheses
      *>   delimiting subscripts, a list of function or method
      *>   arguments, a reference modifier, arithmetic or boolean
      *>   expressions, or conditions." -> OK §2023:8.3.5 SR4
      *> The arithmetic expression opens a parenthesis that is never
      *> closed: not a balanced pair.  Pure-syntax rule, so the generic
      *> parse code is the diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17H1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       01 W-S PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N-A = (N-B + 1.
           STOP RUN.
      *>--- test
      *> id: l1c17_parentheses_balanced
      *> rules: [SR-8.3.5-4]
      *> accept: [85]
      *>---
      *> ISO §2023:8.3.5 SR4 — parentheses: separators, balanced, delimiting
      *> "Except when appearing in a picture character-string, the
      *>  COBOL characters right parenthesis and left parenthesis are
      *>  separators. Except in pseudo-text, parentheses may appear
      *>  only in balanced pairs of left and right parentheses
      *>  delimiting subscripts, a list of function or method
      *>  arguments, a reference modifier, arithmetic or boolean
      *>  expressions, or conditions."
      *> cite.py --check 8.3.5 "Except in pseudo-text, parentheses may
      *>   appear only in balanced pairs of left and right parentheses
      *>   delimiting subscripts, a list of function or method
      *>   arguments, a reference modifier, arithmetic or boolean
      *>   expressions, or conditions." -> OK §2023:8.3.5 SR4
      *> Every legal context the rule names that exists in COBOL 85 is
      *> exercised (boolean expressions and methods arrive in 2002);
      *> the rejection half is pinned by the negatives
      *> l1c17-paren-unclosed, l1c17-paren-extra-close and
      *> l1c17-paren-not-delimiting.
      *>
      *> DERIVED OUTPUT:
      *>   PIC= 12.50  picture exception: "9(3)V9(2)" is ONE picture
      *>               character-string (5 digit positions, 2 after the
      *>               implied point); 12.5 moved to ZZ9.99 shows 12.50.
      *>   SUB=BB CC   subscripts: W-E (2) and W-E (W-I) with W-I = 3.
      *>   FN=  7 AB   function argument lists: MAX (3 7 5) = 7;
      *>               UPPER-CASE ("ab") = "AB".
      *>   RM=BCD      reference modifier: "ABCDE" (2:3).
      *>   AR= 15      nested arithmetic parentheses:
      *>               ((2 + 3) * (4 - 1)) = 15.
      *>   COND=T      condition: (15 > 10) AND (NOT (15 = 20)) true.
      *>   PT=OK       pseudo-text exception: ==ZZ(== holds an
      *>               UNBALANCED "(" and is legal; the source text
      *>               ZZ( is replaced by DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P-N  PIC 9(3)V9(2) VALUE 12.5.
       01 W-TV PIC X(6) VALUE "AABBCC".
       01 W-T REDEFINES W-TV.
          05 W-E PIC XX OCCURS 3 TIMES.
       01 W-I  PIC 9 VALUE 3.
       01 W-S  PIC X(5) VALUE "ABCDE".
       01 W-U  PIC XX.
       01 N-F  PIC 999.
       01 N-A  PIC 999.
       01  P-N-E PIC ZZ9.99.
       01  N-F-E PIC ZZ9.
       01  N-A-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE P-N TO P-N-E
           DISPLAY "PIC=" P-N-E.
           DISPLAY "SUB=" W-E (2) " " W-E (W-I).
           COMPUTE N-F = FUNCTION MAX (3 7 5).
           MOVE FUNCTION UPPER-CASE ("ab") TO W-U.
           MOVE N-F TO N-F-E
           DISPLAY "FN=" N-F-E " " W-U.
           DISPLAY "RM=" W-S (2:3).
           COMPUTE N-A = ((2 + 3) * (4 - 1)).
           MOVE N-A TO N-A-E
           DISPLAY "AR=" N-A-E.
           IF (N-A > 10) AND (NOT (N-A = 20))
               DISPLAY "COND=T"
           ELSE
               DISPLAY "COND=F"
           END-IF.
           REPLACE ==ZZ(== BY ==DISPLAY ==.
           ZZ( "PT=OK".
           REPLACE OFF.
           EXIT PROGRAM.
       END PROGRAM L1C17G.
      *>--- test
      *> id: pb5160_apostrophe_quotation_symbol
      *> rules: [SR-8.3.5-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5160 - the apostrophe as the quotation symbol, at its
      *> introducing edition, COBOL-2002 (constructs
      *> apostrophe-quotation-symbol-2002, VCR row 7.72; below 2002 it
      *> is COBOL0900, negative IV.4.2.2.2.1@1985-Nonnumeric-Literals/
      *> pb5160-apostrophe-literal-85).
      *>   cite.py --check "§2023:8.3.5 SR5" "Either an apostrophe or a
      *>     quotation mark may be used as the quotation symbol
      *>     character in opening and closing delimiters" -> OK
      *>   cite.py --check "§2023:8.3.5 SR5" "an apostrophe when the
      *>     opening delimiter uses an apostrophe" -> OK
      *>   cite.py --check "§2002:F.2" "Apostrophe as quotation symbol.
      *>     The apostrophe character as well as the quotation mark"
      *>     -> OK (the 2002 introduction)
      *>   cite.py --check "§2023:7.2.4.4 GR8" "The two representations
      *>     of the quotation symbol match" -> OK
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   V=[AB]     VALUE 'AB': the apostrophe delimits, the content is
      *>              AB. A lexer without the form fails to compile.
      *>   IT'S       'IT''S': the doubled opener is one apostrophe of
      *>              content (8.3.3.2.3 SR3).
      *>   IT'S       "IT'S" in the same unit: both forms may be used in
      *>              one source unit (8.3.3.1); the apostrophe inside a
      *>              quotation-mark literal is content.
      *>   LEN-SQ=3   FUNCTION LENGTH('A''B'): A, one apostrophe, B.
      *>   H=[AB]     X'4142': the hexadecimal format takes either
      *>              symbol (8.3.3.2.2 format 2); 41 42 are A B.
      *>   EQ         V = 'AB' compares the content, not the delimiters.
      *>   [RR]       'QQ' matches the REPLACE operand =="QQ"== (the
      *>              two representations of the quotation symbol
      *>              match, 7.2.4.4 GR8) -> a raw compare leaves [QQ].
      *>   [SAY "HI...THERE...]  an apostrophe literal continued on the
      *>              next line ends only at an apostrophe (8.3.5 SR5),
      *>              so the quotation mark is content; the spaces to
      *>              margin R are part of the literal (6.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5160APOS.
       REPLACE =="QQ"== BY =="RR"==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC XX VALUE 'AB'.
       01 H PIC XX VALUE X'4142'.
       01 L PIC 9.
       01 Y PIC X(80) VALUE 'SAY "HI                                    
      -    'THERE'.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "V=[" V "]"
           DISPLAY 'IT''S'
           DISPLAY "IT'S"
           MOVE FUNCTION LENGTH('A''B') TO L
           DISPLAY "LEN-SQ=" L
           DISPLAY "H=[" H "]"
           IF V = 'AB' DISPLAY "EQ" END-IF
           DISPLAY "[" 'QQ' "]"
           DISPLAY "[" Y "]"
           GOBACK.
       END PROGRAM PB5160APOS.
