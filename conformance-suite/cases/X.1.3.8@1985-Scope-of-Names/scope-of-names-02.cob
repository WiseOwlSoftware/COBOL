      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5980-own-data-item-hides-global-file-open-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5980. A refusal at 85. §1985:X.1.3.8.2 GR3a (cite.py:
      *> OK): "If the name is declared in program B, the object in
      *> program B is the referenced object." The container declares
      *> file F GLOBAL; the contained program declares its own data
      *> item F. There F names that data item, so OPEN OUTPUT F names
      *> no file and is refused (COBOL1639). The refusal says what F
      *> names here, with its line, and that it hides the container's
      *> GLOBAL file-name; it never says that no SELECT gives the
      *> name, which one does. A compiler that opens the container's
      *> file, or whose refusal sends the programmer to a file
      *> description that exists, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p5980o.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F GLOBAL.
       01  FR  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-1.
           CALL "P5980I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F   PIC X VALUE "D".
       PROCEDURE DIVISION.
       B-1.
           OPEN OUTPUT F.
           EXIT PROGRAM.
       END PROGRAM P5980I.
       END PROGRAM P5980O.
      *>--- test
      *> id: pb5980-own-data-item-hides-global-file-read-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5980. A refusal at 85. §1985:X.1.3.8.2 GR3a (cite.py:
      *> OK): "If the name is declared in program B, the object in
      *> program B is the referenced object." The container declares
      *> file F GLOBAL; the contained program declares its own data
      *> item F. READ F there names that data item, so the statement
      *> names no file and is refused (COBOL1639). The refusal names
      *> the hiding data item and the GLOBAL file-name it hides, as
      *> the OPEN of the same name does (the record verbs share the
      *> file-name resolution with OPEN). A compiler whose READ
      *> refusal says no SELECT gives the name fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p5980r.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F GLOBAL.
       01  FR  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-1.
           CALL "P5980J".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F   PIC X VALUE "D".
       PROCEDURE DIVISION.
       B-1.
           READ F AT END CONTINUE
           END-READ.
           EXIT PROGRAM.
       END PROGRAM P5980J.
       END PROGRAM P5980R.
      *>--- test
      *> id: pb5980-own-data-item-hides-global-record-entry-write-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5980 (review R1-1). A refusal at 85. §1985:X.1.3.8.2 GR3a (cite.py:
      *> OK): "If the name is declared in program B, the object in
      *> program B is the referenced object." The container's FD F has no
      *> GLOBAL clause but its level-1 entry FR does, so FR is a GLOBAL
      *> record-name; the contained program declares
      *> its own data item FR. WRITE FR there names that data item, so it
      *> is no logical record and is refused (COBOL1757); the refusal names
      *> the hiding data item and the GLOBAL record-name it hides, never
      *> that no file description entry has such a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p5980e.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR  GLOBAL PIC X(3).
       PROCEDURE DIVISION.
       MAIN-1.
           CALL "P5980EJ".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980EJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FR  PIC X(3) VALUE "DDD".
       PROCEDURE DIVISION.
       B-1.
           WRITE FR.
           EXIT PROGRAM.
       END PROGRAM P5980EJ.
       END PROGRAM P5980E.
      *>--- test
      *> id: pb5980-own-data-item-hides-global-record-write-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5980 (review R1-1). A refusal at 85. §1985:X.1.3.8.2 GR3a (cite.py:
      *> OK): "If the name is declared in program B, the object in
      *> program B is the referenced object." The container's FD F is GLOBAL,
      *> so its record FR is a GLOBAL name; the contained program declares
      *> its own data item FR. WRITE FR there names that data item, so it
      *> is no logical record and is refused (COBOL1757); the refusal names
      *> the hiding data item and the GLOBAL record-name it hides, never
      *> that no file description entry has such a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p5980w.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F GLOBAL.
       01  FR  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-1.
           CALL "P5980WJ".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5980WJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FR  PIC X(3) VALUE "DDD".
       PROCEDURE DIVISION.
       B-1.
           WRITE FR.
           EXIT PROGRAM.
       END PROGRAM P5980WJ.
       END PROGRAM P5980W.
      *>--- test
      *> id: pb5975-own-index-name-hides-global-data-85
      *> rules: [1985-GR-X.1.3.8.2-3, GR-8.4.6.2.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5975. A refusal at 85. §1985:X.1.3.8 (cite.py: OK):
      *> "a program's reference to such a name, even when it is a
      *> different type of user-defined word, is to the object which
      *> that program describes rather than to the object, possessing
      *> the same name, described in another program"; §1985:X.1.3.8.2
      *> GR3a (cite.py: OK): "If the name is declared in program B,
      *> the object in program B is the referenced object." The
      *> container declares 01 XN GLOBAL; the contained program
      *> declares its own index-name XN (INDEXED BY XN). There XN
      *> names that index-name, so OCCURS ... DEPENDING ON XN names no
      *> data item and is refused (COBOL0851, "declared as an
      *> index-name"). A compiler whose data-name lookup ranks only
      *> some classes against the container's global data item takes
      *> the container's XN (value 2) as the object, compiles, and
      *> prints AB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P75XO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XN PIC 9 VALUE 2 GLOBAL.
       PROCEDURE DIVISION.
       P-1.
           CALL "P75XI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P75XI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 E PIC X OCCURS 3 INDEXED BY XN.
       01 V.
          02 F PIC X OCCURS 1 TO 3 DEPENDING ON XN.
       PROCEDURE DIVISION.
       I-1.
           MOVE "ABC" TO V
           DISPLAY V
           EXIT PROGRAM.
       END PROGRAM P75XI.
       END PROGRAM P75XO.
      *>--- test
      *> id: pb5976-own-condition-name-hides-global-report-85
      *> rules: [1985-GR-X.1.3.8.2-3, GR-8.4.6.2.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5976. A refusal at 85. §1985:X.1.3.8 (cite.py: OK):
      *> "a program's reference to such a name, even when it is a
      *> different type of user-defined word, is to the object which
      *> that program describes"; §1985:X.1.3.8.2 GR3a (cite.py: OK):
      *> "If the name is declared in program B, the object in program
      *> B is the referenced object." The container declares RD R1
      *> GLOBAL; the contained program declares its own level-88 R1
      *> (line 47). There R1 names that condition-name, so TERMINATE
      *> R1 names no report (§1985:XIII.4.7.3 SR1) and is refused
      *> (COBOL1757), and the refusal says that R1 here is the
      *> condition-name at line 47, which hides the container's
      *> report-name. A compiler that terminates the container's
      *> report, or refuses without naming the hider, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P76TO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p76t.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       REPORT SECTION.
       RD R1 GLOBAL.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF
           INITIATE R1
           CALL "P76TI"
           CLOSE RPF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P76TI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC 9 VALUE 1.
           88 R1 VALUE 1.
       PROCEDURE DIVISION.
       I-1.
           TERMINATE R1
           EXIT PROGRAM.
       END PROGRAM P76TI.
       END PROGRAM P76TO.
      *>--- test
      *> id: 1985-GR-X_1_3_8_3-p1
      *> rules: [1985-GR-X.1.3.8.3-p1]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8.3 p1 (Scope of Names). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T GLOBAL.
          05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       P-1.
           MOVE "ABC" TO T.
           SET IX TO 1.
           CALL "XIN".
           DISPLAY "OUTER E(IX)=" E (IX).
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       PROCEDURE DIVISION.
       I-1.
           SET IX TO 3.
           DISPLAY "INNER E(IX)=" E (IX).
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT.
      *>--- test
      *> id: pb5924-index-name-qualified-set-85
      *> rules: [1985-GR-X.1.3.8.3-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.3 (cite.py: OK): "Index-names cannot be qualified"
      *> SET IX OF TBL: a qualified index-name is refused at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  TBL OCCURS 3 TIMES INDEXED BY IX PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO GRP.
           SET IX OF TBL TO 2.
           DISPLAY TBL (IX).
           STOP RUN.
      *>--- test
      *> id: pb5924-index-name-qualified-subscript-85
      *> rules: [1985-GR-X.1.3.8.3-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.3 (cite.py: OK): "Index-names cannot be qualified"
      *> TBL (IX IN GRP): a qualified index-name used as a subscript is refused at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXQUAL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  TBL OCCURS 3 TIMES INDEXED BY IX PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO GRP.
           SET IX TO 2.
           DISPLAY TBL (IX IN GRP).
           STOP RUN.
      *>--- test
      *> id: pb5924-index-name-unqualified-85
      *> rules: [1985-GR-X.1.3.8.3-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.3 (cite.py: OK): "Index-names cannot be qualified"
      *> The unqualified index-name subscripts a qualified table reference: legal, prints the second element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  TBL OCCURS 3 TIMES INDEXED BY IX PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO GRP.
           SET IX TO 2.
           DISPLAY TBL OF GRP (IX).
           EXIT PROGRAM.
       END PROGRAM IXOK.
      *>--- test
      *> id: 1985-SR-X_1_3_8_1-1
      *> rules: [1985-SR-X.1.3.8.1-1]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8.1 SR1 (Scope of Names). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OUTER START".
           CALL "INNER".
           CALL "P2".
           DISPLAY "OUTER END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER CALLED".
           EXIT PROGRAM.
       END PROGRAM INNER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2.
       PROCEDURE DIVISION.
       P2-PARA.
           CALL "INNER"
               ON EXCEPTION DISPLAY "INNER NOT IN P2 SCOPE"
               NOT ON EXCEPTION DISPLAY "INNER REACHED FROM P2"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM P2.
       END PROGRAM OUTER.
