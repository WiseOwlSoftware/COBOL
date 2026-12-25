      *>--- conformance-case
      *> id: l1c17_separator_spaces
      *> rules: [SR-8.3.5-1, SR-8.3.5-9, 1985-SR-IV.4.2.1-1,
      *>    2014-GR-8.1.2-T2.3, 2014-SR-8.3.2-p1, 2014-SR-8.3.2-1,
      *>    2014-SR-8.3.2-3, 2014-SR-8.3.2-9, 2014-SR-8.3.2-2,
      *>    2002-SR-8.3.2-8, 2014-SR-8.3.2-8, 2002-GR-8.1.2-T2.3, 1985-SR-IV.4.2.1-8, 1985-SR-IV.4.2.1-9,
      *>    SR-8.3.5-8, 2002-SR-8.3.2-9, 2002-SR-8.3.2-2,
      *>    2002-SR-8.3.2-3, SR-8.3.5-3]
      *> accept: {from: 85}
      *> source-format: fixed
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
           STOP RUN.
