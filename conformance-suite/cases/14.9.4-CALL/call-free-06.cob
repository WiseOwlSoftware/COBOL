*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb132-call-anylength-content
*> rules: [SR-14.9.4.3-18]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR18 (FORMAT 2): identifier-4 shall not be described with the ANY LENGTH clause -
      *> a prototype-less callee's formal cannot be proven ANY LENGTH (13.18.2.3 SR2 NOTE). The passer's
      *> own ANY LENGTH formal forwarded BY CONTENT is the reachable shape (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N14.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
       MAIN.
           CALL "S1" AS NESTED USING BY CONTENT AL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING LX.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB132N14.
*>--- test
*> id: pb133-arg-mode-content
*> rules: [SR-14.9.4.3-19]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR19: with BY CONTENT (or BY REFERENCE) specified or implied for an argument,
      *> BY REFERENCE shall be specified or implied for the corresponding formal parameter - here the
      *> formal is BY VALUE (kb/Work PB133 wave C2; a keyword-less argument DERIVES its mode from the
      *> formal per GR9 and can never disagree - only a written phrase can).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB133MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY CONTENT W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB133MC.
*>--- test
*> id: pb130_call_format2_bare
*> rules: [SR-14.9.4.3-2, GR-14.9.4.4-9, GR-14.9.23.4-6, FMT-14.9.4.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB130 / PB1135 — CALL Format 2's keyword-less and BY-less argument forms, pinned from the legal
      *> side. ISO 14.9.4.2 prints BY un-underlined before VALUE (5.2.3: optional word) — `USING VALUE N`
      *> parses; Format 2's BY phrases are plain brackets so literal-2 and arithmetic-expression-1 are legal
      *> keyword-less arguments — `USING 42`, `USING (N + 1)` and `USING N + 1` pass a VALUE (GR9 a)2, BY CONTENT).
      *>
      *> DECISION R59 (kb/Work PB1135): a keyword-less `N + 1` is ONE argument, the arithmetic-expression-1 of the
      *> printed format, evaluated before the call. The format prints it under an OPTIONAL `[ BY CONTENT ]` and
      *> cite.py --check 14.9.4.3 "BY CONTENT shall not be omitted when identifier-4 is an identifier that is
      *> permitted as a receiving operand" -> OK 14.9.4.3 20 forbids omitting BY CONTENT only for an identifier
      *> that can receive, which an expression is not; 14.9.4.3 17 makes N in it a sending operand; and
      *> cite.py --check 8.7.1 "preceded by a space and followed by a space" -> OK 8.7.1 makes the `+` the BINARY
      *> operator (a separated sign is no literal, 8.3.3.3.2 2). The earlier "list reading" (the two arguments N and
      *> +1) is gone. The negatives pb130-* pin Format 1's rejections of the same spellings.
      *>
      *> Derivation (N=7): N + 1 = 0008; N - 1 = 0006; N * 2 = 0014; 5 + 1 = 0006 (a numeric literal is the left
      *> operand); BY CONTENT N + 1 = 0008; SUB3 USING N N + 1 is the two arguments N and N + 1: 0007 0008;
      *> SUB3 USING N + 1 N is N + 1 and N: 0008 0007 (an identifier after the literal 1 ends the expression).
      *> Sole operands keep their own kind (14.9.4.4 GR8): `USING N` is identifier-2, passed BY REFERENCE, so
      *> SUB4's store to its formal is visible in N (0099); `USING 42` stays literal-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB130F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB1" AS NESTED USING VALUE N
           CALL "SUB2" AS NESTED USING 42
           CALL "SUB2" AS NESTED USING (N + 1)
           CALL "SUB2" AS NESTED USING N + 1
           CALL "SUB2" AS NESTED USING N - 1
           CALL "SUB2" AS NESTED USING N * 2
           CALL "SUB2" AS NESTED USING 5 + 1
           CALL "SUB2" AS NESTED USING BY CONTENT N + 1
           CALL "SUB3" AS NESTED USING N N + 1
           CALL "SUB3" AS NESTED USING N + 1 N
           CALL "SUB4" AS NESTED USING N
           DISPLAY "N " N
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC 9(4).
       PROCEDURE DIVISION USING VALUE LA.
       M1.
           DISPLAY "S1 " LA
           GOBACK.
       END PROGRAM SUB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 9(4).
       PROCEDURE DIVISION USING LB.
       M2.
           DISPLAY "S2 " LB
           GOBACK.
       END PROGRAM SUB2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC PIC 9(4).
       01 LD PIC 9(4).
       PROCEDURE DIVISION USING LC LD.
       M3.
           DISPLAY "S3 " LC " " LD
           GOBACK.
       END PROGRAM SUB3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LE PIC 9(4).
       PROCEDURE DIVISION USING LE.
       M4.
           MOVE 99 TO LE
           GOBACK.
       END PROGRAM SUB4.
       END PROGRAM PB130F2.
*>--- test
*> id: pb130-cancel-zero-length
*> rules: [SR-14.9.4.3-2, SR-14.9.5.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.5.3 SR2: the CANCEL literal shall not be zero-length. BindCall had the screen and
      *> BindCancel did not - the empty name was silently swallowed by the GR12 guard at run time
      *> (kb/Work PB130; the reader also fixes the old miscited 14.9.5.2 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB130NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN.
           CANCEL ""
           STOP RUN.
*>--- test
*> id: pb133-arg-mode-value
*> rules: [SR-14.9.4.3-21]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR21: with BY VALUE specified for an argument, BY VALUE shall be specified for the
      *> corresponding formal parameter - a bind-time diagnostic under AS NESTED (kb/Work PB133 wave C2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY VALUE W-A OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A=" L-A END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
*>--- test
*> id: message-tag-refused-call-by-value
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> kb/Work PB4740 - ISO 14.9.4.3 SR22: "If identifier-4 or its corresponding formal parameter is specified with a BY
      *> VALUE phrase, identifier-4 shall be of class numeric, object, or pointer." (cite.py --check 14.9.4.3 OK, SR 22.)
      *> The rule does not name class message-tag (14.2.2 SR2 and 14.9.23.3 SR15 do, for the formal and for INVOKE), so a
      *> CALL cannot pass a message tag by value; the argument is classified by 8.5.2.1 Table 2 as class message-tag.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMTCALLBYVALUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY VALUE T
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION USING BY VALUE L-T.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM NEGMTCALLBYVALUE.
*>--- test
*> id: pb132-call-byvalue-implied-class
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR22's OTHER arm: "identifier-4 OR ITS CORRESPONDING FORMAL PARAMETER is specified
      *> with a BY VALUE phrase" - the keyword-less argument's formal is BY VALUE (GR9 b), so the class
      *> screen applies to the alphanumeric argument even though no BY VALUE is written (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AX PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING AX
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB132N9.
*>--- test
*> id: pb132-call-byvalue-index-name
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR22: a BY VALUE operand shall be of class numeric, object, or pointer. An
      *> index-name is class index (8.5.2.1 Table 2's own row) - it bound to BoundIndexRef and slipped
      *> the screen's BoundNumRef guard (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY VALUE IX
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(9) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB132N8.
*>--- test
*> id: pb4431-call-by-value-operand-quoted-as-written
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> kb/Work PB4431 - ISO 14.9.4.3 SR22: "If identifier-4 or its corresponding formal parameter is specified with a
      *> BY VALUE phrase, identifier-4 shall be of class numeric, object, or pointer." A PIC X(4) item written
      *> qualified (A OF G) is refused, and the diagnostic quotes the operand as the program wrote it, qualifier and
      *> spaces included: 'A OF G'. Fails if the CALL is accepted, or the operand is quoted glued ('AOFG').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4431EXPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(4).
          05 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY VALUE A OF G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB4431EXPL.
*>--- test
*> id: pb4431-call-implied-by-value-operand-quoted-as-written
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> kb/Work PB4431 - ISO 14.9.4.3 SR22's other arm: "identifier-4 or its corresponding formal parameter is specified
      *> with a BY VALUE phrase" - the keyword-less qualified argument (A OF G) meets a BY VALUE formal, so it is screened
      *> for class and refused (alphanumeric), and the diagnostic quotes it as written: 'A OF G'. Fails if the CALL is
      *> accepted, or the operand is quoted glued ('AOFG').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4431BARE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(4).
          05 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING A OF G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB4431BARE.
*>--- test
*> id: pb6-call-by-value-alphanumeric
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
*> ISO 14.9.4.3 SR22 - "If identifier-4 or its corresponding formal parameter is specified with a BY VALUE
*> phrase, identifier-4 shall be of class numeric, object, or pointer." GnuCOBOL accepts an alphanumeric
*> operand as an extension and silently assumes BY CONTENT - a DIFFERENT passing mode from the one written.
*> Surfaced by the pre-merge differential: this was already rejected, but by DA6's 8.8.1.1 ARITHMETIC screen,
*> because the grammar production is named arithmeticExpression. Right verdict, wrong rule quoted.
*> (BY VALUE is a COBOL-2002 introduction, so 85 rejects this earlier for a different reason.)
*> PROG2 is CONTAINED because AS NESTED requires it - 14.9.4.3 SR15 sentence 2 fires first otherwise (PB131).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB6BYVALUE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4).
PROCEDURE DIVISION.
MAIN.
    CALL "PROG2" AS NESTED USING BY VALUE X END-CALL.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PROG2.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC X(4).
PROCEDURE DIVISION USING L-X.
P.
    EXIT PROGRAM.
END PROGRAM PROG2.
END PROGRAM NEGPB6BYVALUE.
*>--- test
*> id: pb238-by-value-formal-derived-literal
*> rules: [SR-14.9.4.3-23]
*> portable: unverified
*>---
*> ISO 14.9.4.3 SR23's SECOND subject (kb/Work PB238): "...or its corresponding formal parameter is
*> specified with the BY VALUE phrase". Here the argument carries NO phrase at all - 14.9.4.4 GR9 b)
*> derives BY VALUE from the corresponding formal - so SR23 governs a literal-2 the source never marked.
*> This leg was doubly unreachable before PB238: the bare literal arm hard-coded BY CONTENT (the VALUE
*> outcome happened by the copy-out skip, not by GR9 b)'s mechanism), and nothing consulted the formal's
*> declared mode. The constant-name spelling is the same rule: 13.10.4 GR1 makes K substitute the
*> alphanumeric literal "XY" and GR2 gives it that literal's class, so SR23 screens the SUBSTITUTED
*> literal, never the name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS "XY".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB238N2S" AS NESTED USING K
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238N2S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE LX.
       M1.
           GOBACK.
       END PROGRAM PB238N2S.
       END PROGRAM PB238N2.
