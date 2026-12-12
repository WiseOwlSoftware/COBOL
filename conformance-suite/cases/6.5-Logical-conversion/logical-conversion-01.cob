      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3245_free_segment_hands_on_its_division
      *> rules: [GR-6.5-1, GR-6.5-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>SOURCE FORMAT FREE
*> kb/Work PB3245 (review finding R1-1 sibling) - 6.5 5): "If the line
*>   is a fixed-form line, contains a source indicator, and is not a
*>   continuation line, the program text area of that line is copied to
*>   the resultant compilation group." The fixed-form REMARKS line below
*>   stands in the PROCEDURE DIVISION, which a FREE segment entered, so
*>   it is a procedure paragraph (ISO 8.9 reserves REMARKS at no edition)
*>   and no comment-entry. The free segment used to keep the division it
*>   read to itself, so the fixed segment read REMARKS as a comment-entry
*>   paragraph, dropped its body, and the program was refused
*>   (COBOL0001 at the period of REMARKS).
*>   cite.py --check 6.5 "If the line is a fixed-form line, contains a
*>     source indicator, and is not a continuation line" -> OK
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3245SG.
PROCEDURE DIVISION.
    PERFORM REMARKS.
    GOBACK.
>>SOURCE FORMAT FIXED
       REMARKS.
           DISPLAY "IN-REMARKS".
       END PROGRAM PB3245SG.
      *>--- test
      *> id: pb1361_directive_in_format_in_effect
      *> rules: [GR-6.5-1, GR-7.3.24.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      * ISO/IEC 1989:2023 7.3.3 SR2/SR3, 6.3.2, 7.3.24.3 1) (kb/Work
      * PB1361): a directive line is recognized in the program-text
      * area of the reference format in effect - positions 8-72 in
      * fixed form whatever the sequence area holds, the whole line
      * in free form.
SEQ001 IDENTIFICATION DIVISION.
SEQ002 PROGRAM-ID. PB1361-DIRECTIVE-FORMAT.
SEQ003 PROCEDURE DIVISION.
SEQ004     DISPLAY "FIXED-PART-1".
SEQ005 >>SOURCE FORMAT FREE
DISPLAY "FREE-PART".
                                                                          >>SOURCE FORMAT FIXED
