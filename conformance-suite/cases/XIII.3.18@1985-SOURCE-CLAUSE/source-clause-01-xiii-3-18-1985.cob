      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_18_2
      *> rules: [1985-FMT-XIII.3.18.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.18.2 (THE SOURCE CLAUSE). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 5.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9 SOURCE IS 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf09_08
      *> rules: [1985-GR-XIII.3.18.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.18.4 GR1 - the implicit MOVEs of SOURCE clauses
      *> are executed when the RWCS formats the print lines, just before
      *> the report group is presented.
      *>   cite.py: OK  §1985:XIII.3.18.4 GR1 "It is at this time that
      *>     the implicit MOVE statements specified by SOURCE clauses
      *>     are executed"
      *>   cite.py: OK  §1985:XIII.3.20.4 GR11 "If there is a USE BEFORE
      *>     REPORTING procedure that refers to the data-name of the
      *>     report group, the USE procedure is executed"
      *> DERIVATION. For a detail, the USE BEFORE REPORTING procedure
      *> (11b) runs before the lines are formatted and presented (11e);
      *> it adds 10 to WS-X, so the GENERATEs with WS-X 1 and 2 print
      *> D=11 and D=12. The final control footing is formatted at
      *> TERMINATE (§1985:XIII.3.20.4 GR6), after WS-X became 50: F=50.
      *> Fails with D=01 / D=02 if SOURCE is moved when GENERATE starts,
      *> or F=12 if the footing's SOURCE is captured at the last
      *> GENERATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0908.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf0908.txt".
           SELECT CHK ASSIGN TO "g85bf0908.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC 99    VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "D=".
           05  COLUMN 3 PIC 99 SOURCE WS-X.
       01  CF-F TYPE CF FINAL LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "F=".
           05  COLUMN 3 PIC 99 SOURCE WS-X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DE-SEC SECTION.
           USE BEFORE REPORTING DE-1.
       DE-PARA.
           ADD 10 TO WS-X.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE 1 TO WS-X.
           GENERATE DE-1.
           MOVE 2 TO WS-X.
           GENERATE DE-1.
           MOVE 50 TO WS-X.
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
       END PROGRAM G85BF0908.
      *>--- test
      *> id: pb5775-source-homonym-85
      *> rules: [1985-SR-XIII.3.18.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5775. §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK): "For each nonunique
      *> user-defined name that is explicitly referenced, uniqueness must be
      *> established through a sequence of qualifiers which precludes any
      *> ambiguity of reference." Working-Storage DFLD and report entry DFLD are two
      *> declarations of one user-defined name, and SOURCE DFLD
      *> names it unqualified: the program is refused, and DFLD OF R1 is the
      *> spelling of the report entry. A compiler that resolves the report
      *> group name in a namespace of its own compiles it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "srchom.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-REC.
           05 DFLD PIC X(3) VALUE "WSV".
       REPORT SECTION.
       RD R1.
       01 DET TYPE IS DETAIL.
           02 LINE PLUS 1.
               03 DFLD COLUMN 1 PIC X(3) VALUE "RPV".
               03 COLUMN 6 PIC X(3) SOURCE DFLD.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPF.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb6754-source-counter-of-other-report
      *> rules: [1985-SR-XIII.3.18.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6754. §1985:XIII.3.18.3 SR1 admits a SOURCE operand that is a
      *> "Sum counter that is part of the report within which the SOURCE clause
      *> appears". R1 and R2 each define a sum counter SC ("The highest permissible
      *> qualifier of a sum counter is the report-name", §1985:XIII.3.19.3 SR5), and R1's
      *> SOURCE SC OF R2 names the OTHER report's counter: refused as COBOL2144
      *> (SR1), not as an unqualified-counter error (COBOL2145) the program is
      *> free of.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6754A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb6754a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01 WS-A.
           05 WAMT PIC 99 VALUE 5.
           05 WBMT PIC 99 VALUE 7.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WAMT.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 999 SUM WAMT.
           05 COLUMN 6 PIC 999 SOURCE SC OF R2.
       RD R2 CONTROL IS FINAL
           PAGE LIMIT 20 LINES.
       01 D2 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WBMT.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 999 SUM WBMT.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPF.
           INITIATE R1 R2.
           GENERATE D1.
           GENERATE D2.
           GENERATE D2.
           TERMINATE R1 R2.
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
