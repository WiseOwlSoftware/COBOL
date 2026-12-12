      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4241_selected_branch_division_header_at_85
      *> rules: [GR-6.5-5]
      *> portable: unverified
      *>---
      *> kb/Work PB4241 - the refusal below
      *> pb4241_selected_branch_division_header: the >>DEFINE and >>IF
      *> directives are COBOL-2002 introductions (7.3.11, 7.3.16), so at
      *> --std 85 the same program is refused with COBOL0900 (and nothing
      *> else is wrong with it: the REMARKS paragraph is read as an
      *> ordinary one).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241S85.
000300 >>DEFINE PB4241-SEL AS 1
000400 >>IF PB4241-SEL IS DEFINED
000500 PROCEDURE DIVISION.
000600 MAIN-PARA.
000700     PERFORM REMARKS.
000800     STOP RUN.
000900 >>END-IF
001000 REMARKS.
001100     DISPLAY "IN-REMARKS".
      *>--- test
      *> id: pb4241_when_other_word_is_not_the_default
      *> rules: [GR-6.5-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 7.3.13.3 SR5/SR6: >>WHEN OTHER is the phrase whose
      *> selection object is the word OTHER, specified entirely on its
      *> line. A selection object that merely BEGINS with those letters
      *> (the compilation variable OTHERV) is an ordinary >>WHEN, so the
      *> >>EVALUATE has no default branch and the branch that spells
      *> IDENTIFICATION DIVISION is one the logical conversion cannot
      *> know to be omitted (kb/Work PB4241, review round 1, R1-2). The
      *> text after >>END-EVALUATE is not taken for an IDENTIFICATION
      *> DIVISION, and the paragraph named REMARKS there is an ordinary
      *> paragraph.
      *> Leg that can fail: OTHERV read as the default branch makes every
      *> branch agree on IDENTIFICATION, REMARKS a comment-entry
      *> paragraph, and the statement after its header a syntax error.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241WO.
000300 >>DEFINE OTHERV AS 2
000400 PROCEDURE DIVISION.
000500 MAIN-PARA.
000600     PERFORM REMARKS.
000700     GOBACK.
000800 >>EVALUATE 1
000900 >>WHEN OTHERV
001000 IDENTIFICATION DIVISION.
001100 >>END-EVALUATE
001200 REMARKS.
001300     DISPLAY "IN-REMARKS".
       END PROGRAM PB4241WO.
      *>--- test
      *> id: pb4241_when_other_word_is_not_the_default_at_85
      *> rules: [GR-6.5-5]
      *> portable: unverified
      *>---
      *> kb/Work PB4241 - the refusal below
      *> pb4241_when_other_word_is_not_the_default: the >>DEFINE and
      *> >>EVALUATE directives are COBOL-2002 introductions (7.3.11,
      *> 7.3.13), so at --std 85 the same program is refused with
      *> COBOL0900 (and nothing else is wrong with it: the REMARKS
      *> paragraph is read as an ordinary one).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241W85.
000300 >>DEFINE OTHERV AS 2
000400 PROCEDURE DIVISION.
000500 MAIN-PARA.
000600     PERFORM REMARKS.
000700     STOP RUN.
000800 >>EVALUATE 1
000900 >>WHEN OTHERV
001000 IDENTIFICATION DIVISION.
001100 >>END-EVALUATE
001200 REMARKS.
001300     DISPLAY "IN-REMARKS".
      *>--- test
      *> id: pb4281_comment_entry_after_disagreeing_group_is_removed
      *> rules: [GR-6.5-5]
      *> portable: unverified
      *>---
      *> kb/Work PB4281, docs/CONFORMANCE.md D-CE1 and D-CE2. The
      *> comment-entry paragraphs (AUTHOR here) were removed by COBOL-2002
      *> and no edition has them together with the >>IF directive, so a
      *> program that writes one is refused at 2002 and later with
      *> COBOL0902 (an error in strict mode). The question this test
      *> asks is WHERE the refusal lands: the branches of the >>IF
      *> disagree on the division (the compiled one is the
      *> IDENTIFICATION DIVISION paragraph PROGRAM-ID), so the converter
      *> cannot place the AUTHOR paragraph that follows, carries it, and
      *> the paragraph is decided on the compiled text: a comment-entry
      *> paragraph, refused as the removed paragraph it is, its entry
      *> text (an apostrophe that no token rule accepts) discarded.
      *> Leg that can fail: the paragraph read as program text draws
      *> COBOL5563 and COBOL2633 on the apostrophe instead.
000100 IDENTIFICATION DIVISION.
000200 >>DEFINE PB4281-Y AS 1
000300 >>IF PB4281-Y IS DEFINED
000400 PROGRAM-ID. PB4281N.
000500 >>ELSE
000600 PROCEDURE DIVISION.
000700 >>END-IF
000800 AUTHOR. PAT O'BRIEN.
000900 PROCEDURE DIVISION.
001000     DISPLAY "X".
001100     STOP RUN.
      *>--- test
      *> id: pb4281_disagreeing_branches_paragraph_after_group
      *> rules: [GR-6.5-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 6.5: "Source text and library text in fixed-form
      *> reference format are logically converted to free-form reference
      *> format before the application of replacing and conditional
      *> compilation actions." The conversion therefore cannot know which
      *> branch of a >>EVALUATE the conditional compilation stage will
      *> select, so when the branches disagree on the division (one
      *> enters the IDENTIFICATION DIVISION, the other leaves it) it does
      *> not decide whether a paragraph named AUTHOR, written after
      *> >>END-EVALUATE, is the obsolete comment-entry paragraph of
      *> COBOL-85 or a paragraph of the program: the paragraph is decided
      *> on the compiled text (kb/Work PB4281, docs/CONFORMANCE.md D-CE2).
      *> Here the selected branch (the variable is 1) is the one that
      *> opens the PROCEDURE DIVISION, so AUTHOR is an ordinary paragraph,
      *> its two lines of statements are program text, and the program
      *> displays them. The other branch spells ID DIVISION. and is
      *> omitted (7.3.13.4 4): "all lines of text-2 associated with a WHEN
      *> OTHER phrase are omitted from the resultant text".
      *> Leg that can fail: the carried paragraph (its header and its
      *> two statement lines) lost, or read as a comment-entry paragraph:
      *> the output would be empty.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4281G.
000300 >>DEFINE PB4281-X AS 1
000400 >>EVALUATE PB4281-X
000500 >>WHEN 1
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     PERFORM AUTHOR.
000900     GOBACK.
001000 >>WHEN OTHER
001100 ID DIVISION.
001200 >>END-EVALUATE
001300 AUTHOR.
001400     DISPLAY "IN-AUTHOR-ONE".
001500     DISPLAY "IN-AUTHOR-TWO".
       END PROGRAM PB4281G.
      *>--- test
      *> id: pb4281_disagreeing_branches_paragraph_after_group_at_85
      *> rules: [GR-6.5-5]
      *> portable: unverified
      *>---
      *> kb/Work PB4281 - the refusal below
      *> pb4281_disagreeing_branches_paragraph_after_group: the >>DEFINE
      *> and >>EVALUATE directives are COBOL-2002 introductions (7.3.11,
      *> 7.3.13), so at --std 85 the same program is refused with
      *> COBOL0900.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4281G85.
000300 >>DEFINE PB4281-X AS 1
000400 >>EVALUATE PB4281-X
000500 >>WHEN 1
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     PERFORM AUTHOR.
000900     STOP RUN.
001000 >>WHEN OTHER
001100 ID DIVISION.
001200 >>END-EVALUATE
001300 AUTHOR.
001400     DISPLAY "IN-AUTHOR-ONE".
001500     DISPLAY "IN-AUTHOR-TWO".
      *>--- test
      *> id: pb4281_program_text_paragraph_after_group_is_read_by_copy_and_replace
      *> rules: [GR-6.5-5]
      *> accept: [2002, 2014, 2023]
      *> files: [PB4281RB.cpy]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 6.5: the logical conversion happens "before the
      *> application of replacing and conditional compilation actions",
      *> so it cannot tell which branch of the >>EVALUATE below is
      *> compiled and carries the paragraph REMARKS after it undecided
      *> (kb/Work PB4281, docs/CONFORMANCE.md D-CE2). The compiled branch
      *> opens the PROCEDURE DIVISION, so REMARKS is a paragraph of the
      *> program, and the program text of a paragraph is subject to the
      *> text-manipulation statements like any other: 7.2.4.4 2)
      *> "Pseudo-text-1 specifies the text to be replaced by
      *> pseudo-text-2" applies to the DISPLAY statement written in
      *> REMARKS, which therefore shows 7, and 7.2.3.4 7) "the library
      *> text is included in the resultant text unchanged" applies to
      *> the COPY statement in it, whose DISPLAY is replaced the same way.
      *> Leg that can fail: the paragraph decided after the REPLACE and
      *> COPY stages without a second run of them (the first DISPLAY
      *> would show the item's value 1, and the COPY statement would
      *> reach the parser unexpanded).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4281R.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 PB4281-LIMIT PIC 9 VALUE 1.
