*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4302-address-of-global-from-grandcontained
*> rules: [GR-13.18.27.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> ISO 13.18.27.4 GR2: "A statement in a program contained directly or indirectly within a program that describes a
      *> global name may reference that name without describing it again."  INDIRECTLY: the program that describes GLOBAL R
      *> is OUTER, the program that references it is INNER, and MIDDLE, which sits between them, describes nothing and
      *> references nothing.  The storage INNER's ADDRESS OF takes is OUTER's, so OUTER's R must live where an address can be
      *> taken (8.4.3.11) and INNER's store through the pointer must be the value OUTER reads back.  Expected output: NEWV.
      *> Why each leg can fail: if OUTER's claim looked only at its DIRECT children (MIDDLE), R would stay in ordinary
      *> storage and the SET in INNER would be refused or would address a copy, so OUTER would print OLDV; if MIDDLE
      *> (no GLOBAL name of its own) claimed the cell, R would be declared twice in the generated type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4302-OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 X PIC X(4) VALUE "OLDV".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB4302-MIDDLE"
           DISPLAY X
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4302-MIDDLE.
       PROCEDURE DIVISION.
           CALL "PB4302-INNER"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4302-INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 V PIC X(4) BASED.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
           SET ADDRESS OF V TO P
           MOVE "NEWV" TO V
           GOBACK.
       END PROGRAM PB4302-INNER.
       END PROGRAM PB4302-MIDDLE.
       END PROGRAM PB4302-OUTER.
*>--- test
*> id: l1c12_global_redefines_subject
*> rules: [GR-13.18.27.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.27.4 GR3 — GLOBAL on a REDEFINES entry makes only its subject a global name
      *> "If the GLOBAL clause is used in a data description entry that contains the REDEFINES clause, it
      *> is only the subject of that REDEFINES clause that possesses the global attribute."
      *>   cite.py --check 13.18.27.4 "If the GLOBAL clause is used in a data description entry that
      *>     contains the REDEFINES clause, it is only the subject of that REDEFINES clause that possesses
      *>     the global attribute."  -> OK  §2023:13.18.27.4 GR3  (General rules)
      *> GR2: "A statement in a program contained directly or indirectly within a program that describes a
      *> global name may reference that name without describing it again."
      *>   cite.py --check 13.18.27.4 "A statement in a program contained directly or indirectly within a
      *>     program that describes a global name may reference that name without describing it again."
      *>     -> OK  §2023:13.18.27.4 GR2  (General rules)
      *> POSITIVE HALF: WS-B (the subject of "REDEFINES WS-A GLOBAL") is global, so the contained program
      *> L1C12D references it without describing it (GR2), and it IS the storage of WS-A (a redefinition).
      *> The NEGATIVE HALF (WS-A, the redefined item, is NOT global) is the twin
      *> negative/l1g4-global-redefines-object-not-global.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   MOVE "ABCD" TO WS-A; CALL L1C12D, which DISPLAYs WS-B -> the same four bytes  => IN:ABCD
      *>   L1C12D then MOVEs "WXYZ" TO WS-B; back in L1C12C WS-A shows it           => OUT:WXYZ
      *> The main program runs at 2002 (the row's lowest listed edition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(4) VALUE SPACES.
       01  WS-B    REDEFINES WS-A GLOBAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO WS-A.
           CALL "L1C12D".
           DISPLAY "OUT:" WS-A.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12D.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "IN:" WS-B.
           MOVE "WXYZ" TO WS-B.
           GOBACK.
       END PROGRAM L1C12D.
       END PROGRAM L1C12C.
*>--- test
*> id: l1g4-global-redefines-object-not-global
*> rules: [GR-13.18.27.4-3]
*> portable: unverified
*>---
      *> ISO §2023:13.18.27.4 GR3 — the OBJECT of a GLOBAL REDEFINES entry is not a global name
      *> GR3: "If the GLOBAL clause is used in a data description entry
      *>   that contains the REDEFINES clause, it is only the subject of
      *>   that REDEFINES clause that possesses the global attribute."
      *>   cite.py --check 13.18.27.4 -> OK §2023:13.18.27.4 GR3
      *> WS-A is the redefined item, not the subject, so it is not a
      *>   global name; the contained program L1G4GNB does not describe
      *>   it, so its reference identifies no resource. §2023:8.4.2.1: "In
      *>   order to use a resource, a statement shall contain a reference
      *>   that uniquely identifies that resource" (cite.py --check
      *>   8.4.2.1 -> OK). Diagnostic: COBOL1639 undefined-reference
      *>   (docs/DIAGNOSTICS.md). Twin of the positive witness
      *>   2002/l1g4_global_redefines_subject_group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G4GNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(4) VALUE "1234".
       01  WS-B    REDEFINES WS-A GLOBAL.
           05  WS-B1   PIC 99.
           05  WS-B2   PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "L1G4GNB".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G4GNB.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "IN:" WS-A.
           GOBACK.
       END PROGRAM L1G4GNB.
       END PROGRAM L1G4GNA.
*>--- test
*> id: l1g4_global_redefines_subject_group
*> rules: [GR-13.18.27.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.27.4 GR3 — GLOBAL on a REDEFINES entry: its subject (a group) is global
      *> GR3: "If the GLOBAL clause is used in a data description entry
      *>   that contains the REDEFINES clause, it is only the subject of
      *>   that REDEFINES clause that possesses the global attribute."
      *>   cite.py --check 13.18.27.4 -> OK §2023:13.18.27.4 GR3
      *> GR1: "All data-names subordinate to a global name are global
      *>   names."  cite.py --check 13.18.27.4 -> OK §2023:13.18.27.4 GR1
      *> GR2: "A statement in a program contained directly or indirectly
      *>   within a program that describes a global name may reference
      *>   that name without describing it again."
      *>   cite.py --check 13.18.27.4 -> OK §2023:13.18.27.4 GR2
      *> POSITIVE HALF: WS-B, the subject of "REDEFINES WS-A GLOBAL", is a
      *>   global name, so are WS-B1/WS-B2 (GR1); contained L1G4GRB
      *>   references them undeclared (GR2). WS-B IS WS-A's storage.
      *> NEGATIVE HALF (WS-A is NOT global): the twin
      *>   negative/l1g4-global-redefines-object-not-global.
      *> ⚠ The ELEMENTARY-subject form of this rule crashes the backend
      *>   today (kb/Work PB1523, held repro adjudication/golden-lane-1/
      *>   held-repros/l1c12_global_redefines_subject.cob), so this group
      *>   form is a witness, not the row's closure.
      *> DERIVATION:
      *>   WS-A = "1234"; L1G4GRB DISPLAYs WS-B (the same 4 characters)
      *>   and WS-B2 (characters 3-4)                    => IN:1234 34
      *>   L1G4GRB MOVEs 99 TO WS-B1 (characters 1-2); the container then
      *>   DISPLAYs WS-A, the shared storage             => OUT:9934
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G4GRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(4) VALUE "1234".
       01  WS-B    REDEFINES WS-A GLOBAL.
           05  WS-B1   PIC 99.
           05  WS-B2   PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "L1G4GRB".
           DISPLAY "OUT:" WS-A.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G4GRB.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "IN:" WS-B " " WS-B2.
           MOVE 99 TO WS-B1.
           GOBACK.
       END PROGRAM L1G4GRB.
       END PROGRAM L1G4GRA.
*>--- test
*> id: pb1193-rewrite-global-record-local-fd
*> rules: [SR-13.18.27.3-3, SR-14.9.35.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1193 - the REWRITE twin of pb1193-write-global-record-
      *> local-fd: a contained program REWRITEs a record that is a global
      *> name through its OWN GLOBAL clause (13.18.27.3 SR1 b) while its
      *> file description entry has no GLOBAL clause.
      *> RULE (14.9.35.3 SR3): "If record-name-1 is defined in a
      *> containing program and is referenced in a contained program,
      *> the file description entry for the file associated with
      *> record-name-1 shall contain a GLOBAL clause."
      *> cite.py --check 14.9.35.3 "If record-name-1 is defined in a
      *>   containing program and is referenced in a contained program,
      *>   the file description entry for the file associated with
      *>   record-name-1 shall contain a GLOBAL clause." -> OK 3)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1193N2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
           OPEN I-O F1
           CALL "PB1193N2C"
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N2C.
       PROCEDURE DIVISION.
           MOVE "INNER" TO R1
           REWRITE R1
           EXIT PROGRAM.
       END PROGRAM PB1193N2C.
       END PROGRAM PB1193N2.
*>--- test
*> id: pb1045-global-constant-in-object
*> rules: [SR-13.18.27.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1045 - a constant entry is one of the entries the GLOBAL clause may be written in
      *> (ISO §2023:13.18.27.3 SR1a "A constant entry."), and an instance definition may carry none of them:
      *> ISO §2023:13.18.27.3 SR4 "The GLOBAL clause shall not be specified in a factory definition, an
      *> instance definition, or a method definition." This constant entry in the OBJECT paragraph's
      *> working storage compiled clean, because the class arm asked only the bound files, reports and
      *> level-1 data items. (OO and the constant entry are both COBOL-2002; hence these editions.)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1045K.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KC CONSTANT IS GLOBAL AS 5.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY KC
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS PB1045K.
*>--- test
*> id: pb1045_global_constant_beside_class
*> rules: [SR-13.18.27.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1045 - ISO §2023:13.18.27.3 SR4 bars the GLOBAL clause in a factory, instance or method
      *> definition, and ONLY there: the screen is per definition, never per compilation group.
      *> RULE §2023:13.18.27.3 SR4: "The GLOBAL clause shall not be specified in a factory definition, an
      *>   instance definition, or a method definition." cite.py --check 13.18.27.3 "The GLOBAL clause
      *>   shall not be specified in a factory definition, an instance definition, or a method
      *>   definition" -> OK §2023:13.18.27.3 SR4
      *> RULE §2023:13.18.27.3 SR1a: "A constant entry." -> OK §2023:13.18.27.3 SR1a (a program's constant
      *>   entry may carry GLOBAL), and §2023:13.18.27.4 GR2: "A statement in a program contained directly or
      *>   indirectly within a program that describes a global name may reference that name without
      *>   describing it again." -> OK §2023:13.18.27.4 GR2
      *> SHAPE: PB1045P declares the GLOBAL constant KG and contains PB1045N; the class PB1045C in the
      *>   same compilation group declares constants WITHOUT the clause in its OBJECT working storage
      *>   (KO) and in its method's local storage (KM).
      *> EXPECTED OUTPUT, DERIVED (a constant-name is "as if literal-1 ... were written where
      *>   constant-name-1 is written", §2023:13.10.4 GR1 -> OK):
      *>   NESTED 7  PB1045N references the container's global constant-name KG.
      *>   OBJECT 5 3  the class's own constants, legal because neither carries GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1045P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1045C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KG CONSTANT IS GLOBAL AS 7.
       01 O USAGE OBJECT REFERENCE PB1045C.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB1045N".
           INVOKE PB1045C "NEW" RETURNING O.
           INVOKE O "SHOW".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1045N.
       PROCEDURE DIVISION.
           DISPLAY "NESTED " KG.
           GOBACK.
       END PROGRAM PB1045N.
       END PROGRAM PB1045P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1045C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KO CONSTANT AS 5.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 KM CONSTANT AS 3.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT " KO " " KM.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1045C.
