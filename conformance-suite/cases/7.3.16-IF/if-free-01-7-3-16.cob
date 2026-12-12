*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1363-else-in-evaluate
*> rules: [FMT-7.3.16.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.13.2 general format: >> EVALUATE, one or more >> WHEN, an optional
*> >> WHEN OTHER, then >> END-EVALUATE (cite.py --check 7.3.13.2 "END-EVALUATE" -> OK).
*> Fixed form. kb/Work PB1363.
*> >> ELSE is a phrase of the IF directive only; the innermost open directive is an EVALUATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N05.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>EVALUATE V
       >>WHEN 1
           DISPLAY "W1".
       >>ELSE
           DISPLAY "EL".
       >>END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1363-end-if-without-if
*> rules: [FMT-7.3.16.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.16.2 general format: >> IF, an optional >> ELSE, then >> END-IF
*> (cite.py --check 7.3.16.2 ">> END-IF" -> OK). Fixed form. kb/Work PB1363.
*> A >>END-IF with no open >>IF closes nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N02.
       PROCEDURE DIVISION.
           DISPLAY "A".
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1363-omitted-if-operand-malformed
*> rules: [FMT-7.3.16.2]
*> portable: unverified
*>---
*> 7.2.1 requires compiler directives to be syntactically correct in the initial source text, and the false path of an
*> IF directive is part of that text (7.2.1 Step 1: the lines of a false path "may be omitted from the expanded compilation
*> group", which permits not INCORPORATING them, never accepting a malformed directive among them). kb/Work PB1363. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N15.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>IF 1 =
           DISPLAY "A".
       >>END-IF
       >>END-IF
           STOP RUN.
*>--- test
*> id: conditional_compilation
*> rules: [GR-7.3.16.4-2, FMT-7.3.16.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 7.3.11 / 7.3.16 — conditional compilation: >>DEFINE + >>IF/>>ELSE/>>END-IF defined-condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCTEST.
       PROCEDURE DIVISION.
       MAIN.
>>DEFINE DBG AS 1
>>IF DBG IS DEFINED
           DISPLAY "DEBUG-ON".
>>ELSE
           DISPLAY "DEBUG-OFF".
>>END-IF
           GOBACK.
END PROGRAM CCTEST.
*>--- test
*> id: pb1006-source-format-false-path-below-2002
*> rules: [GR-7.3.16.4-2, GR-7.3.16.4-3]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/7.3.16-IF/pb1006_source_format_in_false_path
      *> (kb/Work PB1006). The DEFINE, IF and SOURCE FORMAT directives are
      *> 2002 introductions (Annex E), so at 1985 the >>DEFINE line draws the
      *> compiler-directive introduction gate, COBOL0900.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1006NG.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 2
       >>SOURCE FREE
       >>END-IF
           DISPLAY "UNREACHED"
           STOP RUN.
*>--- test
*> id: pb1006_source_format_in_false_path
*> rules: [GR-7.3.16.4-2, GR-7.3.16.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1006 (DISCHARGED) - a SOURCE FORMAT directive written in the
      *> FALSE path of an >>IF is still PROCESSED, and the IF directive includes
      *> and omits its two texts.
      *>
      *> THE RULES:
      *>   7.2.1 Step 1 - "Lines that appear in the false path of an IF or
      *>     EVALUATE directive, including library text identified in COPY
      *>     statements, may be omitted from the expanded compilation group.
      *>     SOURCE FORMAT directives in the false path shall be processed to
      *>     correctly interpret input lines."
      *>   7.3.16.4 GR2 - condition TRUE: "all lines of text-1 are included in
      *>     the resultant text and all lines of text-2 are omitted".
      *>   7.3.16.4 GR3 - condition FALSE: text-2 included, text-1 omitted.
      *>   7.3.24.3 GR1 - the text following a SOURCE FORMAT directive is
      *>     treated as fixed or free form as it specifies.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES:
      *>   L1 TEXT-1   V = 1 is TRUE (GR2).
      *>   L2 TEXT-2   V = 2 is FALSE (GR3).
      *>   L3 FREE     the >>SOURCE FREE sits in the false path of >>IF V = 2,
      *>               and Step 1 processes it anyway, so the DISPLAY written
      *>               from column 1 after >>END-IF is read in FREE form. (Read
      *>               in fixed form, columns 1-6 would be its sequence area and
      *>               the program would not compile.)
      *> Directives sit at COLUMN 8 in the fixed-form text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1006SF.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "L1 TEXT-1"
       >>ELSE
           DISPLAY "L1 TEXT-2"
       >>END-IF
       >>IF V = 2
           DISPLAY "L2 TEXT-1"
       >>ELSE
           DISPLAY "L2 TEXT-2"
       >>END-IF
       >>IF V = 2
       >>SOURCE FREE
       >>END-IF
DISPLAY "L3 FREE"
>>SOURCE FIXED
           STOP RUN.
*>--- test
*> id: pb3245_unterminated_literal_in_omitted_text
*> rules: [GR-7.3.16.4-3]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB3245 - ISO 7.3.16.4 3): "If constant-conditional-expression-1
*> evaluates to FALSE, all lines of text-2 are included in the resultant
*> text and all lines of text-1 are omitted from the resultant text". The
*> omitted text-1 holds a literal its line never closes. It is not program
*> text, so the unterminated-literal rule (COBOL5563) does not reach it, and
*> the included text-2 runs: the output is OK. Fails if a stage before
*> conditional compilation refuses the open literal, or if the omitted line
*> reaches the lexer.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3245OMIT.
PROCEDURE DIVISION.
>>DEFINE PB3245-FLAG AS 0
>>IF PB3245-FLAG = 1
    DISPLAY "NEVER CLOSED
>>ELSE
    DISPLAY "OK".
>>END-IF
    GOBACK.
END PROGRAM PB3245OMIT.
*>--- test
*> id: pb806-else-trailing-word-in-omitted-branch
*> rules: [SR-7.3.16.3-3, SR-7.3.16.3-4, FMT-7.3.16.2]
*> portable: unverified
*>---
*> 7.3.3 SR3 (cite.py --check 7.3.3 "may be followed only by space characters and an optional inline comment"
*> -> OK 3)): the general format writes >> ELSE (inside an omitted branch: the directive is still the frame's structure) with no operand, so a word after it is neither space nor comment.
*> kb/Work PB806. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB806N04.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 2
           DISPLAY "A".
       >>ELSE JUNK
           DISPLAY "B".
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1363_conditional_compilation_structure_legal
*> rules: [SR-7.3.16.3-7, FMT-7.3.13.2, FMT-7.3.16.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 7.3.16.2 / 7.3.13.2 general formats (kb/Work PB1363): IF [ELSE] END-IF and
      *> EVALUATE WHEN... [WHEN OTHER] END-EVALUATE nest freely, and the phrase directives may carry an inline comment
      *> (7.3.3 SR3, cite.py --check 7.3.3 "may be followed only by space characters and an optional inline comment"
      *> -> OK 3)). Expected output derived from 7.3.16.4 / 7.3.13.4: with V = 1 the outer IF arm is taken, the EVALUATE
      *> selects WHEN 1 (its nested IF takes its THEN arm), and the omitted ELSE branch's EVALUATE is never compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363OK.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 1
       >>EVALUATE V
       >>WHEN 2
           DISPLAY "W2".
       >>WHEN 1
           DISPLAY "W1".
       >>IF V = 1 *> nested
           DISPLAY "NESTED-IF".
       >>ELSE *> nested else
           DISPLAY "NESTED-ELSE".
       >>END-IF *> nested end
       >>WHEN OTHER
           DISPLAY "OTHER".
       >>END-EVALUATE *> done
       >>ELSE
       >>EVALUATE V
       >>WHEN 1
           DISPLAY "NO".
       >>END-EVALUATE
       >>END-IF
           GOBACK.
END PROGRAM PB1363OK.
*>--- test
*> id: pb1363-else-twice
*> rules: [SR-7.3.16.3-7, FMT-7.3.16.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.16.2 general format: >> IF, an optional >> ELSE, then >> END-IF
*> (cite.py --check 7.3.16.2 ">> END-IF" -> OK). Fixed form. kb/Work PB1363.
*> The format writes [ >> ELSE [ text-2 ] ] - at most one per IF directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N03.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 2
           DISPLAY "A".
       >>ELSE
           DISPLAY "B".
       >>ELSE
           DISPLAY "C".
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1363-else-without-if
*> rules: [SR-7.3.16.3-7, FMT-7.3.16.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.16.2 general format: >> IF, an optional >> ELSE, then >> END-IF
*> (cite.py --check 7.3.16.2 ">> END-IF" -> OK). Fixed form. kb/Work PB1363.
*> A >>ELSE with no open >>IF belongs to no directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N01.
       PROCEDURE DIVISION.
           DISPLAY "A".
       >>ELSE
           DISPLAY "B".
           STOP RUN.
*>--- test
*> id: pb1363-if-not-closed
*> rules: [SR-7.3.16.3-7, FMT-7.3.16.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.16.2 general format: >> IF, an optional >> ELSE, then >> END-IF
*> (cite.py --check 7.3.16.2 ">> END-IF" -> OK). Fixed form. kb/Work PB1363.
*> The >>IF is never closed: >> END-IF is not optional in the format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N04.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A".
           STOP RUN.
