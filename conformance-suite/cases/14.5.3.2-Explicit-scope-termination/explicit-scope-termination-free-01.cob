*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4382-stray-end-if-after-an-empty-if
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4382 (review R1-1 of the wave 20261823 branch). ISO 14.5.3.2: "An explicit scope terminator terminates
*> the scope of: 1) the most-recently preceding unterminated statement having the statement-name for which that
*> scope terminator is defined" (cite.py --check 14.5.3.2 -> OK). The first END-IF below ends the IF whose
*> statement-1 is missing (one fault, at that END-IF, ISO 5.2.6.2: brackets license an omission and the format's
*> imperative-statement-1 is not bracketed; COBOL2072). The IF is then terminated, so the second END-IF follows a
*> complete DISPLAY with no IF open and terminates nothing: refused COBOL0306, the misplaced scope terminator. It
*> fails if the recovery treats the second END-IF as the first IF's own (the record of a statement the recovery
*> left outliving the terminator the fault stood at) and draws nothing for it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4382STRAYENDIF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 END-IF DISPLAY "X" END-IF.
    STOP RUN.
*>--- test
*> id: pb4436-stray-end-if-after-an-else-of-a-left-if
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4436, review R1-1. ISO 14.5.3.2: "An explicit scope terminator terminates the scope of: 1) the most-recently
*> preceding unterminated statement having the statement-name for which that scope terminator is defined" (cite.py
*> --check 14.5.3.2 -> OK). The inner IF has no statement-1 (one fault, COBOL2072, at its own END-IF), and that END-IF
*> terminates it. The ELSE after it is a phrase of the OUTER IF, which holds DISPLAY "Q" and DISPLAY "Z", and the second
*> END-IF terminates the outer IF; the third END-IF has no unterminated IF to end: refused COBOL0306, the misplaced
*> scope terminator. It fails if the ELSE is taken for a fault of its own (a false second diagnostic) or if the recovery
*> loses the stray END-IF that follows.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4436ELSELEFT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 DISPLAY "Q" IF W-K = 1 END-IF ELSE DISPLAY "Z" END-IF END-IF.
    STOP RUN.
*>--- test
*> id: pb4436-stray-end-if-after-an-empty-if-in-an-if
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4436. ISO 14.5.3.2: "An explicit scope terminator terminates the scope of: 1) the most-recently preceding
*> unterminated statement having the statement-name for which that scope terminator is defined" (cite.py --check
*> 14.5.3.2 -> OK). The inner IF below has no statement-1 (one fault, COBOL2072, at its own END-IF), and that END-IF
*> terminates it. The second END-IF terminates the outer IF, which holds DISPLAY "A". The DISPLAY "X" that follows
*> stands in no IF, so the third END-IF has no unterminated IF to end: refused COBOL0306, the misplaced scope
*> terminator. It fails if the recovery of the inner IF swallows the outer IF's END-IF, so that the outer IF is
*> still awaiting one and takes the third as its own, and nothing is said about it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4436STRAYNESTED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 DISPLAY "A" IF W-K = 2 END-IF END-IF DISPLAY "X" END-IF.
    STOP RUN.
