      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c03_cobol_words_case_insensitive
      *> rules: [GR-7.3.10.4-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.10.4 GR1 — COBOL-WORDS literals, and the equated and
      *> substituted words, are case-insensitive
      *>
      *> "1) The content of each literal shall be processed as
      *> case-insensitive whenever the COBOL-WORDS directive is applied
      *> within a compilation group. Any use of an equated or
      *> substituted literal shall be case-insensitive when used
      *> syntactically as a COBOL word."
      *>   cite.py: OK  §2023:7.3.10.4 GR1  (General rules)   (both sentences)
      *> "2) Each literal ... shall be evaluated as case-insensitive."
      *>   cite.py: OK  §2023:7.3.10.3 SR2  (Syntax rules)
      *> The directives must precede the first IDENTIFICATION DIVISION
      *> (§2023:7.3.10.3 SR1), hence their position below this comment.
      *>
      *> Half 1 (literal CONTENT): the literals are written in lower or
      *> mixed case - "display", "Move", "add" - yet each must act on
      *> the reserved word DISPLAY / MOVE / ADD:
      *>   UNDEFINE "add"  -> ADD is no longer reserved, so the
      *>   data-name
      *>                      ADD below is legal (§2023:7.3.10.4 GR3).
      *>   SUBSTITUTE "Move" -> MOVE is no longer reserved, so the
      *>                      data-name MOVE below is legal (GR4).
      *> Half 2 (USE of the equated / substituted word): "show" and
      *> "putval" are used as Show, sHoW, PUTVAL and Putval.
      *>
      *> DERIVATION of each expected line.
      *>   Show "EQ-1"          -> a DISPLAY (GR2 synonym): "EQ-1".
      *>   sHoW "EQ-2"          -> the same synonym, any case: "EQ-2".
      *>   PUTVAL 7 TO ADD      -> the MOVE statement (GR4): ADD = 7.
      *>   Putval "OK" TO MOVE  -> the MOVE statement: MOVE = "OK".
      *>   SHOW ADD " " MOVE    -> "7 OK".
      *> A case-sensitive reading of any literal leaves ADD or MOVE
      *> reserved (the data description is rejected) or leaves Show /
      *> Putval undefined (the statement is rejected).
       >>COBOL-WORDS EQUATE "display" WITH "show"
       >>COBOL-WORDS SUBSTITUTE "Move" BY "putval"
       >>COBOL-WORDS UNDEFINE "add"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C03C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ADD   PIC 9  VALUE 0.
       01  move  PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           Show "EQ-1".
           sHoW "EQ-2".
           PUTVAL 7 TO ADD.
           Putval "OK" TO MOVE.
           SHOW ADD " " MOVE.
           GOBACK.
       END PROGRAM L1C03C.
      *>--- test
      *> id: pb4281_respelled_division_below_2023
      *> rules: [GR-7.3.10.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4281 - the refusal below
      *> pb4281_respelled_division_is_not_a_comment_entry: the
      *> COBOL-WORDS directive is a COBOL-2023 introduction (7.3.10), so
      *> at --std 85, 2002 and 2014 the same program is refused with
      *> COBOL0900.
000100 >>COBOL-WORDS EQUATE "DIVISION" WITH "DIV"
000200 IDENTIFICATION DIV.
000300 PROGRAM-ID. PB4281EB.
000400 PROCEDURE DIV.
000500 MAIN-PARA.
000600     PERFORM REMARKS.
000700     STOP RUN.
000800 REMARKS. DISPLAY "IN-REMARKS".
      *>--- test
      *> id: pb4281_respelled_division_is_not_a_comment_entry
      *> rules: [GR-7.3.10.4-2]
      *> accept: [2023]
      *> files: [PB4281CB.cpy]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 7.3.10.4 GR2: a word that EQUATE makes a synonym
      *> "may be used in any syntax requiring the use of" the reserved
      *> word it stands for. Here DIV stands for DIVISION, so the header
      *> PROCEDURE DIV. leaves the IDENTIFICATION DIVISION, and the
      *> paragraphs named REMARKS and SECURITY after it are ordinary
      *> paragraphs of the program, not the obsolete comment-entry
      *> paragraphs of COBOL-85 (kb/Work PB4281, docs/CONFORMANCE.md
      *> D-CE2). The logical conversion reads the words as written, before
      *> the COBOL-WORDS directive respells any of them, so it cannot tell
      *> DIV from a user word; the paragraphs are decided on the finished
      *> text, through the directive's word map. The SECURITY paragraph
      *> comes from library text, converted with the same doubt and
      *> decided in place once the COPY statement is expanded (7.2.3.4 7).
      *> Leg that can fail: the division left unseen, so REMARKS read as a
      *> comment-entry paragraph (its statements dropped, or refused with
      *> a syntax error on the second period); or a carried paragraph of
      *> the library text lost.
000100 >>COBOL-WORDS EQUATE "DIVISION" WITH "DIV"
000200 IDENTIFICATION DIV.
000300 PROGRAM-ID. PB4281EQ.
000400 PROCEDURE DIV.
000500 MAIN-PARA.
000600     PERFORM REMARKS.
000700     PERFORM SECURITY.
000800     GOBACK.
000900 REMARKS. DISPLAY "IN-REMARKS".
001000 COPY PB4281CB.
       END PROGRAM PB4281EQ.
      *>--- test
      *> id: pb4281_respelled_division_paragraph_is_read_by_copy_and_replace
      *> rules: [GR-7.3.10.4-2, GR-7.2.4.4-2]
      *> accept: [2023]
      *> files: [PB4281RC.cpy]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 7.3.10.4 2): DIV, made a synonym for DIVISION by
      *> the directive, "may be used in any syntax requiring the use of"
      *> DIVISION, so the header PROCEDURE DIV. leaves the
      *> IDENTIFICATION DIVISION and REMARKS after it is an ordinary
      *> paragraph of the program. The logical conversion reads the words
      *> as written (6.5: "before the application of replacing and
      *> conditional compilation actions"), cannot tell DIV from a user
      *> word, and carries the paragraph undecided past the stages that
      *> follow (kb/Work PB4281, docs/CONFORMANCE.md D-CE2); once it is
      *> decided to be program text those stages read it: 7.2.4.4 2)
      *> "Pseudo-text-1 specifies the text to be replaced by
      *> pseudo-text-2" replaces the item's name in the DISPLAY statement
      *> written in the paragraph and in the library text of its COPY
      *> statement (7.2.3.4 7): "the library text is included in the
      *> resultant text unchanged"), so both show 7.
      *> Leg that can fail: the paragraph converted after the REPLACE and
      *> COPY stages without a second run of them: the first statement
      *> would show 1 and the COPY statement would reach the parser
      *> unexpanded.
000100 >>COBOL-WORDS EQUATE "DIVISION" WITH "DIV"
000200 IDENTIFICATION DIV.
000300 PROGRAM-ID. PB4281F.
000400 DATA DIV.
000500 WORKING-STORAGE SECTION.
000600 01 PB4281-LIMIT PIC 9 VALUE 1.
000700 PROCEDURE DIV.
000800 REPLACE ==PB4281-LIMIT== BY ==7==.
000900 MAIN-PARA.
001000     PERFORM REMARKS.
001100     GOBACK.
001200 REMARKS.
001300     DISPLAY PB4281-LIMIT.
001400     COPY PB4281RC.
       END PROGRAM PB4281F.
      *>--- test
      *> id: pb4281_unrelated_cobol_words_directive_keeps_remarks_paragraph_in_the_stages
      *> rules: [GR-7.3.10.4-2, GR-7.2.4.4-2]
      *> accept: [2023]
      *> files: [PB4281UB.cpy]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 7.3.10.4 2): the word SHOW, made a synonym for
      *> DISPLAY by the directive, "may be used in any syntax requiring
      *> the use of" DISPLAY. The directive names no word that tells a
      *> division (DISPLAY and SHOW are statements' words), so it does not
      *> change where the PROCEDURE DIVISION begins, and the paragraph
      *> REMARKS after it is an ordinary paragraph of the program, not
      *> the COBOL-85 comment-entry paragraph (kb/Work PB4281,
      *> docs/CONFORMANCE.md D-CE2). Its text is therefore subject to the
      *> statements of text manipulation as any other: 7.2.4.4 2)
      *> "Pseudo-text-1 specifies the text to be replaced by
      *> pseudo-text-2" replaces the item's name in both DISPLAY
      *> statements, so both show 7, the one written in the paragraph
      *> through the synonym and the one in its COPY statement's library
      *> text (7.2.3.4 7): "the library text is included in the resultant
      *> text unchanged").
      *> Leg that can fail: the directive taken to make every later
      *> paragraph named REMARKS a doubtful comment-entry paragraph, which
      *> the stages that follow then do not read: the first statement
      *> would show 1 and the COPY statement would reach the parser
      *> unexpanded.
