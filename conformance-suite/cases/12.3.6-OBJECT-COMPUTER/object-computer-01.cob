      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3133-object-computer-clause-out-of-order-85
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3133 - the COBOL-85 OBJECT-COMPUTER paragraph prints
      *>   MEMORY SIZE, PROGRAM COLLATING SEQUENCE and SEGMENT-LIMIT in
      *>   that sequence, each in its own bracket, and no rule of the
      *>   format frees the order, so ISO 5.2.1 binds it: "The words,
      *>   phrases, clauses, punctuation, and operands in each general
      *>   format shall be written in the compilation group in the
      *>   sequence given in the general format". DERIVED, NOT QUOTED:
      *>   no 1985 text is in the repository (VERSION_CHANGE_REFERENCE
      *>   row 7.7). SEGMENT-LIMIT written before MEMORY SIZE is
      *>   COBOL2987; it compiled clean at --std 85 before.
      *> cite.py --check 5.2.1 "shall be written in the compilation
      *>   group in the sequence given in the general format" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3133O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS 10
           MEMORY SIZE 20 WORDS.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb3133-object-computer-clause-repeated-85
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3133 - the COBOL-85 OBJECT-COMPUTER paragraph prints
      *>   `[ MEMORY SIZE integer-1 { WORDS | CHARACTERS | MODULES } ]`
      *>   in its own bracket with no ellipsis, so the clause may be
      *>   written at most once (ISO 5.2.6.2 and 5.2.7 state the bracket
      *>   and ellipsis conventions). DERIVED, NOT QUOTED: no 1985 text
      *>   is in the repository (docs/VERSION_CHANGE_REFERENCE.md row
      *>   7.7). A second MEMORY SIZE clause is COBOL2423; it
      *>   compiled clean at --std 85 before.
      *> cite.py --check 5.2.7 "the ellipsis represents the position at
      *>   which the user elects repetition of a portion of a format"
      *>   -> OK  5.2.7
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3133R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ MEMORY SIZE 10 WORDS
           MEMORY SIZE 20 WORDS.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb3133_object_computer_clauses_in_sequence_85
      *> rules: [FMT-12.3.6.2]
      *> accept: [85]
      *>---
      *> kb/Work PB3133 - the COBOL-85 OBJECT-COMPUTER paragraph prints
      *>   computer-name, then MEMORY SIZE, PROGRAM COLLATING SEQUENCE
      *>   and SEGMENT-LIMIT, each in its own bracket with no ellipsis
      *>   and no choice indicators: each clause at most once, in that
      *>   sequence. DERIVED, NOT QUOTED (the repository holds no ANSI
      *>   X3.23-1985 text; docs/VERSION_CHANGE_REFERENCE.md row 7.7 for
      *>   the clause; IBM Enterprise COBOL prints the same figure). The
      *>   positive control: all three, once each, in the printed
      *>   sequence, compile and run. The negatives below 2002 are
      *>   negative/pb3133-object-computer-clause-repeated-85 and
      *>   negative/pb3133-object-computer-clause-out-of-order-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3133P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ
           MEMORY SIZE 10 WORDS
           PROGRAM COLLATING SEQUENCE IS ASC-SEQ
           SEGMENT-LIMIT IS 10.
       SPECIAL-NAMES.
           ALPHABET ASC-SEQ IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PB3133 OBJECT-COMPUTER CLAUSES IN SEQUENCE".
           EXIT PROGRAM.
       END PROGRAM PB3133P.
      *>--- test
      *> id: pb3373-object-computer-literal-clause
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3373 - the CLOSED ISO 12.3.6.2 general format: after OBJECT-COMPUTER.'s optional
      *> computer-name-1 stand only the CHARACTER CLASSIFICATION and PROGRAM COLLATING SEQUENCE clauses.
      *> A literal written after the computer-name used to leave the parser ONE reading: no name, and
      *> XYZ "LIT" as an unrecognized clause, so XYZ was refused as the clause (and, at 85, as a
      *> clause without computer-name-1, COBOL0900).  XYZ is now the computer-name and the literal
      *> is refused BY NAME in the OBJECT-COMPUTER paragraph's format (COBOL1970), the one
      *> diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3373OL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ "LIT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3373OL".
           STOP RUN.
      *>--- test
      *> id: pb3390-object-computer-integer-clause
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3390 - the CLOSED ISO 12.3.6.2 general format: after OBJECT-COMPUTER.'s optional
      *> computer-name-1 stand only the CHARACTER CLASSIFICATION and PROGRAM COLLATING SEQUENCE clauses.
      *> An unsigned integer written after the computer-name used to leave the parser ONE reading: no
      *> name, and XYZ 12 as an unrecognized clause, so XYZ was refused as the clause. No level-number
      *> can follow this paragraph, so the error production now opens at the integer: XYZ is the
      *> computer-name and 12 is refused BY NAME in the OBJECT-COMPUTER paragraph's format
      *> (COBOL1970), the one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3390OI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3390OI".
           STOP RUN.
      *>--- test
      *> id: pb3391-object-computer-predicated-clause-word
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3391 - the CLOSED ISO 12.3.6.2 general format: after OBJECT-COMPUTER.'s optional
      *> computer-name-1 stand only the CHARACTER CLASSIFICATION and PROGRAM COLLATING SEQUENCE
      *> clauses (and at 85 the MEMORY SIZE and SEGMENT-LIMIT clauses), so FOO IS 12 is no clause at
      *> any edition. Its shape is SEGMENT-LIMIT's, which is recognized by the TEXT of its word: the
      *> word run FOO cannot continue at the reserved word IS, the SEGMENT-LIMIT clause was the one
      *> reading left, and its word test refused FOO, so the parse used to stop at a bare COBOL0001
      *> "cannot parse construct near 'FOO'" plus a second refusal of IS as a CONFIGURATION SECTION
      *> paragraph. FOO is now refused BY NAME in the OBJECT-COMPUTER paragraph's format
      *> (COBOL1970), the one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3391OC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ FOO IS 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3391OC".
           STOP RUN.
      *>--- test
      *> id: pb3428-memory-size-unit-word
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3428 - the X3.23-1985 OBJECT-COMPUTER paragraph's
      *> MEMORY SIZE clause is MEMORY SIZE integer {WORDS | CHARACTERS
      *> | MODULES}: the braces require one of the three unit words
      *> (ISO 5.2.6.3 reads braces the same way), and only CHARACTERS
      *> is a lexer token, so WORDS and MODULES are recognized by the
      *> TEXT of the word through a semantic predicate. DERIVED, NOT
      *> QUOTED (the repository holds no X3.23-1985 text; VERSION_CHANGE
      *> _REFERENCE row 7.7). FOO is none of the three, and the predicate
      *> refused it where the expected set could not name the words it
      *> tests, so the parse stopped at a bare COBOL0001 "cannot parse
      *> construct near 'FOO'". The parse at FOO, every predicate on the
      *> way evaluated, now names the three (COBOL5506) at every edition:
      *> the grammar parses the deleted clause at 2002+ too, so the
      *> refusal comes before the clause's deleted-2002 gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3428MS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ MEMORY SIZE 12 FOO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3428MS".
           STOP RUN.
      *>--- test
      *> id: pb3428-segment-limit-integer-omitted
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3428 - the X3.23-1985 OBJECT-COMPUTER paragraph's
      *> SEGMENT-LIMIT clause is SEGMENT-LIMIT IS segment-number, the
      *> segment-number unbracketed (IS is the optional word). DERIVED,
      *> NOT QUOTED (VERSION_CHANGE_REFERENCE row 7.8). With the number
      *> omitted the parse fails at the period; SEGMENT-LIMIT is no lexer
      *> token, and a walk that evaluated no predicate kept the CHARACTER
      *> CLASSIFICATION clause's path open past it, so no hint could say
      *> what the period stands in place of and the diagnostic was a bare
      *> COBOL0001 "cannot parse construct near '.'". The parse at the
      *> period, every predicate on the way evaluated, expects an integer
      *> literal alone, and COBOL5506 names it at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3428SL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3428SL".
           STOP RUN.
      *>--- test
      *> id: pb3428_memory_size_modules_85
      *> rules: [FMT-12.3.6.2]
      *> accept: [85]
      *>---
      *> kb/Work PB3428 - the positive control of
      *> pb3428-memory-size-unit-word: the X3.23-1985 MEMORY SIZE clause
      *> takes MODULES as its unit word, recognized by the word's TEXT
      *> through the same predicate that refuses FOO (pb3133's control
      *> spells WORDS). DERIVED, NOT QUOTED (VERSION_CHANGE_REFERENCE row
      *> 7.7). The program compiles at 85 and displays its name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3428MM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ MEMORY SIZE 12 MODULES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P3428MM".
           EXIT PROGRAM.
       END PROGRAM P3428MM.
      *>--- test
      *> id: pb4919_memory_without_size_85
      *> rules: [FMT-12.3.6.2]
      *> accept: [85]
      *>---
      *> kb/Work PB4919 - the X3.23-1985 MEMORY SIZE clause with its
      *> optional word SIZE omitted. The printed general format
      *> (§1985:VI.4.4.2, page VI-11) underlines MEMORY and the unit
      *> words, NOT SIZE, so MEMORY 8 WORDS is the same clause as
      *> MEMORY SIZE 8 WORDS. The grammar demanded SIZE and refused
      *> this paragraph with COBOL1970 ("'MEMORY' is not a clause").
      *> The clause follows the computer-name XYZ, which 85 requires
      *> before any clause. Fails if SIZE is demanded again.
      *> Expected: the program compiles at 85 and displays its name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4919MS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ MEMORY 8 WORDS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "P4919MS".
           EXIT PROGRAM.
       END PROGRAM P4919MS.
      *>--- test
      *> id: pb5084-segment-limit-out-of-range
      *> rules: [FMT-12.3.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5084 - 1985 XVI.2.3.3 SR1: "Segment-number must be an
      *>   integer ranging in value from 1 through 49." Expected:
      *>   COBOL6819 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5084NSL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ SEGMENT-LIMIT IS 50.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       ERR-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION 99.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5920-object-computer-literal-name
      *> rules: [FMT-12.3.6.2, 1985-SR-VI.4.4.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5920 - the OBJECT-COMPUTER twin of pb5920-source-computer-literal-name: a computer-name is a system-name,
      *> which is a COBOL word (§1985:VI.4.4.3 SR1 "Computer-name is a system-name."; §2002:8.3.1.1.2, §2014:8.3.1.1.2 and
      *> §2023:8.3.2.3.1). The paragraph's clauses may follow its period with no name, so the grammar meets the literal as
      *> the paragraph's first clause and the refusal used to say it was "not a clause of the OBJECT-COMPUTER paragraph"
      *> (COBOL1970). It now says what was written: the paragraph's computer-name-1 is no system-name (COBOL7654), at
      *> every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5920OL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB5920OL".
           STOP RUN.
