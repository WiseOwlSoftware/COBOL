      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-4
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.1 SR4 (Uniqueness of Reference). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6862 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIQREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-NAME PIC X VALUE "A" GLOBAL.
       01  GRP.
           02  DUP-NAME PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           DISPLAY GRP.
           STOP RUN.
      *>--- test
      *> id: pb5427-external-record-name-reused-nested
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5427 - the EXTERNAL half of §1985:IV.4.3.8.1 SR4: "the same data-name must not be used as the name of an
      *>   external record and as the name of any other external data item described in any program contained within or
      *>   containing the program which describes that external data record" (cite.py: OK); from COBOL-2002 the reach is
      *>   "the run unit" (§2023:8.4.2.1, cite.py: OK), which holds this nested pair too. EXR is the external record of
      *>   NEST5427 and the name of an item subordinate to the external record OTHER-EXT of the contained NEST5427I, so a
      *>   program that accepts it binds the two EXRs to different external areas. The refused line is 28.
      *>   conformance:pb5427-external-record-name-shared-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEST5427.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       P1.
           CALL "NEST5427I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEST5427I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-EXT EXTERNAL.
           05  EXR PIC X.
       PROCEDURE DIVISION.
       Q1.
           EXIT PROGRAM.
       END PROGRAM NEST5427I.
       END PROGRAM NEST5427.
      *>--- test
      *> id: pb5427-external-record-name-reused-sibling
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5427 - the REACH of the EXTERNAL half of the name rule. §1985:IV.4.3.8.1 SR4 bounds it to the programs
      *>   "contained within or containing" the one that describes the external record, so two programs side by side (SIB5427A
      *>   and SIB5427B, neither containing the other) escape it at --std 85: conformance:pb5427-external-record-name-reused-
      *>   sibling-85 is that program accepted. From COBOL-2002 the text says "described in the run unit" (§2023:8.4.2.1,
      *>   cite.py: OK on "The same name shall not be used both as the name of an external record and as the name of any other
      *>   external data item described in the run unit"), and the compilation group is the part of the run unit a compiler
      *>   sees, so the same two programs are refused there at the subordinate EXR of SIB5427B (line 28).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIB5427A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM SIB5427A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIB5427B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-EXT EXTERNAL.
           05  EXR PIC X.
       PROCEDURE DIVISION.
       Q1.
           STOP RUN.
       END PROGRAM SIB5427B.
      *>--- test
      *> id: pb5427-external-record-name-reused-sibling-85
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5427 - the ACCEPTED side of conformance:pb5427-external-record-name-reused-sibling: at --std 85 the
      *>   external record EXR of SBL5427A and the item EXR subordinate to the external record OTHER-EXT of SBL5427B are
      *>   in two programs neither of which contains the other, and §1985:IV.4.3.8.1 SR4 reaches only "any program contained
      *>   within or containing the program which describes that external data record" (cite.py: OK). The program only
      *>   translates and runs to STOP RUN, so its .out is empty.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBL5427A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SBL5427A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBL5427B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-EXT EXTERNAL.
           05  EXR PIC X.
       PROCEDURE DIVISION.
       Q1.
           STOP RUN.
       END PROGRAM SBL5427B.
      *>--- test
      *> id: pb5427-external-record-name-shared-legal
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5427 - the LEGAL side of the EXTERNAL half of §1985:IV.4.3.8.1 SR4 (cite.py: OK on "the same data-name must
      *>   not be used as the name of an external record and as the name of any other external data item described in any
      *>   program contained within or containing the program which describes that external data record"). The rule bars
      *>   one name for an external record AND for another external data item; two programs that each describe the external
      *>   record EXR describe ONE record, the sharing the EXTERNAL clause is for, so the name is the record's alone.
      *>   DERIVATION: SHARE5427 moves "Q" to EXR and calls the contained SHARE5427I; its EXR is the same external record
      *>   (§2023:8.6.3: the external attribute makes the record one item of the run unit), so it displays "Q".
      *>   conformance:pb5427-external-record-name-reused-nested is the refused side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHARE5427.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "Q" TO EXR.
           CALL "SHARE5427I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHARE5427I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       Q1.
           DISPLAY EXR.
           EXIT PROGRAM.
       END PROGRAM SHARE5427I.
       END PROGRAM SHARE5427.
      *>--- test
      *> id: pb5972-condition-data-name-one-set-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB5972. §1985:IV.4.2.2.1.1 (cite.py: OK) groups the
      *> user-defined words into disjoint sets, the fourth
      *> "condition-names, data-names, and record-names", and "all
      *> user-defined words within a given disjoint set must be
      *> unique, except as specified in the rules for uniqueness of
      *> reference"; §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK): "For each
      *> nonunique user-defined name that is explicitly referenced,
      *> uniqueness must be established through a sequence of
      *> qualifiers which precludes any ambiguity of reference."
      *> The level-88 X under F of R1 and the data item X of R2 are
      *> one name of one set, legal because every reference below
      *> qualifies it to one of them: X OF F and X IN R1 reach the
      *> level-88 alone (F is 1, so the condition is true twice), X
      *> OF R2 the data item alone (7). A compiler that refuses the
      *> pair at declaration (two types of user-defined word) fails
      *> at translation; one that binds X OF R2 to the level-88's
      *> variable shows 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5972A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  F           PIC 9 VALUE 1.
               88  X       VALUE 1.
       01  R2.
           05  X           PIC 9 VALUE 7.
       01  X-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-1.
           IF X OF F
           DISPLAY "COND".
           IF X IN R1
           DISPLAY "COND2".
           MOVE X OF R2 TO X-E1
           DISPLAY X-E1.
           EXIT PROGRAM.
       END PROGRAM PB5972A.
      *>--- test
      *> id: pb5972-condition-name-unqualified-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5972. §1985:IV.4.2.2.1.1 (cite.py: OK) puts
      *> "condition-names, data-names, and record-names" in one
      *> disjoint set, and §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK):
      *> "For each nonunique user-defined name that is explicitly
      *> referenced, uniqueness must be established through a
      *> sequence of qualifiers which precludes any ambiguity of
      *> reference." IF X in a condition position names neither the
      *> level-88 X nor the data item X uniquely, so it is refused
      *> (COBOL1639). A compiler that resolves X in the
      *> condition-names alone compiles it and shows COND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5972B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  F           PIC 9 VALUE 1.
               88  X       VALUE 1.
       01  R2.
           05  X           PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-1.
           IF X DISPLAY "COND".
           STOP RUN.
      *>--- test
      *> id: pb5972-data-name-unqualified-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5972. §1985:IV.4.2.2.1.1 (cite.py: OK) puts
      *> "condition-names, data-names, and record-names" in one
      *> disjoint set, and §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK):
      *> "For each nonunique user-defined name that is explicitly
      *> referenced, uniqueness must be established through a
      *> sequence of qualifiers which precludes any ambiguity of
      *> reference." DISPLAY X names neither the data item X nor the
      *> level-88 X uniquely, so it is refused (COBOL1639). A
      *> compiler that resolves X in the data-names alone compiles
      *> it and shows 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5972C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  F           PIC 9 VALUE 1.
               88  X       VALUE 1.
       01  R2.
           05  X           PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: pb5972-switch-condition-data-name-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5972. §1985:IV.4.2.2.1.1 (cite.py: OK) puts
      *> "condition-names, data-names, and record-names" in one
      *> disjoint set, the switch-status condition-name SWON of
      *> SPECIAL-NAMES among them, and §1985:IV.4.3.8.1 SRL2.1
      *> (cite.py: OK): "For each nonunique user-defined name that is
      *> explicitly referenced, uniqueness must be established
      *> through a sequence of qualifiers which precludes any
      *> ambiguity of reference." DISPLAY SWON OF R1 reaches the data
      *> item alone and is legal; the unqualified DISPLAY SWON names
      *> the data item and the switch's condition-name alike, so it
      *> is refused (COBOL1639). A compiler that resolves SWON in the
      *> data-names alone compiles it and shows 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5972D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SWON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  SWON        PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY SWON OF R1.
           DISPLAY SWON.
           STOP RUN.
      *>--- test
      *> id: pb6497-switch-condition-77-item-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB6497. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names, data-names, and record-names" in one
      *> disjoint set and §1985:IV.4.2.2.1.1.1 lets a condition-name be defined in SPECIAL-NAMES; §1985:IV.4.3.8.1 SRL2.1
      *> (cite.py: OK) requires qualification of a nonunique name, which a switch condition-name cannot take.
      *> The same over a level-77 item, with the NOT of an OFF STATUS name: refused (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  SW-OFF          PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF NOT SW-OFF DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
      *>--- test
      *> id: pb6497-switch-condition-item-qualified-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB6497. §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) asks qualification only of a nonunique name that is
      *> explicitly referenced. SW-ON is a switch condition-name and a data item, and the data item is referenced
      *> only as SW-ON OF R1, which its qualifier makes unique; no bare SW-ON is written, so the program is legal
      *> and shows the item's value 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       01  SW-ON-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SW-ON OF R1 TO SW-ON-E1
           DISPLAY SW-ON-E1.
           EXIT PROGRAM.
       END PROGRAM PB6497C.
      *>--- test
      *> id: pb6498-paragraph-in-both-duplicated-sections-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference"; SRL2.2: "A name can be qualified even though it does not
      *> need qualification". S1 is declared twice and P2 lies in BOTH sections named S1,
      *> so P2 OF S1 is a nonunique paragraph reference
      *> and no qualifier separates the two: refused, naming the paragraph reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498D.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           PERFORM P2 OF S1.
           STOP RUN.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
       S1 SECTION.
       P2.
           DISPLAY "S1B P2".