000600 >>DEFINE PB4281-Y AS 1
000700 >>EVALUATE PB4281-Y
000800 >>WHEN 1
000900 PROCEDURE DIVISION.
001000 REPLACE ==PB4281-LIMIT== BY ==7==.
001100 MAIN-PARA.
001200     PERFORM REMARKS.
001300     GOBACK.
001400 >>WHEN OTHER
001500 ID DIVISION.
001600 >>END-EVALUATE
001700 REMARKS.
001800     DISPLAY PB4281-LIMIT.
001900     COPY PB4281RB.
       END PROGRAM PB4281R.
      *>--- test
      *> id: pb4487_library_text_copied_twice_is_decided_per_inclusion
      *> rules: [GR-6.5-5]
      *> files: [PB4487RB.cpy]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 6.5: the logical conversion happens "before the
      *> application of replacing and conditional compilation actions",
      *> so after the REPLACE statement below, which names DIVISION, it
      *> cannot tell which division the REMARKS paragraph of library text
      *> PB4487RB stands in, and carries it undecided in each of the two
      *> texts the two COPY statements bring in (kb/Work PB4281, PB4487,
      *> docs/CONFORMANCE.md D-CE2). The first COPY stands in the
      *> IDENTIFICATION DIVISION, where REMARKS is the comment-entry
      *> paragraph and its entry is commentary. The second stands in the
      *> PROCEDURE DIVISION, where REMARKS is a paragraph of the program,
      *> and the REPLACE statement acts on its words: 7.2.4.4 2)
      *> "Pseudo-text-1 specifies the text to be replaced by
      *> pseudo-text-2".
      *> No edition has the REMARKS paragraph (1985 VI.3.2.1.1 prints
      *> none; kb/Work PB5026), so the first inclusion is refused at
      *> every edition with COBOL0902 and the program is a refusal: the
      *> per-inclusion decision it exercises is held by the unit tests
      *> CommentEntryResolverTests (PB4487 facts).
      *> Leg that can fail: the IDENTIFICATION DIVISION inclusion read
      *> as program text, so no COBOL0902 is reported.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4487B.
