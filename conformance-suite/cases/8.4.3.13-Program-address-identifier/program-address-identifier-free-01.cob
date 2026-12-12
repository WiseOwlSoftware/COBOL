*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb549_program_address_identifier
*> rules: [GR-8.4.3.13.4-1, GR-13.18.60.4-24, FMT-8.4.3.13.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB549P AS "PB549X" IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PB549P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB549M.
      *> kb/Work PB549 at the INTRODUCING EDITION of the construct: §2023:14.9.39.2 Format 9
      *> (program-pointer-assignment) and the §2023:8.4.3.13 PROGRAM-ADDRESS-IDENTIFIER that fills it are the
      *> COBOL-2002 program-pointer family.  The identifier's printed general format (PDF p172/folio 142,
      *> RENDERED at 300 dpi) is
      *>       ADDRESS OF PROGRAM { identifier-1 | literal-1 | program-prototype-name-1 }
      *> with ADDRESS and PROGRAM underlined and OF NOT underlined, and the braces are a plain required
      *> choice -- exactly one operand.
      *> ⛔ IT WAS IN THE GRAMMAR AT NO EDITION.  `SET PP TO ADDRESS OF PROGRAM "X"` was
      *> `error COBOL0001: cannot parse construct near 'PROGRAM'`, and the ONLY route into a program-pointer
      *> was `SET PP TO ENTRY "X"` -- the Micro Focus / IBM spelling, whose words appear in no ISO general
      *> format.  So the standard spelling was rejected and the extension was mandatory.
      *> THE FOUR LINES BELOW ARE THE FOUR THINGS THE FORMAT ADMITS:
      *>   1  literal-1                    -- §2023:8.4.3.13.3 SR2, §2023:8.4.3.13.4 GR1b "the value of literal-1"
      *>   2  the same with OF OMITTED     -- §2023:8.3.2.4.3: an unstressed reserved word is optional, and the
      *>                                      figure underlines ADDRESS and PROGRAM only
      *>   3  identifier-1                 -- §2023:8.4.3.13.3 SR1 (alphanumeric or national), §2023:8.4.3.13.4 GR1a
      *>                                      "the content of the data item referenced by identifier-1"
      *>   4  program-prototype-name-1     -- §2023:8.4.3.13.3 SR3 (declared in the REPOSITORY paragraph)
      *> ⚠ ARM 4 IS THE ONE THAT PINS §2023:8.4.3.13.4 GR2: "For a COBOL program, the address is that of the
      *> outermost program identified by the EXTERNALIZED program-name in its PROGRAM-ID paragraph."  The
      *> prototype is written PB549P and its externalized name is "PB549X", so an implementation that took
      *> the source word instead of the externalized name would not find the program at all.
      *> EXPECTED, derived from those rules and never measured -- four lines, one per CALL through the
      *> pointer, in the order the four arms are written:
      *>   SUB / SUB / SUB / PROTO
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB549P AS "PB549X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       01  NM PIC X(6) VALUE "PB549S".
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM "PB549S"
           CALL PP
           SET PP TO ADDRESS PROGRAM "PB549S"
           CALL PP
           SET PP TO ADDRESS OF PROGRAM NM
           CALL PP
           SET PP TO ADDRESS OF PROGRAM PB549P
           CALL PP
           STOP RUN.
       END PROGRAM PB549M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB549S.
       PROCEDURE DIVISION.
           DISPLAY "SUB"
           GOBACK.
       END PROGRAM PB549S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB549P AS "PB549X".
       PROCEDURE DIVISION.
           DISPLAY "PROTO"
           GOBACK.
       END PROGRAM PB549P.
