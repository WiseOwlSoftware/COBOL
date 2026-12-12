      *>--- conformance-file
      *> source-format: fixed
      *>---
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
      *>--- test
      *> id: pb6498-reference-to-duplicated-section-name-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference". S1 is declared as a SECTION twice, and a section-name
      *> has no qualifier that could separate the two, so PERFORM S1 and GO TO S1 each leave an
      *> ambiguous reference: refused, saying the section can only be renamed. (Either statement alone
      *> fails the leg: the refusal is per reference.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498S.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           PERFORM S1.
           GO TO S1.
           STOP RUN.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
      *>--- test
      *> id: pb6497-switch-condition-record-item-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6497. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names, data-names, and record-names" in one
      *> disjoint set and §1985:IV.4.2.2.1.1.1 lets a condition-name be defined in SPECIAL-NAMES, so a switch's status
      *> name and a data item of that spelling are one nonunique name; §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) says
      *> uniqueness "must be established through a sequence of qualifiers", and a switch condition-name takes none.
      *> A bare IF SW-ON beside 05 SW-ON of R1 is refused (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
      *>--- test
      *> id: pb6497-switch-condition-rerun-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6497 review R1-1. The I-O-CONTROL RERUN clause's condition-name-1 is a reference to a
      *> SPECIAL-NAMES switch condition-name like IF's. §1985:IV.4.2.2.1.1 (cite.py: OK) puts "condition-names,
      *> data-names, and record-names" in one disjoint set, and §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK) says
      *> uniqueness "must be established through a sequence of qualifiers which precludes any ambiguity of
      *> reference"; a switch condition-name takes none. RERUN ... EVERY SW-ON beside 05 SW-ON of R1 is refused
      *> (COBOL1639), though the procedure division names the data item only as SW-ON OF R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6497R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat".
       I-O-CONTROL.
           RERUN ON SYSRR EVERY SW-ON.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  R1.
           05  SW-ON       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY SW-ON OF R1.
           STOP RUN.
      *>--- test
      *> id: pb6498-goto-alter-paragraph-of-duplicated-section-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.3.8.1-L2.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 SRL2.1: "uniqueness must be established through a sequence of qualifiers which
      *> precludes any ambiguity of reference"; SRL2.2: "A name can be qualified even though it does not
      *> need qualification". S1 is declared twice and P2 lies in only one of them, so the reference 
      *> P2 OF S1 identifies one paragraph in GO TO, GO TO DEPENDING and ALTER (both operands).
      *>  Expected output: S1 P2, S1 P4 (DEPENDING ON 2), then the altered P5 reaches S1B P3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6498G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           GO TO P2 OF S1.
       P0B.
           GO TO P3 OF S1 P4 OF S1 DEPENDING ON N.
           EXIT PROGRAM.
       P0C.
           ALTER P5 OF S1 TO PROCEED TO P3 OF S1.
           GO TO P5 OF S1.
       S1 SECTION.
       P2.
           DISPLAY "S1 P2".
           GO TO P0B.
       P4.
           DISPLAY "S1 P4".
           GO TO P0C.
       P5.
           GO TO P2.
       S1 SECTION.
       P3.
           DISPLAY "S1B P3".
           EXIT PROGRAM.
       END PROGRAM PB6498G.
