      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1146_procedure_division_formats
      *> rules: [FMT-14.2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB1146. ISO 14.2.1 at --std 85: Format 1 (with-sections) is the procedure division header,
      *> an optional DECLARATIVES portion made of sections, then sections only; each section is "[ sentence ]
      *> ... [ paragraph-name-1. [ sentence ] ... ] ..." (rendered from PDF page 557), so a section MAY open
      *> with sentences before its first paragraph (14.4.3: the paragraph-name-omitted paragraph follows "the
      *> procedure division header or a section header"). Format 2 (without-sections), the nested program
      *> below, is sentences then paragraphs and no section at all. 14.4.1: "If one paragraph is in a
      *> section, all paragraphs shall be in sections" - every paragraph of PB1146P is in one. The reject
      *> side is negative/pb1146-*.
      *>
      *> DERIVATION - control falls through in source order (14.6.2), nothing from the compiler.
      *>  1. The DECLARATIVES section is not executed by fall-through (14.9.49.4 GR3 runs it only for its
      *>     USE condition, which never arises: no file is opened), so execution starts at MAIN-S.
      *>  2. MAIN-S's leading sentence runs first: S-LEAD; then its paragraph MAIN-P: S-PARA.
      *>  3. CALL "PB1146Q": Format 2 - the leading sentence Q-LEAD, then paragraph Q-PARA, then EXIT
      *>     PROGRAM returns.
      *>  4. Fall-through into section TAIL-S: T-PARA, then STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1146P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1146P.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
       MAIN-S SECTION.
       PB4305-LEAD.
           DISPLAY "S-LEAD".
       MAIN-P.
           DISPLAY "S-PARA".
           CALL "PB1146Q".
       TAIL-S SECTION.
       TAIL-P.
           DISPLAY "T-PARA".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1146Q.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "Q-LEAD".
       Q-PARA.
           DISPLAY "Q-PARA".
           EXIT PROGRAM.
       END PROGRAM PB1146Q.
       END PROGRAM PB1146P.
      *>--- test
      *> id: pb4230_section_owns_its_paragraphs
      *> rules: [FMT-14.2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB4230. Every paragraph after a section header is that
      *> section's, up to the next section header.
      *> RULE (14.4.2): "A section consists of a section header followed
      *> by zero, one, or more successive paragraphs. A section ends
      *> immediately before the next section or at the end of the
      *> procedure division"
      *> cite.py --check 14.4.2 "A section consists of a section header
      *>   followed by zero, one, or more successive paragraphs" -> OK
      *> cite.py --check 14.4.2 "A section ends immediately before the
      *>   next section or at the end of the procedure division" -> OK
      *> cite.py --check 14.9.28.4 "the specified set of statements
      *>   consists of all statements beginning with the first statement
      *>   of procedure-name-1 and ending with the last statement of
      *>   procedure-name-2, or, if procedure-name-2 is not specified,
      *>   the last statement of procedure-name-1" -> OK  14.9.28.4 4)
      *> cite.py --check 8.4.2.2.3 "A paragraph-name need not be
      *>   qualified when referred to from within the same section"
      *>   -> OK  8.4.2.2.3 7)
      *> COMMON-P is defined in A-S and in B-S, so it is referenced
      *> qualified from MAIN-S; COMMON-P IN A-S resolves only because
      *> the first COMMON-P is in A-S.
      *> DERIVATION of every output line:
      *>  1. PERFORM A-S runs A-S from its first statement to its last:
      *>     the unnamed sentence (+1), A-1 (+10) and COMMON-P (+100).
      *>     A-S ends before B-S, so B-S's +1000 does not run: 111.
      *>  2. PERFORM COMMON-P OF B-S runs only B-S's COMMON-P: 1000.
      *>  3. PERFORM COMMON-P IN A-S runs only A-S's COMMON-P: 100.
      *>  4. STOP RUN ends the run before control falls into A-S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4230P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 0.
       01  W-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM A-S.
           MOVE W-N TO W-N-E
           DISPLAY "A-S " W-N-E.
           MOVE 0 TO W-N.
           PERFORM COMMON-P OF B-S.
           MOVE W-N TO W-N-E
           DISPLAY "B-S " W-N-E.
           MOVE 0 TO W-N.
           PERFORM COMMON-P IN A-S.
           MOVE W-N TO W-N-E
           DISPLAY "A-S " W-N-E.
           EXIT PROGRAM.
       A-S SECTION.
       PB4305-LEAD.
           ADD 1 TO W-N.
       A-1.
           ADD 10 TO W-N.
       COMMON-P.
           ADD 100 TO W-N.
       B-S SECTION.
       COMMON-P.
           ADD 1000 TO W-N.
       END PROGRAM PB4230P.
      *>--- test
      *> id: pb4238-qualified-paragraph-header
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB4238. ISO 14.2.1 Format 1 prints the paragraph header as
      *> "paragraph-name-1." (cite.py --check 14.2.1 "section-name-1" -> OK): a name
      *> being DEFINED is a bare user-defined word, and qualification is written
      *> only by a procedure-name that refers to a paragraph (14.4.1, "a
      *> paragraph-name (that may be qualified)"). The header "P1 OF S1." is
      *> refused COBOL5716 at every edition; it used to declare a paragraph named
      *> P1OFS1, which "PERFORM P1OFS1" then ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4238PH.
       PROCEDURE DIVISION.
       S1 SECTION.
       MAIN-P.
           PERFORM P1OFS1.
           STOP RUN.
       P1 OF S1.
           DISPLAY "IN P1".
      *>--- test
      *> id: pb4238-qualified-section-header
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB4238. ISO 14.2.1 Format 1 prints the section header as
      *> "section-name-1 SECTION." (cite.py --check 14.2.1 "section-name-1" -> OK):
      *> a section-name being defined is written bare, and 14.4.1 gives
      *> qualification to the procedure-name that refers to a paragraph, so
      *> "S1 OF X SECTION." is refused COBOL5716 at every edition. It used to
      *> declare a section named S1OFX, which "PERFORM S1OFX" then ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4238SH.
       PROCEDURE DIVISION.
       S0 SECTION.
       MAIN-P.
           PERFORM S1OFX.
           STOP RUN.
       S1 OF X SECTION.
       P2.
           DISPLAY "IN S1".
      *>--- test
      *> id: pb4305-declarative-sentence-before-first-paragraph-at-85
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 (branch review round 1, R1-2) - the edition half
      *> of pb4305_declarative_sentence_before_first_paragraph_2002.
      *> COBOL-85 wrote a declarative section as "section-name SECTION.
      *> USE statement. [paragraph-name. [sentence]...]...": a sentence
      *> after the USE statement and before the first paragraph-name is
      *> the 2002 relaxation (Annex F.2 item 90). Expected: COBOL0900 at
      *> 85, at the sentence after the USE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305DN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb4305dn-does-not-exist.dat"
               FILE STATUS IS F1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F1-ST PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
           DISPLAY "D1 " F1-ST.
       END DECLARATIVES.
       M1 SECTION.
       P1.
           OPEN INPUT F1.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb4305-sentences-before-first-paragraph-at-85
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_sentences_before_first_paragraph_2002. COBOL-85
      *>   required a paragraph-name before the first sentence of the
      *>   procedure division (2002 Annex F.2 item 90). Expected:
      *>   COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NPN.
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
      *>--- test
      *> id: pb4305_declarative_sentence_before_first_paragraph_2002
      *> rules: [FMT-14.2.1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 (branch review round 1, R1-2) - 14.2.1 Format 1
      *> prints a declarative section as "section-name-1 SECTION.
      *> use-statement. [ sentence ] ... [ paragraph-name-1. [ sentence ]
      *> ... ] ...": sentences follow the USE statement with no
      *> paragraph-name before them (2002 Annex F.2 item 90 relaxed the
      *> COBOL-85 rule). D1 holds the USE sentence and one more
      *> sentence, and no paragraph. The OPEN of a file that is not
      *> there ends in status 35, so D1 runs: "D1 35", then "DONE".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305DS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb4305ds-does-not-exist.dat"
               FILE STATUS IS F1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F1-ST PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
           DISPLAY "D1 " F1-ST.
       END DECLARATIVES.
       M1 SECTION.
       P1.
           OPEN INPUT F1.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB4305DS.
      *>--- test
      *> id: pb4305_sentences_before_first_paragraph_2002
      *> rules: [FMT-14.2.1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 14.4.3: a paragraph-name may be omitted, "one
      *>   or more successive sentences following the procedure
      *>   division header or a section header" (2002 Annex F.2 item
      *>   90). The procedure division and section S2 each begin with a
      *>   sentence. Expected: "X" then "Y". It fails if either
      *>   sentence is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305PN.
       PROCEDURE DIVISION.
       S1 SECTION.
           DISPLAY "X"
           PERFORM S2
           GOBACK.
       S2 SECTION.
           DISPLAY "Y".
       END PROGRAM PB4305PN.
      *>--- test
      *> id: pb5084-alter-from-another-segment
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.3.1: "A GO TO statement in a section
      *>   whose segment-number is greater than or equal to 50 must not be
      *>   referred to by an ALTER statement in a section with a different
      *>   segment-number." The ALTER in segment 0 names SW, a GO TO of
      *>   independent segment 60. Expected: COBOL6877 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084AL.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           ALTER SW TO PROCEED TO P-2.
           GO TO SW.
       IND-SEC SECTION 60.
       SW.
           GO TO P-1.
       P-1.
           STOP RUN.
       P-2.
           STOP RUN.
      *>--- test
      *> id: pb5084-declarative-segment-number-out-of-range
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.2.3 SR3: "Sections in the
      *>   declaratives must contain segment-numbers less than 50."
      *>   Expected: COBOL6819 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084NSD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS 49.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION 50.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       ERR-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION 99.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5084-merge-output-other-independent-segment
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.3.3: "If a MERGE statement appears in
      *>   an independent segment, then any output procedure referenced by
      *>   that MERGE statement must be contained" totally within
      *>   non-independent segments or "Wholly within the same independent
      *>   segment as that MERGE statement." The MERGE in segment 60 names
      *>   an output procedure of segment 70. Expected: COBOL6877 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084MO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "PB5084WK".
           SELECT IN-FILE ASSIGN TO "PB5084IN".
           SELECT OUT-FILE ASSIGN TO "PB5084OT".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(5).
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO P-60.
       S-60 SECTION 60.
       P-60.
           MERGE SORT-FILE ON ASCENDING KEY SORT-REC
               USING IN-FILE OUT-FILE OUTPUT PROCEDURE IS S-70.
           STOP RUN.
       S-70 SECTION 70.
       P-70.
           RETURN SORT-FILE AT END GO TO P-70-X.
           GO TO P-70.
       P-70-X.
           EXIT.
      *>--- test
      *> id: pb5084-perform-fixed-and-independent
      *> rules: [FMT-14.2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.3.3.2 (1) and (2): the range holds
      *>   either non-independent sections or one independent segment, not
      *>   both. PERFORM S-20 THRU S-60 in segment 10 spans segments 20
      *>   and 60. Expected: COBOL6877 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084PF.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 10.
       M-1.
           PERFORM S-20 THRU S-60.
           STOP RUN.
       S-20 SECTION 20.
       P-20.
           DISPLAY "20".
       S-60 SECTION 60.
       P-60.
           DISPLAY "60".