*>--- test
*> id: l1c23_program_address_outermost
*> rules: [GR-8.4.3.13.4-2, DOC-A.1-217]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.13.4 GR2 — ADDRESS OF PROGRAM names the OUTERMOST program by its EXTERNALIZED name
      *> Rule: "For a COBOL program, the address is that of the outermost program identified by the
      *>   externalized program-name in its PROGRAM-ID paragraph."
      *>   cite.py: OK  §2023:8.4.3.13.4 GR2  (General rules)
      *> Supporting rules:
      *>   §2023:8.4.3.13.4 GR4 "If the runtime system cannot locate the program, the EC-PROGRAM-NOT-FOUND
      *>   exception condition is set to exist and the value of the address-identifier is the predefined
      *>   address NULL."            cite.py: OK  §2023:8.4.3.13.4 GR4  (General rules)
      *>   §2023:8.3.2.2 "For any externalized user-defined words for which the AS phrase is specified, the
      *>   content of the literal specified in that AS phrase is a name that is externalized to the
      *>   operating environment."   cite.py: OK  §2023:8.3.2.2 2)  (User-defined words)
      *>   §2023:8.3.2.2 2) a) (program-address-identifier naming a program) "the program-name is treated as a
      *>   COBOL word that maps to the externalized name of the program"
      *>                             cite.py: OK  §2023:8.3.2.2 2) a)  (User-defined words)
      *> EC-PROGRAM-NOT-FOUND is not enabled (no >>TURN), so a not-located program only yields NULL.
      *> EXPECTED OUTPUT, derived:
      *>   OUTER-S   "L1C23S" names an outermost program (externalized name = its program-name, no AS):
      *>             located, PP is its address, CALL PP runs it.
      *>   NESTED    a direct CALL "L1C23N" from the containing program reaches the contained program,
      *>             so the name is real and in scope here.
      *>   N-NULL    L1C23N is CONTAINED, not outermost; GR2 takes only an outermost program, so no
      *>             program is located and GR4 makes the value NULL.
      *>   EXT-P     "L1C23X" is the externalized name (AS phrase) of outermost L1C23P: located.
      *>   P-NULL    "L1C23P" is the SOURCE word of that program, not its externalized name; no outermost
      *>             program is externalized as L1C23P, so GR4 gives NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM "L1C23S"
           IF PP = NULL
               DISPLAY "S-NULL"
           ELSE
               CALL PP
           END-IF
           CALL "L1C23N"
           SET PP TO ADDRESS OF PROGRAM "L1C23N"
           IF PP = NULL
               DISPLAY "N-NULL"
           ELSE
               CALL PP
           END-IF
           SET PP TO ADDRESS OF PROGRAM "L1C23X"
           IF PP = NULL
               DISPLAY "X-NULL"
           ELSE
               CALL PP
           END-IF
           SET PP TO ADDRESS OF PROGRAM "L1C23P"
           IF PP = NULL
               DISPLAY "P-NULL"
           ELSE
               CALL PP
           END-IF
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23N.
       PROCEDURE DIVISION.
           DISPLAY "NESTED"
           GOBACK.
       END PROGRAM L1C23N.
       END PROGRAM L1C23A.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23S.
       PROCEDURE DIVISION.
           DISPLAY "OUTER-S"
           GOBACK.
       END PROGRAM L1C23S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23P AS "L1C23X".
       PROCEDURE DIVISION.
           DISPLAY "EXT-P"
           GOBACK.
       END PROGRAM L1C23P.
*>--- test
*> id: l1m7-program-address-prototype-signature
*> rules: [GR-8.4.3.13.4-3]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.13.4 GR3 + §2023:14.9.39.3 SR22 — ADDRESS OF PROGRAM program-prototype-name-1 is a
      *> program-pointer restricted to THAT prototype, so SETting it into a pointer restricted to a prototype
      *> of a different signature is refused.
      *> GR3: "When program-prototype-name-1 is specified, the program-address-identifier has the
      *>   characteristics of a program-pointer restricted to program-prototype-name-1."
      *>   cite.py: OK  §2023:8.4.3.13.4 GR3  (General rules)
      *> SR22: "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined
      *>   address NULL or shall reference a program-pointer and the program-prototypes associated with
      *>   identifier-7 and identifier-8 shall have the same signature."   cite.py: OK  §2023:14.9.39.3 SR22
      *> RP is restricted to L1M7PNA (one USING formal, PIC X(2)); the sender is restricted to L1M7PNB (two
      *> USING formals), so the two prototypes' signatures differ (§2023:8.13: "This information about a source
      *> unit, excluding the externalized name of the source unit, is called its signature." — cite.py: OK
      *> §2023:8.13; the information listed there includes the parameters).  Every other rule is met: both prototypes
      *> precede the program and are named in its REPOSITORY (§2023:8.4.3.13.3 SR3), RPT is a TYPEDEF
      *> (§2023:13.18.60.3 SR19).  Expected: COBOL1959 (prototype-pointer-signature, docs/DIAGNOSTICS.md).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PNA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM L1M7PNA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PNB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       01 L-Y PIC X(2).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM L1M7PNB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1M7PNA
           PROGRAM L1M7PNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO L1M7PNA.
       01 RP TYPE RPT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RP TO ADDRESS OF PROGRAM L1M7PNB
           STOP RUN.
       END PROGRAM L1M7PNM.
