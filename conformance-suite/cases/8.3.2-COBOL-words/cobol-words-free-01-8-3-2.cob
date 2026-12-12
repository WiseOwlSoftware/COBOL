*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb301-column-reserved-at-every-edition
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB301 - the COMPLEMENT that keeps the screen-word rule from degenerating into "admit every word
      *> the screen grammar tokenizes". COLUMN is a screen-surface token like the other twenty-one (the
      *> 13.17.2 COLUMN clause and the ACCEPT/DISPLAY positioning phrase both spell it), but ISO 8.9 reserves it
      *> at EVERY edition - it is the report-writer COLUMN clause's word long before the screen module existed -
      *> so 8.3.2.1 rule 1 bars it from a user-defined-word slot at 85 as well as at 2023. A gate derived from
      *> 8.10 membership alone, or a blanket nameSlot admission, would accept this program and silently break
      *> the COLUMN clause; this case is what fails first if that happens.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB301COLUMNRES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COLUMN PIC X(3) VALUE "W22".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY COLUMN.
           STOP RUN.
*>--- test
*> id: pb301-screen-words-reserved-from-2002
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB301 - the REJECTING arm of the screen-word rule, and the reason the fix is a nameSlot row and
      *> not an unconditional admission. ISO 8.9 reserves COL, COLS, COLUMNS, CRT, CURSOR and SCREEN from
      *> COBOL-2002, and 8.3.2.1 rule 1 - "Reserved words shall not be used as user-defined words or
      *> system-names" - therefore bars every one of them from the slot below at 2002/2014/2023. The SAME six
      *> declarations are CONFORMING at COBOL-85, where 8.9 does not reserve them; that acceptance lane is
      *> conformance-suite/cases/_unassigned/pb301_screen_words_as_user_words_85.
      *> WHAT THIS PINS THAT "is rejected" DOES NOT: the DIAGNOSTIC. The generated reservation gate withdraws
      *> each word from `cobolWord` at the editions 8.9 reserves it and `reservedGatedWord` re-admits it in the
      *> DEFINITION slot alone, so the entry still PARSES and the 8.9 funnel answers with COBOL0901 naming
      *> the rule. Without that second half the user gets COBOL0001 "no viable alternative", which names
      *> nothing and sends them looking for a syntax error that is not there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB301RESERVED2002.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> 8.3.2.1 rule 1 bars a reserved word from BOTH slots it names - "user-defined words OR
      *> SYSTEM-NAMES" - so the implementor-name of a 12.3.7 SPECIAL-NAMES entry is refused too. CRT
      *> without STATUS is not the declined CRT STATUS clause (12.3.7 spells that CRT STATUS IS), so this
      *> is the ordinary implementor-name entry the COBOL-85 lane compiles - and the same text at 2002+
      *> must draw COBOL0901, not the screen module's COBOL1560.
       SPECIAL-NAMES.
           CRT IS SCR-MNEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COL     PIC X(3) VALUE "W16".
       01 COLS    PIC X(3) VALUE "W17".
       01 COLUMNS PIC X(3) VALUE "W18".
       01 CRT     PIC X(3) VALUE "W19".
       01 CURSOR  PIC X(3) VALUE "W20".
       01 SCREEN  PIC X(3) VALUE "W21".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY COL COLS COLUMNS CRT CURSOR SCREEN.
           STOP RUN.
*>--- test
*> id: pb3957-order-reserved-at-every-edition
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB3957 - ORDER is a reserved word at EVERY edition, COBOL-85 included. ISO 8.9 reserves it (cite.py:
      *> OK 8.9 "ORDER") and 8.3.2.1 1) - "Reserved words shall not be used as user-defined words or system-names"
      *> (cite.py: OK) - refuses a data item called ORDER. The 2002 standard's Annex F.1 item 6 ("The following reserved
      *> words have been added", printed page 835 of the post-ballot text, kb/Work PB3602 source P2) lists the 84 words
      *> 2002 reserved that the previous standard did not, and ORDER is not among them although the same text's 8.9
      *> list holds it, so the previous standard reserved it. scripts/gen-reserved-words.ps1 asserts that for every 8.9
      *> word. An earlier revision cleared ORDER at 85 on a corpus proof that did not exist: ST127A spells SORT's
      *> WITH DUPLICATES IN ORDER keyword, and no CCVS program declares a data item named ORDER.
      *> Expected: COBOL0901 naming ORDER at all four editions. It fails if COBOL-85 admits the word as a name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3957ORDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ORDER PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY ORDER.
           STOP RUN.
