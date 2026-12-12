*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6488-s2-decl-from-outside-2002
*> rules: [SR-14.9.49.3-4]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb362-goto-into-declarative, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> ISO §2023:14.9.49.3 SR4: "Procedure-names within a declarative section may be referenced in a different
*> declarative section or in a nondeclarative procedure only with a PERFORM statement." The GO TO DP1
*> in the nondeclarative portion names a paragraph of declarative section D1 (kb/Work PB362). The legal
*> PERFORM of the same paragraph is conformance:cases/14.9.49-USE/pb362_declaratives_reference_boundary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2DECLFROMOUTSIDE2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb362gid.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP1.
           ADD 1 TO N.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1.
           GO TO DP1.
*>--- test
*> id: l1_use_mixed_org_access
*> rules: [SR-14.9.49.3-5]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR5 — "The files implicitly or explicitly referenced in the USE statement
      *> need not all have the same organization or access." This is the FORMAT 1 half, and it
      *> pins BOTH words of "implicitly or explicitly": one explicitly-referencing declarative
      *> (ON F1 F2) and one implicitly-referencing declarative (ON INPUT), each serving a
      *> SEQUENTIAL file and an INDEXED / ACCESS DYNAMIC file at once.
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · SR5 is a RELAXATION, so the only conforming behaviour is to ACCEPT: this program must
      *>    compile, and each declarative must serve both of its files.
      *>  · F1 / F2 legs: §2023:14.9.6.4 GR1 — "If the file connector is not open, the CLOSE statement
      *>    is unsuccessful and the I-O status indicator for the file connector is set to '42'"
      *>    (§2023:9.1.13.7 GR2 names the same value). §2023:14.9.49.4 GR6a then executes the
      *>    file-scoped procedure "when the condition described in the USE statement occurs", so
      *>    the explicit handler runs once for the SEQUENTIAL F1 and once for the INDEXED F2.
      *>  · F3 / F4 legs: §2023:14.9.27.4 GR4 Table 18 — for a non-optional file that is unavailable
      *>    the INPUT row reads "Open is unsuccessful" — and §2023:9.1.13.6 GR5 gives the value: an
      *>    OPEN with the INPUT phrase on a file "not described as optional" whose physical file
      *>    "is not present" sets I-O status 35. The corpus runner executes each program in a
      *>    fresh empty directory and nothing creates these two files, so 35 is deterministic. §2023:14.9.49.4 GR6b then executes the
      *>    mode-scoped procedure "for any file open in the input mode or in the process of being
      *>    opened in the input mode" — again once for a SEQUENTIAL and once for an INDEXED file.
      *>  · The two declaratives cannot be confused: §2023:14.9.49.4 GR5 — "a USE statement specifying
      *>    file-name-1 takes precedence over any USE statements specifying an INPUT, OUTPUT,
      *>    I-O, or EXTEND phrase" — and F3/F4 appear in no file-scoped USE at all.
      *>  · Control returns from each handler by §2023:14.9.33.4 GR2a: RESUME AT NEXT STATEMENT
      *>    transfers to an implicit CONTINUE immediately following the failing statement, so the
      *>    DISPLAY after it reports the status the failed statement left behind.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE5A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1use5a-1.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "l1use5a-2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F2-KEY
               FILE STATUS IS ST2.
           SELECT F3 ASSIGN TO "l1use5a-3.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST3.
           SELECT F4 ASSIGN TO "l1use5a-4.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F4-KEY
               FILE STATUS IS ST4.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       FD F2.
       01 R2.
          05 F2-KEY PIC X(4).
          05 F2-DATA PIC X(4).
       FD F3.
       01 R3 PIC X(8).
       FD F4.
       01 R4.
          05 F4-KEY PIC X(4).
          05 F4-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       01 ST4 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
      *> ONE explicit declarative over a SEQUENTIAL/SEQUENTIAL and an INDEXED/DYNAMIC file.
       EXPLICIT-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1 F2.
       EXPLICIT-PARA.
           DISPLAY "EXPLICIT-USE-FIRED"
           RESUME AT NEXT STATEMENT.
      *> ONE implicit declarative — it names no file at all — over the other such pair.
       IMPLICIT-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       IMPLICIT-PARA.
           DISPLAY "IMPLICIT-INPUT-USE-FIRED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           CLOSE F1
           DISPLAY "F1-SEQ=" ST1
           CLOSE F2
           DISPLAY "F2-IDX=" ST2
           OPEN INPUT F3
           DISPLAY "F3-SEQ=" ST3
           OPEN INPUT F4
           DISPLAY "F4-IDX=" ST4
           DISPLAY "DONE"
           GOBACK.
