      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_9_2
      *> rules: [1985-FMT-XIII.3.9.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.2 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 19 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE OMITTED
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL
           LINE NUMBER IS PLUS 1.
           05  COLUMN 1 SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-10
      *> rules: [1985-SR-XIII.3.9.3-10]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR10 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 10 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS 1.
           05  PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5310_sum_counter_occurs_depending_object
      *> rules: [1985-SR-XIII.3.9.3-10]
      *> accept: [85]
      *>---
      *> kb/Work PB5310 - 1985:XIII.3.9.3 SR10d: "Data-name-1 may be
      *> referenced only if the entry defines a sum counter" (cite.py:
      *> OK). The rule limits WHICH report entry a reference may name, not
      *> where it is written; 1985 has no rule barring a data division
      *> clause from naming a sum counter (that is ISO/IEC 1989:2002
      *> 13.7.5.1.3, refused from 2002 by
      *> 13.8.6.2.3-Report-Items/pb1046-report-item-as-occurs-depending-
      *> object). The OCCURS DEPENDING ON object "must describe an
      *> integer" (VI 5.8.3 SR6), and the counter KTOT of PIC 9(3) does.
      *> So TAB's current extent is KTOT's value.
      *> DERIVATION (W-V = 2): after INITIATE, MOVE 3 TO KTOT (a sum
      *> counter may be altered in the procedure division) gives TAB 3
      *> occurrences: LENGTH(TAB) = 3 and MOVE "ABCDEFGHI" TO TAB moves
      *> ABC. GENERATE DET adds W-V to the CF FINAL counter (XIII 3.19.4
      *> GR: summed at each GENERATE of a detail group), so KTOT is 5:
      *> LENGTH(TAB) = 5 and the MOVE moves ABCDE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5310A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "pb5310a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 2.
       01  W-LX.
           05  W-L PIC 9.
       01  TAB.
           05  TE PIC X OCCURS 1 TO 9 TIMES DEPENDING ON KTOT.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE W-V.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RFILE.
           INITIATE RPT.
           MOVE 3 TO KTOT.
           COMPUTE W-L = FUNCTION LENGTH (TAB).
           MOVE "ABCDEFGHI" TO TAB.
           DISPLAY "[" TAB "] " W-LX.
           GENERATE DET.
           COMPUTE W-L = FUNCTION LENGTH (TAB).
           MOVE "ABCDEFGHI" TO TAB.
           DISPLAY "[" TAB "] " W-LX.
           TERMINATE RPT.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM PB5310A.
      *>--- test
      *> id: pb6026-elementary-entry-name-referenced-85
      *> rules: [1985-SR-XIII.3.9.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB6026. A format 3 (elementary) entry: 1985:XIII.3.9.3
      *> SR10d, "Data-name-1 is optional but may be specified in any
      *> entry. Data-name-1 may be referenced only if the entry defines
      *> a sum counter." DI defines none, so MOVE DI is refused at 85
      *> (COBOL5092) citing SR10d; the 01 entry's data-name is held to
      *> SR5 and a group entry's to SR7 (1985-SR-XIII_3_9_3-5, -7), so
      *> a message that cites SR10d for those, or SR5 for this one,
      *> fails one of the three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6026C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb6026c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W PIC X(3).
       REPORT SECTION.
       RD  R1.
       01  DA TYPE DETAIL LINE PLUS 1.
           05  DI COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P0.
           MOVE DI TO W.
           STOP RUN.
      *>--- test
      *> id: pb5310_nested_global_sum_counter_odo_object
      *> rules: [1985-SR-XIII.3.9.3-10, 1985-GR-X.1.3.8.2-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5310 review R1-1 sweep - the nested program PB53GI
      *> declares no counter KTOT, so the name is the GLOBAL report RPT's
      *> counter of the containing program (1985:X.1.3.8.2 GR1: the set
      *> of names "consists of all names which are defined in program B
      *> and all global names which are defined in program A"; cite.py:
      *> OK), and at 85 it may be an OCCURS DEPENDING ON object
      *> (XIII.3.9.3 SR10d). The extent is read from the container's
      *> counter: this compiled to C# naming a counter field the nested
      *> program does not have (CS0103) before the fix.
      *> DERIVATION: MOVE 4 TO KTOT alters RPT's counter; TAB has 4
      *> occurrences after MOVE "ABCDE" TO TAB: [ABCD]. MOVE 2 TO KTOT
      *> gives 2 occurrences: [AB].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB53GO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb53go.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF IS GLOBAL REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W-V PIC 9(3) VALUE 2.
       REPORT SECTION.
       RD RPT IS GLOBAL CONTROL FINAL.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9(3) SOURCE W-V.
       01 TYPE CF FINAL LINE PLUS 1.
          05 KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB53GI".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB53GI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPG ASSIGN TO "pb53gi.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPG REPORT IS RPU.
       WORKING-STORAGE SECTION.
       01 X-V PIC 9(3) VALUE 3.
       01 TAB.
          05 TE PIC X OCCURS 1 TO 5 DEPENDING ON KTOT.
       REPORT SECTION.
       RD RPU CONTROL FINAL.
       01 DM TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9(3) SOURCE X-V.
       PROCEDURE DIVISION.
       INNER-PARA.
           MOVE 4 TO KTOT.
           MOVE "ABCDE" TO TAB.
           DISPLAY "[" TAB "]".
           MOVE 2 TO KTOT.
           DISPLAY "[" TAB "]".
           EXIT PROGRAM.
       END PROGRAM PB53GI.
       END PROGRAM PB53GO.
      *>--- test
      *> id: pb5310_nested_sum_counter_hides_global
      *> rules: [1985-SR-XIII.3.9.3-10, 1985-GR-X.1.3.8.2-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5310 review R1-1 - a sum counter named as the OCCURS
      *> DEPENDING ON object of a nested program's Working-Storage item
      *> (legal at 85, 1985:XIII.3.9.3 SR10d) resolves by the same scope
      *> rule as every name: 1985:X.1.3.8.2 GR3a "If the name is declared
      *> in program B, the object in program B is the referenced object"
      *> (cite.py: OK). The outer program's GLOBAL report RPT and the
      *> nested program's own report RPU each declare a CF FINAL sum
      *> counter KTOT, so in PB53NI the name KTOT is RPU's counter, not
      *> an ambiguity between the two.
      *> DERIVATION: PB53NI's MOVE 4 TO KTOT alters RPU's counter, so
      *> TAB's current extent is 4: MOVE "ABCDE" TO TAB moves ABCD and
      *> DISPLAY shows [ABCD]. MOVE 2 TO KTOT then gives TAB 2
      *> occurrences, whose content is AB: [AB].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB53NO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb53no.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF IS GLOBAL REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W-V PIC 9(3) VALUE 2.
       REPORT SECTION.
       RD RPT IS GLOBAL CONTROL FINAL.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9(3) SOURCE W-V.
       01 TYPE CF FINAL LINE PLUS 1.
          05 KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB53NI".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB53NI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPG ASSIGN TO "pb53ni.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPG REPORT IS RPU.
       WORKING-STORAGE SECTION.
       01 X-V PIC 9(3) VALUE 3.
       01 TAB.
          05 TE PIC X OCCURS 1 TO 5 DEPENDING ON KTOT.
       REPORT SECTION.
       RD RPU CONTROL FINAL.
       01 DM TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9(3) SOURCE X-V.
       01 TYPE CF FINAL LINE PLUS 1.
          05 KTOT COLUMN 1 PIC 9(3) SUM X-V.
       PROCEDURE DIVISION.
       INNER-PARA.
           MOVE 4 TO KTOT.
           MOVE "ABCDE" TO TAB.
           DISPLAY "[" TAB "]".
           MOVE 2 TO KTOT.
           DISPLAY "[" TAB "]".
           EXIT PROGRAM.
       END PROGRAM PB53NI.
       END PROGRAM PB53NO.
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-11
      *> rules: [1985-SR-XIII.3.9.3-11]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR11 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from written and run by the triage of
      *> the drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 FIRST DETAIL 3.
       01  RHG TYPE IS REPORT HEADING LINE NUMBER IS 1.
           05  PIC X(5) VALUE "HELLO".
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5243_table1_permitted_rows
      *> rules: [1985-SR-XIII.3.9.3-11]
      *> accept: [85]
      *>---
      *> kb/Work PB5243 - §1985:XIII.3.9.3 SR11 Table 1 (cite.py: OK), "Permissible Clause Combinations in Format 3 Entries": every row, as
      *> a program COBOL-85 must ACCEPT, including the one the 2023 screen used to refuse. "An 'M' indicates that the presence of the clause
      *> is mandatory. A 'P' ... permitted, but not required. A blank indicates that the clause is not permitted."
      *>   row 1  PIC M, SUM M, SIGN P, LINE P          U1: a SUM entry with no COLUMN clause (a counter that prints nowhere).
      *>   row 2  PIC, COLUMN, SUM M; BLANK WHEN ZERO, USAGE, SIGN, LINE P     S2.
      *>   row 3  PIC, SOURCE M; COLUMN, JUSTIFIED, GROUP INDICATE, USAGE, SIGN, LINE P   G1 prints (COLUMN 5); G2 has NO COLUMN
      *>          clause, "a 1985 entry with no COLUMN is not printed but is legal": the 2023 rule that JUSTIFIED needs a COLUMN clause
      *>          (§2023:13.15.3 SR15) refused it. (GROUP INDICATE without a COLUMN clause is refused: §1985:XIII.3.13.3 SR1, kb/Work PB5806.)
      *>   row 4  PIC, SOURCE M; COLUMN, BLANK WHEN ZERO, GROUP INDICATE, USAGE, SIGN, LINE P   B4.
      *>   row 5  PIC, COLUMN, VALUE M; JUSTIFIED, GROUP INDICATE, USAGE, SIGN, LINE P   V5.
      *> DERIVATION. One GENERATE with WS-C "QQ", WS-Z 0, WS-A 7. Detail line: G1 is the first presentation of its group (§1985:XIII.3.13.4
      *> GR1 a), so it presents WS-C, "QQ" moved to PIC X(5) JUSTIFIED RIGHT: "   QQ" in columns 5-9; B4 moves 0 to PIC 99 BLANK WHEN ZERO:
      *> two spaces in columns 11-12; V5 "ABC" in columns 14-16. The footing line has S2: the counter holds 7 (§1985:XIII.3.19.4 GR2 adds
      *> WS-A at the GENERATE), moved to PIC 99: "07".  The line is read back byte-wise, as conformance:pb541_report_national_item does.
      *> Each leg can fail: a binder that refuses a row (any of the five, or G2) stops at the translation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5243P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5243P.TXT".
           SELECT CHK ASSIGN TO "PB5243P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-C    PIC XX    VALUE "QQ".
       01  WS-Z    PIC 99    VALUE 0.
       01  WS-A    PIC 9     VALUE 7.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DET TYPE DE LINE PLUS 1.
           05  G1 COLUMN 5 PIC X(5) JUSTIFIED RIGHT SOURCE WS-C
               GROUP INDICATE.
           05  G2 PIC X(5) SOURCE WS-C JUSTIFIED RIGHT.
           05  B4 COLUMN 11 PIC 99 BLANK WHEN ZERO SOURCE WS-Z.
           05  V5 COLUMN 14 PIC X(3) JUSTIFIED RIGHT VALUE "ABC".
       01  CFT TYPE CF FINAL LINE PLUS 1.
           05  U1 PIC 99 SUM WS-A.
           05  S2 COLUMN 1 PIC 99 BLANK WHEN ZERO USAGE DISPLAY
               SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DET.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB5243P.
      *>--- test
      *> id: g85_bf09_04
      *> rules: [1985-SR-XIII.3.9.3-2, 1985-SR-XIII.3.9.3-7]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.9.3 SR2 - in a report group description entry the
      *> data-name comes right after the level-number and the other
      *> clauses may be written in any sequence.
      *> §1985:XIII.3.9.3 SR7 - in a format 2 entry data-name-1 is
      *> optional and, when present, may only qualify a sum counter
      *> reference.
      *>   cite.py: OK  §1985:XIII.3.9.3 SR2 "the clauses may be written
      *>     in any sequence"
      *>   cite.py: OK  §1985:XIII.3.9.3 SR7 "If present it may be used
      *>     only to qualify a sum counter reference"
      *>   cite.py: OK  §1985:XIII.3.19.4 GR5 "the data-name is the name
      *>     of the sum counter"
      *> DERIVATION. DE-1 writes LINE before TYPE; its items write
      *> SOURCE or VALUE before PICTURE and COLUMN: lines "3 X" and "4
      *> X" (SR2 pins these). CF-F has two format 2 entries named LN1
      *> and LN2 and one unnamed format 2 entry (SR7: optional). Each
      *> named entry holds a sum counter T; T IN LN1 and T IN LN2 are
      *> told apart only by the format 2 names (SR7 pins lines 1-2). T
      *> IN LN1 sums WS-K: 3 + 4 = 7. T IN LN2 writes SUM before PICTURE
      *> and COLUMN and sums WS-K and WS-J (10) on each GENERATE
      *> (§1985:XIII.3.19.4 GR2): 13 + 14 = 27. The USE BEFORE REPORTING
      *> procedure runs before CF-F is presented (§1985:XIII.3.20.4 GR10
      *> c): LN1 T=007, LN2 T=027. The printed lines are 07, ZZ (the
      *> unnamed line) and 027. Fails to translate if an order or the
      *> unnamed format 2 entry is refused, or with equal values if the
      *> qualification resolves to one counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0904.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf0904.txt".
           SELECT CHK ASSIGN TO "g85bf0904.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9     VALUE 0.
       01  WS-J    PIC 99    VALUE 10.
       01  WS-O    PIC 999.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-O-E PIC ZZ9.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 LINE PLUS 1 TYPE IS DETAIL.
           05  COLUMN 1 SOURCE WS-K PIC 9.
           05  VALUE "X" PIC X COLUMN 3.
       01  CF-F TYPE CONTROL FOOTING FINAL.
           05  LN1 LINE PLUS 1.
               10  T COLUMN 1 PIC 99 SUM WS-K.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX VALUE "ZZ".
           05  LN2 LINE PLUS 1.
               10  T SUM WS-K WS-J PIC 999 COLUMN 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SEC SECTION.
           USE BEFORE REPORTING CF-F.
       CF-PARA.
           MOVE T IN LN1 TO WS-O.
           MOVE WS-O TO WS-O-E
           DISPLAY "LN1 T=" WS-O-E.
           MOVE T IN LN2 TO WS-O.
           MOVE WS-O TO WS-O-E
           DISPLAY "LN2 T=" WS-O-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE 3 TO WS-K.
           GENERATE DE-1.
           MOVE 4 TO WS-K.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   IF WS-I NOT > 20
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85BF0904.
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-3
      *> rules: [1985-SR-XIII.3.9.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR3 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 15 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL1746 there; a compiler that
      *> accepts it fails. Placed from written and run by the
      *> witnesses-85m drafting pass (a first draft for a 1985 rule no
      *> pass had drafted, its expectation derived from the rule's text
      *> and its citations checked with cite.py) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGLVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGLVL.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               50  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-4
      *> rules: [1985-SR-XIII.3.9.3-4]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR4 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 17 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985
      *> audit's drafts pass (a draft that mismatched on an older build,
      *> re-run to MATCH with its expectation unchanged, witnesses-85g)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL.
           02  LINE 1.
               03  COLUMN 1 PIC X(5) VALUE "HELLO".
           02  LINE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_9_3-5
      *> rules: [1985-SR-XIII.3.9.3-5]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.9.3 SR5 (THE REPORT GROUP DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 24 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL5092 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY DETAIL-LINE.
           STOP RUN.