000300 REPLACE ==PB4487-R== BY =="R"== ==DIVISION== BY ==DIVISION==.
000400     COPY PB4487RB.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01 PB4487-V PIC 9 VALUE 1.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     DISPLAY PB4487-V.
001100     GO TO REMARKS.
001200     COPY PB4487RB.
001300     STOP RUN.
      *>--- test
      *> id: pb4487_paragraph_a_program_text_candidate_copies_in_is_a_comment_entry
      *> rules: [GR-6.5-5]
      *> accept: [85]
      *> files: [PB4487IB.cpy]
      *> main: yes
      *>---
      *> ISO 1989:2023 6.5: the logical conversion happens "before the
      *> application of replacing and conditional compilation actions",
      *> so after the REPLACE statement below, which names DIVISION, it
      *> cannot tell which division a comment-entry paragraph word stands
      *> in, and carries both REMARKS and AUTHOR undecided (kb/Work PB4281,
      *> PB4487, docs/CONFORMANCE.md D-CE2). REMARKS stands in the
      *> PROCEDURE DIVISION, so it is a paragraph of the program, and its
      *> COPY statement is processed: 7.2.3.4 7) "the library text is
      *> included in the resultant text unchanged", and that text opens
      *> the IDENTIFICATION DIVISION of the nested program PB4487I. AUTHOR
      *> therefore stands in an IDENTIFICATION DIVISION and is the
      *> COBOL-85 comment-entry paragraph: its entry, a name with an
      *> apostrophe in it, is commentary. The run shows the item's value
      *> and then the nested program's DISPLAY.
      *> Leg that can fail: AUTHOR decided on the text in which REMARKS
      *> was still hidden from COPY (still in the PROCEDURE DIVISION), and
      *> kept so once REMARKS is read: the entry reaches the stages as
      *> program text, an alphanumeric literal that is never closed.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4487A.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 PB4487-V PIC 9 VALUE 1.
       01  PB4487-V-E PIC X.
000600 PROCEDURE DIVISION.
000700 REPLACE ==DIVISION== BY ==DIVISION==.
000800 MAIN-PARA.
           MOVE PB4487-V TO PB4487-V-E