SEQ008     DISPLAY "FIXED-PART-2".
SEQ009     GOBACK.
       END PROGRAM PB1361-DIRECTIVE-FORMAT.
      *>--- test
      *> id: pb4412-blank-debugging-line-before-first-when
      *> rules: [GR-6.5-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 6.5 GR 2: "If the line is a comment line or a blank line, that line is logically
      *> discarded." A line whose only character is the debugging indicator D in position 7 holds nothing in
      *> its program-text area, so it is a blank line and is no text. 7.3.13.2 writes no text between the
      *> EVALUATE directive and its first WHEN, and a blank line is none, so the directive is legal; no WHEN
      *> is TRUE, so 7.3.13.4 GR 5 includes the WHEN OTHER lines and the program shows OK. (kb/Work PB4412
      *> review R1-1: the blank debugging line kept a slot for the debugging-mode decision and was read as text.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4412A3.
       PROCEDURE DIVISION.
       >>EVALUATE TRUE
      D
       >>WHEN TRACING IS DEFINED
           DISPLAY "TRACE"
       >>WHEN OTHER
           DISPLAY "OK"
       >>END-EVALUATE
           GOBACK.
       END PROGRAM PB4412A3.
      *>--- test
      *> id: pb1494_comment_entry_in_copybook
      *> rules: [GR-6.5-5]
      *> accept: [85]
      *> files: [PB1494CE.cpy]
      *>---
      *> kb/Work PB1494 - the converse: a copybook of COBOL-85 comment-entry
      *> paragraphs copied INTO the IDENTIFICATION DIVISION (the COPY
      *> statement stands there) keeps its paragraph headers and discards
      *> the entries, exactly as the same paragraphs written in the program
      *> do (accepted at 85, removed from 2002 - kb/Work R61).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1494CEP.
000300     COPY PB1494CE.
000400 PROCEDURE DIVISION.
       PB4305-LEAD.
000500     DISPLAY "OK".
000600     EXIT PROGRAM.
       END PROGRAM PB1494CEP.
      *>--- test
      *> id: pb1494_remarks_paragraph_in_copybook
      *> rules: [GR-6.5-5]
      *> accept: [85]
      *> files: [PB1494RM.cpy]
      *>---
      *> kb/Work PB1494 - the obsolete comment-entry paragraphs (AUTHOR,
      *> INSTALLATION, DATE-WRITTEN, DATE-COMPILED, SECURITY, REMARKS) exist
      *> only in the IDENTIFICATION DIVISION. Library text is converted in
      *> the division its COPY statement stands in, so a PROCEDURE DIVISION
      *> paragraph named REMARKS, copied from a library, is an ordinary
      *> paragraph (6.5 5): its program text is copied, not discarded).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1494RMP.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     PERFORM REMARKS.
000600     EXIT PROGRAM.
000700     COPY PB1494RM.
       END PROGRAM PB1494RMP.
      *>--- test
      *> id: pb1758-fixed-author-at-2014
      *> rules: [GR-6.5-5]
      *> portable: unverified
      *>---
      *> The AUTHOR comment paragraph is an obsolete COBOL-85 element
      *> removed at COBOL-2002 (kb/Work R61: accepted at 85, rejected
      *> from 2002; ISO 2023 11.2.1's general format has no such
      *> paragraph). The fixed-form conversion keeps the paragraph
      *> header so the ONE removal gate sees it as it does in free form
      *> (kb/Work PB1494, PB1758).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1758AU.
000300 AUTHOR. SOMEONE.
000400 PROCEDURE DIVISION.
000500     DISPLAY "OK".
000600     STOP RUN.
      *>--- test
      *> id: pb1758-fixed-remarks-at-2023
      *> rules: [GR-6.5-5]
      *> portable: unverified
      *>---
      *> The REMARKS paragraph is absent from every held edition
      *> (1985 VI.3.2.1.1 prints none; kb/Work PB5026, VCR row 7.10);
      *> fixed form must enforce it as free form does (kb/Work PB1494,
      *> PB1758).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1758RM.
000300 REMARKS. THE OLD COMMENT ENTRY.
000400 PROCEDURE DIVISION.
000500     DISPLAY "OK".
000600     STOP RUN.
      *>--- test
      *> id: pb1758_comment_entry_multiline
      *> rules: [GR-6.5-5]
      *> accept: [85]
      *>---
      *> kb/Work PB1494, PB1758 - the COBOL-85 comment-entry. At
      *> COBOL-85 the IDENTIFICATION DIVISION's AUTHOR, INSTALLATION,
      *> DATE-WRITTEN, DATE-COMPILED and SECURITY paragraphs hold a
      *> free-text COMMENT-ENTRY that runs to the next Area-A word,
      *> with embedded periods, quotes and reserved words (kb/Work R61:
      *> accepted at 85, rejected from 2002). The logical conversion
      *> keeps the paragraph HEADER and discards the entry.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1758ML.
000300 AUTHOR. A. WRITER, "THE" AUTHOR.
000400 INSTALLATION. FEDERAL COMPUTER CENTER.
000500     5203 LEESBURG PIKE. AUTOMATED DATA AND
000600     TELECOMMUNICATION SERVICE (ADTS), MOVE TO DISPLAY.
000700 DATE-WRITTEN. 1985.
000800 SECURITY. NONE.
000900 PROCEDURE DIVISION.
       PB4305-LEAD.
001000     DISPLAY "OK".
001100     EXIT PROGRAM.
       END PROGRAM PB1758ML.
      *>--- test
      *> id: pb4241_copy_operand_names_division
      *> rules: [GR-6.5-5]
      *> accept: [85]
      *> files: [PB4241RO.cpy, PB4241RP.cpy]
      *>---
      *> kb/Work PB4241 - the operands of a COPY or REPLACE statement are
      *> words to match or to write, not text that stands in a division
      *> (7.2.3.3 1): the statement may stand wherever a
      *> character-string may). A pseudo-text operand that spells
      *> PROCEDURE DIVISION therefore leaves the IDENTIFICATION DIVISION
      *> no more than the COPY statement itself does, and the INSTALLATION
      *> and SECURITY paragraphs after it are still COBOL-85
      *> comment-entry paragraphs: their free text, here a quotation mark
      *> that is never closed, is commentary (6.5 5 copies the program
      *> text area to the resultant compilation group, and the comment
      *> entry is the implementor's reading of it, docs/CONFORMANCE.md
      *> D-CE1). The first COPY is written on one line, the second across
      *> two. Leg that can fail: the operand read as a division header
      *> leaves the division, INSTALLATION is read as program text, and
      *> the unclosed literal is refused.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241ROP.
