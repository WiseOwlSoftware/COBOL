*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4432_if_names_own_constant_name_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 review R1-1 (the reverse arm) - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the
*> item in source element B is the referenced item." PB4432W declares the GLOBAL item X with the condition-name RELF;
*> PB4432X, contained in it, declares its own constant-name RELF (5) and writes IF RELF. In PB4432X, RELF is the literal
*> 5 (ISO 13.10.4 GR1), which is none of the conditions of 8.8.4 (COBOL2318). Fails if the statement is accepted and
*> tests the container's condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 1.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4432X".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF CONSTANT AS 5.
       PROCEDURE DIVISION.
           IF RELF DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4432X.
       END PROGRAM PB4432W.
*>--- test
*> id: pb4432_if_names_own_file_name_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 review R1-1 (the reverse arm) - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the
*> item in source element B is the referenced item." PB4432AA declares the GLOBAL item X with the condition-name RELF;
*> PB4432AB, contained in it, declares its own file RELF (SELECT RELF, FD RELF) and writes IF RELF. In PB4432AB, RELF is
*> its file-name, which identifies no data item (COBOL1639). Fails if the statement is accepted and tests the
*> container's condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 1.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4432AB".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb4432.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RR PIC X.
       PROCEDURE DIVISION.
           IF RELF DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4432AB.
       END PROGRAM PB4432AA.
*>--- test
*> id: pb4432_if_names_own_index_name_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 review R1-1 (the reverse arm) - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the
*> item in source element B is the referenced item." PB4432S declares the GLOBAL item X with the condition-name RELF;
*> PB4432T, contained in it, declares its own table T1 INDEXED BY RELF and writes IF RELF. In PB4432T, RELF is its
*> index-name, which is no identifier (COBOL1637), so the IF cannot take it as a condition. Fails if the statement is
*> accepted and tests the container's condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 1.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4432T".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E PIC X OCCURS 3 INDEXED BY RELF.
       PROCEDURE DIVISION.
           IF RELF DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4432T.
       END PROGRAM PB4432S.
*>--- test
*> id: pb4432_odo_names_own_condition_name_hiding_container_global_constant_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source element B is the
*> referenced item." PB4432H declares the constant-name RELF IS GLOBAL (a CONSTANT entry, ISO 13.10); PB4432J, contained
*> in it, declares its own condition-name RELF and writes OCCURS DEPENDING ON RELF. PB4432J's condition-name is the
*> referenced item, and it identifies no data item (COBOL0851, "is declared as a condition-name"). Fails if the clause
*> is refused as a constant-name (the farther declaration).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF CONSTANT GLOBAL AS 5.
       PROCEDURE DIVISION.
           CALL "PB4432J".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
          88 RELF VALUE 1.
       01 T.
          05 E PIC X OCCURS 1 TO 3 DEPENDING ON RELF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB4432J.
       END PROGRAM PB4432H.
*>--- test
*> id: pb4432_odo_names_own_condition_name_hiding_container_global_index_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 - ISO 8.4.6.2.1 1): the set of names consists of "all names that are defined in source element B and all
*> global names" of its containers, and 3) a): "If the name is declared in source element B, the item in source element B
*> is the referenced item." PB4432F declares the GLOBAL table T1 whose INDEXED BY phrase names RELF; PB4432G, contained in
*> it, declares its own condition-name RELF and writes OCCURS DEPENDING ON RELF. PB4432G's condition-name is the
*> referenced item, and it identifies no data item (COBOL0851, "is declared as a condition-name"). Fails if the clause
*> is refused as an index-name (the farther declaration).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS GLOBAL.
          05 E PIC X OCCURS 3 INDEXED BY RELF.
       PROCEDURE DIVISION.
           CALL "PB4432G".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
          88 RELF VALUE 1.
       01 T.
          05 E2 PIC X OCCURS 1 TO 3 DEPENDING ON RELF.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB4432G.
       END PROGRAM PB4432F.