*>--- test
*> id: pb4437-stray-end-evaluate-after-an-if-first-in-a-when-group
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4437. ISO 14.5.3.2: "An explicit scope terminator terminates the scope of: 1) the most-recently preceding
*> unterminated statement having the statement-name for which that scope terminator is defined" (cite.py --check
*> 14.5.3.2 -> OK). The IF that is the first statement of the WHEN 1 group has no statement-1 (one fault, COBOL2072,
*> at its ELSE: ISO 5.2.6.2, the format's imperative-statement-1 is not bracketed). Its ELSE branch DISPLAY W-A, its
*> END-IF and the DISPLAY "X" after it are all in order, and the first END-EVALUATE terminates the EVALUATE: so the
*> program holds ONE fault and ONE misplaced terminator, the second END-EVALUATE, refused COBOL0306. It fails if the
*> recovery takes the IF's own END-IF for a stray one (a false COBOL0306 that discards the rest of the sentence with it),
*> so that the second END-EVALUATE, the true stray, is never reported.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4437WHENIF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
01 W-A PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-P.
    EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY "X" END-EVALUATE END-EVALUATE.
    STOP RUN.
*>--- test
*> id: pb4438-stray-end-if-directly-after-a-recovered-end-if
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4438. ISO 14.5.3.2: "An explicit scope terminator terminates the scope of: 1) the most-recently preceding
*> unterminated statement having the statement-name for which that scope terminator is defined" (cite.py --check
*> 14.5.3.2 -> OK). The first END-IF below ends the IF whose statement-1 is missing (one fault, COBOL2072, ISO 5.2.6.2:
*> brackets license an omission and the format's imperative-statement-1 is not bracketed). That IF is then terminated,
*> and the second END-IF, written DIRECTLY after it with no statement between, has no unterminated IF to end: refused
*> COBOL0306, the misplaced scope terminator. It fails if the recovery that consumed the first END-IF goes on to the
*> sentence's period and swallows the second one, so that nothing is said about it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4438DIRECTSTRAY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 END-IF END-IF.
    STOP RUN.
*>--- test
*> id: pb4447-stray-end-if-after-an-evaluate-in-an-if-holding-an-empty-if
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4447. ISO 14.5.3.2: "An explicit scope terminator terminates the scope of: 1) the most-recently preceding
*> unterminated statement having the statement-name for which that scope terminator is defined" (cite.py --check
*> 14.5.3.2 -> OK). The innermost IF has no statement-1 (one fault, COBOL2072, at its ELSE: ISO 5.2.6.3, the format's
*> imperative-statement-1 is not bracketed). Its ELSE is that IF's own phrase (ISO 14.5.3.3: "Any phrase encountered is
*> the next phrase of the most-recently preceding unterminated statement with which that phrase may be syntactically
*> associated", cite.py --check 14.5.3.3 -> OK), the first END-IF terminates it, the first END-EVALUATE the EVALUATE,
*> the second END-IF the outer IF: so the program holds ONE fault and ONE misplaced terminator, the third END-IF,
*> refused COBOL0306. It fails if the outer IF takes the inner IF's ELSE or END-IF for its own, so that the
*> END-EVALUATE draws a false COBOL0306 (an EVALUATE the source holds) and the true stray END-IF is never reported.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4447EVALIF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
01 W-A PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY "X" END-EVALUATE END-IF END-IF.
    STOP RUN.
