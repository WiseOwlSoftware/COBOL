      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5150_global_subordinate_name_unique_beside_other_names
      *> rules: [GR-13.18.27.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5150 - the LEGAL side of the global-subordinate uniqueness rule. SUB-G is subordinate to the GLOBAL record GLB,
      *>   so it is a global name (§2023:13.18.27.4 GR1, cite.py: OK) and the contained program reads it. No other item of the
      *>   source element is spelled SUB-G; the non-global name N is spelled by two items told apart by qualification
      *>   (§2023:8.4.2.2.1). conformance:pb5629_global_subordinate_names_told_apart_by_qualification pins the same-named subordinates (PB5629).
      *> DERIVATION. The outer program displays N OF L1 and N OF L2 ("A", "B"), then the contained program displays SUB-G ("S").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5150P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GLB GLOBAL.
           02  SUB-G PIC X VALUE "S".
       01  L1.
           02  N PIC X VALUE "A".
       01  L2.
           02  N PIC X VALUE "B".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY N OF L1 N OF L2
           CALL "PB5150Q"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5150Q.
       PROCEDURE DIVISION.
       Q-MAIN.
           DISPLAY SUB-G
           EXIT PROGRAM.
       END PROGRAM PB5150Q.
       END PROGRAM PB5150P.
      *>--- test
      *> id: pb5629_global_subordinate_names_told_apart_by_qualification
      *> rules: [GR-13.18.27.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5629 - the data-names subordinate to a GLOBAL record are global names (§2023:13.18.27.4 GR1, cite.py: OK), a
      *>   matter of scope; the item that possesses the global attribute is the record the clause is written on
      *>   (§2023:13.18.27.4 GR3: "it is only the subject of that REDEFINES clause that possesses the global attribute", cite.py:
      *>   OK), so the sentence of §2023:8.4.2.1 ("The same name shall not be used both as the name of an item possessing the
      *>   global attribute and as the name of any other data item", cite.py: OK) is about a GLOBAL record's own name.
      *>   Same-named subordinates are told apart by qualification (§2023:8.4.2.2.1: "Identical user-defined names may be
      *>   specified in a source unit"): X sits under A and under B of the GLOBAL record GLB, CODE-X also sits under the local
      *>   record LOC, and the contained program reads each by qualification (§1985:X.1.3.8.2 GR1, cite.py: OK, applies "the
      *>   normal rules for qualification" to a global name). conformance:negative/1985-SR-IV_4_3_8_1-4 and
      *>   pb5073-global-data-name-duplicated are the refused side (a GLOBAL record's own name).
      *> DERIVATION. The outer program displays X OF A OF GLB and X OF B OF GLB ("12"); the contained program displays the
      *>   same two and CODE-X OF GLB ("123"); CODE-X OF LOC ("L") is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5629P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GLB GLOBAL.
           02  A.
               03  X PIC X VALUE "1".
           02  B.
               03  X PIC X VALUE "2".
           02  CODE-X PIC X VALUE "3".
       01  LOC.
           02  CODE-X PIC X VALUE "L".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY X OF A OF GLB X OF B OF GLB
           CALL "PB5629Q"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5629Q.
       PROCEDURE DIVISION.
       Q-MAIN.
           DISPLAY X OF A OF GLB X OF B OF GLB CODE-X OF GLB
           EXIT PROGRAM.
       END PROGRAM PB5629Q.
       END PROGRAM PB5629P.
      *>--- test
      *> id: pb3557-contained-clause-qualifies-by-global-file
      *> rules: [GR-13.18.27.4-1, GR-13.18.27.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB3557, review finding R2-1's sibling. A container's GLOBAL file-name qualifies its record's
      *> data-names in a contained program's own DATA DIVISION clauses, as it does in the PROCEDURE DIVISION.
      *>
      *> THE RULE. ISO/IEC 1989:2023 section 13.18.27.4 GR2: "A statement in a program contained directly or
      *> indirectly within a program that describes a global name may reference that name without describing it
      *> again." The FD RELF of the container carries the GLOBAL clause, so RELF, its record RREC and RREC's
      *> subordinate CNT are global names (GR1), and 8.4.2.2.2 Format 1 lets a data-name carry its
      *> file-report-qualifier: "data-name-1 [ data-qualifier ] ... [ file-report-qualifier ]". The OCCURS ...
      *> DEPENDING ON clause of the contained program's own table T names CNT IN RREC IN RELF. The compiler
      *> resolved that clause before the container's files joined the contained program's file table, so the
      *> file-name qualifier matched nothing and the legal program was refused: COBOL0851 "data-name-1 is not
      *> defined under the given qualifiers".
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT. The container opens RELF for output, so its record area is available
      *> (9.1.2: "For files open in the extend or output mode, the logical record is available until execution of
      *> a successful write or rewrite"). The contained program moves 3 to CNT, so 13.18.38.4 GR7 ("The value of
      *> the data item referenced by data-name-1 represents the current number of occurrences of the subject of
      *> the entry") gives T three occurrences of E, and DISPLAY of the group T shows its three current
      *> characters: AAA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3557q.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS GLOBAL.
       01 RREC.
          05 CNT PIC 9.
          05 FILLER PIC X(9).
       PROCEDURE DIVISION.
           OPEN OUTPUT RELF
           CALL "PB3557QI"
           CLOSE RELF
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557QI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT IN RREC IN RELF.
       PROCEDURE DIVISION.
           MOVE 3 TO CNT IN RREC IN RELF
           MOVE ALL "A" TO T
           DISPLAY "T=" T
           GOBACK.
       END PROGRAM PB3557QI.
       END PROGRAM PB3557Q.
      *>--- test
      *> id: pb3766-contained-clauses-name-global-data-item
      *> rules: [GR-13.18.27.4-1, GR-13.18.27.4-2, SR-12.4.5.8.3-2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB3766, review finding R1-1 (the data-item arm of the report case). The data-names of a
      *> container's GLOBAL items are visible to the programs it contains, in the clauses of their own DATA
      *> DIVISION as well as in their PROCEDURE DIVISION.
      *>
      *> THE RULE. ISO/IEC 1989:2023 section 13.18.27.4 GR1: "A constant-name, data-name, file-name, report-name,
      *> or screen-name described using a GLOBAL clause is a global name. All data-names subordinate to a global
      *> name are global names." GR2: "A statement in a program contained directly or indirectly within a program
      *> that describes a global name may reference that name without describing it again." The FILE STATUS
      *> clause of the contained program's own file DAT names GS, a two-character alphanumeric item defined in
      *> the container's working-storage section (12.4.5.8.3 SR2), and the OCCURS ... DEPENDING ON clause of its
      *> own table T names GN, a GLOBAL item of the container. The compiler resolved both before it inherited the
      *> container's GLOBAL items and refused the program: COBOL1639 "the clause's data-name references no data
      *> item" and COBOL0851 "data-name-1 is not defined".
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT. GN holds 2, so 13.18.38.4 GR7 ("The value of the data item referenced
      *> by data-name-1 represents the current number of occurrences of the subject of the entry") gives T two
      *> occurrences of E, and DISPLAY of the group T shows its two current characters: AA. The OPEN INPUT of DAT
      *> is attempted on a file that is not OPTIONAL and whose physical file is not present, so the I-O status
      *> is 35 (9.1.13.6 item 5), and GS, the FILE STATUS item, receives it (12.4.5.8.4 GR1): the container
      *> displays GS=35 after the contained program displayed T=AA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GS PIC XX GLOBAL.
       01 GN PIC 9 GLOBAL VALUE 2.
       PROCEDURE DIVISION.
           CALL "PB3766GI"
           DISPLAY "GS=" GS
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766GI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DAT ASSIGN TO "pb3766-absent.dat"
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD DAT.
       01 DAT-REC PIC X.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON GN.
       PROCEDURE DIVISION.
           OPEN INPUT DAT
           MOVE ALL "A" TO T
           DISPLAY "T=" T
           EXIT PROGRAM.
       END PROGRAM PB3766GI.
       END PROGRAM PB3766G.
      *>--- test
      *> id: pb4199-contained-file-clauses-name-global-data-items
      *> rules: [GR-13.18.27.4-1, GR-13.18.27.4-2, SR-12.4.5.8.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB4199, the siblings of pb3766-contained-clauses-name-global-data-item. ISO/IEC 1989:2023 13.18.27.4 GR1: "A
      *> constant-name, data-name, file-name, report-name, or screen-name described using a GLOBAL clause is a global name",
      *> and GR2: "A statement in a program contained directly or indirectly within a program that describes a global name
      *> may reference that name without describing it again." The contained program PB4199I names, in the clauses of its
      *> OWN data division, five items of its container PB4199: the FILE STATUS item GS (a two-character alphanumeric item,
      *> 12.4.5.8.3 SR2), the RELATIVE KEY item GK, the ASSIGN USING item GN, the RECORD ... DEPENDING ON item GR, and the
      *> LINAGE operand GL. All five are described GLOBAL in the container, none in the contained program; the compiler
      *> resolved these clauses before it inherited the container's GLOBAL items and refused each as undefined.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT. GN holds the file name "pb4199-absent.dat" of the file DYN, which is not
      *> OPTIONAL and whose physical file is not present, so OPEN INPUT DYN gives I-O status 35 (9.1.13.6 item 5) and GS,
      *> the FILE STATUS item of DYN, receives it (12.4.5.8.4 GR1); the container displays GS=35 after the contained
      *> program returns. Nothing else of the program reaches the file system.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4199.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GS PIC XX GLOBAL.
       01 GK PIC 9(4) GLOBAL.
       01 GN PIC X(17) GLOBAL VALUE "pb4199-absent.dat".
       01 GR PIC 9(2) GLOBAL VALUE 5.
       01 GL PIC 9(2) GLOBAL VALUE 4.
       PROCEDURE DIVISION.
           CALL "PB4199I"
           DISPLAY "GS=" GS
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4199I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN ASSIGN USING GN
               FILE STATUS IS GS.
           SELECT REL ASSIGN TO "pb4199-absent-rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS GK.
           SELECT VAR ASSIGN TO "pb4199-absent-var.dat".
           SELECT PGE ASSIGN TO "pb4199-absent-pge.dat".
       DATA DIVISION.
       FILE SECTION.
       FD DYN.
       01 DYN-REC PIC X.
       FD REL.
       01 REL-REC PIC X.
       FD VAR RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS
           DEPENDING ON GR.
       01 VAR-REC PIC X(5).
       FD PGE LINAGE IS GL LINES.
       01 PGE-REC PIC X.
       PROCEDURE DIVISION.
           OPEN INPUT DYN
           EXIT PROGRAM.
       END PROGRAM PB4199I.
       END PROGRAM PB4199.
      *>--- test
      *> id: pb1523_global_fd_records_and_redefiners
      *> rules: [GR-13.18.27.4-1, GR-13.18.27.4-3, 1985-GR-X.4.4.4-2, 1985-GR-X.4.6.4-1]
      *> accept: [85]
      *>---
      *> ISO 13.18.27.4 GR1-GR3: a GLOBAL FD with several record descriptions and
      *>   GLOBAL REDEFINES entries are reachable from a contained program.
      *> GR1: "All data-names subordinate to a global name are global
      *>   names."  cite.py --check 13.18.27.4 -> OK 13.18.27.4 1)
      *> GR2: "A statement in a program contained directly or indirectly
      *>   within a program that describes a global name may reference
      *>   that name without describing it again."
      *>   cite.py --check 13.18.27.4 -> OK 13.18.27.4 2)
      *> GR3: "it is only the subject of that REDEFINES clause that
      *>   possesses the global attribute."  cite.py --check 13.18.27.4
      *>   -> OK 13.18.27.4 3)
      *> Shapes (each used to crash the backend, kb/Work PB1523):
      *>   FD F GLOBAL with TWO records R1 / R2 (13.18.33.4 GR3: the
      *>   records are implicit redefinitions of one area), an ELEMENTARY
      *>   subject WS-B REDEFINES WS-A GLOBAL (WS-A is NOT global), a
      *>   second elementary subject WS-D REDEFINES WS-C GLOBAL, and a
      *>   program contained TWO levels deep that uses all of them.
      *> DERIVATION (one storage area per redefinition, 13.18.44.4 GR1):
      *>   INNER stores "ABCDE" into R1; R2 is the same area, so
      *>   R2A = "AB" and R2B = "CDE"                   => AB/CDE
      *>   WS-A = "1234" and WS-B (PIC 9(4)) is its storage = 1234;
      *>   ADD 1 TO WS-B leaves 1235 in the shared area  => 1235
      *>   INNER2 MOVEs "PQRS" TO WS-D (WS-C's storage); the container
      *>   then DISPLAYs WS-A and WS-C                   => 1235/PQRS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1523A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1523.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F GLOBAL.
       01  R1      PIC X(5).
       01  R2.
           05  R2A PIC X(2).
           05  R2B PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(4) VALUE "1234".
       01  WS-B    REDEFINES WS-A GLOBAL PIC 9(4).
       01  WS-C    PIC X(4) VALUE "WXYZ".
       01  WS-D    REDEFINES WS-C GLOBAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1523B".
           DISPLAY WS-A "/" WS-C.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1523B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
       SUB-P.
           MOVE "ABCDE" TO R1.
           DISPLAY R2A "/" R2B.
           ADD 1 TO WS-B.
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E.
           CALL "PB1523C".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1523C.
       PROCEDURE DIVISION.
       SUB2-P.
           MOVE "PQRS" TO WS-D.
           EXIT PROGRAM.
       END PROGRAM PB1523C.
       END PROGRAM PB1523B.
       END PROGRAM PB1523A.
      *>--- test
      *> id: pb6905-recursive-at-85
      *> rules: [GR-13.18.27.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB6905 - the edition half of
      *>   pb6905_global_of_recursive_container. The RECURSIVE clause is
      *>   2002 and later, so the same container is refused at 85:
      *>   COBOL0885.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905N85 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-X PIC 9(4) GLOBAL VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB6905N85I" USING G-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905N85I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
       P-PARA.
           ADD 1 TO N
           EXIT PROGRAM.
       END PROGRAM PB6905N85I.
       END PROGRAM PB6905N85.
      *>--- test
      *> id: pb6905_global_of_recursive_container
      *> rules: [GR-13.18.27.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6905 - ISO 2023 13.18.27.4 GR2: "A statement in a program
      *>   contained directly or indirectly within a program that
      *>   describes a global name may reference that name without
      *>   describing it again."
      *>   cite.py --check 13.18.27.4 "A statement in a program contained
      *>     directly or indirectly within a program that describes a
      *>     global name may reference that name without describing it
      *>     again." -> OK  13.18.27.4 GR2
      *> The container is RECURSIVE (2002 and later), so its working-storage
      *> is static (13.5.4 GR1) and its cell-backed items are static
      *> members. G-X is passed BY REFERENCE (cell-backed) and G-B is
      *> BASED (cell-backed through its address); the contained programs
      *> reference both. Each used to be refused by the generated C#
      *> (CS0176) although the same program without RECURSIVE compiled.
      *> DERIVATION: G-X starts 7; INNERP adds 1 through the BY REFERENCE
      *> argument, so 0008; INNER2 DISPLAYs G-X -> 0008. G-B is allocated
      *> INITIALIZED (numeric zero), the container moves 5 to it, INNERB
      *> DISPLAYs it -> 0005.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905OUT RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-X PIC 9(4) GLOBAL VALUE 7.
       01 G-B PIC 9(4) GLOBAL BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB6905INP" USING G-X
           CALL "PB6905IN2"
           ALLOCATE G-B INITIALIZED
           MOVE 5 TO G-B
           CALL "PB6905INB"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905INP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
       P-PARA.
           ADD 1 TO N
           GOBACK.
       END PROGRAM PB6905INP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905IN2.
       PROCEDURE DIVISION.
       Q-PARA.
           DISPLAY G-X.
       END PROGRAM PB6905IN2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905INB.
       PROCEDURE DIVISION.
       B-PARA.
           DISPLAY G-B.
       END PROGRAM PB6905INB.
       END PROGRAM PB6905OUT.
      *>--- test
      *> id: pb4454_global_file_operand_beside_intermediate_same_name
      *> rules: [GR-13.18.27.4-2, GR-12.4.5.13.4-2, GR-14.9.51.4-29]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4454, the file operand two programs out and a name
      *> in between. The RECURSIVE container OUTERDEEP describes the
      *> GLOBAL relative file RFL with RELATIVE KEY RK and FILE STATUS
      *> FS, both local to it. Its contained program MIDDLE describes
      *> its OWN RK (value 77); INNERMOST, contained in MIDDLE, writes
      *> RFL twice.
      *>   python scripts/spec/cite.py --check 12.4.5.13.4 "The relative
      *>   key data item associated with the execution of an
      *>   input-output statement is the data item referenced by
      *>   data-name-1"            -> OK  12.4.5.13.4 2)
      *> data-name-1 is the RK of OUTERDEEP's SELECT, whatever a program
      *> between the two names RK.
      *>   python scripts/spec/cite.py --check 8.4.6.1 "a source
      *>   element's reference to such a name, even when it is a
      *>   different type of user-defined word, is to the item which
      *>   that source element describes rather than to the item,
      *>   possessing the same name, described in another source
      *>   element"                -> OK  8.4.6.1
      *> so MIDDLE's DISPLAY RK shows MIDDLE's own 0077, untouched.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the relative
      *>   record number of the record being released is moved into
      *>   the relative key data item by the operating environment
      *>   during execution of the WRITE statement"
      *>                           -> OK  14.9.51.4 29) a)
      *> The sequential WRITEs release records 1 and 2, so the
      *> container's RK is 0002 afterwards, with status 00. The
      *> container is RECURSIVE: WiseOwl keeps a recursive program's
      *> working-storage once, on its class (the static data of 13.5.4
      *> GR1), so the contained programs reach it through the class.
      *>
      *> WHY EACH LEG CAN FAIL: a key stored into a member named for
      *> MIDDLE's RK would leave 0000 in the container and change
      *> MIDDLE's 0077.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERDEEP RECURSIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFL ASSIGN TO "pb4454-deep.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RFL IS GLOBAL.
       01 RFL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 0.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT RFL
           CALL "MIDDLE"
           CLOSE RFL
           DISPLAY "RK=" RK " FS=" FS
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDDLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 77.
       PROCEDURE DIVISION.
           CALL "INNERMOST"
           DISPLAY "MIDDLE RK=" RK
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERMOST.
       PROCEDURE DIVISION.
           MOVE "ABC" TO RFL-REC
           WRITE RFL-REC
           WRITE RFL-REC
           EXIT PROGRAM.
       END PROGRAM INNERMOST.
       END PROGRAM MIDDLE.
       END PROGRAM OUTERDEEP.
      *>--- test
      *> id: pb4454_contained_io_on_global_file_clause_operands
      *> rules: [GR-13.18.27.4-2, GR-12.4.5.13.4-2, GR-14.9.51.4-29, GR-14.9.30.4-25, GR-13.18.43.4-13, GR-13.18.43.4-14, GR-13.18.43.4-15, GR-13.18.34.4-6, GR-14.9.40.4-15]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB4454. A program CONTAINED in the one that describes a
      *> GLOBAL file runs input-output statements on that file whose
      *> operands are NOT global: the file's own clauses name them
      *> (RELATIVE KEY, RECORD ... DEPENDING ON, LINAGE) in the
      *> container, where they are ordinary local items the contained
      *> program may not name. The compiler used to stop with an
      *> InvalidOperationException from the bound place table.
      *>
      *>  python scripts/spec/cite.py --check 8.4.5 "Name resolution for
      *>   any implicitly referenced data item in a procedure division
      *>   statement always occurs during processing of the source
      *>   element that contains the explicit specification establishing
      *>   that implicit reference"  -> OK  8.4.5
      *>   python scripts/spec/cite.py --check 8.4.5 "it might not be
      *>   possible to reference explicitly that same data item in the
      *>   contained program that has an implicit reference to it"
      *>                             -> OK  8.4.5 (NOTE 1)
      *>  python scripts/spec/cite.py --check 13.18.27.4 "A statement in
      *>   a program contained directly or indirectly within a program
      *>   that describes a global name may reference that name without
      *>   describing it again"      -> OK  13.18.27.4 2)
      *> The clause operand is the FILE's, resolved in the container;
      *> the contained program's READ, WRITE and SORT reach its storage
      *> through the file, never through a name it writes.
      *>
      *> EXPECTED OUTPUT, LINE BY LINE (every value from the rule cited;
      *> the container's items are the ones the checks read):
      *> 10: random WRITE of RND at RND-KEY = 5.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "prior to the
      *>   execution of the WRITE statement the value of the relative
      *>   key data item shall be initialized by the runtime element
      *>   with the relative record number to be associated with the
      *>   record that is to be written"  -> OK  14.9.51.4 29) b)
      *>   No record 5 exists: "10 WRITTEN", status 00. The same WRITE
      *>   again finds record 5:
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the execution
      *>   of the WRITE statement is unsuccessful, the invalid key
      *>   condition exists, and the I-O status for the write file
      *>   connector is set to '22'"  -> OK  14.9.51.4 29) b)
      *>   "10 INVALID KEY", status 22.
      *> 11: random READ at RND-KEY = 5 finds "ZZZ" (status 00); at
      *>   RND-KEY = 7 there is none: status 23
      *>   python scripts/spec/cite.py --check 9.1.13.5 "an attempt is
      *>   made to randomly access a record that does not exist in the
      *>   physical file"            -> OK  9.1.13.5 3) a)
      *>   The owner then READs record 5 itself and sees the contained
      *>   program's "ZZZ": the WRITE used the key 5, the container's.
      *> 20/21/22: SEQR, sequential. Three WRITEs release records 1, 2
      *>   and 3 and
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the relative
      *>   record number of the record being released is moved into the
      *>   relative key data item by the operating environment during
      *>   execution of the WRITE statement"  -> OK  14.9.51.4 29) a)
      *>   so SEQ-KEY is 0003; three READ NEXTs return ONE, TWO, THR and
      *>   python scripts/spec/cite.py --check 14.9.30.4 "the execution
      *>   of a READ statement moves the relative record number of the
      *>   record made available to the relative key data item"
      *>                             -> OK  14.9.30.4 25)
      *>   leave SEQ-KEY at 0003; a fourth READ finds no next record:
      *>   python scripts/spec/cite.py --check 9.1.13.4 "A sequential
      *>   READ statement is attempted and no next or prior logical
      *>   record exists in the physical file"  -> OK  9.1.13.4 1)
      *>   "22 AT END" with status 10, shown after the READ.
      *> 30/31: VARF, RECORD 3 TO 5. The length written is the content
      *>   of the DEPENDING item
      *>  python scripts/spec/cite.py --check 13.18.43.4 "If data-name-1
      *>   is specified, by the content of the data item referenced by
      *>   data-name-1"              -> OK  13.18.43.4 13) a)
      *>   so 3 and 5 are written (status 00, 00); 9 is above integer-3
      *>   python scripts/spec/cite.py --check 13.18.43.4 "the execution
      *>   of the REWRITE or WRITE statement is unsuccessful"
      *>                             -> OK  13.18.43.4 14)
      *>   python scripts/spec/cite.py --check 9.1.13.7 "an attempt is
      *>   made to write or rewrite a record that is larger than the
      *>   largest or smaller than the smallest record allowed by the
      *>   RECORD IS VARYING clause"  -> OK  9.1.13.7 4) a)
      *>   so the third WRITE gives status 44. The two READs give back
      *>   python scripts/spec/cite.py --check 13.18.43.4 "the contents
      *>   of the data item referenced by data-name-1 will indicate the
      *>   number of bytes in the record just read"
      *>                             -> OK  13.18.43.4 15)
      *>   VAR-LEN 03 and then 05 (status 00).
      *> 40: PGE, LINAGE IS PGE-SIZE LINES WITH FOOTING AT PGE-FOOT, the
      *>   container's 4 and 3, read when OPEN OUTPUT completed
      *>   python scripts/spec/cite.py --check 13.18.34.4 "At the
      *>   completion of an OPEN statement with the OUTPUT phrase"
      *>                             -> OK  13.18.34.4 6) b) 1.
      *>   Four plain WRITEs, page size 4 and footing start 3, give
      *>   the answers docs/CONFORMANCE.md pins for the GR26 boundary
      *>   (pb686_linage_gr26_boundary, the PLN file): NO-EOP, EOP, EOP,
      *>   EOP. A footing start or page size read wrongly changes them.
      *> 50: SORT RIN to ROUT, both relative, KEYs IN-KEY and OUT-KEY.
      *>  python scripts/spec/cite.py --check 14.9.40.4 "After execution
      *>   of the SORT statement, the content of the relative key data
      *>   item indicates the last record returned to the file"
      *>                             -> OK  14.9.40.4 15)
      *>   OUT-KEY is 0003 afterwards; the owner reads ROUT back in key
      *>   order: AAA 0001, BBB 0002, CCC 0003 (the GR25 move again).
      *>
      *> WHY EACH LEG CAN FAIL: a place read by item that the contained
      *> program's table does not hold stops the compilation (RND-KEY,
      *> SEQ-KEY, VAR-LEN, PGE-SIZE, PGE-FOOT, IN-KEY, OUT-KEY); a wrong
      *> storage would store the key, the length or the status into
      *> the contained program's own member, so the owner would show
      *> 0000 or the old value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4454.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQR ASSIGN TO "pb4454-seqr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS SEQ-KEY FILE STATUS IS SEQ-STAT.
           SELECT RND ASSIGN TO "pb4454-rnd.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RND-KEY FILE STATUS IS RND-STAT.
           SELECT VARF ASSIGN TO "pb4454-var.dat"
               FILE STATUS IS VAR-STAT.
           SELECT PGE ASSIGN TO "pb4454-pge.dat".
           SELECT RIN ASSIGN TO "pb4454-rin.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS IN-KEY.
           SELECT ROUT ASSIGN TO "pb4454-rout.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS OUT-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD SEQR IS GLOBAL.
       01 SEQR-REC PIC X(3).
       FD RND IS GLOBAL.
       01 RND-REC PIC X(3).
       FD VARF IS GLOBAL
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS
           DEPENDING ON VAR-LEN.
       01 VARF-REC PIC X(5).
       FD PGE IS GLOBAL LINAGE IS PGE-SIZE LINES
           WITH FOOTING AT PGE-FOOT.
       01 PGE-REC PIC X(4).
       FD RIN IS GLOBAL.
       01 RIN-REC PIC X(3).
       FD ROUT IS GLOBAL.
       01 ROUT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 SEQ-KEY PIC 9(4) VALUE 0.
       01 SEQ-STAT PIC XX.
       01 RND-KEY PIC 9(4) VALUE 0.
       01 RND-STAT PIC XX.
       01 VAR-LEN PIC 9(2) VALUE 0.
       01 VAR-STAT PIC XX.
       01 PGE-SIZE PIC 9(2) VALUE 4.
       01 PGE-FOOT PIC 9(2) VALUE 3.
       01 IN-KEY PIC 9(4) VALUE 0.
       01 OUT-KEY PIC 9(4) VALUE 0.
       01 PHASE PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RND
           CLOSE RND
           OPEN I-O RND
           MOVE 10 TO PHASE
           MOVE 5 TO RND-KEY
           CALL "PB4454I" USING PHASE
           DISPLAY "RND-STAT=" RND-STAT
           CALL "PB4454I" USING PHASE
           DISPLAY "RND-STAT=" RND-STAT
           MOVE 11 TO PHASE
           CALL "PB4454I" USING PHASE
           DISPLAY "RND-STAT=" RND-STAT
           MOVE 7 TO RND-KEY
           CALL "PB4454I" USING PHASE
           DISPLAY "RND-STAT=" RND-STAT
           MOVE 5 TO RND-KEY
           READ RND
           DISPLAY "OWNER READ " RND-KEY " " RND-REC
           CLOSE RND
           MOVE 20 TO PHASE
           CALL "PB4454I" USING PHASE
           DISPLAY "SEQ-KEY=" SEQ-KEY " SEQ-STAT=" SEQ-STAT
           MOVE 21 TO PHASE
           CALL "PB4454I" USING PHASE
           DISPLAY "SEQ-KEY=" SEQ-KEY " SEQ-STAT=" SEQ-STAT
           MOVE 22 TO PHASE
           CALL "PB4454I" USING PHASE
           DISPLAY "SEQ-STAT=" SEQ-STAT
           MOVE 23 TO PHASE
           CALL "PB4454I" USING PHASE
           OPEN OUTPUT VARF
           MOVE 3 TO VAR-LEN
           MOVE 30 TO PHASE
           CALL "PB4454I" USING PHASE
           DISPLAY "VAR-STAT=" VAR-STAT
           MOVE 5 TO VAR-LEN
           CALL "PB4454I" USING PHASE
           DISPLAY "VAR-STAT=" VAR-STAT
           MOVE 9 TO VAR-LEN
           CALL "PB4454I" USING PHASE
           DISPLAY "VAR-STAT=" VAR-STAT
           CLOSE VARF
           OPEN INPUT VARF
           MOVE 0 TO VAR-LEN
           MOVE 31 TO PHASE
           CALL "PB4454I" USING PHASE
           DISPLAY "VAR-LEN=" VAR-LEN " VAR-STAT=" VAR-STAT
           CALL "PB4454I" USING PHASE
           DISPLAY "VAR-LEN=" VAR-LEN " VAR-STAT=" VAR-STAT
           CLOSE VARF
           OPEN OUTPUT PGE
           MOVE 40 TO PHASE
           CALL "PB4454I" USING PHASE
           CLOSE PGE
           OPEN OUTPUT RIN
           MOVE "CCC" TO RIN-REC
           WRITE RIN-REC
           MOVE "AAA" TO RIN-REC
           WRITE RIN-REC
           MOVE "BBB" TO RIN-REC
           WRITE RIN-REC
           CLOSE RIN
           MOVE 50 TO PHASE
           CALL "PB4454I" USING PHASE
           DISPLAY "OUT-KEY=" OUT-KEY
           OPEN INPUT ROUT
           PERFORM 3 TIMES
               READ ROUT
               DISPLAY ROUT-REC " " OUT-KEY
           END-PERFORM
           CLOSE ROUT
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4454I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-WORK ASSIGN TO "pb4454-sw.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SORT-WORK.
       01 SORT-REC PIC X(3).
       LINKAGE SECTION.
       01 PHASE PIC 9(2).
       PROCEDURE DIVISION USING PHASE.
       MAIN-PARA.
           EVALUATE PHASE
           WHEN 10
               MOVE "ZZZ" TO RND-REC
               WRITE RND-REC
                   INVALID KEY DISPLAY "10 INVALID KEY"
                   NOT INVALID KEY DISPLAY "10 WRITTEN"
               END-WRITE
           WHEN 11
               READ RND
                   INVALID KEY DISPLAY "11 NO RECORD"
                   NOT INVALID KEY DISPLAY "11 READ " RND-REC
               END-READ
           WHEN 20
               OPEN OUTPUT SEQR
               MOVE "ONE" TO SEQR-REC
               WRITE SEQR-REC
               MOVE "TWO" TO SEQR-REC
               WRITE SEQR-REC
               MOVE "THR" TO SEQR-REC
               WRITE SEQR-REC
               CLOSE SEQR
           WHEN 21
               OPEN INPUT SEQR
               PERFORM 3 TIMES
                   READ SEQR NEXT
                   DISPLAY "21 READ " SEQR-REC
               END-PERFORM
           WHEN 22
               READ SEQR NEXT
                   AT END DISPLAY "22 AT END"
                   NOT AT END DISPLAY "22 READ " SEQR-REC
               END-READ
           WHEN 23
               CLOSE SEQR
           WHEN 30
               MOVE "ABCDE" TO VARF-REC
               WRITE VARF-REC
           WHEN 31
               READ VARF
                   AT END DISPLAY "31 AT END"
                   NOT AT END DISPLAY "31 READ"
               END-READ
           WHEN 40
               MOVE "AAAA" TO PGE-REC
               WRITE PGE-REC
                   AT END-OF-PAGE DISPLAY "P1 EOP"
                   NOT AT END-OF-PAGE DISPLAY "P1 NO-EOP"
               END-WRITE
               MOVE "BBBB" TO PGE-REC
               WRITE PGE-REC
                   AT END-OF-PAGE DISPLAY "P2 EOP"
                   NOT AT END-OF-PAGE DISPLAY "P2 NO-EOP"
               END-WRITE
               MOVE "CCCC" TO PGE-REC
               WRITE PGE-REC
                   AT END-OF-PAGE DISPLAY "P3 EOP"
                   NOT AT END-OF-PAGE DISPLAY "P3 NO-EOP"
               END-WRITE
               MOVE "DDDD" TO PGE-REC
               WRITE PGE-REC
                   AT END-OF-PAGE DISPLAY "P4 EOP"
                   NOT AT END-OF-PAGE DISPLAY "P4 NO-EOP"
               END-WRITE
           WHEN 50
               SORT SORT-WORK ON ASCENDING KEY SORT-REC
                   USING RIN GIVING ROUT
           END-EVALUATE
           EXIT PROGRAM.
       END PROGRAM PB4454I.
       END PROGRAM PB4454.
      *>--- test
      *> id: pb4454_global_file_operand_under_unnamed_root
      *> rules: [GR-13.18.27.4-2, GR-12.4.5.13.4-2, GR-14.9.51.4-29, GR-14.9.51.4-32]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB4454, review round 1 R1-1. The file clause operands of
      *> a GLOBAL file sit under a level-01 entry that has no data-name:
      *> the container OUTERG describes the GLOBAL relative file RFL
      *> with RELATIVE KEY RK and FILE STATUS FS, and the GLOBAL
      *> sequential file SFL with FILE STATUS SFS. RK and FS are
      *> subordinate to one unnamed 01 group and SFS to another.
      *>   python scripts/spec/cite.py --check 13.18.20.3 "If the
      *>   entry-name clause is not specified in a data description
      *>   entry, a report group description entry, or a screen
      *>   description entry, the word FILLER is assumed"
      *>                           -> OK  13.18.20.3 2)
      *> so a level-01 entry written without a name is a legal home for
      *> a named elementary item, and RK, FS and SFS are ordinary named
      *> items of OUTERG that the contained programs may not name.
      *>   python scripts/spec/cite.py --check 12.4.5.13.4 "The relative
      *>   key data item associated with the execution of an
      *>   input-output statement is the data item referenced by
      *>   data-name-1"            -> OK  12.4.5.13.4 2)
      *> RFL is ACCESS MODE RANDOM and is opened I-O, so the governing
      *> rules are the random-access branch of the WRITE rule and the
      *> I-O insert rule, not the sequential branch (29) a), where the
      *> operating environment moves the record number into the key):
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the access
      *>   mode of the write file connector is random or dynamic, prior
      *>   to the execution of the WRITE statement the value of the
      *>   relative key data item shall be initialized by the runtime
      *>   element with the relative record number to be associated
      *>   with the record that is to be written"
      *>                           -> OK  14.9.51.4 29) b)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "That record is
      *>   then released to the operating environment by the execution
      *>   of the WRITE statement"
      *>                           -> OK  14.9.51.4 32)
      *> INNERG writes RFL once with RK = 2 set by the owner: the key is
      *> the caller's input and is not overwritten, so record 2 is
      *> released, status 00, RK stays 0002. INNERS writes SFL once:
      *> status 00 reaches SFS in the container.
      *>
      *> EXPECTED OUTPUT, LINE BY LINE:
      *> RK=0002 FS=00 (INNERG's WRITE used the container's key and
      *>   stored the status into the container's FS)
      *> SFS=00        (INNERS's WRITE stored the container's SFS)
      *>
      *> WHY EACH LEG CAN FAIL: a clause operand under an unnamed root
      *> that the contained program's table does not hold stops the
      *> compilation (RK, FS, SFS); a wrong storage would show 0000 or
      *> spaces in the container.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFL ASSIGN TO "pb4454-fl-rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
           SELECT SFL ASSIGN TO "pb4454-fl-seq.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SFS.
       DATA DIVISION.
       FILE SECTION.
       FD RFL IS GLOBAL.
       01 RFL-REC PIC X(3).
       FD SFL IS GLOBAL.
       01 SFL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 FILLER.
           05 RK PIC 9(4) VALUE 0.
           05 FS PIC XX.
       01 FILLER.
           05 SFS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFL
           CLOSE RFL
           OPEN I-O RFL
           MOVE 2 TO RK
           CALL "INNERG"
           DISPLAY "RK=" RK " FS=" FS
           CLOSE RFL
           OPEN OUTPUT SFL
           CALL "INNERS"
           DISPLAY "SFS=" SFS
           CLOSE SFL
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER.
           05 LOC PIC 9(4) VALUE 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ZZZ" TO RFL-REC
           WRITE RFL-REC
           EXIT PROGRAM.
       END PROGRAM INNERG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO SFL-REC
           WRITE SFL-REC
           EXIT PROGRAM.
       END PROGRAM INNERS.
       END PROGRAM OUTERG.
      *>--- test
      *> id: pb4454_contained_io_on_global_file_assign_using
      *> rules: [GR-13.18.27.4-2, GR-14.9.40.4-15]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4454, the ASSIGN ... USING operand. The container
      *> PB4454U describes the GLOBAL file DYN, assigned by the content
      *> of its local item FNAME. The contained program PB4454UI opens,
      *> writes and sorts DYN; it cannot name FNAME.
      *>   python scripts/spec/cite.py --check 9.1.21 "whose content at
      *>   the time an OPEN, SORT, or MERGE statement for that file is
      *>   executed uniquely identifies the specific physical file to
      *>   be accessed"             -> OK  9.1.21
      *>  python scripts/spec/cite.py --check 8.4.5 "Name resolution for
      *>   any implicitly referenced data item in a procedure division
      *>   statement always occurs during processing of the source
      *>   element that contains the explicit specification
      *>   establishing that implicit reference"  -> OK  8.4.5
      *> So the contained OPEN and the contained SORT name the physical
      *> file by the content of FNAME, the container's item.
      *>
      *> EXPECTED OUTPUT. FNAME holds "pb4454-using.dat", the literal
      *> the container's second file CHK is assigned to, so CHK is the
      *> same physical file:
      *> phase 1: OPEN OUTPUT DYN, three WRITEs, CLOSE: status 00
      *>   (DYN-STAT is DYN's FILE STATUS item in the container). CHK
      *>   reads the first record written: CCCCC.
      *> phase 2: SORT ... USING DYN GIVING OUTF opens DYN by the same
      *>   content; the records come back in ascending order,
      *>   AAAAA BBBBB CCCCC; status 00.
      *> phase 3: FNAME names a file that does not exist; OPEN INPUT of
      *>   a file that is not OPTIONAL gives status 35
      *>   python scripts/spec/cite.py --check 9.1.13.6 "an OPEN
      *>   statement with the INPUT, I-O, or EXTEND phrase is
      *>   attempted on a file that is not described as optional and
      *>   the physical file is not present"  -> OK  9.1.13.6 5)
      *>
      *> WHY EACH LEG CAN FAIL: with FNAME unread, phase 1 would not
      *> create the file CHK reads and phase 3 could not tell a missing
      *> file from an unnamed one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4454U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN ASSIGN USING FNAME
               FILE STATUS IS DYN-STAT.
           SELECT CHK ASSIGN TO "pb4454-using.dat".
       DATA DIVISION.
       FILE SECTION.
       FD DYN IS GLOBAL.
       01 DYN-REC PIC X(5).
       FD CHK.
       01 CHK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 FNAME PIC X(16) VALUE "pb4454-using.dat".
       01 DYN-STAT PIC XX.
       01 PHASE PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO PHASE
           CALL "PB4454UI" USING PHASE
           DISPLAY "DYN-STAT=" DYN-STAT
           OPEN INPUT CHK
           READ CHK
           DISPLAY "CHK READ " CHK-REC
           CLOSE CHK
           MOVE 2 TO PHASE
           CALL "PB4454UI" USING PHASE
           DISPLAY "DYN-STAT=" DYN-STAT
           MOVE "pb4454-absent.d" TO FNAME
           MOVE 3 TO PHASE
           CALL "PB4454UI" USING PHASE
           DISPLAY "DYN-STAT=" DYN-STAT
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4454UI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "pb4454-sorted.dat".
           SELECT SORT-WORK ASSIGN TO "pb4454-usw.dat".
       DATA DIVISION.
       FILE SECTION.
       FD OUTF.
       01 OUTF-REC PIC X(5).
       SD SORT-WORK.
       01 SORT-REC PIC X(5).
       LINKAGE SECTION.
       01 PHASE PIC 9.
       PROCEDURE DIVISION USING PHASE.
       MAIN-PARA.
           EVALUATE PHASE
           WHEN 1
               OPEN OUTPUT DYN
               MOVE "CCCCC" TO DYN-REC
               WRITE DYN-REC
               MOVE "AAAAA" TO DYN-REC
               WRITE DYN-REC
               MOVE "BBBBB" TO DYN-REC
               WRITE DYN-REC
               CLOSE DYN
           WHEN 2
               SORT SORT-WORK ON ASCENDING KEY SORT-REC
                   USING DYN GIVING OUTF
               OPEN INPUT OUTF
               PERFORM 3 TIMES
                   READ OUTF
                   DISPLAY "SORTED " OUTF-REC
               END-PERFORM
               CLOSE OUTF
           WHEN 3
               OPEN INPUT DYN
           END-EVALUATE
           EXIT PROGRAM.
       END PROGRAM PB4454UI.
       END PROGRAM PB4454U.
