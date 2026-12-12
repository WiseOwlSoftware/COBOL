*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2499-set-mnemonic-qualified
*> rules: [FMT-14.9.39.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.39.2 Format 3: SET { mnemonic-name-1 } ... TO { ON | OFF }. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYSW written with a qualifier is no SET statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The grammar spelled each receiver as a dataReference and the binder read only the word, so the
      *> suffix compiled clean and vanished; each receiver is now a word and the suffix a named syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499SQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS MYSW ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           SET MYSW OF WS-G TO ON.
           STOP RUN.
*>--- test
*> id: pb2499-set-mnemonic-refmod
*> rules: [FMT-14.9.39.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.39.2 Format 3: SET { mnemonic-name-1 } ... TO { ON | OFF }. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYSW written with a reference modification is no SET statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The grammar spelled each receiver as a dataReference and the binder read only the word, so the
      *> suffix compiled clean and vanished; each receiver is now a word and the suffix a named syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499SR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS MYSW ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           SET MYSW (1:1) TO ON.
           STOP RUN.
*>--- test
*> id: pb2499-set-mnemonic-subscript
*> rules: [FMT-14.9.39.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.39.2 Format 3: SET { mnemonic-name-1 } ... TO { ON | OFF }. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYSW written with a subscript is no SET statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The grammar spelled each receiver as a dataReference and the binder read only the word, so the
      *> suffix compiled clean and vanished; each receiver is now a word and the suffix a named syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499SS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS MYSW ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           SET MYSW (1) TO ON.
           STOP RUN.
*>--- test
*> id: pb4209-set-up-by-zero-integer-receiver
*> rules: [FMT-14.9.39.2]
*> portable: unverified
*>---
      *> ISO 14.9.39.2 prints no SET general format whose UP BY / DOWN BY receiving
      *> operand is an integer data item: Format 2's receiver is index-name-3
      *> (GR4 "For each occurrence of index-name-3"), Format 10's a data-pointer
      *> and Format 14's a CAPACITY register. The COBOL2112 refusal quotes the
      *> amount AS THE PROGRAMMER WROTE IT (kb/Work PB4209): the token rewriter
      *> gives a bare ZERO the text "0", and the message used to print
      *> UP/DOWN BY 0. Fails if the message spells the rewritten token.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4209B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET WS-N UP BY ZERO
           DISPLAY WS-N
           STOP RUN.
*>--- test
*> id: pb4267-set-receivers-quoted-as-written
*> rules: [FMT-14.9.39.2]
*> portable: unverified
*>---
*> kb/Work PB4267 - ISO 14.9.39.2: no SET general format admits a receiving list of an alphanumeric item and an integer
*> item with UP BY, so the statement is refused (COBOL2112), and the diagnostic quotes each receiver as the program
*> wrote it, qualifiers and spaces included: 'A OF G' 'N OF G'. Fails if the statement is accepted, or a receiver is
*> quoted glued ('AOFG').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4267S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X.
          05 N PIC 9.
       PROCEDURE DIVISION.
           SET A OF G N OF G UP BY 1
           STOP RUN.
*>--- test
*> id: pb450-set-address-second-operand-below-2002
*> rules: [FMT-14.9.39.2]
*> portable: unverified
*>---
*> kb/Work PB450 - the COBOL-2002 introduction gate on SET Format 7, asked at the position an arity-one
*> production could not reach. ISO 14.9.39.2 Format 7 repeats the whole
*> `{ ADDRESS OF data-name-1 | identifier-5 }` brace, so the ADDRESS phrase here is written in the SECOND
*> receiving operand and the first is a plain identifier-5. The gate is a parse-tree override on the WHOLE
*> setAddressStatement rule (VersionConformancePass.ParseArm.VisitSetAddressStatement), so it fires wherever
*> in the receiving list the ADDRESS phrase stands.
*> !! THE PROGRAM CARRIES EXACTLY ONE setAddressStatement, AND IT IS THE MIXED ONE, ON PURPOSE. A companion
*> `SET P1 TO ADDRESS OF REC-A` would draw the SAME COBOL0900 from a shape the OLD grammar could express,
*> so this case would stay green even if the mixed receiving list regressed to COBOL0001 - which is exactly
*> what it was before kb/Work PB450 half 2 (measured: `SET ADDRESS OF B1 P1 TO P2` was
*> `error COBOL0001: unexpected 'P1'`) (feedback_green_gates_arent_evidence).
*> Format 7's COBOL-2002 date is constructs.json SetAddress2002 / usage-pointer-2002 - the data-pointer
*> family's edition.
*> 85 ONLY: at 2002 and above this is conforming source - the positive is
*> conformance-suite/cases/14.9.39-SET/pb450_set_format7_receiving_list.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB450F7.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P1 USAGE POINTER.
01 P2 USAGE POINTER.
01 B1 BASED.
   05 B1A PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    SET P2 ADDRESS OF B1 TO P1.
    DISPLAY "UNREACHED".
    STOP RUN.
*>--- test
*> id: pb6119-set-index-no-sending-operand
*> rules: [FMT-14.9.39.2, 1985-FMT-VI.6.23.2]
*> portable: unverified
*>---
*> kb/Work PB6119. §2023:14.9.39.2 Format 1 prints 'SET { index-name-1 | identifier-1 } ... TO { arithmetic-expression-1 | index-name-2 | identifier-2 }' with the
*> sending operand required (§1985:VI.6.23.2 the same). This SET ends at the separator period right after TO. The operand that is due may
*> open with a '(' (arithmetic-expression-1), and the bare COBOL0001 came from reading that '(' as a sign that an element before the period
*> was complete. WHAT THIS PINS: the refusal names the SET statement and the operand it still needs (COBOL5506, 'ends the SET
*> statement where an operand is still due'), not the bare COBOL0001 "cannot parse construct near '.'". The case fails if the bare error returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6119S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET I TO.
           STOP RUN.
*>--- test
*> id: pb935-set-entry-restricted-identifier-list
*> rules: [GR-13.18.60.4-25, SR-14.9.39.3-22]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 GR25 over the vendor SET … TO ENTRY spelling, identifier operand and a receiving LIST
      *> (kb/Work PB935). "A restricted program-pointer shall contain only the predefined address NULL or the address
      *> of a program with the same signature as that identified by the specified program-prototype-name."
      *> cite.py: OK  §2023:13.18.60.4 GR25  (General rules)
      *> The ENTRY operand NM is an identifier whose content names the program (a value), so the sender is an
      *> unrestricted program-address however it is spelled. UPP is unrestricted and is written FIRST; RP is
      *> restricted to PB935Y and is the SECOND receiver of the list, so the verdict is asked of every receiver
      *> and never of a representative one (the SR22 reading of kb/Work PB3224, which this form shares). Refused
      *> COBOL1959 (prototype-pointer-signature) at every edition that has the program-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB935Y IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB935Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB935N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB935Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB935Y.
       01 RP TYPE RPT.
       01 UPP USAGE PROGRAM-POINTER.
       01 NM PIC X(8) VALUE "PB935Y".
       PROCEDURE DIVISION.
       MAIN-P.
           SET UPP RP TO ENTRY NM
           STOP RUN.
       END PROGRAM PB935N2.
*>--- test
*> id: pb935-set-entry-restricted-literal
*> rules: [GR-13.18.60.4-25, SR-14.9.39.3-22]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 GR25 over the vendor SET … TO ENTRY spelling (kb/Work PB935).
      *>   "If program-prototype-name-1 is specified, this data item is a restricted program-pointer. A restricted
      *>   program-pointer shall contain only the predefined address NULL or the address of a program with the same
      *>   signature as that identified by the specified program-prototype-name."
      *>   cite.py: OK  §2023:13.18.60.4 GR25  (General rules)
      *> The obligation is on the ITEM, whichever statement loads it. PP is restricted to PB935X (RPT is a TYPEDEF,
      *> §2023:13.18.60.3 SR19) and the ENTRY operand is a literal, which names a program by VALUE: its sender is an
      *> unrestricted program-address, associated with no program-prototype, exactly the literal-1 arm of
      *> ADDRESS OF PROGRAM that §2023:14.9.39.3 SR22 refuses for a restricted receiver (§2023:8.4.3.13.4 GR3 gives only the
      *> program-prototype-name-1 arm a restriction). Both prototypes precede the program and are named in its
      *> REPOSITORY. The conforming spelling is SET PP TO ADDRESS OF PROGRAM PB935X, the positive golden
      *> 13.18.60-USAGE/pb817_restricted_program_pointer. Refused COBOL1959 (prototype-pointer-signature) at
      *> every edition that has the program-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB935X IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB935X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB935N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB935X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB935X.
       01 PP TYPE RPT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ENTRY "PB935X"
           STOP RUN.
       END PROGRAM PB935N1.
*>--- test
*> id: pb459_set_index_amount_guards
*> rules: [GR-14.9.39.4-1, GR-14.9.39.4-2, GR-14.9.39.4-3, GR-14.9.39.4-4, DOC-A.1-128]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB459 - the SET-family AMOUNT guards with exception CHECKING OFF (the default): the standard
      *> states the LENIENT outcome outright, so the answer does not depend on the EC model at all.
      *>
      *> ISO 14.9.39.4 GR2 a) 1. a - "If the value of arithmetic-expression-1 does not result in an integer, and
      *>   - the EC-BOUND-SUBSCRIPT exception condition is set to exist, and
      *>   - the execution of the SET statement is unsuccessful and
      *>   - the content of the receiving operand is unchanged."
      *> ISO 14.9.39.4 GR3 - the same three consequents for Format 2's arithmetic-expression-2.
      *> ISO 14.9.39.4 GR4 a) - if the incremented/decremented occurrence number "is outside the limit specified
      *>   in General rule 2 of 13.18.38, OCCURS clause", EC-RANGE-INDEX, unsuccessful, receiving operand
      *>   unchanged.
      *> ISO 13.18.38.4 GR2 - that limit is the IMPLEMENTOR's index range. WiseOwl COBOL's index cell is a signed
      *>   64-bit occurrence number (docs/CONFORMANCE.md 7, DOC-A.1-128), so the range is
      *>   -9223372036854775808 .. +9223372036854775807.
      *>
      *> With checking OFF the condition is not set to exist, but the other two consequents are not conditional
      *> on checking - they are what the SET statement DOES - so every line below is derived from the rule text
      *> alone. Before PB459 each of these emitted a bare (long) narrowing of the amount: the fraction was
      *> truncated away before any test could see it and the 64-bit boundary was a silent wrap.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> UPBY-FRAC   SET IX TO 2, then UP BY 1.5. GR3: 1.5 is not an integer, so the SET is unsuccessful and IX
      *>             is unchanged => +0000000000000000002. (The pre-PB459 answer was 3 - the truncated 1.)
      *> TO-FRAC     SET IX TO 1.5 on that same IX. GR2 a) 1. a: unsuccessful, IX unchanged => still 2.
      *> UPBY-2P0    SET IX TO 2, then UP BY 2.0. The test is on the VALUE, not on the SCALE: 2.0 IS an integer,
      *>             so GR4 b) applies and IX refers to occurrence 4 => +0000000000000000004.
      *> OVERFLOW    SET IX TO 1, UP BY 9223372036854775800 (result 9223372036854775801 - inside the range, so
      *>             GR4 b), taken), then UP BY 100. That result, 9223372036854775901, is outside the
      *>             implementor range, so GR4 a): unsuccessful, IX unchanged => +9223372036854775801.
      *>             (The pre-PB459 answer wrapped to a NEGATIVE occurrence number and the program carried on.)
      *> NEGOCC      SET IX TO -3. GR2 a) 1. c sets the index "to a value causing it to refer to the table
      *>             element that would correspond in occurrence number to that expression, EVEN IF THAT
      *>             OCCURRENCE IS NOT A VALID OCCURRENCE WITHIN THIS TABLE", and -3 is inside the implementor
      *>             range, so this is LEGAL and must not raise => -0000000000000000003. This line is the
      *>             control that keeps the new guard from becoming a table-bounds test.
      *>
      *>   UPBY-FRAC=+0000000000000000002
      *>   TO-FRAC=+0000000000000000002
      *>   UPBY-2P0=+0000000000000000004
      *>   OVERFLOW=+9223372036854775801
      *>   NEGOCC=-0000000000000000003
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB459SETIXG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9(2) OCCURS 5 TIMES INDEXED BY IX.
       01 FRAC PIC 9V9 VALUE 1.5.
       01 N PIC S9(19) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2
           SET IX UP BY FRAC
           SET N TO IX
           DISPLAY "UPBY-FRAC=" N
           SET IX TO FRAC
           SET N TO IX
           DISPLAY "TO-FRAC=" N
           SET IX TO 2
           SET IX UP BY 2.0
           SET N TO IX
           DISPLAY "UPBY-2P0=" N
           SET IX TO 1
           SET IX UP BY 9223372036854775800
           SET IX UP BY 100
           SET N TO IX
           DISPLAY "OVERFLOW=" N
           SET IX TO -3
           SET N TO IX
           DISPLAY "NEGOCC=" N
           GOBACK.
