      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1357-replace-also-below-2002
      *> rules: [FMT-7.2.4.2]
      *> portable: unverified
      *>---
      *> ISO §2023:7.2.4.2 format 1 REPLACE [ALSO] and format 2 REPLACE [LAST] OFF
      *> (cite.py --check 7.2.4.2 "REPLACE [ ALSO ]": OK). The stacking phrases
      *> are a COBOL-2002 introduction (constructs row replace-also-last-2002,
      *> a provisional pre-2023 edge): COBOL0900 at COBOL-85 (kb/Work
      *> PB1357). Fixed form, columns 8-72.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1357AL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AA PIC X(2) VALUE "AA".
       PROCEDURE DIVISION.
           REPLACE ALSO ==XX1== BY ==AA==.
           DISPLAY XX1.
           REPLACE LAST OFF.
           STOP RUN.
      *>--- test
      *> id: l1c24_replace_source_text_is_cc_group
      *> rules: [GR-7.2.4.4-1]
      *> accept: [2002]
      *> files: [l1c24ca.cpy]
      *> portable: unverified
      *>---
      *> ISO §2023:7.2.4.4 GR1 — REPLACE acts on the conditionally-processed
      *> compilation group (after >>IF selection and COPY REPLACING)
      *> RULE §2023:7.2.4.4 GR1: "In subsequent general rules of the REPLACE
      *>   statement, 'source text' refers to the
      *>   conditionally-processed
      *>   compilation group."
      *>   cite.py --check 7.2.4.4 "'source text' refers to the
      *>   conditionally-processed compilation group" -> OK §2023:7.2.4.4 GR1
      *> What that group is (§2023:7.2.1): Step 1 incorporates library text;
      *> false-path lines of an IF directive may be omitted; Step 2
      *> processes IF directives and "the replacing actions of COPY
      *> statements"; Step 3 then applies REPLACE.
      *>   cite.py --check 7.2.1 "Step 3: The conditionally-processed
      *>   compilation group is read and the replacing actions of
      *>   REPLACE statements are applied in order." -> OK §2023:7.2.1
      *>   cite.py --check 7.2.1 "the replacing actions of COPY
      *>   statements" -> OK §2023:7.2.1 (Step 2 d))
      *>   cite.py --check 7.2.4.4 "A format 1 REPLACE statement without
      *>   the ALSO phrase cancels the active REPLACE statement"
      *>     -> OK §2023:7.2.4.4 (7) b); the tool labels the line 7) a) 2.)
      *>   cite.py --check 7.3.8.4.4 "A defined condition using the IS
      *>   DEFINED" -> OK §2023:7.3.8.4.4 GR1
      *> Support file: l1c24ca.cpy = one line "DISPLAY CPWORD."
      *> EXPECTED OUTPUT, DERIVED:
      *>   BASE-REPLACE-KEPT  L1C24NONE is never defined, so the >>IF is
      *>     false; its REPLACE is not in the conditionally-processed
      *>     group, so it neither cancels (7) b)) nor supersedes the
      *>     base
      *>     REPLACE: TAGA still becomes "BASE-REPLACE-KEPT".
      *>   TRUE-PATH-REPLACE  the >>ELSE path is in the group; its
      *>     REPLACE
      *>     cancels the base one and replaces TAGB.
      *>   COPY-TEXT-REPLACED library text is part of the group: CPWORD
      *>     in the copybook is replaced by the active REPLACE.
      *>   AFTER-COPY-REPLACING  COPY ... REPLACING CPWORD BY MIDWORD
      *>     is a Step 2 action, so REPLACE (Step 3) sees MIDWORD and
      *>     replaces
      *>     it. Applying REPLACE first would print COPY-TEXT-REPLACED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24I.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==TAGA== BY =="BASE-REPLACE-KEPT"==.
       >>IF L1C24NONE IS DEFINED
           REPLACE ==TAGA== BY =="FALSE-PATH-REPLACE"==.
       >>END-IF
           DISPLAY TAGA.
       >>IF L1C24NONE IS DEFINED
           DISPLAY "FALSE-PATH-TEXT".
       >>ELSE
           REPLACE ==TAGB== BY =="TRUE-PATH-REPLACE"==
                   ==CPWORD== BY =="COPY-TEXT-REPLACED"==
                   ==MIDWORD== BY =="AFTER-COPY-REPLACING"==.
       >>END-IF
           DISPLAY TAGB.
           COPY l1c24ca.
           COPY l1c24ca REPLACING ==CPWORD== BY ==MIDWORD==.
           GOBACK.
       END PROGRAM L1C24I.
      *>--- test
      *> id: l1c24_replace_free_form_result
      *> rules: [GR-7.2.4.4-10]
      *> accept: [85]
      *>---
      *> ISO §2023:7.2.4.4 GR10 — REPLACE result is free-form text; spaces
      *> only where they already exist
      *> RULE §2023:7.2.4.4 GR10: "The text that results from the processing
      *>   of a REPLACE statement shall be in logical free-form
      *>   reference
      *>   format. Text-words inserted into the resultant text as a
      *>   result of processing a REPLACE statement are placed in
      *>   accordance with the rules of free-form reference format. When
      *>   inserting text-words of pseudo-text-2 into the resultant
      *>   text,
      *>   additional spaces may be introduced only between text-words
      *>   where there already exists a space or a space is assumed.
      *>   NOTE 2 A space is assumed at the end of a source line."
      *>   cite.py --check 7.2.4.4 "additional spaces may be introduced
      *>   only between text-words where there already exists a space"
      *>     -> OK §2023:7.2.4.4 GR10
      *>   cite.py --check 7.2.4.4 "A space is assumed at the end of a
      *>   source line." -> OK §2023:7.2.4.4 GR10 (NOTE 2)
      *> EXPECTED OUTPUT, DERIVED:
      *>   Line 1: LW (2 chars) becomes a 40-char literal on a
      *>     fixed-form
      *>     line whose tail literal already ends AT column 72, so the
      *>     result line runs past column 72. The result is free-form,
      *>     which has no column-72 program-text limit: nothing is cut,
      *>     and DISPLAY shows the two literals concatenated in full.
      *>   Line 2: pseudo-text-2 spans three source lines. Its words
      *>     "MULTI-" and "LINE" are separated only by the space assumed
      *>     at the end of a line (NOTE 2); they stay two operands, so
      *>     DISPLAY prints MULTI-LINE.
      *>   Line 3: a literal is ONE text-word, so no space may be added
      *>     or removed inside it: "A  B   C" prints with 2 and 3
      *>     spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24J.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==LW== BY
               =="LONG-PSEUDO-TEXT-2-WORD-0123456789ABCDEF"==
                   ==MLT== BY ==
                   "MULTI-"
                   "LINE" ==
                   ==SPW== BY =="A  B   C"==.
           DISPLAY LW "|TAIL-OF-THE-ORIGINAL-LINE-ENDING-AT-COLUMN-72|".
           DISPLAY MLT.
           DISPLAY SPW.
           EXIT PROGRAM.
       END PROGRAM L1C24J.
      *>--- test
      *> id: pb1357_replace_also_last
      *> rules: [GR-7.2.4.4-4, GR-7.2.4.4-5, GR-7.2.4.4-6, GR-7.2.4.4-7, FMT-7.2.4.2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1357 - the REPLACE statement's states (ISO 7.2.4.4
      *> GR4-GR7): an active statement, a last-in first-out queue of
      *> inactive ones, and cancellation. RULES (cite.py --check):
      *>   7.2.4.4 4) b) "held in a last-in first-out queue"   -> OK
      *>   7.2.4.4 6) a) "The ALSO phrase, if specified, has no
      *>     effect" (none active)                            -> OK
      *>   7.2.4.4 6) b) "A format 2 REPLACE statement has no
      *>     effect" (none active)                            -> OK
      *>   7.2.4.4 7) a) ALSO pushes the active statement; the new
      *>     one has "all the operands of the current statement
      *>     followed by the operands of the most recent statement
      *>     pushed"                                          -> OK
      *>   7.2.4.4 7) b) without ALSO: cancels the active one and
      *>     the whole queue                                  -> OK
      *>   7.2.4.4 7) c) LAST OFF pops; 7) d) OFF cancels all -> OK
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [X1-X2-] LAST OFF with none active: no effect.
      *>   [AAX2-]  ALSO with none active: active {XX1->AA}.
      *>   [AABB]   ALSO pushes: {XX2->BB, XX1->AA}.
      *>   [CCBB]   ALSO again: {XX1->CC, XX2->BB, XX1->AA}; the
      *>            current operand is compared FIRST (a queue in the
      *>            wrong order prints AABB).
      *>   [AABB]   LAST OFF pops {XX2->BB, XX1->AA}.
      *>   [AAX2-]  LAST OFF pops {XX1->AA}.
      *>   [X1-CC]  ALSO then a plain REPLACE: the queue is canceled.
      *>   [X1-X2-] LAST OFF with an empty queue: none active.
      *>   [X1-X2-] OFF cancels the active one AND the queue, so the
      *>            LAST OFF after it has no effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1357RAL02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AA PIC X(2) VALUE "AA".
       01 BB PIC X(2) VALUE "BB".
       01 CC PIC X(2) VALUE "CC".
       01 XX1 PIC X(3) VALUE "X1-".
       01 XX2 PIC X(3) VALUE "X2-".
       PROCEDURE DIVISION.
           REPLACE LAST OFF.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE ALSO ==XX1== BY ==AA==.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE ALSO ==XX2== BY ==BB==.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE ALSO ==XX1== BY ==CC==.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE LAST OFF.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE LAST OFF.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE ALSO ==XX2== BY ==BB==.
           REPLACE ==XX2== BY ==CC==.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE LAST OFF.
           DISPLAY "[" XX1 XX2 "]".
           REPLACE ==XX1== BY ==AA==.
           REPLACE ALSO ==XX2== BY ==BB==.
           REPLACE OFF.
           REPLACE LAST OFF.
           DISPLAY "[" XX1 XX2 "]".
           GOBACK.
       END PROGRAM PB1357RAL02.
      *>--- test
      *> id: pb5277_replace_scope_compilation_group
      *> rules: [GR-7.2.4.4-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.3 GR5 (cite.py --check: OK): "A REPLACE statement that is
      *> placed in the active state remains active until it is placed in the
      *> inactive state, it is cancelled, or the end of the compilation group is
      *> reached". Both programs are in one compilation group, so TAG is replaced
      *> by "A" in each: A, A from 2002 on. COBOL-85 ends the scope at the end of
      *> the separately compiled program: pb5277-replace-scope-ended (kb/Work
      *> PB5277).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC44A.
       REPLACE ==TAG== BY =="A"==.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY TAG.
           CALL "SC44B".
           GOBACK.
       END PROGRAM SC44A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC44B.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY TAG.
           GOBACK.
       END PROGRAM SC44B.
      *>--- test
      *> id: pb1358_replace_anywhere
      *> rules: [SR-7.2.4.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1358 - a REPLACE statement is recognized wherever the
      *> character-string REPLACE is a text-word, not only as the first
      *> word of a line. RULES (cite.py --check):
      *>   7.2.4.3 1) "A REPLACE statement may be specified anywhere in
      *>     source text or in library text that a character-string
      *>     or a separator ... may appear"                  -> OK 1)
      *>   7.2.4.3 2) "shall be preceded by a space except when it is
      *>     the first statement in a compilation group"     -> OK 2)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [START] then [AAA]: the REPLACE after DISPLAY on one line is
      *>         processed (before: COBOL0001 near '=').
      *>   [B-C]  a REPLACE INSIDE a DISPLAY statement vanishes; the
      *>         word after it is replaced: DISPLAY "[" "B-C" "]".
      *>   [Y]    REPLACE-FLAG is one text-word, not a REPLACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1358RA85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       01 REPLACE-FLAG PIC X VALUE "Y".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "[START]". REPLACE ==XX1== BY ==AAA==.
           DISPLAY "[" XX1 "]".
           DISPLAY "[" REPLACE ==XX2== BY =="B-C"==. XX2 "]".
           DISPLAY "[" REPLACE-FLAG "]".
           GOBACK.
       END PROGRAM PB1358RA85.
      *>--- test
      *> id: pb1353-source-format-in-replace-pseudo-text
      *> rules: [SR-7.2.4.3-10, SR-7.3.3-8]
      *> portable: unverified
      *>---
      *> 7.2.4.3 SR10: 'Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2'. The >>SOURCE FORMAT line below stands inside
      *> pseudo-text-2 of the REPLACE statement; logical conversion
      *> discards it before REPLACE reads its operands, so only the blank
      *> it leaves is seen (kb/Work PB1353). Fixed form.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1353SR.