000100 >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
000200 IDENTIFICATION DIVISION.
000300 PROGRAM-ID. PB4281U.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01 PB4281-LIMIT PIC 9 VALUE 1.
000700 PROCEDURE DIVISION.
000800 REPLACE ==PB4281-LIMIT== BY ==7==.
000900 MAIN-PARA.
001000     PERFORM REMARKS.
001100     GOBACK.
001200 REMARKS.
001300     SHOW PB4281-LIMIT.
001400     COPY PB4281UB.
       END PROGRAM PB4281U.
      *>--- test
      *> id: l1c03_cobol_words_directing_unaffected
      *> rules: [GR-7.3.10.4-6]
      *> accept: [2023]
      *> files: [l1c03_cwbook.cpy]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.10.4 GR6 — COBOL-WORDS does not reach the compiler
      *> directing statements (COPY, REPLACE) or compiler directives
      *> (>>IF, >>SOURCE)
      *>
      *> "6) A COBOL-WORDS directive does not affect any Compiler
      *> directing statements or Compiler directives."
      *>   cite.py: OK  §2023:7.3.10.4 GR6  (General rules)
      *> "The compiler directing statements are the COPY statement and
      *> the REPLACE statement."
      *>   cite.py: OK  §2023:7.2.2.2   (Compiler directing statements)
      *> What UNDEFINE / SUBSTITUTE would otherwise do: "any syntax
      *> requiring the use of the COBOL word that is the content of
      *> literal-3 shall not be available for use in this compilation
      *> group" (UNDEFINE)
      *>   cite.py: OK  §2023:7.3.10.4 GR3  (General rules)
      *> "the COBOL word that is the content of literal-5 shall be used
      *> in any syntax where the COBOL word that is the content of
      *> literal-4 is documented as required or optional" (SUBSTITUTE)
      *>   cite.py: OK  §2023:7.3.10.4 GR4  (General rules)
      *> >>IF: "If constant-conditional-expression-1 evaluates to TRUE,
      *> all lines of text-1 are included in the resultant text and all
      *> lines of text-2 are omitted from the resultant text."
      *>   cite.py: OK  §2023:7.3.16.4 GR2  (General rules)
      *> >>SOURCE: "the source text or library text following the
      *> directive ... shall be treated as fixed form if FIXED is
      *> specified, or as free form if FREE is specified"
      *>   cite.py: OK  §2023:7.3.24.3 GR1  (General rules)
      *>
      *> COPY, REPLACE, END-IF and SOURCE are UNDEFINEd and IF is
      *> SUBSTITUTEd by WHENIF, yet GR6 keeps the COPY and REPLACE
      *> statements and the >>IF / >>END-IF / >>SOURCE directives
      *> working. The IF STATEMENT (not a directive) is spelled WHENIF,
      *> which proves the SUBSTITUTE is in force for ordinary syntax.
      *>
      *> DERIVATION of each expected line.
      *>   DISPLAY CP-ITEM   -> CP-ITEM exists only because COPY
      *>                        incorporated l1c03_cwbook.cpy (VALUE
      *>                        "COPIED") -> "COPIED".
      *>   DISPLAY OLDTXT    -> REPLACE turned OLDTXT into the literal
      *>                        "REPLACED" -> "REPLACED".
      *>   >>IF L1C03VAR = 1 -> TRUE (DEFINE ... AS 1), so text-1 is
      *>                        kept and text-2 dropped -> "DIRECTIVE
      *>                        IF TRUE" and no "...FALSE" line.
      *>   WHENIF 1 = 1 ...  -> the IF statement: "STATEMENT IF".
      *>   The procedure division from >>SOURCE FORMAT IS FREE on is
      *>   written in free form starting in column 1; it compiles only
      *>   if that directive took effect.
      *>   "END" closes the run.
       >>COBOL-WORDS UNDEFINE "COPY"
       >>COBOL-WORDS UNDEFINE "REPLACE"
       >>COBOL-WORDS SUBSTITUTE "IF" BY "WHENIF"
       >>COBOL-WORDS UNDEFINE "END-IF"
       >>COBOL-WORDS UNDEFINE "SOURCE"
       >>DEFINE L1C03VAR AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C03D.
       REPLACE ==OLDTXT== BY =="REPLACED"==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "l1c03_cwbook.cpy".
       >>SOURCE FORMAT IS FREE
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY CP-ITEM.
    DISPLAY OLDTXT.