*>--- test
*> id: pb4447-stray-end-perform-after-an-if-ended-early-by-a-fault-inside-it
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4447. ISO 14.5.3.2: "An explicit scope terminator terminates the scope of: 1) the most-recently preceding
*> unterminated statement having the statement-name for which that scope terminator is defined" (cite.py --check
*> 14.5.3.2 -> OK). The innermost IF (W-K = 1) has no statement-1 (one fault, COBOL2072, at its ELSE: ISO 5.2.6.3).
*> The ELSE after the second END-IF is a phrase of the OUTER IF, which holds DISPLAY "Z" and the middle IF (ISO 14.5.3.3:
*> "Any phrase encountered is the next phrase of the most-recently preceding unterminated statement with which that
*> phrase may be syntactically associated", cite.py --check 14.5.3.3 -> OK), and the last END-IF terminates it. The
*> END-PERFORM then has no unterminated PERFORM to end: refused COBOL0306, the misplaced scope terminator. It fails
*> if the recovery loses the outer IF (the fault deep inside ended its block before the middle IF), so that its ELSE
*> and END-IF draw false diagnostics and the true stray END-PERFORM is never reported.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4447DEEPFAULT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
01 W-A PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 DISPLAY "Z" IF W-K = 2 IF W-K = 1 ELSE DISPLAY W-A END-IF END-IF ELSE DISPLAY "Y" END-IF END-PERFORM.
    STOP RUN.
*>--- test
*> id: pb4448-empty-if-after-a-statement-in-an-inline-perform
*> rules: [GR-14.5.3.2-1]
*> portable: unverified
*>---
*> kb/Work PB4448. ISO 5.2.6.3: braces enclosing a portion of a general format indicate that "the syntax element
*> contained within the braces or one of the alternatives contained within the braces shall be explicitly specified"
*> (cite.py --check 5.2.6.3 -> OK), and IF's statement-1 is such an element, so the IF below, which has none, holds
*> ONE fault, refused COBOL2072 at the END-IF that stands where the statement is due. The first END-IF terminates that
*> IF (ISO 14.5.3.2: "1) the most-recently preceding unterminated statement having the statement-name for which that
*> scope terminator is defined", cite.py --check 14.5.3.2 -> OK), and the second one then terminates nothing: COBOL0306.
*> The IF follows a complete DISPLAY in an inline PERFORM's block, whose END-PERFORM is mandatory, so the block's own
*> parse ends before the IF and reports where it stands. It fails if the report is the bare "unexpected 'IF'" that
*> says no statement may begin there (COBOL5506), a claim about a word the source may legally begin a statement with,
*> and the fault in the IF is then never named.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4448PERFORMIF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-K PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM UNTIL W-N = 2 DISPLAY "A" IF W-K = 2 END-IF END-IF END-PERFORM.
    STOP RUN.
*>--- test
*> id: pb4132-stray-end-display
*> rules: [GR-14.5.3.2-1, SR-8.3.2.1-1]
*> portable: unverified
*>---
*> kb/Work PB4132. ISO 14.5.3.2: "The scope of a statement may be explicitly
*> terminated by using its associated scope terminator as specified in Table 12"
*> and "An explicit scope terminator terminates the scope of: 1) the
*> most-recently preceding unterminated statement having the statement-name for
*> which that scope terminator is defined" (cite.py --check 14.5.3.2 -> OK).
*> END-DISPLAY below follows a complete MOVE and no DISPLAY statement is open, so
*> it terminates nothing: refused COBOL0306, the misplaced scope terminator, as a
*> stray END-ADD in the same place is.
*> END-DISPLAY is reserved from 2002 (ISO 8.9), so there it is that keyword and
*> never a user-defined word: ISO 8.3.2.1 1) "Reserved words shall not be used as
*> user-defined words or system-names" (cite.py --check 8.3.2.1 -> OK) is not what
*> the source breaks, although the MOVE's receiving list would take another
*> operand. It used to draw COBOL0901 ("cannot be used as a user-defined word"):
*> the syntax-error listener wrote the reservation over every report on a
*> reservation-gated word. At 85, where 8.9 leaves END-DISPLAY free, the same
*> text is a second receiving operand that names nothing, a different refusal,
*> so 85 is not listed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4132SD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9 VALUE 0.
01 W-K PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1 TO W-N END-DISPLAY
    MOVE 2 TO W-K.
    DISPLAY W-N W-K.
    STOP RUN.
*>--- test
*> id: pb4132-stray-end-display-sentence-start
*> rules: [GR-14.5.3.2-1, SR-8.3.2.1-1]
*> portable: unverified
*>---
*> kb/Work PB4132 (review R1-1). ISO 14.5.3.2: "The scope of a statement may be
*> explicitly terminated by using its associated scope terminator as specified
*> in Table 12" (cite.py --check 14.5.3.2 -> OK). END-DISPLAY below begins a
*> sentence: no statement is open, so it terminates nothing and is refused
*> COBOL0306, the misplaced scope terminator, at the word, as a stray END-ADD in
*> the same place is.
*> Nor is it a paragraph-name: ISO 14.4.3 "A paragraph consists of a
*> paragraph-name followed by a separator period" (cite.py --check 14.4.3 -> OK),
*> and no period follows the word. END-DISPLAY is reserved from 2002 (ISO 8.9),
*> so there it is that keyword. It used to be read as a paragraph header missing
*> its period, refused at MOVE with COBOL0307 "A period may be missing", and the
*> period that advice adds makes it a header naming a reserved word (ISO 8.3.2.1
*> 1), COBOL0901). At 85, where 8.9 leaves END-DISPLAY free, the same text is
*> that paragraph header missing its period, a different refusal, so 85 is not
*> listed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4132SS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9 VALUE 0.
01 W-K PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1 TO W-N.
    END-DISPLAY MOVE 2 TO W-K.
    DISPLAY W-N W-K.
    STOP RUN.
*>--- test
*> id: pb4382-stray-end-if-after-an-enclosing-terminator
*> rules: [GR-14.5.3.2-2]
*> portable: unverified
*>---
*> kb/Work PB4382 (review R2-2 of the wave 20261823 branch). ISO 14.5.3.2: "An explicit scope terminator terminates
*> the scope of: ... 2) any unterminated statements that appear between that statement-name and the explicit scope
*> terminator" (cite.py --check 14.5.3.2 -> OK). The IF below has no statement-1 (one fault, COBOL2072, at the
*> END-PERFORM that follows its condition). That END-PERFORM terminates the PERFORM and the unterminated IF between
*> them, so the END-IF after DISPLAY "X" follows a complete statement with no IF open and terminates nothing: refused
*> COBOL0306, the misplaced scope terminator. It fails if the recovery keeps the IF it left as awaiting an END-IF
*> after the statement enclosing it ended, and draws nothing for the stray one.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4382STRAYENCL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM UNTIL W-N = 2 IF W-N = 1 END-PERFORM DISPLAY "X" END-IF.
    STOP RUN.