000300 PROCEDURE DIVISION.
000400     REPLACE ==AA== BY ==BB
000500 >>SOURCE FORMAT FIXED
000600         CC==.
000700     DISPLAY "AA".
000800     STOP RUN.
      *>--- test
      *> id: pb1384-directive-within-replace
      *> rules: [SR-7.2.4.3-10, SR-7.3.3-8]
      *> portable: unverified
      *>---
      *> 7.3.3 SR8 b): a compiler directive is not specified within a
      *> source text manipulation statement. The >>DEFINE below stands
      *> inside the REPLACE statement, between BY and its second
      *> pseudo-text (kb/Work PB1384).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1384R.
000300 PROCEDURE DIVISION.
000400     REPLACE ==AA== BY
000500 >>DEFINE VV AS 1
000600         ==BB==.
000700     DISPLAY "AA".
000800     STOP RUN.
      *>--- test
      *> id: pb1353-replace-operand-content
      *> rules: [SR-7.2.4.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:7.2.4.3 SR3 "Pseudo-text-1 shall contain one or more text-words,
      *> at least one of which shall be neither a separator comma nor a
      *> separator semicolon", SR5 "Partial-word-1 shall consist of one
      *> text-word" (cite.py --check: OK §2023:7.2.4.3 3) and 5)). ==,== names no
      *> text-word: COBOL2572 (kb/Work PB1353) - before, the operand was
      *> silently discarded. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1353RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
           REPLACE ==,== BY ==AAA==.
           DISPLAY AAA.
           STOP RUN.
