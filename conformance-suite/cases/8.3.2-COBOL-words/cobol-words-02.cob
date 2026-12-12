      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4155-call-null-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4155, the CALL arm of PB1673. At COBOL-85 §2023:8.9
      *> does not reserve NULL (reserved-words.json r85 false), so
      *> it is a user-defined word, and this program declares none:
      *> the NULL operand of each CALL argument below names nothing
      *> declared - the §2023:8.4.2.1 undefined reference ("a statement
      *> shall contain a reference that uniquely identifies that
      *> resource"), COBOL1639. It is never the Format 2 argument
      *> diagnostic of a program-prototype CALL (COBOL0899), nor the
      *> BY REFERENCE address screen of §2023:14.9.4.3 SR3 (COBOL1677):
      *> both describe a predefined NULL the edition does not have.
      *> The 2002 half is pb1630_null_argument_crossing; the sibling
      *> positions (VALUE, DISPLAY, a relation, SET) are
      *> pb1673-null-undeclared-at-85 and
      *> pb1673-set-null-undeclared-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4155C.
       PROCEDURE DIVISION.
           CALL "X" USING NULL.
           CALL "X" USING BY REFERENCE NULL.
           CALL "X" USING BY CONTENT NULL.
           STOP RUN.
      *>--- test
      *> id: pb4174-context-words-arithmetic-2002
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4174 - the context-sensitive words (ISO 8.10) a
      *> refusal names as expected are the ones the TARGETED edition
      *> has. 8.10: "If a context-sensitive word is used where the
      *> context-sensitive word is permitted in the general format, the
      *> word is treated as a keyword; otherwise it is treated as a
      *> user-defined word" (cite.py --check 8.10 "treated as a
      *> keyword" -> OK), so a word the edition has not listed is a
      *> user-defined word there. The OPTIONS paragraph's ARITHMETIC
      *> clause has NATIVE and STANDARD in the 2002 standard;
      *> STANDARD-BINARY and STANDARD-DECIMAL are the 2014 additions
      *> (the 2002 list of 8.10 has neither). The parse is the superset
      *> of the editions, yet at 2002 the sentence names the two words
      *> the edition has. The 2014 twin pins the longer list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4174A02.
       OPTIONS.
           ARITHMETIC IS FOO.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb4174-context-words-arithmetic-2014
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4174 - the 2014 twin of
      *> pb4174-context-words-arithmetic-2002. From the 2014 standard
      *> the OPTIONS paragraph's ARITHMETIC clause also has
      *> STANDARD-BINARY and STANDARD-DECIMAL (8.10, cite.py --check
      *> 8.10 "treated as a keyword" -> OK; Annex E.3.3 item 13 does
      *> not list them among the 2023 additions, so they were in the
      *> previous standard, 2014), and the refusal names all four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4174A14.
       OPTIONS.
           ARITHMETIC IS FOO.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb4174-context-words-rounded-mode-2014
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4174 - the 2014 twin of
      *> pb4174-context-words-rounded-mode-85. ROUNDED MODE IS is a
      *> 2014 phrase (14.7.4) and its eight mode names are 8.10
      *> context-sensitive words of the 2014 standard (cite.py --check
      *> 8.10 "treated as a keyword" -> OK), so from 2014 the refusal
      *> of a mode that is none of them names all eight.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4174R14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO W-N ROUNDED MODE IS FOO.
           STOP RUN.
      *>--- test
      *> id: pb4174-context-words-rounded-mode-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4174 - ROUNDED MODE IS is a 2014 phrase (14.7.4),
      *> and its mode names (AWAY-FROM-ZERO, NEAREST-EVEN, PROHIBITED,
      *> TRUNCATION, ...) are context-sensitive words first listed in
      *> 2014 (8.10, cite.py --check 8.10 "treated as a keyword" ->
      *> OK). Below 2014 each is a user-defined word, so a refusal
      *> at the mode written here has no keyword to name: the sentence
      *> that listed the eight mode names at COBOL-85 sent a reader to
      *> words their edition does not have. The bare COBOL0001 stands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4174R85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO W-N ROUNDED MODE IS FOO.
           STOP RUN.
      *>--- test
      *> id: pb4174-expected-words-are-the-editions-2002
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4174 - the twin of pb4174-expected-words-are-the-
      *> editions-85 at 2002 and 2014. ISO 8.3.2.1 1): "Reserved words
      *> shall not be used as user-defined words or system-names."
      *> (cite.py --check 8.3.2.1 -> OK). B-AND, B-OR and B-XOR are
      *> reserved from 2002 (reserved-words.json), so the sentence for an
      *> unclosed parenthesis (8.3.5 4)) names them from here on; the
      *> shift operators B-SHIFT-L, B-SHIFT-LC, B-SHIFT-R and B-SHIFT-RC
      *> are 2023's (ISO Annex E.2 3), cite.py --check E.2 "B-SHIFT-L" ->
      *> OK) and stay out of the list at 2002 and 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4174E02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N-A = (N-B + 1.
           STOP RUN.
      *>--- test
      *> id: pb4174-expected-words-are-the-editions-2023
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4174 - the twin of pb4174-expected-words-are-the-
      *> editions-85 at 2023, the edition that reserves the shift
      *> operators (ISO Annex E.2 3): "The boolean operators B-SHIFT-L,
      *> B-SHIFT-R, B-SHIFT-LC and B-SHIFT-RC have been added",
      *> cite.py --check E.2 "B-SHIFT-L" -> OK). After the open
      *> parenthesis of 8.3.5 4) the sentence names all seven boolean
      *> operators: nothing the superset parse holds is hidden from the
      *> edition that has it (ISO 8.3.2.1 1), cite.py --check 8.3.2.1 ->
      *> OK).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4174E23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N-A = (N-B + 1.
           STOP RUN.
      *>--- test
      *> id: pb4174-expected-words-are-the-editions-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4174 - the words COBOL5506 names as expected at a
      *> refused token are the words the TARGETED edition has. ISO
      *> 8.3.2.1 1): "Reserved words shall not be used as user-defined
      *> words or system-names." (cite.py --check 8.3.2.1 -> OK), so a
      *> word 8.9 has not reserved at an edition is a user-defined word
      *> there, never a keyword a diagnostic may send the user to. The
      *> boolean operators B-AND, B-OR and B-XOR are 2002 reservations
      *> (reserved-words.json r85 false) and the shift operators B-SHIFT-L,
      *> B-SHIFT-LC, B-SHIFT-R and B-SHIFT-RC are 2023's (ISO Annex E.2 3):
      *> "The boolean operators B-SHIFT-L, B-SHIFT-R, B-SHIFT-LC and
      *> B-SHIFT-RC have been added", cite.py --check E.2 "B-SHIFT-L" ->
      *> OK). The parse is the superset of the four editions, so after
      *> the open parenthesis of 8.3.5 4) ("parentheses may appear only
      *> in balanced pairs") its expected set holds all seven. At
      *> COBOL-85 the sentence names none of them: only the arithmetic
      *> operators and the right parenthesis. Twin tests at 2002 and
      *> 2023 pin the other lists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4174E85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N-A = (N-B + 1.
           STOP RUN.
      *>--- test
      *> id: pb4206-go-to-reserved-verb-as-procedure-name
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4206 - the GO TO sibling of pb4206-perform-reserved-verb-
      *> as-procedure-name. 8.3.2.1 1): "Reserved words shall not be used
      *> as user-defined words or system-names", and 8.9 reserves SEND at
      *> COBOL-85, COBOL-2002 and COBOL-2023. Expected: COBOL0901 naming
      *> SEND. It fails when GO TO's procedure-name slot cannot hold the
      *> word and the parse reads GO TO without its operand (the 1985
      *> target-less form) followed by a SEND statement whose operand is
      *> missing: the error then falls at the period and never names SEND.
      *> No paragraph is named SEND, so COBOL1639 (8.4.2.1, the reference
      *> identifies no resource) is reported beside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4206GOTO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN".
           GO TO SEND.
       P-END.
           STOP RUN.
      *>--- test
      *> id: pb4206-perform-reserved-verb-as-procedure-name
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4206 - 8.3.2.1 1): "Reserved words shall not be used as
      *> user-defined words or system-names." A procedure-name is a
      *> user-defined word (8.3.2.2), and 8.9 reserves RECEIVE at COBOL-85,
      *> COBOL-2002 and COBOL-2023, so PERFORM RECEIVE names a procedure
      *> with a reserved word. Expected: COBOL0901 naming RECEIVE. It fails
      *> when the procedure-name slot cannot hold the word and the parse
      *> reads it as the RECEIVE verb of an inline PERFORM instead: the
      *> error then falls at the period ("unexpected '.'") and the word is
      *> never named. No paragraph is named RECEIVE, so 14.9.28.3 SR12 is
      *> broken too and COBOL1639 is reported beside it. The 2014 twin,
      *> where 8.9 leaves the word free, is
      *> pb4206_free_verbs_as_procedure_names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4206PFM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4206_free_verbs_as_procedure_names
      *> rules: [SR-8.3.2.1-1]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB4206 - the edition half of pb4206-perform-reserved-verb-
      *> as-procedure-name. RECEIVE and SEND are on the 8.9 lists of
      *> COBOL-85, COBOL-2002 and COBOL-2023 but not COBOL-2014
      *> (reserved-words.json r2014 false), so at 2014 each is an ordinary
      *> user-defined word: 8.3.2.2 "A user-defined word is a COBOL word
      *> that is supplied by the user to satisfy the format of a clause or
      *> statement", and 14.4.1 "A procedure-name is a word used to refer to
      *> a paragraph or section". Every procedure-name slot below holds one:
      *> PERFORM's procedure-name-1, its THRU procedure-name-2, the TIMES
      *> form and GO TO DEPENDING's list. Each also BEGINS a statement, so a
      *> parse that read the word as the RECEIVE / SEND verb instead of the
      *> name (the inline PERFORM, a target-less GO TO followed by a
      *> statement) fails here. Expected, by 14.9.28.4 and 14.9.17.4 GR2
      *> with W-N = 2: RECEIVE; SEND RECEIVE; RECEIVE twice; then GO TO
      *> RECEIVE, which falls through into P-END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4206FREE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM RECEIVE.
           PERFORM SEND THRU RECEIVE.
           PERFORM RECEIVE 2 TIMES.
           GO TO P-END RECEIVE DEPENDING ON W-N.
       SEND.
           DISPLAY "SEND".
       RECEIVE.
           DISPLAY "RECEIVE".
       P-END.
           DISPLAY "END".
           GOBACK.
       END PROGRAM PB4206FREE.
      *>--- test
      *> id: pb4229-procedure-name-reserved-at-every-edition
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4229 - 8.3.2.1 1): "Reserved words shall not be used
      *> as user-defined words or system-names." A procedure-name is a
      *> user-defined word (8.3.2.2), and 8.9 reserves READ at every
      *> edition, so PERFORM READ names a procedure with a reserved
      *> word. Expected: COBOL0901 naming READ, and nothing else (the
      *> parse fails, so no bind-time rule is asked). It fails when the
      *> parse reads READ as the READ verb of an inline PERFORM and the
      *> error falls at the period ("unexpected '.'"), never naming the
      *> word. The reservation-gated twin is
      *> pb4206-perform-reserved-verb-as-procedure-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4229PFM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM READ.
           STOP RUN.
