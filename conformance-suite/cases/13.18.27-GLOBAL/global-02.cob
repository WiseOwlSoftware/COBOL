      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4305-global-in-linkage-at-85
      *> rules: [SR-13.18.27.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_global_in_linkage_2002. COBOL-85 did not allow GLOBAL
      *>   in the linkage section (2002 Annex F.2 item 61). Expected:
      *>   COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NGL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X GLOBAL.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           EXIT PROGRAM.
      *>--- test
      *> id: pb4305_global_in_linkage_2002
      *> rules: [SR-13.18.27.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 13.18.27.3 SR1 b): GLOBAL may be written on a
      *>   level-1 entry "specified in the file, working-storage,
      *>   local-storage, or linkage section" (2002 Annex F.2 item 61).
      *>   L is a GLOBAL linkage record of a called program, read by
      *>   the program it contains. Expected: "ABC". It fails if GLOBAL
      *>   is refused in the linkage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305GL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB4305GS" USING W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305GS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3) GLOBAL.
       PROCEDURE DIVISION USING L.
       MAIN-S.
           CALL "PB4305GT"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305GT.
       PROCEDURE DIVISION.
       MAIN-T.
           DISPLAY L
           GOBACK.
       END PROGRAM PB4305GT.
       END PROGRAM PB4305GS.
       END PROGRAM PB4305GL.
      *>--- test
      *> id: pb5073-global-data-name-duplicated
      *> rules: [SR-13.18.27.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5073 - 2023:8.4.2.1 (the same sentence in 1985:IV.4.3.8.1): "The same name shall not be used both as the name of
      *>   an item possessing the global attribute and as the name of any other data item described in the source element that
      *>   describes that global data item." (cite.py: OK). DUP-NAME is the name of the GLOBAL item and of an item of GRP, and no
      *>   statement references it, so no uniqueness-of-reference rule is involved. conformance:pb5073_global_name_unique_beside_
      *>   qualified_locals is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-NAME PIC X VALUE "A" GLOBAL.
       01  GRP.
           02  DUP-NAME PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5073-global-data-name-duplicated-by-type-copy
      *> rules: [SR-13.18.27.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5073 review R1-1 - 2023:8.4.2.1 (cite.py: OK): a GLOBAL name is no other data item's name in the source element.
      *>   2023:13.18.57.4 GR1 (cite.py: OK): the TYPE clause is "as though the data description identified by type-name-1 had
      *>   been coded in place", so V.G is a data item named G beside the GLOBAL item G. Nothing references G. The refusal is reported at V, the entry
      *>   whose TYPE clause brought the copy in (kb/Work PB5629), not at G of the TYPEDEF T, which is legal on its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  G PIC X.
       01  G PIC X GLOBAL.
       01  V TYPE T.
       PROCEDURE DIVISION.
       P-MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5073_global_name_unique_beside_qualified_locals
      *> rules: [SR-13.18.27.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5073 - the LEGAL side of the global-name uniqueness rule. 1985:IV.4.3.8.1 and 2023:8.4.2.1 forbid one name for
      *> a global item AND another data item of its source element; a NON-global name two items share stays legal, told apart
      *> by qualification (2023:8.4.2.2.3), and a GLOBAL name that no other item of the element spells is legal.
      *> conformance:negative/pb5073-global-data-name-duplicated is the refused side.
      *> RULE: cite.py --check "§2023:8.4.2.1" "The same name shall not be used both as the name of an item possessing the
      *>   global attribute and as the name of any other data item described in the source element that describes that global
      *>   data item" -> OK.
      *> DERIVATION. G-ONLY is global and spelled by one item. A is spelled by an item of GRP1 and an item of GRP2, neither
      *> global, so A OF GRP1 and A OF GRP2 name two items ("X", "Y"). The contained program reads G-ONLY through its global
      *> attribute (2023:13.18.27.4 GR2) and displays "G".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-ONLY PIC X VALUE "G" GLOBAL.
       01  GRP1.
           02  A PIC X VALUE "X".
       01  GRP2.
           02  A PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY A OF GRP1 A OF GRP2 G-ONLY
           CALL "PB5073Q"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073Q.
       PROCEDURE DIVISION.
       Q-MAIN.
           DISPLAY G-ONLY
           EXIT PROGRAM.
       END PROGRAM PB5073Q.
       END PROGRAM PB5073P.
      *>--- test
      *> id: pb6074_global_data_name_duplicated_by_same_as_copy
      *> rules: [SR-13.18.27.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6074 item 4 - the SAME AS arm of the copy clash that pb5073-global-data-name-duplicated-by-type-copy pins for TYPE.
      *>   §2023:13.18.49.4 GR1 (cite.py: OK): the effect of SAME AS is as though the data description of data-name-1 "had been coded in
      *>   place of the SAME AS clause", so V holds a data item named G, and §2023:8.4.2.1 (cite.py: OK) forbids G beside the GLOBAL
      *>   item G. Two refusals follow: SRC's own G (a data item named G beside the GLOBAL G) and
      *>   the copy under V; the second is reported at V, the entry whose SAME AS clause brought it in (kb/Work PB5629), and its message
      *>   says so, which is the text this case's diagnostics file expects. Nothing references G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6074S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05  G PIC X.
       01  G PIC X GLOBAL.
       01  V SAME AS SRC.
       PROCEDURE DIVISION.
       P-MAIN.
           STOP RUN.
      *>--- test
      *> id: pb369_global_file_use_selection
      *> rules: [SR-13.18.27.3-1, GR-14.9.49.4-4]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.4 GR4 (FORMATS 1 AND 2), the Format-1 half: for an
      *> I-O exception raised by a statement in a contained program the
      *> declarative selected is a) the qualifying declarative in the
      *> source element that contains the statement, else b) a qualifying
      *> declarative with the GLOBAL attribute in the next inclusive
      *> directly containing source element, repeated outward (kb/Work
      *> PB369; the Format-2 half is pb369_global_report_use_selection).
      *> GF is a GLOBAL file (§2023:13.18.27.3 SR1d) whose OPEN INPUT fails:
      *> the file does not exist and is not OPTIONAL, status 35.
      *>   PB369GFA: USE GLOBAL AFTER ERROR ON GF   -> "OUTER-GLOBAL"
      *>   PB369GFB (in A): its OWN USE AFTER ERROR ON GF (the inherited
      *>     global file-name, §2023:13.18.27.4 GR2)     -> "B-OWN"
      *>   PB369GFC (in B): no declaratives.
      *> B's OPEN -> a) B's own beats A's GLOBAL one:      "B-OWN 35"
      *> C's OPEN -> B's is not GLOBAL, so b) goes to A:   "OUTER-GLOBAL 35"
      *> A's OPEN -> a) A's own:                           "OUTER-GLOBAL 35"
      *> EDITION: nested programs, GLOBAL and USE are COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369GFA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "pb369gf-does-not-exist.dat"
               FILE STATUS IS GF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD GF GLOBAL.
       01 GF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 GF-ST PIC XX VALUE "00" GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
       A-D1-P.
           DISPLAY "OUTER-GLOBAL " GF-ST.
       END DECLARATIVES.
       A-MAIN SECTION.
       A-1.
           CALL "PB369GFB".
           OPEN INPUT GF.
           DISPLAY "A DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369GFB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       B-D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON GF.
       B-D1-P.
           DISPLAY "B-OWN " GF-ST.
       END DECLARATIVES.
       B-MAIN SECTION.
       B-1.
           OPEN INPUT GF.
           CALL "PB369GFC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369GFC.
       PROCEDURE DIVISION.
       C-1.
           OPEN INPUT GF.
           EXIT PROGRAM.
       END PROGRAM PB369GFC.
       END PROGRAM PB369GFB.
       END PROGRAM PB369GFA.
      *>--- test
      *> id: pb369_global_report_use_selection
      *> rules: [SR-13.18.27.3-1, GR-14.9.49.4-4, GR-14.9.49.4-8, FMT-14.9.49.2]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.18.27.3 SR1e permits GLOBAL on a report description
      *> entry; §2023:13.18.27.4 GR1 makes the report-name and every data-name
      *> subordinate to it (its groups, its sum counter TOT-N) global
      *> names, and GR2 lets a directly OR indirectly contained program
      *> reference them without describing them again (kb/Work PB369).
      *> §2023:14.9.49.4 GR4 (FORMATS 1 AND 2) selects the USE BEFORE REPORTING
      *> declarative per STATEMENT: a) the qualifying declarative in the
      *> source element that contains the GENERATE / TERMINATE, else b) a
      *> qualifying declarative with the GLOBAL attribute in the next
      *> inclusive directly containing source element, repeated outward.
      *>   PB369GRA (declares R-1 GLOBAL):
      *>     GLOBAL on DET-1 and TOT, NON-global on DET-2.
      *>   PB369GRB (in A): its own non-global declarative on DET-1.
      *>   PB369GRC (in B): no declaratives at all.
      *> A: GENERATE DET-1 -> a) A's own          "A-GLOBAL DET-1 N=1"
      *>    GENERATE DET-2 -> a) A's own          "A-LOCAL  DET-2 N=1"
      *> B: GENERATE DET-1 -> a) B's own beats A  "B-OWN    DET-1 N=2"
      *>    GENERATE DET-2 -> A's is not GLOBAL, so b) finds none: nothing
      *> C: GENERATE DET-1 -> B's is not GLOBAL, so b) goes on to A
      *>                                          "A-GLOBAL DET-1 N=3"
      *>    TOT-N = 1+1+2+2+3 = 9 (§2023:13.18.54.4 GR7c.1 - WS-N is added
      *>    at every GENERATE for the report); PAGE-COUNTER OF R-1 = 1.
      *>    TERMINATE R-1 -> the CF FINAL group TOT: C none, B none, A's
      *>    GLOBAL one (GR4 b) twice removed)     "A-GLOBAL TOT   T= 9"
      *> The FD is GLOBAL too: §2023:14.9.16.3 SR3 and §2023:14.9.46.3 SR2 require it
      *> of a contained GENERATE / TERMINATE (the refused shape is
      *> conformance:cases/14.9.16-GENERATE/pb369-contained-report-file-not-global).
      *> The report file is not read back: the LINE SEQUENTIAL
      *> organization that would read it is a COBOL-2023 introduction.
      *> EDITION: Report Writer, nested programs, GLOBAL and USE BEFORE
      *> REPORTING are all COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369GRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb369gra.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       01 WS-T PIC 99 VALUE 0 GLOBAL.
       01  WS-N-E PIC X.
       01  WS-T-E PIC Z9.
       REPORT SECTION.
       RD R-1 IS GLOBAL CONTROL IS FINAL
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 25.
       01 DET-1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-N.
       01 DET-2 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "X".
       01 TOT TYPE CF FINAL LINE PLUS 1.
          02 TOT-N COLUMN 1 PIC 99 SUM WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-D1 SECTION.
           USE GLOBAL BEFORE REPORTING DET-1.
       A-D1-P.
           MOVE WS-N TO WS-N-E
           DISPLAY "A-GLOBAL DET-1 N=" WS-N-E.
       A-D2 SECTION.
           USE BEFORE REPORTING DET-2.
       A-D2-P.
           MOVE WS-N TO WS-N-E
           DISPLAY "A-LOCAL  DET-2 N=" WS-N-E.
       A-D3 SECTION.
           USE GLOBAL BEFORE REPORTING TOT.
       A-D3-P.
           MOVE TOT-N TO WS-T.
           MOVE WS-T TO WS-T-E
           DISPLAY "A-GLOBAL TOT   T=" WS-T-E.
       END DECLARATIVES.
       A-MAIN SECTION.
       A-1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           MOVE 1 TO WS-N.
           GENERATE DET-1.
           GENERATE DET-2.
           CALL "PB369GRB".
           CLOSE RPT.
           DISPLAY "A DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369GRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       B-D1 SECTION.
           USE BEFORE REPORTING DET-1.
       B-D1-P.
           MOVE WS-N TO WS-N-E
           DISPLAY "B-OWN    DET-1 N=" WS-N-E.
       END DECLARATIVES.
       B-MAIN SECTION.
       B-1.
           MOVE 2 TO WS-N.
           GENERATE DET-1.
           GENERATE DET-2.
           DISPLAY "B GENERATED DET-2".
           CALL "PB369GRC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369GRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-T-E PIC Z9.
       PROCEDURE DIVISION.
       C-1.
           MOVE 3 TO WS-N.
           GENERATE DET-1.
           MOVE TOT-N TO WS-T.
           MOVE WS-T TO WS-T-E
           DISPLAY "C TOT-N=" WS-T-E.
           MOVE PAGE-COUNTER OF R-1 TO WS-T.
           MOVE WS-T TO WS-T-E
           DISPLAY "C PAGE-COUNTER=" WS-T-E.
           TERMINATE R-1.
           EXIT PROGRAM.
       END PROGRAM PB369GRC.
       END PROGRAM PB369GRB.
       END PROGRAM PB369GRA.
      *>--- test
      *> id: pb1242-same-record-area-global-fd
      *> rules: [SR-13.18.27.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1242 - F1's file description entry carries GLOBAL.
      *>   cite.py --check 13.18.27.3 "If the SAME RECORD AREA clause is specified for several files, the record description" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1242N12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1242N121.dat".
           SELECT F2 ASSIGN TO "PB1242N122.dat".
           SELECT F3 ASSIGN TO "PB1242N123.dat".
           SELECT S1 ASSIGN TO "PB1242N12s.dat".
           SELECT R1 ASSIGN TO "PB1242N12r.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb1242-same-record-area-global-record
      *> rules: [SR-13.18.27.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1242 - F1's record description entry carries GLOBAL.
      *>   cite.py --check 13.18.27.3 "If the SAME RECORD AREA clause is specified for several files, the record description" -> OK
      *> COBOL2738 (same-clause-rule). The positive twin is conformance/2002/pb1087_same_clauses_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1242N13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1242N131.dat".
           SELECT F2 ASSIGN TO "PB1242N132.dat".
           SELECT F3 ASSIGN TO "PB1242N133.dat".
           SELECT S1 ASSIGN TO "PB1242N13s.dat".
           SELECT R1 ASSIGN TO "PB1242N13r.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6) GLOBAL.
       FD F2.
       01 F2-REC PIC X(6).
       FD F3.
       01 F3-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       FD R1 REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb1193_global_record_under_local_fd
      *> rules: [SR-13.18.27.3-3, SR-14.9.35.3-3, SR-14.9.51.3-21]
      *> accept: [85]
      *>---
      *> kb/Work PB1193 - a GLOBAL clause on a file-section level-1
      *> record under an FD WITHOUT GLOBAL makes the RECORD-NAME a
      *> global name while the FILE stays the container's alone.
      *> RULE (13.18.27.3 SR1 b): "The GLOBAL clause may be specified
      *> only in the following entries: ... A data description entry
      *> whose level-number is 1 that is specified in the file,
      *> working-storage, local-storage, or linkage section."
      *> RULE (13.18.27.4 GR1): a data-name "described using a GLOBAL
      *> clause is a global name"; GR2: "A statement in a program
      *> contained directly or indirectly within a program that
      *> describes a global name may reference that name without
      *> describing it again."
      *> The contained PB1193C reads and moves into R1 (legal); the
      *> container alone WRITEs it (14.9.51.3 SR21 forbids the WRITE in
      *> PB1193C - negative pb1193-write-global-record-local-fd). The
      *> GLOBAL FD F2's record R2 is written by the contained program,
      *> which SR21 admits.
      *> cite.py --check 13.18.27.3 "A data description entry whose
      *>   level-number is 1 that is specified in the file, working-
      *>   storage, local-storage, or linkage section." -> OK 1) b)
      *> cite.py --check 14.9.51.3 "If record-name-1 is defined in a
      *>   containing program and is referenced in a contained program"
      *>   -> OK 21)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1193F1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "PB1193F2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5) GLOBAL.
       FD F2 GLOBAL.
       01 R2 PIC X(5).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT F1 F2
           MOVE "OUTER" TO R1
           CALL "PB1193C"
           WRITE R1
           CLOSE F1 F2
           OPEN INPUT F1 F2
           READ F1 AT END DISPLAY "F1 EOF".
           DISPLAY "F1 " R1
           READ F2 AT END DISPLAY "F2 EOF".
           DISPLAY "F2 " R2
           CLOSE F1 F2
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193C.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "C " R1
           MOVE "INNER" TO R1
           MOVE "WROTE" TO R2
           WRITE R2
           EXIT PROGRAM.
       END PROGRAM PB1193C.
       END PROGRAM PB1193M.
      *>--- test
      *> id: pb1193-write-global-record-local-fd
      *> rules: [SR-13.18.27.3-3, SR-14.9.51.3-21]
      *> portable: unverified
      *>---
      *> kb/Work PB1193 - a contained program WRITEs a record that is a
      *> global name through its OWN GLOBAL clause (13.18.27.3 SR1 b)
      *> while its file description entry has no GLOBAL clause.
      *> RULE (14.9.51.3 SR21): "If record-name-1 is defined in a
      *> containing program and is referenced in a contained program,
      *> the file description entry for the file-name associated with
      *> record-name-1 shall contain a GLOBAL clause."
      *> cite.py --check 14.9.51.3 "If record-name-1 is defined in a
      *>   containing program and is referenced in a contained program,
      *>   the file description entry for the file-name associated with
      *>   record-name-1 shall contain a GLOBAL clause." -> OK 21)
      *> Before the fix the WRITE was refused only because the record
      *> was "not a logical record of any file description entry" - a
      *> false reason. COBOL1757 now names SR21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1193N1.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CALL "PB1193N1C"
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N1C.
       PROCEDURE DIVISION.
           MOVE "INNER" TO R1
           WRITE R1
           EXIT PROGRAM.
       END PROGRAM PB1193N1C.
       END PROGRAM PB1193N1.
