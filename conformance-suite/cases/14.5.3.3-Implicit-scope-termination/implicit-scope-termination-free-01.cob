*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4425-literal-where-the-next-sentence-begins
*> rules: [GR-14.5.3.3-1]
*> portable: unverified
*>---
*> kb/Work PB4425 - a literal written where the next sentence of a paragraph begins is named by the diagnostic,
*> not left the bare COBOL0001. The separator period after DISPLAY "A" terminates its statement (ISO 14.5.3.3
*> 1) c), cite.py OK 14.5.3.3) and its sentence ("A sentence is a sequence of one or more procedural
*> statements, the last of which is terminated by a separator period", 14.5.1, cite.py OK), so the next
*> sentence may begin at "B". A statement "begins with the first word of the statement name" (14.5.3.1,
*> cite.py OK), and a literal is none. The refusal is the statement arm of the written-kind refusal (COBOL5506,
*> PB4224) at every edition. It fails if the report is the bare COBOL0001 the parse gives at the program's end,
*> where it stands once every sentence, paragraph and section has refused the literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4425NEXTSENT.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "A". "B".
    STOP RUN.
*>--- test
*> id: pb4447-stray-end-if-after-the-phrase-of-a-containing-if-ended-an-empty-if
*> rules: [GR-14.5.3.3-4]
*> portable: unverified
*>---
*> kb/Work PB4447 review R1-1. ISO 14.5.3.3 4): "for a conditional statement contained within another statement, by ... b)
*> the next phrase of any containing statement", and "Any phrase encountered is the next phrase of the most-recently
*> preceding unterminated statement with which that phrase may be syntactically associated. If all permitted
*> occurrences of a phrase have already been specified for a given statement, a subsequent occurrence of that phrase is
*> not syntactically associated with that statement" (cite.py --check 14.5.3.3 -> OK). The inner IF has no statement-1
*> (one fault, COBOL2072, at its first ELSE: ISO 5.2.6.3) and takes the one ELSE its format prints, so the second ELSE is
*> the outer IF's, which ends the inner IF. ISO 14.5.3.2 1): the first END-IF terminates the outer IF, the most-recently
*> preceding unterminated IF, and the second END-IF has none: refused COBOL0306. It fails if the inner IF still awaits
*> its END-IF after the outer IF's phrase ended it, so that the first END-IF is taken for the inner IF's and the true
*> stray END-IF is never reported.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4447PHRASEEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 IF W-K = 2 ELSE DISPLAY "X" ELSE DISPLAY "Y" END-IF END-IF.
    STOP RUN.
*>--- test
*> id: pb4449-second-else-after-an-empty-if-in-an-if
*> rules: [GR-14.5.3.3-4]
*> portable: unverified
*>---
*> kb/Work PB4449. ISO 14.5.3.3 4): "Any phrase encountered is the next phrase of the most-recently preceding
*> unterminated statement with which that phrase may be syntactically associated. If all permitted occurrences of a
*> phrase have already been specified for a given statement, a subsequent occurrence of that phrase is not
*> syntactically associated with that statement" (cite.py --check 14.5.3.3 -> OK). The inner IF has no statement-1 (one
*> fault, COBOL2072, at its END-IF: ISO 5.2.6.3). The first ELSE is the next phrase of the outer IF, which holds
*> DISPLAY "Q" and the inner IF; the IF's format prints the ELSE phrase once, so the second ELSE is associated with no
*> statement: refused COBOL2269, the statement ends before it. It fails if the recovery that left the outer IF takes every
*> later ELSE for its phrase, so that the second one is never reported.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4449SECONDELSE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 DISPLAY "Q" IF W-K = 1 END-IF ELSE DISPLAY "Z" ELSE DISPLAY "Y" END-IF.
    STOP RUN.