END PROGRAM PB459SETIXG.
*>--- test
*> id: pb460_set_program_pointer_effect
*> rules: [GR-14.9.39.4-17, DOC-A.1-175, DOC-A.1-217]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB460 - the WITNESS for docs/CONFORMANCE.md DOC-A.1-175, Annex A.1 item 175 "SET statement
      *> (effect of SET on program whose address is being stored in a program-pointer). This item is
      *> required. This item shall be documented in the implementor's user documentation."
      *> (python scripts/spec/cite.py --check A.1 "SET statement (effect of SET on program whose address
      *> is being stored in a program-pointer)" -> OK A.1 175)), over ISO 14.9.39.4 GR17: "The effect of the
      *> SET statement on the program whose address is being stored in the program-pointer is
      *> implementor-defined." (cite.py --check 14.9.39.4 -> OK 17)).
      *> THE DETERMINATION BEING WITNESSED: NONE - storing a program's address neither activates, loads,
      *> cancels nor re-initializes the program. The observation that distinguishes "none" from "places the
      *> program in its initial state": PB460SUB counts its own activations in WORKING-STORAGE, which
      *> 8.6.4 keeps in its last-used state ("the content of the data item ... is that of the last time
      *> it was modified") between CALLs of a non-INITIAL program.
      *>  . CALL "PB460SUB" -> the first activation: COUNT=1.
      *>  . SET PP-1 TO ENTRY "PB460SUB" / SET PP-2 TO PP-1 / SET PP-3 TO ENTRY "PB460SUB" - three SETs
      *>    storing its address; none may touch it, so CALL PP-2 -> COUNT=2 (not 1, which a SET that
      *>    re-initialized the program would give).
      *>  . SET PP-4 TO ENTRY "PB460NEVER" names a program never called; the SET does not activate it
      *>    (it would DISPLAY "NEVER-RAN" if it did); PP-4 is not NULL - the program was located - so PP4-SET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB460PPMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP-1 USAGE PROGRAM-POINTER.
       01 PP-2 USAGE PROGRAM-POINTER.
       01 PP-3 USAGE PROGRAM-POINTER.
       01 PP-4 USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB460SUB"
           SET PP-1 TO ENTRY "PB460SUB"
           SET PP-2 TO PP-1
           SET PP-3 TO ENTRY "PB460SUB"
           SET PP-4 TO ENTRY "PB460NEVER"
           IF PP-4 NOT = NULL DISPLAY "PP4-SET" END-IF
           CALL PP-2
           GOBACK.
       END PROGRAM PB460PPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB460SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO WS-COUNT
           DISPLAY "COUNT=" WS-COUNT
           GOBACK.
       END PROGRAM PB460SUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB460NEVER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NEVER-RAN"
           GOBACK.
       END PROGRAM PB460NEVER.
*>--- test
*> id: pb465-set-pointer-up-by-at-85
*> rules: [GR-14.9.39.4-19]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.39 Format 10 - SET {identifier-9}... {UP|DOWN} BY arithmetic-expression-3 - is a
*> COBOL-2002 introduction, and so are the two general rules that govern it (GR19's EC-SIZE-ADDRESS on an
*> amount that "does not evaluate to an integer" and GR20's EC-RANGE-PTR on a resulting address "outside the
*> range of values allowed by the implementor for a data-pointer data item"). COBOL-85 has no data-pointer
*> category at all, so the whole statement is refused at --std 85 by the pointer-arithmetic-2002 edition gate.
*>
*> kb/Work PB465 - the COMPLEMENT of conformance-suite/cases/14.9.39-SET/pb465_set_pointer_range_ec.cob. That golden pins
*> what the two rules DO at the edition that introduces them; this one pins that they are not available below
*> it, so a repair to GR19/GR20 cannot quietly make the construct compile at 85. The program also trips the
*> USAGE POINTER and SET ADDRESS OF gates - every data-pointer construct is post-85 - so the expected .err
*> names THIS construct's gate text rather than the bare COBOL0900 code, which any of the three would
*> satisfy: a case that can pass on a sibling's diagnostic is evidence about the sibling.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB465SETPTR85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF PIC X(8) VALUE "ABCDEFGH".
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF BUF
           SET P UP BY 2
           STOP RUN.
