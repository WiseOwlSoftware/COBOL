*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5786_own_data_item_hides_container_global_file_name
*> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB5786 - ISO 8.4.6.2.1 3) a), the reverse arm: PB5786C declares the file GX IS GLOBAL; PB5786D, contained in it,
*> declares its own data item GX and writes OPEN OUTPUT GX. GX there is B's data-name, which is no file-name (COBOL1639).
*> Fails if the OPEN is accepted and opens the container's file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GX ASSIGN TO "PB5786C.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD GX IS GLOBAL.
       01 GXR PIC X(4).
       PROCEDURE DIVISION.
       PA.
           CALL "PB5786D".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GX PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       PB.
           OPEN OUTPUT GX.
           EXIT PROGRAM.
       END PROGRAM PB5786D.
       END PROGRAM PB5786C.
*>--- test
*> id: pb5786_own_file_name_hides_container_global_data_item
*> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB5786 - ISO 8.4.6.2.1 1): the set of names is "all names that are defined in source element B and all global
*> names" of its containers, and 3) a): "If the name is declared in source element B, the item in source element B is the
*> referenced item." PB5786A declares the data item FX IS GLOBAL; PB5786B, contained in it, declares its own file FX and
*> writes MOVE "LOCL" TO FX. FX there is B's file-name, which identifies no data item (COBOL1639, "is a file-name"). Fails
*> if the MOVE is accepted and changes the container's item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FX GLOBAL PIC X(4) VALUE "GLOB".
       PROCEDURE DIVISION.
       PA.
           CALL "PB5786B".
           DISPLAY "A FX=" FX.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "PB5786B.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 FXR PIC X(4).
       PROCEDURE DIVISION.
       PB.
           MOVE "LOCL" TO FX.
           EXIT PROGRAM.
       END PROGRAM PB5786B.
       END PROGRAM PB5786A.
*>--- test
*> id: pb4432_qualified_condition_name_beside_own_capacity_register
*> rules: [GR-8.4.6.2.1-2]
*> accept: [2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB4432 review R2-2 - ISO 8.4.6.2.1 2): "If only one item is identified, it is the referenced item." Rule 1
*> applies qualification over the whole set before rule 3 ranks it by source element. PB4432AJ declares the GLOBAL
*> item X with the condition-name CAP; PB4432AK, contained in it, declares a dynamic table whose CAPACITY IN phrase
*> names the register CAP (ISO 13.18.38.3 SR30). The written qualifier OF X reaches only the condition-name, so CAP OF X
*> identifies one item - the container's level-88 - although PB4432AK's own register CAP is declared nearer.
*> EXPECTED OUTPUT, DERIVED: X holds 0, so IF CAP OF X is false: NOT; SET CAP OF X TO TRUE makes X equal the VALUE of
*> CAP, 1, so IF CAP OF X is then true: COND.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4432AJ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X IS GLOBAL PIC 9 VALUE 0.
   88 CAP VALUE 1.
PROCEDURE DIVISION.
    CALL "PB4432AK".
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4432AK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TBL.
   05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP.
PROCEDURE DIVISION.
    IF CAP OF X DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
    SET CAP OF X TO TRUE.
    IF CAP OF X DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
    EXIT PROGRAM.
END PROGRAM PB4432AK.
END PROGRAM PB4432AJ.
*>--- test
*> id: pb163_global_local_storage
*> rules: [GR-8.4.6.2.1-2, SR-13.18.27.3-1, GR-13.18.27.4-2, FMT-13.18.27.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB163 - ISO 13.18.27.3 SR1b: GLOBAL may be specified on a level-1 entry in the file,
      *> working-storage, LOCAL-STORAGE, or linkage section. The registration pass scanned WS only, so a
      *> GLOBAL LOCAL-STORAGE item was UNDEFINED in every containee (COBOL1639 on conforming source).
      *> Derived: the containee reads the container's per-activation LS through the containment bridge
      *> (13.18.27 GR2) - SEES=0007.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLSP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS-X GLOBAL PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           CALL "GLSC"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLSC.
       PROCEDURE DIVISION.
       P.
           DISPLAY "SEES=" LS-X
           GOBACK.
       END PROGRAM GLSC.
       END PROGRAM GLSP.
*>--- test
*> id: pb4219_apply_commit_own_condition_name_beats_container_global_file
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4219 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source element B is
*> the referenced item." PB4219D declares the file RELF IS GLOBAL; PB4219E, contained in it, declares its own
*> condition-name RELF and writes APPLY COMMIT ON RELF. PB4219E's condition-name is the referenced item, and a
*> condition-name is not a data item, so the clause's identifier-1 references no data item (COBOL1639, "is declared as a
*> condition-name"). Fails if the clause is accepted, or refused under SR11 about the container's file (the farther
*> declaration).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb4219d.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS GLOBAL.
       01 RR PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
          88 RELF VALUE "A".
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB4219E.
       END PROGRAM PB4219D.
