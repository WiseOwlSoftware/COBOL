      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1360-define-directive-continued-fixed
      *> rules: [SR-7.3.3-1]
      *> portable: unverified
      *>---
      *> 7.3.3 SR1: 'A compiler directive shall be specified on one
      *> line, except for the EVALUATE and the IF directives for which
      *> specific rules are specified.' The >>DEFINE below is continued
      *> with a column-7 hyphen; the continuation line is refused by
      *> name and does not extend the directive's operand, so XX stays
      *> "AB" (kb/Work PB1360).
000100 >>DEFINE XX AS "AB"
000200-    "CD"
000300 IDENTIFICATION DIVISION.
000400 PROGRAM-ID. PB1360DF.
000500 PROCEDURE DIVISION.
000600 >>IF XX = "ABCD"
000700     DISPLAY "JOINED".
000800 >>END-IF
000900     STOP RUN.
      *>--- test
      *> id: pb1360-display-directive-continued-fixed
      *> rules: [SR-7.3.3-1, SR-7.3.12.3-1]
      *> portable: unverified
      *>---
      *> 7.3.12.3 SR1: 'The DISPLAY directive shall begin on a new line
      *> and shall be specified entirely on that line.' The >>DISPLAY
      *> below is continued with a column-7 hyphen; the continuation
      *> line is refused by name (kb/Work PB1360, 7.3.3 SR1).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1360DD.
000300 PROCEDURE DIVISION.
000400 >>DISPLAY "AAAA"
000500-    "BBB"
000600     STOP RUN.
      *>--- test
      *> id: pb1360-evaluate-operand-continued
      *> rules: [SR-7.3.3-1, SR-7.3.13.3-2]
      *> portable: unverified
      *>---
      *> 7.3.13.3 SR2: 'EVALUATE operand-1 shall begin on a new line and
      *> shall be specified entirely on that line.' The operand below is
      *> written as 1 on the directive line and + 1 on the next: the
      *> second line is program text between >>EVALUATE and its first
      *> >>WHEN, which 7.3.13.2 admits no text between. It is refused by
      *> name rather than read as part of the operand (kb/Work PB1360).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1360EV.
000300 PROCEDURE DIVISION.
000400 >>EVALUATE 1
000500 + 1
000600 >>WHEN 1
000700     DISPLAY "ONE".
000800 >>END-EVALUATE
000900     STOP RUN.
      *>--- test
      *> id: pb807-define-directive-concatenation
      *> rules: [SR-7.3.3-10]
      *> portable: unverified
      *>---
      *> 7.3.3 SR10 (2002: 7.2.2 SR10, the same words): "A literal in a
      *> compiler directive shall not be specified as a concatenation
      *> expression" (kb/Work PB807). The DEFINE directive exists in
      *> 2002, so the refusal witnesses the rule at 2002 as at 2023; the
      *> DISPLAY directive form (pb807-display-directive-concatenation)
      *> needs the 2023 >>DISPLAY.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB807D.
000300 PROCEDURE DIVISION.
000400 >>DEFINE V AS "A" & "B"
000500     STOP RUN.
      *>--- test
      *> id: pb807-display-directive-concatenation
      *> rules: [SR-7.3.3-10]
      *> portable: unverified
      *>---
      *> 7.3.3 SR10: a literal in a compiler directive shall not be
      *> specified as a concatenation expression; the DISPLAY directive
      *> reads its literals by the same rule as DEFINE (kb/Work PB807).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB807C.
000300 PROCEDURE DIVISION.
000400 >>DISPLAY "A" & "B"
000500     STOP RUN.
      *>--- test
      *> id: pb1690-directive-after-program-text-fixed
      *> rules: [SR-7.3.3-2, SR-7.3.12.3-1]
      *> portable: unverified
      *>---
      *> 7.3.3 SR2: 'A compiler directive shall be preceded only by
      *> zero, one, or more space characters.' The directive below
      *> follows a DISPLAY statement on its line; it is refused by
      *> name, not as a stray '>' (kb/Work PB1690).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1690FX.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N PIC 9 VALUE 1.
000600 PROCEDURE DIVISION.
000700 DISPLAY N. >>DEFINE X AS 1
000800     STOP RUN.
      *>--- test
      *> id: pb1365_turn_directive_in_program_text_area
      *> rules: [SR-7.3.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 7.3.3 SR3 (fixed-form): "a compiler directive shall be written in the program-text area and may be
      *> followed only by space characters and an optional inline comment" (cite.py --check 7.3.3 "When the reference format is
      *> fixed-form, a compiler directive shall be written in the program-text area" -> OK 3)). 6.3.1: "The sequence number
      *> occupies six character positions (1-6)" and "The program-text area begins in character position 8" (cite.py --check
      *> 6.3.1 "The program-text area begins in character position 8" -> OK). 6.3.2: the sequence number area "may consist of
      *> any character in the computer's coded character set" (cite.py --check 6.3.2 "may consist of any character in the
      *> computer's coded character set"), so a sequence number on the directive's line is not part of the directive.
      *> kb/Work PB1365: the TURN below carries a sequence number with a letter in it and an inline comment after its CHECKING
      *> phrase, and the CHECKING phrase has its ON implied (7.3.25.2 printed diagram, PDF page 115: ON is not underlined).
      *> 7.3.25.4 GR6: "If the ON phrase is specified or implied" checking is enabled, so the subscript 5 of 3 sets
      *> EC-BOUND-SUBSCRIPT (8.4.2.3.4 GR2: "If the value of the subscript is not a positive integer or is less than one or is
      *> greater than the highest permissible occurrence number, the EC-BOUND-SUBSCRIPT exception condition is set to exist" ->
      *> cite.py --check OK) and the declarative runs: the handler line, then AFTER. Fixed form.
000010 >>TURN EC-BOUND-SUBSCRIPT CHECKING *> sequence number 000010
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE T (IDX) TO R.
           DISPLAY "AFTER".
           GOBACK.
       END PROGRAM PB1365PT.
      *>--- test
      *> id: pb5599_directive_word_as_data_name
      *> rules: [SR-7.3.3-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5599 - a compiler-directive word is reserved within the
      *> context of the directive that specifies it, so outside a
      *> directive it is an ordinary user-defined word: SOURCE-FORMAT and
      *> LISTING are on every edition's clause 8.12 table and are data
      *> names here.
      *>   cite.py: OK  §2002:7.2.2 SR7  "A compiler-directive word is
      *>   reserved within the context of the compiler directive in
      *>   which it is specified"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5599DN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SOURCE-FORMAT PIC 9 VALUE 1.
       01 LISTING PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY SOURCE-FORMAT LISTING.
           GOBACK.
       END PROGRAM PB5599DN.