000900     DISPLAY PB4487-V-E.
001000     CALL "PB4487I".
001100     GO TO REMARKS.
001200 REMARKS.
001300     STOP RUN.
001400     COPY PB4487IB.
001500 AUTHOR. PAT O'BRIEN.
001600 PROCEDURE DIVISION.
001700 INNER-PARA.
001800     DISPLAY "INNER".
001900 END PROGRAM PB4487I.
002000 END PROGRAM PB4487A.
      *>--- test
      *> id: pb4241_continued_division_header
      *> rules: [GR-6.5-6]
      *> accept: [85, 2002, 2014]
      *>---
      *> ISO 1989:2023 6.5 6) b) (kb/Work PB4241): "otherwise, the
      *> content of the program-text area, beginning with the first
      *> non-space character, is appended immediately to the right of the
      *> last character in the latest logical line of the resultant
      *> compilation group." The header PROCEDURE DIVI / -SION. is ONE
      *> logical line, PROCEDURE DIVISION., so it leaves the
      *> IDENTIFICATION DIVISION and the paragraph named REMARKS after it
      *> is an ordinary paragraph, not the obsolete comment-entry
      *> paragraph (whose body would be discarded, and the PERFORM below
      *> would find no paragraph). The division a text stands in is read
      *> from the logical lines, never from half of a continued word.
      *> Leg that can fail: REMARKS read as a comment-entry paragraph
      *> draws a syntax error on the statement after the header.
      *> COBOL-2023 removed the continuation of a word in fixed form
      *> (Annex E.2), so the program is accepted from 85 through 2014.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241CH.
000300 PROCEDURE DIVI
000400-    SION.
000500 MAIN-PARA.
000600     PERFORM REMARKS.
000700     EXIT PROGRAM.
000800 REMARKS.
000900     DISPLAY "IN-REMARKS".
       END PROGRAM PB4241CH.
      *>--- test
      *> id: pb4241_continued_division_header_across_blank_line
      *> rules: [GR-6.5-6]
      *> accept: [85, 2002, 2014]
      *>---
      *> ISO 1989:2023 6.3.6: "A blank line may be written as any line of
      *> a compilation group", and 6.5 2): a blank line is logically
      *> discarded, so the continuation line after it still appends to
      *> the latest logical line (6.5 6) b)). The header PROCEDURE DIVI /
      *> (blank line) / -SION. is ONE logical line, PROCEDURE DIVISION.,
      *> so it leaves the IDENTIFICATION DIVISION and the paragraph named
      *> REMARKS after it is an ordinary paragraph (kb/Work PB4241,
      *> review round 1, R1-1). A blank line does not complete the line
      *> before it.
      *> Leg that can fail: REMARKS read as a comment-entry paragraph
      *> draws a syntax error on the statement after the header.
      *> COBOL-2023 removed the continuation of a word in fixed form
      *> (Annex E.2), so the program is accepted from 85 through 2014.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241BL.
000300 PROCEDURE DIVI

000400-    SION.
000500 MAIN-PARA.
000600     PERFORM REMARKS.
000700     EXIT PROGRAM.
000800 REMARKS.
000900     DISPLAY "IN-REMARKS".
       END PROGRAM PB4241BL.
      *>--- test
      *> id: pb1067_library_text_source_format
      *> rules: [GR-6.5-7, GR-6.5-9, GR-7.3.4-5, GR-7.3.24.3-1, GR-7.3.24.3-3, GR-7.3.24.3-5]
      *> accept: [2002]
      *> files: [pb1067a.cpy, pb1067b.cpy]
      *> portable: unverified
      *>---
      *> kb/Work PB1067 - library text is logically converted by the
      *> same 6.5 walker as the source text, starting in the format in
      *> effect for its COPY statement; its own SOURCE FORMAT
      *> directives switch it, and the COPY's text reverts after it.
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   7.3.24.3 1) "shall be treated as fixed form if FIXED is
      *>     specified, or as free form if FREE is specified" -> OK 1)
      *>   7.3.24.3 3) "The default reference format of library text
      *>     is the reference format that was in effect for the COPY
      *>     statement"                                     -> OK 3)
      *>   7.3.24.3 5) "the reference format shall revert to the
      *>     reference format that was in effect for the COPY
      *>     statement"                                     -> OK 5)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [CPY-FIXED]  pb1067a starts fixed (the COPY is in fixed
      *>                form): its sequence area is not program text.
      *>   [CPY-FREE]   pb1067a's >>SOURCE FREE makes its next line
      *>                free form; read as fixed it was dropped.
      *>   [MAIN-FIXED] after pb1067a the main text is fixed form
      *>                again: 000400 is its sequence area.
      *>   [LIB-FREE]   pb1067b, copied from free-form text, starts
      *>                free: its DISPLAY in column 1 is program text.
      *>   [LIB-FIXED]  pb1067b switches itself to fixed form.
      *>   [MAIN-FREE]  after pb1067b the main text is free form
      *>                again, so a DISPLAY in column 1 is program text.
       >>SOURCE FORMAT FIXED
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1067SRC02.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY pb1067a.
000400     DISPLAY "[MAIN-FIXED]"
       >>SOURCE FORMAT FREE
COPY pb1067b.
DISPLAY "[MAIN-FREE]"
GOBACK.
       END PROGRAM PB1067SRC02.