>>IF L1C03VAR = 1
    DISPLAY "DIRECTIVE IF TRUE".
>>ELSE
    DISPLAY "DIRECTIVE IF FALSE".
>>END-IF
    WHENIF 1 = 1 DISPLAY "STATEMENT IF".
    DISPLAY "END".
    GOBACK.
       END PROGRAM L1C03D.
      *>--- test
      *> id: pb4488_cobol_words_directing_statements_precede_the_directive
      *> rules: [GR-7.3.10.4-6, GR-7.3.10.4-2, GR-7.3.10.4-4, GR-7.3.10.4-5]
      *> accept: [2023]
      *> files: [PB4488RS.cpy, PB4488SH.cpy]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 7.3.10.4 GR6 (kb/Work PB4488): "6) A COBOL-WORDS
      *> directive does not affect any Compiler directing statements or
      *> Compiler directives."
      *>   cite.py: OK  §2023:7.3.10.4 GR6  (General rules)
      *> The order of 7.2.1 says the same: "Step 1: Library text identified
      *> in COPY statements is incorporated" and "Step 3: The
      *> conditionally-processed compilation group is read and the
      *> replacing actions of REPLACE statements are applied in order."
      *> come first, and "Step 4: The results of Step 3 are read, and the
      *> actions of the COBOL-WORDS directive are applied in order."
      *> comes last.
      *>   cite.py: OK  §2023:7.2.1   (General)  (each of the three)
      *> REPLACE matching: "Pseudo-text-1 matches the source text if, and
      *> only if, the ordered sequence of text-words that forms
      *> pseudo-text-1 is equal, character for character, to the ordered
      *> sequence of source text-words."
      *>   cite.py: OK  §2023:7.2.4.4 GR8b  (General rules)
      *> The directives: SUBSTITUTE "COPY" BY "CPY" (GR4 takes COPY from
      *> the syntax of the compilation stage), RESERVE "PB4488RS" (GR5: a
      *> text-name the program may not use as a user-defined word),
      *> EQUATE "DISPLAY" WITH "SHOW" (GR2), and EQUATE of the INSPECT
      *> phrase words REPLACING and BY, which the COPY and REPLACE
      *> statements below spell with the reserved words themselves.
      *>
      *> DERIVATION of each expected line, in execution order.
      *>   COPY PB4488RS.  -> Step 1 incorporates the library text before
      *>                      the directive acts, so neither the
      *>                      SUBSTITUTE of COPY nor the RESERVE of its
      *>                      text-name reaches the statement (GR6). It
      *>                      declares RS-ITEM, VALUE "R" -> "R".
      *>   COPY PB4488SH.  -> the library text SHOW "LIBRARY". is
      *>                      incorporated (Step 1) and then read by
      *>                      Step 4, which makes SHOW a DISPLAY -> "LIBRARY".
      *>   SHOW "A".       -> REPLACE (Step 3) compares the text-words as
      *>                      written: SHOW is not DISPLAY, so the REPLACE
      *>                      does not match it; Step 4 then makes SHOW a
      *>                      DISPLAY -> "A".
      *>   DISPLAY "A".    -> the REPLACE statement matches DISPLAY "A" and
      *>                      writes DISPLAY "Z" -> "Z".
      *>   REPLACE ==YY== BY ==SHOW==  turns YY "REPLACED". into
      *>                      SHOW "REPLACED". and Step 4 reads that
      *>                      result -> "REPLACED".
      *>   INSPECT W RPLG ALL "A" BYX "C" -> GR2 makes RPLG REPLACING and
      *>                      BYX BY in the INSPECT statement, which the
      *>                      directive does reach -> W is "AAB", so "CCB".
      *> Legs that can fail: the COPY statement read through the map (the
      *> library text not incorporated, or a refusal at the SUBSTITUTEd
      *> COPY or the RESERVEd text-name); the REPLACE statement matching
      *> the synonym; Step 4 not reaching library text or replaced text;
      *> the directive not reaching the INSPECT phrase words.
000100 >>COBOL-WORDS SUBSTITUTE "COPY" BY "CPY"
000200 >>COBOL-WORDS RESERVE "PB4488RS"
000300 >>COBOL-WORDS EQUATE "DISPLAY" WITH "SHOW"
000400 >>COBOL-WORDS EQUATE "REPLACING" WITH "RPLG"
000500 >>COBOL-WORDS EQUATE "BY" WITH "BYX"
000600 IDENTIFICATION DIVISION.
000700 PROGRAM-ID. PB4488A.
000800 DATA DIVISION.
000900 WORKING-STORAGE SECTION.
001000 01 W PIC X(3) VALUE "AAB".
001100 COPY PB4488RS.
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     DISPLAY RS-ITEM.
001500     COPY PB4488SH.
001600     REPLACE ==DISPLAY "A"== BY ==DISPLAY "Z"==.
001700     SHOW "A".
001800     DISPLAY "A".
001900     REPLACE OFF.
002000     REPLACE ==YY== BY ==SHOW==.
002100     YY "REPLACED".
002200     REPLACE OFF.
002300     INSPECT W RPLG ALL "A" BYX "C".
002400     SHOW W.
002500     GOBACK.
       END PROGRAM PB4488A.