END PROGRAM L1USE5A.
*>--- test
*> id: l1_use_mixed_org_format3
*> rules: [SR-14.9.49.3-5]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR5 — "The files implicitly or explicitly referenced in the USE statement
      *> need not all have the same organization or access." The rule is headed FORMATS 1 AND 3;
      *> this is the FORMAT 3 half (the sibling arm of the two-format dispatch, whose Format 1
      *> half is l1_use_mixed_org_access). SR5's subject — "implicitly OR explicitly" — gives the
      *> rule FOUR arms in all, and this program carries the two Format 3 ones:
      *>   1. Format 1 EXPLICIT  (ON F1 F2)                     — l1_use_mixed_org_access
      *>   2. Format 1 IMPLICIT  (ON INPUT, naming no file)     — l1_use_mixed_org_access
      *>   3. Format 3 EXPLICIT  (exception-name-2 FILE …)      — HERE, section F3-SECT
      *>   4. Format 3 IMPLICIT  (a bare exception-name-1)      — HERE, section F3-IMPL-SECT
      *> Arm 4 is a real arm, not a nicety. §2023:14.9.49.2 Format 3's second brace group offers
      *> "exception-name-1" ALONE as its first alternative — a USE with no FILE phrase, whose
      *> files are therefore referenced implicitly — and §2023:14.9.49.4 GR3f gives that form its
      *> own selection tier ("All format 3 USE statements in which file-name-2 is not specified
      *> and exception-name-1 is a level-2 exception-name are examined"), distinct from the
      *> GR3 d) tier arm 3 uses.  (cite.py --check on GR3 f)'s text reports "§2023:14.9.49.4 GR3e":
      *> the transcription lost that paragraph's list nesting at a printed page break, so the
      *> tool attributes it to the preceding sibling. The matched paragraph is f).)
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · SR5 is a RELAXATION: the only conforming behaviour is to ACCEPT each declarative and
      *>    let it serve files that differ in BOTH organization and access. F1 and F3 are
      *>    SEQUENTIAL / SEQUENTIAL; F2 and F4 are INDEXED / ACCESS DYNAMIC.
      *>  · SR13 is satisfied for arm 3: "Exception-name-2 shall be an exception-name beginning
      *>    with 'EC-I-O'" — EC-I-O is such a name (§2023:14.6.13.1's table lists it as the level-2
      *>    input-output category), so FILE may be written with it. Arm 4 writes no FILE phrase,
      *>    so SR13 does not reach it.
      *>  · SR14 permits the two declaratives to coexist: it forbids only a repeated PAIR of
      *>    exception-name-2 and file-name-2, and arm 4 specifies no file-name-2 at all, so the
      *>    pairs (EC-I-O, F1) and (EC-I-O, F2) are each still written exactly once.
      *>  · §2023:7.3.25.4 GR1 makes the default '>>TURN EC-ALL CHECKING OFF', so EC-I-O checking is
      *>    turned on explicitly; GR3 of the same clause spreads a level-2 name to "all
      *>    exception-names that are subordinate to that level-2 exception-name".
      *>  · EVERY leg: §2023:14.9.6.4 GR1 — a CLOSE of a connector that is not open is unsuccessful
      *>    and sets I-O status '42' (§2023:9.1.13.7 GR2 names the same value for "a CLOSE or
      *>    UNLOCK statement ... attempted for a file connector that is not in an open mode").
      *>    No file here is ever opened, so no leg depends on a physical file being present or
      *>    absent. §2023:14.6.13.1's table maps I-O status "4x" to EC-I-O-LOGIC-ERROR, which is
      *>    subordinate to the level-2 EC-I-O.
      *>  · Arm 3 legs (F1, F2): §2023:14.9.49.4 GR3d selects "format 3 USE statements in which
      *>    file-name-2 is specified and exception-name-2 is a level-2 exception-name" when the
      *>    raised condition matches and is associated with that file-name-2 — so the ONE
      *>    file-scoped declarative runs for the SEQUENTIAL F1 and for the INDEXED F2.
      *>  · Arm 4 legs (F3, F4): no declarative names F3 or F4, so GR3 c) and d) find no
      *>    qualifying statement (their candidates are associated with F1 and F2 only), and e)
      *>    finds none either (EC-I-O is a level-2 name, not level-3). Selection therefore
      *>    reaches GR3 f), where the bare EC-I-O declarative qualifies — so the ONE file-less
      *>    declarative runs for the SEQUENTIAL F3 and for the INDEXED F4. That is precisely
      *>    the "implicitly referenced" half of SR5's subject: F3 and F4 are named nowhere in
      *>    any USE statement, and SR5 still requires them to be served despite differing in
      *>    organization and access.
      *>  · Control returns by §2023:14.9.33.4 GR2a (RESUME AT NEXT STATEMENT) in every leg, so the
      *>    DISPLAY after each CLOSE reports the status that CLOSE left.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE5B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1use5b-1.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "l1use5b-2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F2-KEY
               FILE STATUS IS ST2.
           SELECT F3 ASSIGN TO "l1use5b-3.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST3.
           SELECT F4 ASSIGN TO "l1use5b-4.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F4-KEY
               FILE STATUS IS ST4.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       FD F2.
       01 R2.
          05 F2-KEY PIC X(4).
          05 F2-DATA PIC X(4).
       FD F3.
       01 R3 PIC X(8).
       FD F4.
       01 R4.
          05 F4-KEY PIC X(4).
          05 F4-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       01 ST4 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
      *> ARM 3 — Format 3 EXPLICIT: one exception-name file-scoped onto a SEQUENTIAL file and an
      *> INDEXED / ACCESS DYNAMIC file at once (§2023:14.9.49.4 GR3d).
       F3-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O FILE F1 FILE F2.
       F3-PARA.
           DISPLAY "FORMAT3-USE-FIRED"
           RESUME AT NEXT STATEMENT.
      *> ARM 4 — Format 3 IMPLICIT: a bare exception-name-1, naming no file, serving a
      *> SEQUENTIAL file and an INDEXED / ACCESS DYNAMIC file at once (§2023:14.9.49.4 GR3f).
       F3-IMPL-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       F3-IMPL-PARA.
           DISPLAY "FORMAT3-IMPLICIT-USE-FIRED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           CLOSE F1
           DISPLAY "F1-SEQ=" ST1
           CLOSE F2
           DISPLAY "F2-IDX=" ST2
           CLOSE F3
           DISPLAY "F3-SEQ=" ST3
           CLOSE F4
           DISPLAY "F4-IDX=" ST4
           DISPLAY "DONE"
           GOBACK.