*>--- test
*> id: pb4432_perform_varying_names_own_condition_name_hiding_container_global_index_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source element B is the
*> referenced item." PB4432K declares the GLOBAL table T1 whose INDEXED BY phrase names RELF; PB4432L, contained in it,
*> declares its own condition-name RELF and writes PERFORM VARYING RELF. PB4432L's condition-name is the referenced item,
*> and it identifies no data item (COBOL1639), so the varying position cannot take it. Fails if the statement is
*> accepted and varies the container's index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS GLOBAL.
          05 E PIC X OCCURS 3 INDEXED BY RELF.
       PROCEDURE DIVISION.
           CALL "PB4432L".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
           PERFORM VARYING RELF FROM 1 BY 1 UNTIL RELF > 2
               CONTINUE
           END-PERFORM.
           GOBACK.
       END PROGRAM PB4432L.
       END PROGRAM PB4432K.
*>--- test
*> id: pb4432_set_to_true_names_own_capacity_register_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 review R1-1 (the reverse arm) - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the
*> item in source element B is the referenced item." PB4432Y declares the GLOBAL item X with the condition-name CAP;
*> PB4432Z, contained in it, declares its own dynamic table whose CAPACITY IN phrase names the register CAP (ISO
*> 13.18.38.3 SR30: a data-name of its entry's source element) and writes SET CAP TO TRUE. In PB4432Z, CAP is that
*> register, not a condition-name (COBOL1639). Fails if the statement is accepted and sets the container's X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 0.
          88 CAP VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4432Z".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP.
       PROCEDURE DIVISION.
           SET CAP TO TRUE.
           EXIT PROGRAM.
       END PROGRAM PB4432Z.
       END PROGRAM PB4432Y.
*>--- test
*> id: pb4432_set_to_true_names_own_index_name_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4432 review R1-1 (the reverse arm) - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the
*> item in source element B is the referenced item." PB4432U declares the GLOBAL item X with the condition-name RELF;
*> PB4432V, contained in it, declares its own table T1 INDEXED BY RELF and writes SET RELF TO TRUE. In PB4432V, RELF is
*> its index-name, not a condition-name (COBOL1639), so the condition-only position of SET Format 4 refuses it. Fails if
*> the statement is accepted and sets the container's X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 0.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4432V".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E PIC X OCCURS 3 INDEXED BY RELF.
       PROCEDURE DIVISION.
           SET RELF TO TRUE.
           EXIT PROGRAM.
       END PROGRAM PB4432V.
       END PROGRAM PB4432U.
*>--- test
*> id: pb4433_evaluate_subscripts_own_scalar_data_item_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4433 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source element B is the
*> referenced item." PB4433U declares the condition-name RELF under its GLOBAL group G; PB4433V, contained in it, declares
*> its own scalar data item RELF and writes EVALUATE RELF (1) WHEN 3. The selection subject is PB4433V's item with a
*> subscript, and 8.4.2.3.3 SR2 ("If a subscript is specified, the data description entry describing
*> qualified-data-name-1 ... shall contain an OCCURS clause or shall be subordinate to a data description entry that
*> contains an OCCURS clause") refuses it (COBOL2096), the verdict the same reference draws with no level-88 of the
*> spelling. Fails if the subject is classed as a condition-name (COBOL1639, or a Table 15 pairing error), or accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4433U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 K PIC 9 VALUE 1.
             88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4433V".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4433V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           EVALUATE RELF (1)
               WHEN 3
                   DISPLAY "B"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB4433V.
       END PROGRAM PB4433U.
*>--- test
*> id: pb4433_if_subscripts_own_scalar_data_item_hiding_container_global_condition_name
*> rules: [GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4433 - ISO 8.4.6.2.1 3) a): "If the name is declared in source element B, the item in source element B is the
*> referenced item." PB4433S declares the condition-name RELF under its GLOBAL group G; PB4433T, contained in it, declares
*> its own scalar data item RELF and writes IF RELF (1). A bare operand of IF admits a data item, so RELF (1) is PB4433T's
*> item with a subscript, and 8.4.2.3.3 SR2 ("If a subscript is specified, the data description entry describing
*> qualified-data-name-1 ... shall contain an OCCURS clause or shall be subordinate to a data description entry that
*> contains an OCCURS clause") refuses it (COBOL2096), the verdict the same reference draws with no level-88 of the
*> spelling. Fails if the reference is told the position requires a condition-name (COBOL1639), or is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4433S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 K PIC 9 VALUE 1.
             88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4433T".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4433T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF RELF (1)
               DISPLAY "A"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4433T.
       END PROGRAM PB4433S.
