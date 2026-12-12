      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1525_flag_extensions_changes_nothing
      *> rules: [GR-4.2.10-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB1525 - ISO 1989:2023 4.2.10: "An implementation shall provide a warning mechanism that optionally may
      *> be invoked by the user at compile time to indicate use of a nonstandard extension in a compilation group."
      *> The mechanism is a WARNING (COBOL2894), so it must change nothing about the program: this source uses the
      *> vendor usages COMP-3, COMP-5 and COMP-2, which the compiler accepts at every edition and names under
      *> --flag-extensions, and it compiles and runs exactly as it does without the option. The warnings themselves are
      *> asserted by unit NonstandardExtensionWarningTests and the register by NonstandardExtensionRegisterDriftTests
      *> (the corpus compares output, never the warning channel). Values are plain arithmetic: 12 + 3 = 15, and the
      *> COMP-2 item holds 1.5 exactly (a power of two).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1525FLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(5) COMP-3 VALUE 12.
       01 B PIC S9(5) COMP-5 VALUE 3.
       01 C COMP-2 VALUE 1.5.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           ADD B TO A.
           DISPLAY A " " B " " C.
           EXIT PROGRAM.
       END PROGRAM PB1525FLG.
      *>--- test
      *> id: pb4341-exec-is-a-user-word
      *> rules: [GR-4.2.10-1]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4341 - EXEC, SQL and END-EXEC are user-defined words. 4.2.10: documentation "shall specify
      *> any reserved words added for nonstandard extensions" (cite.py OK 4.2.10 3)), and the refusal of an
      *> embedded block (COBOL5818) reserves none: the 8.9 list of no edition holds EXEC or END-EXEC, so EXEC
      *> opens a block only in a source whose every EXEC opens one. Here the source writes EXEC as a word (01
      *> EXEC), so it is read as COBOL throughout: DISPLAY EXEC SQL END-EXEC names three data items.
      *> EXPECTED VALUES, DERIVED: 14.9.11.4 GR1, "The DISPLAY statement causes
      *> the content of each operand to be transferred to the device in the order listed" (cite.py OK
      *> 14.9.11.4 1)), so the line is the three one-character VALUEs in order, ESX; the MOVE gives EXEC the
      *> content of SQL (14.9.25), so the second line is S. It fails if the word EXEC is ever taken for a block
      *> in a program that writes it as a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4341U1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXEC     PIC X VALUE "E".
       01 SQL      PIC X VALUE "S".
       01 END-EXEC PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY EXEC SQL END-EXEC.
           MOVE SQL TO EXEC.
           DISPLAY EXEC.
           EXIT PROGRAM.
       END PROGRAM PB4341U1.
      *>--- test
      *> id: pb4341-exec-sql-block-in-branches
      *> rules: [GR-4.2.10-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4341 (review R1-1, R1-2) - an embedded SQL block that is the only statement of a branch,
      *> and one whose SQL text holds a qualified name, are each refused by name, once. ISO/IEC 1989 defines no
      *> EXEC construct: the block is the input of a precompiler, which 4.2.14 lets an implementation require
      *> ("This permits an implementation to require components outside the COBOL implementation, such as
      *> precompilers"; cite.py OK 4.2.14), and this implementation has none (4.2.10 3); docs/CONFORMANCE.md
      *> section 3.2). Each block stands for the statements its precompiler writes, so the IF, the EVALUATE and
      *> the inline PERFORM around them are whole: 14.9.19.3 1), "Statement-1 and statement-2 represent either
      *> one or more imperative statements or a conditional statement" (cite.py OK 14.9.19.3 1)). The period in
      *> T.A is followed by no space, so it is no separator period (8.3.5 3), "The COBOL character period, when
      *> followed by a space, is a separator"; cite.py OK 8.3.5 3)): it is text of its block. Expected:
      *> COBOL5818 at each EXEC and nothing else. It fails if a branch's block is read as nothing (a false
      *> END-IF or WHEN OTHER diagnostic, or the later blocks lost), or if T.A ends its block early (COBOL0001
      *> near SQL). The count is pinned by EmbeddedPrecompilerBlockTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4341R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W-N = 0
               EXEC SQL COMMIT END-EXEC
           ELSE
               EXEC SQL ROLLBACK END-EXEC
           END-IF.
           EVALUATE W-N
             WHEN 1
               EXEC SQL OPEN C1 END-EXEC
             WHEN OTHER
               EXEC SQL CLOSE C1 END-EXEC
           END-EVALUATE.
           PERFORM UNTIL W-N > 3
               EXEC SQL FETCH C1 INTO :W-X END-EXEC
               ADD 1 TO W-N
           END-PERFORM.
           EXEC SQL SELECT T.A INTO :W-X FROM T END-EXEC.
           DISPLAY W-X.
           STOP RUN.
      *>--- test
      *> id: pb4341-exec-sql-block-refused
      *> rules: [GR-4.2.10-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4341 - an embedded SQL block is refused by name, once per block. ISO/IEC 1989 defines no EXEC
      *> construct: EXEC SQL ... END-EXEC is the input of a vendor's precompiler, which 4.2.14 lets an
      *> implementation require ("This permits an implementation to require components outside the COBOL
      *> implementation, such as precompilers"; cite.py OK 4.2.14), and this implementation has none, so no
      *> support is claimed (4.2.10: documentation "shall identify nonstandard extensions for which support is
      *> claimed"; cite.py OK 4.2.10 3); docs/CONFORMANCE.md section 3.2). Expected: COBOL5818 at each EXEC
      *> (lines 23, 27, 31 and 32 of this file), and nothing else: the parse goes on after each END-EXEC, as if
      *> the precompiler had replaced the block. It fails if the block draws "cannot parse construct near 'SQL'"
      *> (the message of a typo), if a word of the SQL text that is a COBOL verb (DELETE) resumes the parse as
      *> a statement, or if the recovery from a block in WORKING-STORAGE loses the rest of the program (each
      *> later block would go unreported). The count is pinned by EmbeddedPrecompilerBlockTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4341R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01 W-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           EXEC SQL
               SELECT A, B INTO :W-X, :W-N FROM T WHERE C = 'Q'
           END-EXEC
           DISPLAY W-X.
           EXEC SQL DELETE FROM T END-EXEC.
           EXEC CICS RETURN END-EXEC.
           STOP RUN.
      *>--- test
      *> id: pb4381-exec-is-an-index-name
      *> rules: [GR-4.2.10-1]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4381 review R1-1 - EXEC is a user-defined word (8.9 lists none of EXEC, END-EXEC), so a
      *> table may be indexed by an index-name EXEC. Its declaration INDEXED BY EXEC IDX. puts a user-defined
      *> word after EXEC in a sentence with no END-EXEC, the shape of an embedded block left unterminated
      *> (COBOL5842), and no lexical rule can tell them apart: only the grammar can. The source parses as COBOL
      *> with EXEC as a word, so it is COBOL throughout, and neither COBOL5818 nor COBOL5842 is drawn.
      *> EXPECTED VALUES, DERIVED: 14.9.11.4 GR1, "The DISPLAY statement causes the content of each operand to
      *> be transferred to the device in the order listed" (cite.py OK 14.9.11.4 1)); SET index-name TO 2 gives
      *> the index the occurrence number 2, MOVE "A" TO T (IDX) stores into occurrence 2 and DISPLAY T (IDX)
      *> reads it back, so the one line is A. It fails if a user-defined word after an EXEC with no END-EXEC
      *> is taken for an unterminated block in a program that writes EXEC as a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4381U1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 T PIC X OCCURS 3 INDEXED BY EXEC IDX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET EXEC IDX TO 2.
           MOVE "A" TO T (IDX).
           DISPLAY T (IDX).
           EXIT PROGRAM.
       END PROGRAM PB4381U1.
      *>--- test
      *> id: pb4381-exec-sql-block-unterminated
      *> rules: [GR-4.2.10-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4381 - an embedded SQL block left without its END-EXEC is refused as that fault (COBOL5842),
      *> and the blocks of the source that do close stay refused by name, each once, as before. ISO/IEC 1989
      *> defines no EXEC construct: the block is the input of a precompiler, which 4.2.14 lets an implementation
      *> require ("This permits an implementation to require components outside the COBOL implementation, such
      *> as precompilers"; cite.py OK 4.2.14), and this implementation has none (4.2.10 3); docs/CONFORMANCE.md
      *> section 3.2). The sentence of the second block ends at its period before any END-EXEC: 8.3.5 3), "The
      *> COBOL character period, when followed by a space, is a separator" (cite.py OK 8.3.5 3)), so the block's
      *> text ends there. EXEC is no reserved word of any edition (8.9), but this source declares no data item
      *> named EXEC, so every EXEC of it opens a block. Expected: the refusal of an embedded block at the EXEC of lines 27 and 31,
      *> COBOL5842 at the EXEC of line 29, and nothing else. It fails if the unterminated block makes the
      *> source read as COBOL throughout (the two closed blocks then draw "cannot parse construct near SQL"
      *> again), if the unterminated block is lost (no COBOL5842), or if a closed block is reported twice. The
      *> count is pinned by EmbeddedPrecompilerBlockTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4381R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           EXEC SQL SELECT A INTO :W-X FROM T END-EXEC.
           DISPLAY W-X.
           EXEC SQL SELECT B INTO :W-X FROM T.
           DISPLAY W-X.
           EXEC SQL COMMIT END-EXEC.
           STOP RUN.
      *>--- test
      *> id: pb4384-exec-sql-semicolon-in-block
      *> rules: [GR-4.2.10-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4384 - a semicolon inside an embedded SQL block is text of the block, not a COBOL separator, so
      *> it draws no separator diagnostic of its own. The block is the input of a precompiler (4.2.14: "This
      *> permits an implementation to require components outside the COBOL implementation, such as
      *> precompilers"; cite.py OK 4.2.14) and this implementation has none, so it is refused by name, once
      *> (COBOL5818; 4.2.10 3); docs/CONFORMANCE.md section 3.2). 8.3.5 2), "The COBOL characters comma and
      *> semicolon, immediately followed by a space, are separators" (cite.py OK 8.3.5 2)), is a rule of COBOL
      *> text; the semicolon of A;B is followed by B, so if the block's text were judged as COBOL it would draw
      *> COBOL2631. Expected: COBOL5818 at the EXEC of line 23 and nothing else. It fails if the semicolon draws
      *> COBOL2631. The count is pinned by EmbeddedPrecompilerBlockTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4384R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           EXEC SQL SELECT A;B INTO :W-X FROM T END-EXEC.
           STOP RUN.
