      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1-set-sr12a2-superclass-sender
      *> rules: [GR-13.18.60.4-22, SR-14.9.39.3-12]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.39.3 SR12a.2. — "if the data item referenced by
      *> identifier-3 is described without an ONLY phrase, the
      *> object-class-name specified in the description of the data
      *> item referenced by identifier-4 shall reference the same
      *> class or a subclass of the class specified in the description
      *> of the data item referenced by identifier-3".
      *> `SET D TO B` is the NARROWING direction: identifier-3 is D,
      *> described OBJECT REFERENCE L1A2ND, and identifier-4 is B,
      *> described OBJECT REFERENCE L1A2NB.  L1A2NB is the SUPERCLASS
      *> of L1A2ND, so it is neither the same class as L1A2ND nor a
      *> subclass of it, and the SET violates a)2.  D carries no ONLY
      *> phrase, so a)2. — not a)1. — is the arm that applies, and
      *> neither operand carries FACTORY, so a)3. is satisfied and
      *> cannot be the reason for the rejection.
      *> This is the rejecting twin of 2002/l1_set_sr12a2_class_-
      *> conformance, whose `SET B TO D` is the same pair of items
      *> with the operands exchanged and which must COMPILE AND RUN;
      *> a compiler that rejected both, or accepted both, would fail
      *> exactly one of the pair.
      *> Reject-at names 2002 onward because object-reference data
      *> items and class definitions are COBOL-2002 constructs; the
      *> rule itself carries no edition condition.
      *> WHY THE .err ASSERTS THE RULE TAG AND NOT THE BARE CODE.
      *> COBOL0867 is emitted from seven distinct sites in the
      *> object-reference SET binder (SR9, SR8, SELF outside a
      *> method, SR12c2, SR10d1/d2, SR13 and the sender-shape
      *> fallback), and the widening check itself has a SECOND
      *> message for an UNRESOLVABLE class pair -- which is exactly
      *> how the forward/mutual class references below could
      *> plausibly misbehave.  A bare code would stay GREEN on any
      *> of them, and a shipped negative already asserts the bare
      *> COBOL0867 for a different rule.  The .err therefore
      *> holds `ISO SET SR12a2`, a contiguous substring of the
      *> conformance arm's own message; the code and the tag are
      *> NOT contiguous in the emitted text, so the tag is the
      *> discriminating half and the one that must be kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SETA2N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1A2NB
           CLASS L1A2ND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE L1A2NB.
       01 D USAGE OBJECT REFERENCE L1A2ND.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1A2NB "NEW" RETURNING B.
           SET D TO B.
           STOP RUN.
       END PROGRAM L1SETA2N.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1A2NB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1A2NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1A2ND INHERITS FROM L1A2NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1A2NB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1A2ND.
      *>--- test
      *> id: pb215_index_windows
      *> rules: [SR-13.18.60.3-10, DOC-A.1-194]
      *> accept: [85]
      *>---
      *> THE TWO INDEX CLAUSES LIST DIFFERENT CONTEXTS (kb/Work PB215), and this
      *> program uses every legal side of the difference at once.
      *>
      *> ISO 13.18.60.3 SR10: "An index data item may be referenced explicitly
      *> only in a SEARCH or SET statement, a relation condition, an intrinsic
      *> function argument" ... - so SET IDX TO IX, SET IX TO IDX and IF IDX = IX
      *> are legal. ISO 13.18.38.3 r7 admits an index-NAME "as a subscript" and
      *> "in the VARYING phrase of a PERFORM statement" - so E(IX + 1) and
      *> PERFORM VARYING V FROM IX are legal. (The illegal sides - an index DATA
      *> item in a subscript or in PERFORM VARYING - are the pb215 negatives.)
      *>
      *> EXPECTED OUTPUT, from the rules:
      *>   SET IX TO 3; SET IDX TO IX; SET IX TO 1; SET IX TO IDX -> IX is 3 again,
      *>   so the relation IDX = IX is true            -> REL=EQ
      *>   E(IX + 1) is occurrence 4 of "ABCDE"         -> SUB=D
      *>   14.9.28.4 GR12: the initialization value of FROM IX is "the occurrence
      *>   number corresponding to the value of the index" = 3; BY 1 augments;
      *>   UNTIL V > 4 stops after 4                    -> V= 3, V= 4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB215P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 V PIC 99.
       01 T.
          05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  V-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCDE" TO T
           SET IX TO 3
           SET IDX TO IX
           SET IX TO 1
           SET IX TO IDX
           IF IDX = IX
               DISPLAY "REL=EQ"
           ELSE
               DISPLAY "REL=NE"
           END-IF
           DISPLAY "SUB=" E(IX + 1)
           PERFORM VARYING V FROM IX BY 1 UNTIL V > 4
               MOVE V TO V-E
               DISPLAY "V=" V-E
           END-PERFORM
           EXIT PROGRAM.
       END PROGRAM PB215P.
      *>--- test
      *> id: pb215-perform-varying-target-index-data-item
      *> rules: [SR-13.18.60.3-10, SR-14.9.28.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB215, the other arm of the FROM/BY fix. The induction variable
      *> was resolved through SET's receiver, which admits an index data item
      *> because 13.18.60.3 SR10 lists "a SEARCH or SET statement". PERFORM is not
      *> on that list, and 14.9.28.3 SR2: "Each identifier shall reference a
      *> numeric elementary item". It varied silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB215N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 3
               ADD 1 TO N
           END-PERFORM
           DISPLAY "N=" N
           STOP RUN.
      *>--- test
      *> id: pb153-pointer-to-type-without-typedef
      *> rules: [SR-13.18.60.3-18]
      *> portable: unverified
      *>---
      *> ISO 13.18.60.3 SR18: "If type-name-1 is specified, the
      *> TYPEDEF clause shall be specified for the subject of the
      *> entry." SO THE OBVIOUS SPELLING OF A RESTRICTED POINTER IS
      *> ITSELF NONCONFORMING - it must be declared as a TYPE
      *> DECLARATION and reached through a TYPE clause. The legal
      *> shape is pinned by the positive golden
      *> conformance-suite/cases/13.18.60-USAGE/pb153_restricted_pointer.
      *> This exact illegal spelling had reached the corpus: the
      *> version-matrix row usage-pointer-to-type-2014 carried it as
      *> the construct's canonical witness, unexercised and therefore
      *> never contradicted. kb/Work PB153.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 P USAGE POINTER TO TPT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb495-sr2-contradicting-group-usage
      *> rules: [SR-13.18.60.3-2, SR-13.18.60.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB495 — ISO 13.18.60.3 SR2: "If the USAGE clause is written in the data description entry for a
      *> group item, it may also be written in the data description entry for any subordinate elementary item or
      *> group item, but the same usage shall be specified in both entries." B writes USAGE DISPLAY inside a group
      *> that wrote USAGE COMPUTATIONAL, so the two entries do not specify the same usage and the source is
      *> nonconforming at every edition (COMPUTATIONAL, DISPLAY and the group-level USAGE clause are all COBOL-85).
      *> The rule had NO site in the compiler before PB495: the nearer clause simply won and the outer one was
      *> discarded in silence, so B bound as a 4-byte DISPLAY item and the group measured 6 bytes where the
      *> conforming spelling gives 4 -- a width no written clause asked for, which a REDEFINES window, a record
      *> image or a CALL boundary would then key on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB495A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE COMPUTATIONAL.
          05 A PIC 9(4).
          05 B PIC 9(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: ca35_comp_alpha_picture
      *> rules: [SR-13.18.60.3-3]
      *> portable: unverified
      *>---
      *> CA35 (CONFORMANCE-FIX-QUEUE): USAGE BINARY/COMPUTATIONAL/PACKED-DECIMAL shall be specified only with a picture
      *> that describes a NUMERIC item (ISO 13.18.60.3 SR3). PIC XX is alphanumeric, so USAGE COMP is illegal ->
      *> rejected (COBOL0881), mirroring the enforced USAGE BIT SR5 case. Pre-fix it silently bound as category
      *> Alphanumeric with the COMP usage dropped. Edition-invariant (85/2002/2014/2023).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCA35A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XX COMP.
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: ca35_packed_alpha_picture
      *> rules: [SR-13.18.60.3-3]
      *> portable: unverified
      *>---
      *> CA35 (CONFORMANCE-FIX-QUEUE): the SR3 guard covers USAGE PACKED-DECIMAL (= COMP-3) too. PIC A(4) is alphabetic,
      *> so USAGE PACKED-DECIMAL is illegal -> rejected (COBOL0881, ISO 13.18.60.3 SR3). Edition-invariant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCA35B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC A(4) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: program_pointer
      *> rules: [SR-13.18.60.3-8, GR-13.18.60.4-24, SR-14.9.4.3-1, SR-14.9.39.3-21, GR-14.9.39.4-16, GR-14.9.39.4-17, DOC-A.1-175, DOC-A.1-217]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.60.4 GR24 — USAGE PROGRAM-POINTER (2002): a data item
      *> that may contain the address of a program (for a COBOL program,
      *> an OUTERMOST program). Covers: the initial NULL state
      *> (§2023:13.18.63); SET Format 9 (§2023:14.9.39.3 SR21) with the §2023:8.4.3.13
      *> program-address-identifier sender — ENTRY literal and ENTRY
      *> identifier (GR1a) — a program-pointer sender, and NULL;
      *> §2023:8.8.4.2.16 pointer relations (= / NOT = / NULL); CALL through
      *> the pointer (§2023:14.9.4.3 SR1 — identifier-1 references a
      *> program-pointer; GR — the item contains the location of the
      *> program being called); and the §2023:8.4.3.13.4 GR4 not-found leg
      *> (EC-PROGRAM-NOT-FOUND set to exist, the value becomes NULL —
      *> checking not enabled here, so execution continues per
      *> §2023:14.6.13.1.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPMAINP10PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP-1 USAGE PROGRAM-POINTER.
       01 PP-2 USAGE PROGRAM-POINTER.
       01 W-NAME PIC X(12) VALUE "PPSUBP10PT".
       PROCEDURE DIVISION.
       MAIN.
           IF PP-1 = NULL DISPLAY "INIT-NULL" END-IF.
           SET PP-1 TO ENTRY "PPSUBP10PT".
           IF PP-1 NOT = NULL DISPLAY "SET-LIT" END-IF.
           CALL PP-1.
           SET PP-2 TO ENTRY W-NAME.
           IF PP-1 = PP-2 DISPLAY "SAME" END-IF.
           SET PP-2 TO PP-1.
           IF PP-2 NOT = NULL DISPLAY "COPIED" END-IF.
           CALL PP-2.
           SET PP-1 TO NULL.
           IF PP-1 = NULL DISPLAY "NULLED" END-IF.
           SET PP-1 TO ENTRY "NOSUCHPROG".
           IF PP-1 = NULL DISPLAY "NOTFOUND-NULL" END-IF.
           GOBACK.
       END PROGRAM PPMAINP10PT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPSUBP10PT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SUB-CALLED".
           GOBACK.
       END PROGRAM PPSUBP10PT.
