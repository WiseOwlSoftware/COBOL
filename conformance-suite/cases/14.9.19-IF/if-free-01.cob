*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4133-if-condition-omitted
*> rules: [FMT-14.9.19.2]
*> portable: unverified
*>---
      *> kb/Work PB4133 - ISO 14.9.19.2: "IF condition-1 THEN statement-1 [ ELSE statement-2 ] END-IF". The
      *> condition is not bracketed (5.2.6.2: only bracketed portions may be omitted), so IF DISPLAY "X"
      *> END-IF omits it and is in no format. The one fault is the DISPLAY where the condition is due.
      *> ANTLR's single-token deletion took it for a stray word, read "X" as the condition and drew,
      *> after the true COBOL0001, a false COBOL2072 for the empty block that repair left (the count is
      *> pinned by ParseRecoveryDeletionTests and GeneralFormatViolationTests).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4133IF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF DISPLAY "X" END-IF
           STOP RUN.
*>--- test
*> id: pb6119-if-no-condition-operand
*> rules: [FMT-14.9.19.2, 1985-FMT-VI.6.16.2]
*> portable: unverified
*>---
*> kb/Work PB6119. §2023:14.9.19.2 Format 1 prints 'IF condition-1 THEN statement-1 ...' (§1985:VI.6.16.2 the same). The condition N = needs the right operand of
*> its relation, and this IF ends at the separator period where that operand is due; the operand may open with a '('. WHAT THIS PINS: the refusal names the IF statement and the operand it still needs (COBOL5506, 'ends the IF
*> statement where an operand is still due'), not the bare COBOL0001 "cannot parse construct near '.'". The case fails if the bare error returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6119I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = .
           STOP RUN.
*>--- test
*> id: pb6207-if-and-no-operand
*> rules: [FMT-14.9.19.2, 1985-FMT-VI.6.16.2]
*> portable: unverified
*>---
*> kb/Work PB6207. §2023:8.8.4.12.1: a succeeding relation condition may omit its subject (`N > 1 AND < 5`), so after AND the
*> position takes an operand or a relational operator. This IF ends at the separator period right after AND.
*> WHAT THIS PINS: the refusal names the IF statement, the operand it still needs and a relational operator (COBOL5506,
*> 'ends the IF statement where an operand is still due'), not the bare COBOL0001. The case fails if the bare error returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6207I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N > 1 AND .
           STOP RUN.