000300 COPY PB4241RO REPLACING ==PROCEDURE DIVISION== BY ==X==.
000400 INSTALLATION. "AN UNCLOSED QUOTATION MARK, FREE TEXT.
000500 COPY PB4241RP
000600     REPLACING ==PROCEDURE DIVISION== BY ==X==.
000700 REPLACE ==ENVIRONMENT DIVISION== BY ==ENVIRONMENT DIVISION==.
000800 SECURITY. "NONE EITHER.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     DISPLAY "OK".
001200     EXIT PROGRAM.
       END PROGRAM PB4241ROP.
      *>--- test
      *> id: pb4241_omitted_branch_division_header
      *> rules: [GR-6.5-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 6.5: "Source text and library text in fixed-form
      *> reference format are logically converted to free-form reference
      *> format before the application of replacing and conditional
      *> compilation actions." The conversion cannot know which branch of
      *> a >>IF the conditional compilation stage will omit, so a
      *> division header written in a branch only one path of the
      *> directive reaches is no evidence of where the text after the
      *> directive stands (kb/Work PB4241). Here the omitted branch spells
      *> IDENTIFICATION DIVISION; the text after >>END-IF is still in the
      *> PROCEDURE DIVISION, and the paragraph named REMARKS is an
      *> ordinary paragraph, not the obsolete comment-entry paragraph.
      *> Leg that can fail: REMARKS read as a comment-entry paragraph
      *> draws a syntax error on the statement after its header.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241OB.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     PERFORM REMARKS.
000600     GOBACK.
000700 >>IF PB4241-NEVER IS DEFINED
000800 IDENTIFICATION DIVISION.
000900 >>END-IF
001000 REMARKS.
001100     DISPLAY "IN-REMARKS".
       END PROGRAM PB4241OB.
      *>--- test
      *> id: pb4241_omitted_branch_division_header_at_85
      *> rules: [GR-6.5-5]
      *> portable: unverified
      *>---
      *> kb/Work PB4241 - the refusal below pb4241_omitted_branch_division_header:
      *> the >>IF directive is a COBOL-2002 introduction (7.3.16), so at
      *> --std 85 the same program is refused with COBOL0900 (and nothing
      *> else is wrong with it: the REMARKS paragraph is read as an
      *> ordinary one).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241O85.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     PERFORM REMARKS.
000600     STOP RUN.
000700 >>IF PB4241-NEVER IS DEFINED
000800 IDENTIFICATION DIVISION.
000900 >>END-IF
001000 REMARKS.
001100     DISPLAY "IN-REMARKS".
      *>--- test
      *> id: pb4241_selected_branch_division_header
      *> rules: [GR-6.5-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 6.5: "Source text and library text in fixed-form
      *> reference format are logically converted to free-form reference
      *> format before the application of replacing and conditional
      *> compilation actions." The conversion cannot know which branch of
      *> a >>IF the conditional compilation stage will select, so a
      *> division header written in a branch is no evidence of where the
      *> text after the directive stands, in EITHER direction (kb/Work
      *> PB4241, review round 1, R1-3): here the SELECTED branch (the
      *> variable is defined) leaves the IDENTIFICATION DIVISION, and the
      *> paragraph named REMARKS after >>END-IF is an ordinary paragraph
      *> of the PROCEDURE DIVISION, not the obsolete comment-entry
      *> paragraph.
      *> Leg that can fail: REMARKS read as a comment-entry paragraph
      *> draws a syntax error on the statement after its header.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB4241SB.
000300 >>DEFINE PB4241-SEL AS 1
000400 >>IF PB4241-SEL IS DEFINED
000500 PROCEDURE DIVISION.
000600 MAIN-PARA.
000700     PERFORM REMARKS.
000800     GOBACK.
000900 >>END-IF
001000 REMARKS.
001100     DISPLAY "IN-REMARKS".
       END PROGRAM PB4241SB.