*>--- test
*> id: pb4219_own_condition_name_hides_container_global_data_item
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4219 (the data-name / condition-name sibling) - ISO 8.4.6.2.1 1): the set of names is "all names that are
*> defined in source element B and all global names" of its containers, and 3) a): "If the name is declared in source
*> element B, the item in source element B is the referenced item." PB4219F declares the data item RELF IS GLOBAL;
*> PB4219G, contained in it, declares its own condition-name RELF and writes DISPLAY RELF. PB4219G's condition-name is
*> the referenced item, and it identifies no data item (COBOL1639, "is a condition-name"). Fails if the statement is
*> accepted and displays the container's 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 7 GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB4219G".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY RELF.
           EXIT PROGRAM.
       END PROGRAM PB4219G.
       END PROGRAM PB4219F.
*>--- test
*> id: pb4219_own_data_item_hides_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4219 (the data-name / condition-name sibling) - ISO 8.4.6.2.1 3) a): "If the name is declared in source
*> element B, the item in source element B is the referenced item." PB4219H declares the condition-name RELF under its
*> GLOBAL group G; PB4219J, contained in it, declares its own numeric data item RELF and writes IF RELF. PB4219J's data
*> item is the referenced item, and a numeric data item is no conditional expression (COBOL2318). Fails if the
*> statement is accepted and tests the container's condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 K PIC 9 VALUE 1.
             88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4219J".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF RELF DISPLAY "TRUE" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4219J.
       END PROGRAM PB4219H.
*>--- test
*> id: pb4219_search_all_relation_names_own_data_item_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4219 review R1-1 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source
*> element B is the referenced item." PB4219W declares the GLOBAL table T whose KEY K carries the condition-name RELF;
*> PB4219X, contained in it, declares its own numeric data item RELF and writes SEARCH ALL E ... WHEN RELF (IX) = 1.
*> RELF names PB4219X's data item, which is not referenced in the KEY phrase of E (14.9.37.3 SR8, COBOL1965); it is
*> not a condition-name written as the comparison's receiving operand. Fails if the statement is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T GLOBAL.
          05 E OCCURS 3 ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC 9.
                88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4219X".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           SEARCH ALL E AT END DISPLAY "END"
             WHEN RELF (IX) = 1 DISPLAY "HIT"
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB4219X.
       END PROGRAM PB4219W.
*>--- test
*> id: pb4219_search_all_when_names_own_data_item_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4219 review R1-1 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source
*> element B is the referenced item." PB4219U declares the GLOBAL table T whose KEY K carries the condition-name RELF;
*> PB4219V, contained in it, declares its own numeric data item RELF and writes SEARCH ALL E ... WHEN RELF (IX). RELF
*> names PB4219V's data item, and a WHEN phrase without a relational operator is 14.9.37.2 Format 2's
*> condition-name-1 alternative (COBOL1639, worded as a data item that hides the container's condition-name). Fails if
*> the statement is accepted and searches on the container's condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T GLOBAL.
          05 E OCCURS 3 ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC 9.
                88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4219V".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           SEARCH ALL E AT END DISPLAY "END"
             WHEN RELF (IX) DISPLAY "HIT"
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB4219V.
       END PROGRAM PB4219U.
*>--- test
*> id: pb4219_set_names_own_data_item_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4219 review R1-1 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source
*> element B is the referenced item." PB4219S declares the condition-name RELF under its GLOBAL group G; PB4219T,
*> contained in it, declares its own numeric data item RELF and writes SET RELF TO TRUE. RELF names PB4219T's data
*> item, and 14.9.39.3 SR6 requires a condition-name associated with a conditional variable (COBOL1639, worded as a
*> data item that hides the container's condition-name). Fails if the statement is accepted and sets the container's
*> conditional variable K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 K PIC 9 VALUE 1.
             88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4219T".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4219T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           SET RELF TO TRUE.
           EXIT PROGRAM.
       END PROGRAM PB4219T.
       END PROGRAM PB4219S.
*>--- test
*> id: pb4432_display_names_own_condition_name_hiding_container_global_capacity_register
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 (the capacity-register sibling) - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the
*> item in source element B is the referenced item." PB4432M declares the GLOBAL record TBL whose dynamic table names the
*> capacity register CAP (ISO 13.18.38.3 SR30: a data-name of its entry's source element); PB4432N, contained in it,
*> declares its own condition-name CAP and writes DISPLAY CAP. PB4432N's condition-name is the referenced item, and it
*> identifies no data item (COBOL1639). Fails if the statement is accepted and displays the container's register.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL IS GLOBAL.
          05 WE PIC 9(3) OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 4.
       PROCEDURE DIVISION.
           CALL "PB4432N".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
          88 CAP VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY CAP.
           GOBACK.
       END PROGRAM PB4432N.
       END PROGRAM PB4432M.
*>--- test
*> id: pb4432_if_names_own_capacity_register_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 review R1-1 (the reverse arm) - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the
*> item in source element B is the referenced item." PB4432AE declares the GLOBAL item X with the condition-name CAP;
*> PB4432AF, contained in it, declares its own dynamic table whose CAPACITY IN phrase names the register CAP (ISO
*> 13.18.38.3 SR30: a data-name of its entry's source element) and writes IF CAP. In PB4432AF, CAP is that numeric
*> register, which is none of the conditions of 8.8.4 (COBOL2318). Fails if the statement is accepted and tests the
*> container's condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 1.
          88 CAP VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4432AF".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP.
       PROCEDURE DIVISION.
           IF CAP DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4432AF.
       END PROGRAM PB4432AE.