*>--- test
*> id: l1m7_program_address_prototype_restricted
*> rules: [GR-8.4.3.13.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:8.4.3.13.4 GR3 — ADDRESS OF PROGRAM program-prototype-name-1 has the characteristics of a
      *> program-pointer RESTRICTED to that prototype, so it may be SET into a restricted program-pointer.
      *> GR3: "When program-prototype-name-1 is specified, the program-address-identifier has the
      *>   characteristics of a program-pointer restricted to program-prototype-name-1."
      *>   cite.py: OK  §2023:8.4.3.13.4 GR3  (General rules)
      *> §2023:14.9.39.3 SR22: "If identifier-7 references a restricted program-pointer, identifier-8 shall be the
      *>   predefined address NULL or shall reference a program-pointer and the program-prototypes associated
      *>   with identifier-7 and identifier-8 shall have the same signature."   cite.py: OK  §2023:14.9.39.3 SR22
      *> §2023:13.18.60.3 SR19: a restricted program-pointer is declared only in a TYPEDEF (hence RPT / TYPE RPT).
      *>   cite.py: OK  §2023:13.18.60.3 SR19
      *> §2023:12.3.8.3 SR14: the REPOSITORY PROGRAM name is "the name of a program prototype specified in this
      *>   compilation group" — L1M7PPA, the IS PROTOTYPE unit that opens the group.  cite.py: OK  §2023:12.3.8.3 SR14
      *> §2023:8.4.3.13.4 GR2: "For a COBOL program, the address is that of the outermost program identified by the
      *>   externalized program-name in its PROGRAM-ID paragraph."  cite.py: OK  §2023:8.4.3.13.4 GR2
      *>   The prototype's externalized name is "L1M7PPA"; the only program DEFINITION with that externalized
      *>   name is L1M7PPD AS "L1M7PPA", whose LINKAGE/USING matches the prototype's (same signature).
      *> EXPECTED OUTPUT, derived line by line:
      *>   RP-NULL   RP is set to the predefined NULL (SR22's first alternative) and compares equal to NULL.
      *>   RP-SET    GR3 makes the sender restricted to L1M7PPA — the very prototype RP is restricted to — so
      *>             SR22 is met and §2023:14.9.39.4 GR16 stores the address: RP is no longer NULL.
      *>   PA OK     CALL through RP activates the program GR2 identifies (L1M7PPD), which displays "PA " and
      *>             its argument X1 ("OK").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PPA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM L1M7PPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1M7PPA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO L1M7PPA.
       01 RP TYPE RPT.
       01 X1 PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-P.
           SET RP TO NULL
           IF RP = NULL
               DISPLAY "RP-NULL"
           ELSE
               DISPLAY "RP-NOTNULL"
           END-IF
           SET RP TO ADDRESS OF PROGRAM L1M7PPA
           IF RP NOT = NULL
               DISPLAY "RP-SET"
           ELSE
               DISPLAY "RP-UNSET"
           END-IF
           CALL RP USING X1
           STOP RUN.
       END PROGRAM L1M7PPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PPD AS "L1M7PPA".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       P-MAIN.
           DISPLAY "PA " L-X
           GOBACK.
       END PROGRAM L1M7PPD.
*>--- test
*> id: pb1453_program_address_operand_not_found
*> rules: [GR-8.4.3.13.4-4]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1453 - an ADDRESS OF PROGRAM operand raises the fatal
      *> EC-PROGRAM-NOT-FOUND wherever the operand is written: in a
      *> relation condition (IF, EVALUATE WHEN, PERFORM UNTIL) and as an
      *> INVOKE argument, not only on SET and CALL. (The unhandled arms -
      *> abnormal run-unit termination - are asserted with their exit
      *> codes by FatalRaiseSelectionTests; a corpus golden must exit 0.)
      *>
      *> THE RULES.
      *> §2023:8.4.3.13.4 GR4: "If the runtime system cannot locate the
      *>   program, the EC-PROGRAM-NOT-FOUND exception condition is set
      *>   to exist and the value of the address-identifier is the
      *>   predefined address NULL."
      *>   OK  §2023:8.4.3.13.4 GR4  (General rules)
      *> §2023:14.6.13.1.1: "when the general rules for a statement indicate
      *>   that a specific exception condition exists, it is raised only
      *>   if checking for that exception condition is enabled." The
      *>   raise belongs to the DETECTION inside the statement, so the
      *>   statement kind does not matter.
      *>   OK  §2023:14.6.13.1.1  (General)
      *> §2023:14.6.13.1.3 GR5: with checking enabled and an applicable USE
      *>   statement "the associated declarative is executed"; NOTE 1 (after 4))
      *>   "The user is able to continue by using a RESUME statement".
      *>   OK  §2023:14.6.13.1.3 GR5  (Fatal exception conditions)
      *> §2023:14.9.33.4 GR2 a) 1. and 3.: NEXT STATEMENT transfers to an
      *>   implicit CONTINUE that "immediately follows the end of the
      *>   statement that was executing"; "the applicable statement is
      *>   the one in which the exception condition was raised", and for
      *>   a contained statement "the lowest level statement, not the
      *>   containing statement"; NOTE 1: a condition raised while
      *>   evaluating the condition of an IF resumes "after the END-IF".
      *>   OK  §2023:14.9.33.4 GR2a  (General rules)
      *>
      *> DERIVATION.
      *> CTRL-IF NOT-NULL -- PB1453A is a program of this run unit, so
      *>   ADDRESS OF PROGRAM locates it: no condition, the IF takes its
      *>   ELSE (GR4 gives a located program an address, not NULL).
      *> NF-HANDLED (1) then NO "REL-1" line -- PB1453Z is not in the
      *>   run unit: GR4 raises the condition while the IF's condition
      *>   is evaluated, the declarative runs (5)), RESUME AT NEXT
      *>   STATEMENT continues after END-IF, so neither arm of the IF
      *>   executes.
      *> EC1=EC-PROGRAM-NOT-FOUND -- the last exception status.
      *> NF-HANDLED (2), no "REL-2" -- the same through the
      *>   identifier form (GR1a: the program named by the content of
      *>   WS-NAME, "PB1453Y"), written as NOT = NULL.
      *> NF-HANDLED (3), no "EV" line -- an EVALUATE WHEN condition:
      *>   the applicable statement is the EVALUATE, resumed after
      *>   END-EVALUATE.
      *> NF-HANDLED (4), no "LOOP" line -- a PERFORM UNTIL condition,
      *>   resumed after END-PERFORM.
      *> INV-FOUND PROG -- an INVOKE argument that locates its program
      *>   passes a non-NULL program-pointer (the method answers PROG).
      *> NF-HANDLED (5) and INV-MISS NONE -- the failed argument raises
      *>   during the INVOKE: the declarative runs and RESUME AT NEXT
      *>   STATEMENT abandons the INVOKE, so the method never runs and
      *>   WS-R keeps the NONE it was given.
      *> EC2=EC-PROGRAM-NOT-FOUND -- the condition was set again.
       >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1453A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1453K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(7) VALUE "PB1453Y".
       01 WS-R PIC X(4) VALUE "NONE".
       01 WS-O USAGE OBJECT REFERENCE PB1453K.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
       D-NF-P.
           DISPLAY "NF-HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           IF ADDRESS OF PROGRAM "PB1453A" = NULL
               DISPLAY "CTRL-IF NULL"
           ELSE
               DISPLAY "CTRL-IF NOT-NULL"
           END-IF
           IF ADDRESS OF PROGRAM "PB1453Z" = NULL
               DISPLAY "REL-1 EQ"
           ELSE
               DISPLAY "REL-1 NE"
           END-IF
           DISPLAY "EC1=" FUNCTION EXCEPTION-STATUS
           IF ADDRESS OF PROGRAM WS-NAME NOT = NULL
               DISPLAY "REL-2 NE"
           ELSE
               DISPLAY "REL-2 EQ"
           END-IF
           EVALUATE TRUE
               WHEN ADDRESS OF PROGRAM "PB1453Z" = NULL
                   DISPLAY "EV EQ"
               WHEN OTHER
                   DISPLAY "EV OTHER"
           END-EVALUATE
           PERFORM UNTIL ADDRESS OF PROGRAM "PB1453Z" = NULL
               DISPLAY "LOOP"
           END-PERFORM
           INVOKE PB1453K "NEW" RETURNING WS-O
           INVOKE WS-O "WHICH" USING ADDRESS OF PROGRAM "PB1453A"
               RETURNING WS-R
           DISPLAY "INV-FOUND " WS-R
           MOVE "NONE" TO WS-R
           INVOKE WS-O "WHICH" USING ADDRESS OF PROGRAM "PB1453Z"
               RETURNING WS-R
           DISPLAY "INV-MISS " WS-R
           DISPLAY "EC2=" FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END PROGRAM PB1453A.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1453K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHICH.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LPP USAGE PROGRAM-POINTER.
       01 LR PIC X(4).
       PROCEDURE DIVISION USING LPP RETURNING LR.
           IF LPP = NULL MOVE "NULL" TO LR ELSE MOVE "PROG" TO LR.
           GOBACK.
       END METHOD WHICH.
       END OBJECT.
       END CLASS PB1453K.