END PROGRAM L1USE5B.
*>--- test
*> id: l1_use_error_exception_synonym
*> rules: [SR-14.9.49.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR6 — "The words ERROR and EXCEPTION are synonymous and may be used
      *> interchangeably." (FORMAT 1.) Two declaratives differ in NOTHING but that one word: the
      *> two files are declared identically, both are provoked by the identical statement, and
      *> both handlers do the identical thing. If the two spellings were not one statement form,
      *> the EXCEPTION-spelled section could not be a Format 1 file-exception declarative and the
      *> HANDLER-VIA-EXCEPTION line could not appear.
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · §2023:14.9.6.4 GR1 — "If the file connector is not open, the CLOSE statement is
      *>    unsuccessful and the I-O status indicator for the file connector is set to '42'";
      *>    §2023:9.1.13.7 GR2 names the same value for "a CLOSE or UNLOCK statement … attempted
      *>    for a file connector that is not in an open mode". Neither file is ever opened.
      *>  · §2023:14.9.49.4 GR6a — "If file-name-1 is specified, the associated procedure is
      *>    executed when the condition described in the USE statement occurs" — runs each
      *>    file-scoped declarative once, so both handler lines appear, each reporting 42.
      *>  · SR6 is what makes the second declarative a Format 1 USE at all; therefore the
      *>    ERROR leg and the EXCEPTION leg must be byte-identical but for the tag.
      *>  · Control returns by §2023:14.9.33.4 GR2a (RESUME AT NEXT STATEMENT), so the AFTER-
      *>    lines show the same 42 the handler saw — the two spellings agree after the
      *>    declarative as well as inside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE6A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1use6a-1.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "l1use6a-2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       FD F2.
       01 R2 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SPELLED-ERROR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       SPELLED-ERROR-PARA.
           DISPLAY "HANDLER-VIA-ERROR=" ST1
           RESUME AT NEXT STATEMENT.
       SPELLED-EXCEPTION-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       SPELLED-EXCEPTION-PARA.
           DISPLAY "HANDLER-VIA-EXCEPTION=" ST2
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           CLOSE F1
           DISPLAY "AFTER-F1=" ST1
           CLOSE F2
           DISPLAY "AFTER-F2=" ST2
           DISPLAY "DONE"
           GOBACK.
END PROGRAM L1USE6A.
*>--- test
*> id: l1-use-input-phrase-twice
*> rules: [SR-14.9.49.3-7]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR7 — "The INPUT, OUTPUT, I-O, and EXTEND phrases may each be specified
      *> only once in the declaratives portion of a given procedure division." Two Format 1 USE
      *> statements in ONE declaratives portion each specify the INPUT phrase, so the INPUT
      *> phrase is specified twice and the source shall be rejected. SR7 is a FORMAT 1 rule and
      *> Format 1 exists at every edition, so all four reject.
      *> (The accepting complement — all four phrases, each written exactly once — is
      *> conformance-suite/cases/14.9.49-USE/l1_use_four_mode_phrases.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE7N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1use7n-1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       INPUT-ONE-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       INPUT-ONE-PARA.
           CONTINUE.
       INPUT-TWO-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       INPUT-TWO-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN INPUT F1
           DISPLAY "ST1=" ST1
           STOP RUN.
*>--- test
*> id: l1_use_four_mode_phrases
*> rules: [SR-14.9.49.3-7]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR7 — "The INPUT, OUTPUT, I-O, and EXTEND phrases may each be specified
      *> only once in the declaratives portion of a given procedure division." This is the
      *> ACCEPTING complement of that rule (its rejecting half is
      *> conformance-suite/cases/14.9.49-USE/l1-use-input-phrase-twice): all FOUR phrases appear, each
      *> exactly once, so the source conforms and each phrase names a DISTINCT open-mode scope.
      *> The four fired handlers are what makes the once-each reading falsifiable: were any two
      *> of the four phrases treated as one scope, this program would have to be rejected as a
      *> duplicate, and were a phrase mapped to the wrong mode the wrong handler line would
      *> appear.
      *> DERIVATION — every expected line follows from the rule text, nothing from the compiler.
      *>  · FI, FIO, FE: §2023:14.9.27.4 GR4 Table 18 — for a NON-optional file that is unavailable,
      *>    "Open is unsuccessful" in the INPUT, I-O and EXTEND rows — and §2023:9.1.13.6 GR5 gives
      *>    the value: an OPEN "with the INPUT, I-O, or EXTEND phrase … attempted on a file that
      *>    is not described as optional and the physical file is not present" sets I-O status
      *>    35. The corpus runner runs each program in a fresh empty directory and nothing
      *>    creates these three files, so 35 is deterministic.
      *>  · FO: Table 18's OUTPUT row — an unavailable file is CREATED, a normal open — so the
      *>    first OPEN OUTPUT is successful, §2023:9.1.13.2 GR1 "I-O status = 00". The second is
      *>    §2023:14.9.27.4 GR2, "The file connector referenced by file-name-1 shall not be open. If
      *>    it is open, the execution of the OPEN statement is unsuccessful and the I-O status
      *>    associated with file-name-1 is set to '41'" (§2023:9.1.13.7 GR1 names the same value).
      *>  · Handler selection is §2023:14.9.49.4 GR6b INPUT / c) OUTPUT / d) I-O / e) EXTEND: each
      *>    procedure is executed for a file "open in the <mode> mode or in the process of being
      *>    opened in the <mode> mode". No declarative names a file, so GR3 b) reaches them and
      *>    GR5's file-name precedence never applies.
      *>  · FIO is ORGANIZATION INDEXED so that OPEN I-O is unambiguously an operation the
      *>    organization supports and §2023:9.1.13.6 GR6a.2 (status 37) cannot be the applicable
      *>    rule instead of rule 5.
      *>  · Control returns from each handler by §2023:14.9.33.4 GR2a (RESUME AT NEXT STATEMENT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE7P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FI ASSIGN TO "l1use7p-i.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS STI.
           SELECT FO ASSIGN TO "l1use7p-o.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS STO.
           SELECT FIO ASSIGN TO "l1use7p-io.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FIO-KEY
               FILE STATUS IS STIO.
           SELECT FE ASSIGN TO "l1use7p-e.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS STE.
       DATA DIVISION.
       FILE SECTION.
       FD FI.
       01 RI PIC X(8).
       FD FO.
       01 RO PIC X(8).
       FD FIO.
       01 RIO.
          05 FIO-KEY PIC X(4).
          05 FIO-DATA PIC X(4).
       FD FE.
       01 RE PIC X(8).
       WORKING-STORAGE SECTION.
       01 STI  PIC XX.
       01 STO  PIC XX.
       01 STIO PIC XX.
       01 STE  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       MODE-INPUT-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       MODE-INPUT-PARA.
           DISPLAY "H-INPUT"
           RESUME AT NEXT STATEMENT.
       MODE-OUTPUT-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       MODE-OUTPUT-PARA.
           DISPLAY "H-OUTPUT"
           RESUME AT NEXT STATEMENT.
       MODE-IO-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       MODE-IO-PARA.
           DISPLAY "H-IO"
           RESUME AT NEXT STATEMENT.
       MODE-EXTEND-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       MODE-EXTEND-PARA.
           DISPLAY "H-EXTEND"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN INPUT FI
           DISPLAY "FI=" STI
           OPEN I-O FIO
           DISPLAY "FIO=" STIO
           OPEN EXTEND FE
           DISPLAY "FE=" STE
           OPEN OUTPUT FO
           DISPLAY "FO1=" STO
           OPEN OUTPUT FO
           DISPLAY "FO2=" STO
           CLOSE FO
           DISPLAY "DONE"
           GOBACK.
END PROGRAM L1USE7P.
*>--- test
*> id: l1-use-sr8-file-in-two-statements
*> rules: [SR-14.9.49.3-8]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR8 - "The same file-name shall not appear in more than one USE AFTER
      *> EXCEPTION statement within the same procedure division." Two Format-1 USE statements in
      *> ONE procedure division each name F1, so the file-name appears in more than one such
      *> statement and the source shall be rejected. SR8 is a FORMAT 1 rule and Format 1 exists
      *> at every edition, so all four reject.
      *> (The accepting complement - ONE statement naming the same file twice - is
      *> conformance-suite/cases/14.9.49-USE/l1_use_sr8_file_named_twice.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE8N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1use8n-1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ONE-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ONE-PARA.
           CONTINUE.
       TWO-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       TWO-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN INPUT F1
           DISPLAY "ST1=" ST1
           STOP RUN.
*>--- test
*> id: pb365-report-group-ambiguous
*> rules: [SR-14.9.49.3-9]
*> portable: unverified
*>---
*> ISO §2023:8.4.2.2.3 SR1: "For each non unique user-defined name that is explicitly referenced, uniqueness shall
*> be established through a sequence of qualifiers that precludes any ambiguity of reference."  §2023:8.4.2.2.1
*> states the same rule and lists its six exceptions; none of them covers a report-group name (2 REDEFINES,
*> 3 VARYING, 4 an unreferenced type declaration, 5 a data-name in a clause subordinate to the same group,
*> 6 a paragraph-name in its own section).
*>
*> DET-A is described in BOTH report description entries, and BOTH the USE BEFORE REPORTING declarative and
*> the GENERATE name it WITHOUT the report-name qualifier §2023:8.4.2.2.2 Format 1 provides.  Each is an ambiguous
*> reference and each is COBOL1920.  Rejected at EVERY edition: the uniqueness rule has no introduction
*> edition and the Report Writer module carries it in all four.  Before kb/Work PB365 this program compiled
*> with ZERO diagnostics and bound both references to R-A's group, purely because R-A is written first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB365AMB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "pb365-amb-a.rpt".
           SELECT RB ASSIGN TO "pb365-amb-b.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RA REPORT IS R-A.
       FD RB REPORT IS R-B.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-A PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "A=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       RD R-B PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "B=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           ADD 1 TO WS-N.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RA.
           OPEN OUTPUT RB.
           INITIATE R-A.
           INITIATE R-B.
           GENERATE DET-A.
           TERMINATE R-A.
           TERMINATE R-B.
           CLOSE RA.
           CLOSE RB.
           DISPLAY "N=" WS-N.
           STOP RUN.
*>--- test
*> id: pb365_report_group_qualified
*> rules: [SR-14.9.49.3-9, GR-14.9.49.4-1, FMT-14.9.49.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.16.3 SR1: "Data-name-1 shall name a detail report group. It may be qualified by a
      *> report-name."  ISO §2023:14.9.49.3 SR9: "Identifier-1 shall reference a report group."  Identifier-1 and
      *> data-name-1 are ordinary identifiers, so §2023:8.4.2.2.1 governs both — "Identical user-defined names may be
      *> specified in a source unit; however, uniqueness shall be established through qualification for each
      *> user-defined name explicitly referenced" — and §2023:8.4.2.2.2 Format 1's file-report-qualifier makes the
      *> REPORT-NAME the qualifier a level-01 report group has.  §2023:8.4.2.2.3 SR3: "The words IN and OF are
      *> equivalent", so both spellings appear below on purpose.
      *>
      *> THE POINT OF THIS PROGRAM.  Two report description entries EACH describe a detail group named DET-A.
      *> Before kb/Work PB365 the qualified spelling did not parse at all (`GENERATE DET-A OF R-B` was COBOL0001
      *> "no viable alternative at input 'OF'" — legal COBOL rejected), and the USE and GENERATE binders each
      *> resolved the bare name by scanning the reports in written order and RETURNING ON THE FIRST MATCH, so
      *> the declarative silently attached to R-A's group because R-A is written first.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  The declarative names DET-A OF R-B, so §2023:14.9.49.4 GR8 ("The
      *> declarative is invoked just before the named report group is produced") makes R-B's DET-A the only
      *> group that runs it.  GEN-A is displayed, then GENERATE DET-A OF R-A presents R-A's group with NO
      *> declarative — nothing further is displayed.  GEN-B is displayed, then GENERATE DET-A IN R-B presents
      *> R-B's group: GR9 c)/d) run the procedure before the group's LINE clauses are processed, so HOOK is
      *> displayed and WS-N becomes 1.  TERMINATE prints no further group (neither RD has RH/PH/CH/CF/PF/RF,
      *> §2023:14.9.46.4 GR3).  Expected: GEN-A, GEN-B, HOOK, N=1 — in that order.  The ORDER is the discriminator:
      *> a first-report-wins binder produces GEN-A, HOOK, GEN-B, N=1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB365RGQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "pb365-rgq-a.rpt".
           SELECT RB ASSIGN TO "pb365-rgq-b.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RA REPORT IS R-A.
       FD RB REPORT IS R-B.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-A PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "A=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       RD R-B PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "B=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR SECTION.
           USE BEFORE REPORTING DET-A OF R-B.
       BR-P.
           DISPLAY "HOOK".
           ADD 1 TO WS-N.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RA.
           OPEN OUTPUT RB.
           INITIATE R-A.
           INITIATE R-B.
           DISPLAY "GEN-A".
           GENERATE DET-A OF R-A.
           DISPLAY "GEN-B".
           GENERATE DET-A IN R-B.
           TERMINATE R-A.
           TERMINATE R-B.
           CLOSE RA.
           CLOSE RB.
           DISPLAY "N=" WS-N.
           GOBACK.
END PROGRAM PB365RGQ.