*>--- test
*> id: pb4207-name-carries-the-sentence-past-the-next-verb
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4207, review R3-1.  RECEIVE is written as the receiving operand of the MOVE, and ISO 8.3.2.1 1) ("Reserved
      *> words shall not be used as user-defined words or system-names", cite.py --check 8.3.2.1 -> OK) is what that breaks:
      *> the first diagnostic is COBOL0901 at the word.  RECEIVE W-Y also reads as the start of a RECEIVE statement (14.9.31.2
      *> prints "RECEIVE FROM data-name-1 GIVING identifier-1 data-name-2"; cite.py --check 14.9.31.2 "GIVING" -> OK), but that
      *> reading is refused at the DISPLAY after two tokens, while the word read as the name carries the sentence on to the
      *> real fault in it, a DISPLAY with nothing after UPON (14.9.11.2 prints "UPON mnemonic-name-1"; cite.py --check 14.9.11.2
      *> "UPON" -> OK).  Of the two readings the one that goes further is the one the report names, so the correct DISPLAY
      *> before the UPON draws no diagnostic of its own and the UPON fault is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4207NAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-Y PIC X(4).
       01 W-Z PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W-X TO RECEIVE W-Y
           DISPLAY W-Z
           DISPLAY W-Z UPON.
           STOP RUN.
*>--- test
*> id: pb4207-next-statement-cut-short-by-the-statement-after-it
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4207, review R2-1.  The MOVE below has no receiving operand (14.9.25.2 prints "TO identifier-2 ..."; cite.py
      *> --check 14.9.25.2 "TO" -> OK), and the verb on the next line begins an ADD statement that has a missing receiver of
      *> its own (14.9.2.2 prints "TO identifier-2 ..."; cite.py --check 14.9.2.2 "TO" -> OK), no period between it and the
      *> DISPLAY statement after it.  Both faults are missing operands; ADD is written correctly.  ISO 8.3.2.1 1) ("Reserved
      *> words shall not be used as user-defined words or system-names", cite.py --check 8.3.2.1 -> OK) is NOT what the source
      *> breaks, so the first diagnostic is the ordinary refusal at that token, "unexpected 'ADD'", and the ADD's own fault
      *> (the DISPLAY where its receiver stands) is reported after it, not lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4207CUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-Y PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W-X TO
           ADD 1 TO
           DISPLAY W-Y.
           STOP RUN.
*>--- test
*> id: pb4207-next-statement-verb-after-missing-receiver
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4207 - the MOVE below has no receiving operand (14.9.25.2 prints "TO identifier-2 ..."; cite.py --check 14.9.25.2 "TO" -> OK), and
      *> the verb on the next line begins a RECEIVE statement that is complete.  The fault is the missing
      *> receiver; the verb is written correctly.  ISO 8.3.2.1 1) ("Reserved words shall not be used as
      *> user-defined words or system-names", cite.py --check 8.3.2.1 -> OK) is therefore NOT what the source
      *> breaks, and the report must not say RECEIVE "cannot be used as a user-defined word" (COBOL0901): it
      *> is the ordinary refusal at that token, "unexpected 'RECEIVE'", and the one diagnostic of the source.
      *> RECEIVE is reserved at 85 and 2023; at 2002 and 2014 it is a user word, so the MOVE's receiver
      *> would be the data item RECEIVE (a different refusal), and those editions are not listed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4207NEXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-Y PIC X(4).
       01 W-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W-X TO
           RECEIVE FROM W-X GIVING W-Y W-N
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb4207-next-statement-with-its-own-fault
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4207, review R1-1.  The MOVE below has no receiving operand (14.9.25.2 prints "TO identifier-2 ..."; cite.py
      *> --check 14.9.25.2 "TO" -> OK), and the verb on the next line begins an ADD statement that has a missing receiver of
      *> its own (14.9.2.2 prints "TO identifier-2 ..."; cite.py --check 14.9.2.2 "TO" -> OK).  Both faults are
      *> missing operands; ADD is written correctly.  ISO 8.3.2.1 1) ("Reserved words shall not be used as user-defined
      *> words or system-names", cite.py --check 8.3.2.1 -> OK) is NOT what the source breaks, so the first diagnostic is
      *> the ordinary refusal at that token, "unexpected 'ADD'", and the ADD's own fault is reported after it, not lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4207OWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-Y PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W-X TO
           ADD 1 TO.
           DISPLAY W-Y.
           STOP RUN.
*>--- test
*> id: pb4208-always-reserved-verb-as-operand
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4208 - ISO 8.3.2.1 1): "Reserved words shall not be used as user-defined words or
      *> system-names" (cite.py --check 8.3.2.1 -> OK).  CONTINUE is reserved at EVERY edition (8.9) and
      *> begins a statement, so written as the sending operand of the MOVE it is that misuse, exactly as
      *> RECEIVE or SEND is where 8.9 reserves them: ONE diagnostic, COBOL0901 naming the word.  It drew
      *> COBOL0001 and then COBOL2269 at TO ("The CONTINUE statement ends before this token"): the parser's
      *> recovery resumed AT the verb, read it as a CONTINUE statement of its own and refused the next token.
      *> Refused at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4208CONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CONTINUE TO W-X.
           STOP RUN.