*>--- test
*> id: pb239_call_address_identifier
*> rules: [GR-8.4.3.13.4-4, SR-14.9.4.3-3, SR-14.9.4.3-4, FMT-14.9.4.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB239 - an ADDRESS-IDENTIFIER as a CALL argument. ISO
      *> 14.9.4.3 SR3: "Identifier-2 shall reference an address-identifier
      *> or a data item defined in the file, working-storage, local-storage,
      *> or linkage section"; SR4: "... or if identifier-2 is an
      *> address-identifier, identifier-2 is a sending operand". The
      *> address-identifier is 8.4.3.1.2 identifier Format 9: the 8.4.3.11
      *> data arm (ADDRESS OF identifier-1) and the 8.4.3.13 program arm.
      *> Before PB239 every CALL below was a COBOL0001 parse error.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULES:
      *>  1. ADDRESS OF R, BY REFERENCE implied (14.9.4.4 GR5). 8.4.3.11.4
      *>     GR1: the pointer "contains the address of identifier-1", so the
      *>     callee's BASED LR (14.9.39.4 GR13) sees R - LR=HEL - and its
      *>     MOVE lands in R: R=XYZLO. Its SET P TO NULL changes nothing
      *>     the caller can see (SR4/SR5: a sending operand; Annex
      *>     D.6.5.6.4 "it will never be updated even when passed by
      *>     reference") - the second call proves it: it reaches R again.
      *>  2. BY CONTENT ADDRESS OF E(2): the address OF THE OCCURRENCE
      *>     (8.4.3.11.4 GR1) - LR=BBB, then T=AAAXYZCCC.
      *>  3. BY VALUE ADDRESS OF R to a BY VALUE pointer formal (14.9.4.3
      *>     SR22 admits class pointer; Format 2 via the program prototype):
      *>     LV=XYZLO, then R=VVVVV.
      *>  4. ADDRESS OF PROGRAM "PB239TG": 8.4.3.13.4 GR1b - the callee's
      *>     program-pointer activates PB239TG: TARGET CALLED. A program
      *>     that cannot be located is GR4's predefined address NULL (EC
      *>     checking is not enabled, so nothing is raised): Q=NULL.
      *>  5. THE EVIDENCE HALF: a BY CONTENT data item. 14.2.3 GR9 - the
      *>     formal is a record "allocated by the activating runtime
      *>     element" into which the argument is moved, so the callee's
      *>     ADD 10 reaches that record and never N: N=005.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239VL IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE V.
       END PROGRAM PB239VL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB239VL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(5) VALUE "HELLO".
       01 T.
          05 E PIC X(3) OCCURS 3.
       01 N PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AAABBBCCC" TO T
           CALL "PB239SB" USING ADDRESS OF R
           DISPLAY "R=" R
           CALL "PB239SB" USING BY REFERENCE ADDRESS R
           DISPLAY "R=" R
           CALL "PB239SB" USING BY CONTENT ADDRESS OF E(2)
           DISPLAY "T=" T
           CALL PB239VL USING BY VALUE ADDRESS OF R
           DISPLAY "R=" R
           CALL "PB239PP" USING ADDRESS OF PROGRAM "PB239TG"
           CALL "PB239PP" USING BY CONTENT ADDRESS OF PROGRAM "PB239NO"
           CALL "PB239AD" USING BY CONTENT N
           DISPLAY "N=" N
           STOP RUN.
       END PROGRAM PB239MN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239SB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE POINTER.
       01 LR PIC X(3) BASED.
       PROCEDURE DIVISION USING P.
       MAIN.
           SET ADDRESS OF LR TO P
           DISPLAY "LR=" LR
           MOVE "XYZ" TO LR
           SET P TO NULL
           EXIT PROGRAM.
       END PROGRAM PB239SB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239VL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V USAGE POINTER.
       01 LV PIC X(5) BASED.
       PROCEDURE DIVISION USING BY VALUE V.
       MAIN.
           SET ADDRESS OF LV TO V
           DISPLAY "LV=" LV
           MOVE "VVVVV" TO LV
           EXIT PROGRAM.
       END PROGRAM PB239VL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239PP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING Q.
       MAIN.
           IF Q = NULL
               DISPLAY "Q=NULL"
           ELSE
               CALL Q
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB239PP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239TG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "TARGET CALLED"
           EXIT PROGRAM.
       END PROGRAM PB239TG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239AD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC 9(3).
       PROCEDURE DIVISION USING F.
       MAIN.
           ADD 10 TO F
           EXIT PROGRAM.
       END PROGRAM PB239AD.
*>--- test
*> id: pb239_call_program_address_not_found
*> rules: [GR-8.4.3.13.4-4, SR-14.9.4.3-4]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB239 - a PROGRAM-ADDRESS-IDENTIFIER argument that cannot
      *> be located, with EC-PROGRAM-NOT-FOUND checking ENABLED. 8.4.3.13.4
      *> GR4: "the EC-PROGRAM-NOT-FOUND exception condition is set to exist".
      *> 14.9.4.4 GR3a: identifier-2 is "evaluated ... at the beginning of
      *> the execution of the CALL statement. If an exception condition
      *> exists, no program is called and execution proceeds as specified
      *> in General rule 3h" - and GR3h item 1 runs ON EXCEPTION for an
      *> EC-PROGRAM condition. So PB239PQ is never activated (no "CALLED"
      *> line) and the phrase runs: EXC. The located spelling of the same
      *> statement calls normally and takes NOT ON EXCEPTION (GR3i).
       >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239NF.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB239PQ" USING ADDRESS OF PROGRAM "PB239ZZ"
               ON EXCEPTION DISPLAY "EXC"
               NOT ON EXCEPTION DISPLAY "NOEXC"
           END-CALL
           CALL "PB239PQ" USING ADDRESS OF PROGRAM "PB239NF"
               ON EXCEPTION DISPLAY "EXC"
               NOT ON EXCEPTION DISPLAY "NOEXC"
           END-CALL
           STOP RUN.
       END PROGRAM PB239NF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239PQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING Q.
       MAIN.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM PB239PQ.
*>--- test
*> id: pb1452-program-address-alphabetic-operand
*> rules: [SR-8.4.3.13.3-1]
*> portable: unverified
*>---
*> kb/Work PB5615: at --std 2002 §2002:8.5.2.1 lets an alphabetic item stand wherever an elementary alphanumeric one is permitted as an operand, so this source is refused at 2014 and 2023 only (the 2002 twins are the pb5615-* cases).
      *> kb/Work PB1452 — the negative twin of 2002/pb1452_program_address_identifier_operands. §2023:8.4.3.13.3 SR1
      *> "Identifier-1 shall be of category alphanumeric or national": a PIC A item is category ALPHABETIC (§2023:8.5.2.1
      *> Table 2 lists alphabetic as its own category), outside SR1's list, though the storage model folds it into
      *> alphanumeric. The raw category test accepted it and located the program named by its content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1452N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 AB PIC A(8) VALUE "PBNEGSUB".
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM AB
           STOP RUN.
       END PROGRAM PB1452N1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBNEGSUB.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PBNEGSUB.
*>--- test
*> id: pb850-set-program-address-alphanumeric-edited
*> rules: [SR-8.4.3.13.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 8.4.3.13.3 SR1 (the program-address-identifier): "Identifier-1 shall be of category
*> alphanumeric or national." AE (PIC XXXBXX) is category ALPHANUMERIC-EDITED (8.5.2.4), a category of
*> its own in 8.5.2.1 Table 2, so it cannot name the program. A REFERENCE-MODIFIED view of it would be
*> legal: 8.4.3.3.4 GR6 a) makes that view category alphanumeric (the positive golden
*> pb850_edited_category_screens). The screen read the category alone and accepted it (kb/Work PB850).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850SPAE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
01 AE PIC XXXBXX VALUE "PB8 50".
PROCEDURE DIVISION.
MAIN.
    SET PP TO ADDRESS OF PROGRAM AE
    STOP RUN.
END PROGRAM PB850SPAE.
*>--- test
*> id: pb850_edited_refmod_program_name
*> rules: [SR-8.4.3.13.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.4.3.13.3 SR1: the program-address-identifier's
      *> "Identifier-1 shall be of category alphanumeric or national." An
      *> alphanumeric-edited item is neither (8.5.2.1 Table 2; the negative
      *> golden pb850-set-program-address-alphanumeric-edited), but a
      *> REFERENCE-MODIFIED view of it is: 8.4.3.3.4 GR6 a) "the category
      *> alphanumeric-edited is considered class and category alphanumeric".
      *> This golden pins that the tightened category screen (kb/Work PB850)
      *> still admits the view, and that the view names the program: AE holds
      *> "PB850SUB X" through its insertion B, AE(1:8) is "PB850SUB", and
      *> 8.4.3.13.4 GR2 takes the outermost program of that name, so the CALL
      *> through the pointer reaches PB850SUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB850RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 AE PIC X(8)BX.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PB850SUBX" TO AE
           DISPLAY "[" AE "]"
           SET PP TO ADDRESS OF PROGRAM AE(1:8)
           CALL PP
           DISPLAY "BACK"
           GOBACK.
       END PROGRAM PB850RM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB850SUB.
       PROCEDURE DIVISION.
       MAIN-SUB.
           DISPLAY "IN PB850SUB"
           GOBACK.
       END PROGRAM PB850SUB.
*>--- test
*> id: pb1452_program_address_identifier_operands
*> rules: [SR-8.4.3.13.3-1, FMT-8.4.3.13.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1452 — ISO/IEC 1989:2023 §2023:8.4.3.13.2's program-address-identifier,
      *>     ADDRESS OF PROGRAM { identifier-1 | literal-1 | program-prototype-name-1 },
      *> and §2023:8.4.3.13.3 SR1 "Identifier-1 shall be of category alphanumeric or national". Two defects, one operand:
      *>  (a) the category screen read the item's own PICTURE category — null for a GROUP — so an alphanumeric or national
      *>      GROUP item, and a reference-modified slice of one, was refused as "category (none)". §2023:8.5.2.1: "an
      *>      alphanumeric group item has class and category alphanumeric" (a national group item: national), and
      *>      §2023:8.4.3.3.4 GR6 gives a reference-modified item "the same class, category, and usage" as identifier-1.
      *>  (b) the grammar wrote identifier-1 as a data reference only. §2023:8.4.3.1.3 SR1: "whenever the format for an
      *>      identifier allows another identifier to be specified, that other identifier may be any of the formats for
      *>      an identifier", so a function-identifier of category alphanumeric (§2023:8.4.3.2.1: it references the data item
      *>      that results from the function) is identifier-1 — a parse error before.
      *> §2023:8.4.3.13.4 GR1a: the program is the one named by "the content of the data item referenced by identifier-1".
      *> Every spelling below names PB1452SUB, so every activation displays IN-SUB. EXPECTED OUTPUT, line by line:
      *>   1=GROUP   GRP is G1 "PB1" + G2 "452SUB" -> "PB1452SUB"                                           IN-SUB
      *>   2=NATGRP  NG is a GROUP-USAGE NATIONAL group, N(3) "PB1" + N(6) "452SUB" (§2023:13.18.29.4 GR2)        IN-SUB
      *>   3=REFMOD  NAMES holds two PIC X(9) occurrences; NAMES(10:9) is the second, a slice of a GROUP     IN-SUB
      *>   4=UPPER   FUNCTION UPPER-CASE(LOW) over the data item LOW = "pb1452sub" (run time) is "PB1452SUB"                  IN-SUB
      *>   5=FOLD    FUNCTION UPPER-CASE("pb1452sub") is "PB1452SUB"                                          IN-SUB
      *>   6=ARG     the SAME identifier is a CALL argument (§2023:14.9.4.3; identifier Format 9, §2023:8.4.3.1.2): the
      *>             callee's program-pointer formal holds the address, and CALLing it activates PB1452SUB    IN-SUB
      *>   REL-EQ    the identifier as a relation operand (§2023:8.8.4.2.2): the address equals PP's, which holds
      *>             the same program's address                                                                 REL-EQ
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1452M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 GRP.
          05 G1 PIC X(3) VALUE "PB1".
          05 G2 PIC X(6) VALUE "452SUB".
       01 NG GROUP-USAGE NATIONAL.
          05 N1 PIC N(3) VALUE N"PB1".
          05 N2 PIC N(6) VALUE N"452SUB".
       01 NAMES.
          05 NM PIC X(9) OCCURS 2 VALUE "PB1452SUB".
       01 LOW PIC X(9) VALUE "pb1452sub".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1=GROUP"
           SET PP TO ADDRESS OF PROGRAM GRP
           CALL PP
           DISPLAY "2=NATGRP"
           SET PP TO ADDRESS OF PROGRAM NG
           CALL PP
           DISPLAY "3=REFMOD"
           SET PP TO ADDRESS OF PROGRAM NAMES(10:9)
           CALL PP
           DISPLAY "4=UPPER"
           SET PP TO ADDRESS OF PROGRAM FUNCTION UPPER-CASE(LOW)
           CALL PP
           DISPLAY "5=FOLD"
           SET PP TO ADDRESS OF PROGRAM FUNCTION UPPER-CASE("pb1452sub")
           CALL PP
           DISPLAY "6=ARG"
           CALL "PB1452TK"
               USING ADDRESS OF PROGRAM FUNCTION UPPER-CASE(LOW)
           SET PP TO ADDRESS OF PROGRAM "PB1452SUB"
           IF PP = ADDRESS OF PROGRAM FUNCTION UPPER-CASE(LOW)
               DISPLAY "REL-EQ"
           ELSE
               DISPLAY "REL-NE"
           END-IF
           GOBACK.
       END PROGRAM PB1452M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1452TK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING LK-PP.
           CALL LK-PP
           GOBACK.
       END PROGRAM PB1452TK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1452SUB.
       PROCEDURE DIVISION.
           DISPLAY "IN-SUB"
           GOBACK.
       END PROGRAM PB1452SUB.
*>--- test
*> id: pb549-program-address-operand-shape
*> rules: [SR-8.4.3.13.3-1, GR-13.18.60.4-24]
*> portable: unverified
*>---
      *> kb/Work PB549 — §2023:8.4.3.13.3 syntax rule 1: "Identifier-1 shall be of category alphanumeric or
      *> national." The braced operand list of a program-address-identifier is three alternatives with three
      *> rules over them (SR1 identifier-1, SR2 "Literal-1 shall be an alphanumeric or national literal whose
      *> length is not zero", SR3 "Program-prototype-name-1 shall be a program prototype specified in the
      *> REPOSITORY paragraph"), and the grammar cannot tell identifier-1 from program-prototype-name-1 — both
      *> are a bare word — so all three are screened at BIND, by name, on COBOL2157. NN is a PIC 9 item:
      *> it is neither a prototype declared in the REPOSITORY paragraph nor an alphanumeric or national
      *> identifier, and §2023:8.4.3.13.4 GR1a routes its CONTENT through §2023:8.3.2.2 as a program-name, which a
      *> numeric item cannot supply.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB549OPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       01  NN PIC 9(4) VALUE 12.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM NN
           STOP RUN.