*>--- test
*> id: pb4218-reserved-verb-whole-until-operand
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4218 - ISO 8.3.2.1 1): "Reserved words shall not be used as user-defined words or
      *> system-names" (cite.py --check 8.3.2.1 -> OK).  RECEIVE is reserved at 85 and again at 2023 (8.9), and
      *> it is the WHOLE left operand of the inline PERFORM's UNTIL condition (14.9.28.2 until-phrase), so the
      *> source breaks the rule once: ONE diagnostic, COBOL0901.  Deleting the word could not repair the
      *> condition (nothing remains of it), the recovery resumed at the "1" (an integer begins a TIMES phrase)
      *> and the PERFORM lost its UNTIL reading: a false COBOL5506 "missing token before DISPLAY ... expected
      *> TIMES" followed.  The word is now read as the user-defined word it stood for and the PERFORM is
      *> parsed as written.  RECEIVE is a user word at 2002 and 2014, so those editions are not listed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4218UNTIL.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM UNTIL RECEIVE = 1 DISPLAY "X" END-PERFORM.
           STOP RUN.
*>--- test
*> id: pb655-alter-dataname-85
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
*> ISO 8.9 / 8.3.2.1 1) - ALTER is reserved at COBOL-85 (reserved-words.json r85 true),
*> so declaring it as a data-name is refused there, and refused BY NAME: a gated word is
*> never a cobolWord, the declaration parses through reservedGatedWord, and because 85
*> RESERVES the word the token-level gate does not retype it - so the funnel answers
*> COBOL0901 ('ALTER' is a reserved word in COBOL-85) instead of a raw COBOL0001. The
*> positive twin is
*> 2002/pb655_dropped_words_user_words (kb/Work PB655).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PB655-ALTER-85.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-G.
    05 ALTER PIC X(2) VALUE "AL".
 PROCEDURE DIVISION.
 MAIN-PARA.
     DISPLAY "UNREACHABLE"
     STOP RUN.
*>--- test
*> id: pb655_dropped_words_user_words
*> rules: [SR-8.3.2.1-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.9 - words the 2002 reserved-word list DROPPED are user-defined words
      *> from 2002 on (kb/Work PB655). ALTER, AUTHOR, LABEL, TAPE and SECURITY are
      *> reserved at 85 only (reserved-words.json r85 true, r2002/r2014/r2023 false),
      *> yet each is a lexer token because the 85 formats spell it, and until PB655 no
      *> cobolWord row admitted the token - so every declaration and reference below was
      *> a raw COBOL0001 parse error at 2002, 2014 and 2023.
      *> Legs: a plain name, a SUBSCRIPTED table element (the lexer's subscript-trigger
      *> set must carry the token), a QUALIFIED reference, and each word as a NON-FIRST
      *> operand of a DISPLAY list - where ALTER could begin the next statement. The
      *> token-level reservation gate retypes each DECLARED free word to a plain name
      *> before the parse that counts, so every one of those positions reads a name.
      *> Expected output read off the source: VALUE clauses and the two MOVEs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB655-DROPPED-WORDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  ALTER         PIC X(2) VALUE "AL".
           05  AUTHOR        PIC X(2) VALUE "AU".
           05  SECURITY      PIC X(2) VALUE "SE".
       01  WS-T.
           05  LABEL         PIC X(2) OCCURS 2.
       01  TAPE              PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "L1" TO LABEL (1)
           MOVE "L2" TO LABEL (TAPE)
           DISPLAY "A=" ALTER " " AUTHOR " " SECURITY
           DISPLAY "Q=" ALTER OF WS-G
           DISPLAY "L=" LABEL (1) LABEL (2) " T=" TAPE
           GOBACK.
END PROGRAM PB655-DROPPED-WORDS.
*>--- test
*> id: pb764-reserved-word-as-system-name
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
*> kb/Work PB764 - ISO 8.3.2.1 1): "Reserved words shall not be used as
*> user-defined words or system-names." external-locale-name-1 (the LOCALE
*> clause, 12.3.7.2) and entry-convention-name-1 (the ENTRY-CONVENTION
*> clause, 11.9.7) are SYSTEM-NAMES (8.3.2.3.1); NESTED and USER-DEFAULT are 8.9-reserved
*> from 2002 - so both slots below are refused with COBOL0901. The 8.9
*> funnel's retired keyword ladder exempted BOTH slots whole (it could not
*> tell the keyword COBOL from the name beside it), so this compiled clean
*> before PB764 split the keyword off as a `formatWord`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB764SYSNAME.
       OPTIONS.
           ENTRY-CONVENTION IS NESTED.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS USER-DEFAULT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "UNREACHABLE".
           STOP RUN.
