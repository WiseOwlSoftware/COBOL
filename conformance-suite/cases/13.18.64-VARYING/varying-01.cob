      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1305-report-varying-85
      *> rules: [FMT-13.18.64.2]
      *> portable: unverified
      *>---
      *> kb/Work PB1305 - the report VARYING clause (§2023:13.18.64) is a
      *> COBOL-2002 introduction; COBOL-85 has no VARYING clause in a
      *> report group description entry, so the clause is refused at
      *> 85 by its introduction gate (COBOL0900). The positive twins
      *> are conformance:cases/13.18.64-VARYING/pb1305_report_varying_expression and
      *> conformance:cases/13.18.64-VARYING/pb1305_report_varying_standard_decimal.
      *> "Each entry containing a VARYING clause establishes an
      *> independent temporary integer data item that shall be large
      *> enough to contain the maximum expected value."
      *>   cite.py: OK  §2023:13.18.64.4 GR1  (General rules)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1305R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1305r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-V.
       REPORT SECTION.
       RD  R-V.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING K FROM 2 * 3 - 5
                   BY 4 - 2 SOURCE K.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT PRT.
           INITIATE R-V.
           GENERATE DET-A.
           TERMINATE R-V.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5624-present-when-varying-counter-85
      *> rules: [FMT-13.18.64.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5624 - the program of pb5624-present-when-varying-counter
      *> names a VARYING counter, a COBOL-2002 introduction (§2023:13.18.64):
      *> COBOL-85 has no VARYING clause, so it is refused at 85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5624PW8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5624p8.txt".
           SELECT CHK ASSIGN TO "pb5624p8.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9 VALUE 2.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-V TYPE DE.
           02  LINE PLUS 1 OCCURS 3 TIMES VARYING R.
               03  COLUMN 1 PIC X(1) VALUES "A" "B" "C"
                   PRESENT WHEN R NOT = 2.
               03  COLUMN 3 PIC 9 SOURCE R.
               03  COLUMN 5 PIC 99 SUM WS-N
                   PRESENT WHEN R NOT = 1.
       01  DET-W TYPE DE.
           02  LINE PLUS 1 OCCURS 4 TIMES VARYING Q
                   PRESENT WHEN Q NOT = 3.
               03  COLUMN 1 PIC 9 SOURCE Q.
               03  COLUMN 3 PIC X VALUE "x" PRESENT WHEN Q = 2.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2
                   VARYING K SOURCE K
                   PRESENT WHEN K NOT = 2.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-V.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
      *>--- test
      *> id: pb6146-absent-earlier-operand-live-column-85
      *> rules: [FMT-13.18.64.2]
      *> portable: unverified
      *>---
      *> kb/Work PB6146: operand 1 of a multiple COLUMN clause is absent
      *> in occurrence 1 (J = 1 fails PRESENT WHEN), operand 2 is present.
      *> An absent item leaves the horizontal counter where it was
      *> (§2023:13.18.41.4 GR2b), so operand 2 lands at counter 5 + 2 = 7
      *> (§2023:13.18.14.4 GR8), not at the column operand 1 would leave
      *> it on (9). Occurrence 2 (STEP 10) shows J = 2 at 17, 10 columns
      *> right of repetition 0's column 7: "HELLO 2         2".
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6146L8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb6146l8.txt".
           SELECT CHK ASSIGN TO "pb6146l8.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-W TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HELLO".
               03  OCCURS 2 TIMES STEP 10 VARYING G.
                   04  COLUMN PLUS 2 PLUS 2 PIC 9
                       VARYING J SOURCE J
                       PRESENT WHEN J NOT = 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
      *>--- test
      *> id: pb6178-absent-field-anchor-layout-85
      *> rules: [FMT-13.18.64.2]
      *> portable: unverified
      *>---
      *> kb/Work PB6178: the 1985 edition has no VARYING or STEP phrase; refused.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6178A8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb6178a8.txt".
           SELECT CHK ASSIGN TO "pb6178a8.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-W TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HELLO".
               03  OCCURS 2 TIMES STEP 10 VARYING G.
                   04  COLUMN PLUS 2 PLUS 2 PIC 9
                       SOURCE G
                       PRESENT WHEN G NOT = 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
      *>--- test
      *> id: pb5624-present-when-absent-first-repetition-anchor
      *> rules: [GR-13.18.38.4-12, GR-13.18.64.4-4, GR-13.18.41.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5624 review finding R1-1: a STEPped entry with a
      *> relative COLUMN whose first repetition is absent (PRESENT WHEN
      *> K NOT = 1) still fixes the step anchor, because §2023:13.18.38.4
      *> GR12 measures each later repetition from the column repetition 0
      *> would occupy. HELLO fills columns 1-5; the anchor is 5 + 2 = 7;
      *> K = 2 lands at 9 and K = 3 at 11: "HELLO   2 3".
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5624AN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5624an.txt".
           SELECT CHK ASSIGN TO "pb5624an.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-W TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HELLO".
               03  COLUMN PLUS 2 PIC 9 OCCURS 3 TIMES STEP 2
                   VARYING K SOURCE K
                   PRESENT WHEN K NOT = 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB5624AN.
      *>--- test
      *> id: pb5624-present-when-absent-operand-anchor
      *> rules: [GR-13.18.38.4-12, GR-13.18.64.4-4, GR-13.18.41.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5624 review finding R2-1: the multi-COLUMN shape of
      *> R1-1. Every relative operand of a multiple COLUMN clause under a
      *> STEPped OCCURS has its own step anchor, written for repetition 0
      *> whether or not that operand is present (§2023:13.18.38.4 GR12).
      *> HELLO fills 1-5; operand 1 of occurrence 1 is at 7, operand 2
      *> (absent: J = 2, G = 1) would be at 9. Occurrence 2 (STEP 10)
      *> places J = 1 at 17 and J = 2 at 19: "HELLO 1         1 2".
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5624AO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5624ao.txt".
           SELECT CHK ASSIGN TO "pb5624ao.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-W TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HELLO".
               03  OCCURS 2 TIMES STEP 10 VARYING G.
                   04  COLUMN PLUS 2 PLUS 2 PIC 9
                       VARYING J SOURCE J
                       PRESENT WHEN J NOT = 2 OR G = 2.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB5624AO.
      *>--- test
      *> id: pb6146-absent-earlier-operand-live-column
      *> rules: [GR-13.18.38.4-12, GR-13.18.64.4-4, GR-13.18.41.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6146: operand 1 of a multiple COLUMN clause is absent
      *> in occurrence 1 (J = 1 fails PRESENT WHEN), operand 2 is present.
      *> An absent item leaves the horizontal counter where it was
      *> (§2023:13.18.41.4 GR2b), so operand 2 lands at counter 5 + 2 = 7
      *> (§2023:13.18.14.4 GR8), not at the column operand 1 would leave
      *> it on (9). Occurrence 2 (STEP 10) shows J = 2 at 17, 10 columns
      *> right of repetition 0's column 7: "HELLO 2         2".
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6146LC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb6146lc.txt".
           SELECT CHK ASSIGN TO "pb6146lc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-W TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HELLO".
               03  OCCURS 2 TIMES STEP 10 VARYING G.
                   04  COLUMN PLUS 2 PLUS 2 PIC 9
                       VARYING J SOURCE J
                       PRESENT WHEN J NOT = 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB6146LC.
      *>--- test
      *> id: pb6178-absent-field-anchor-layout
      *> rules: [GR-13.18.38.4-12, GR-13.18.64.4-4, GR-13.18.41.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6178: the WHOLE field of occurrence 1 is absent
      *> (G = 1 fails its PRESENT WHEN), so it places nothing and leaves
      *> the horizontal counter at 5 (§2023:13.18.41.4 GR2b). Occurrence 2
      *> (STEP 10) is positioned 10 columns to the right of the column the
      *> items occupy in the preceding occurrence (§2023:13.18.38.4 GR12b);
      *> the preceding occurrence printed nothing, so the column is the one
      *> its entry lays out when present: operand 1 at 5 + 2 = 7, operand 2
      *> at 7 + 2 = 9, never both at 7. G = 2 prints at 17 and 19:
      *> "HELLO" + 11 spaces + "2 2".
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6178AF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb6178af.txt".
           SELECT CHK ASSIGN TO "pb6178af.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-W TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "HELLO".
               03  OCCURS 2 TIMES STEP 10 VARYING G.
                   04  COLUMN PLUS 2 PLUS 2 PIC 9
                       SOURCE G
                       PRESENT WHEN G NOT = 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB6178AF.
      *>--- test
      *> id: pb1305_report_varying_expression
      *> rules: [GR-13.18.64.4-3, GR-13.18.64.4-5, FMT-13.18.64.2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
       >>TURN EC-REPORT-VARYING CHECKING ON
      *> kb/Work PB1305 - a report VARYING clause whose FROM / BY is an
      *> arithmetic expression. The engine held each counter in a C#
      *> `long` local, so any expression with an operator (which the
      *> numeric renderer widens to Int128) or a nonzero-scale operand
      *> failed the generated-C# build (CS0266) - a compiler crash on
      *> conforming source - and a noninteger value never raised
      *> EC-REPORT-VARYING.
      *>
      *> "VARYING { data-name-1 [ FROM arithmetic-expression-1 ]
      *> [ BY arithmetic-expression-2 ] } ..."   (§2023:13.18.64.2)
      *> "Each entry containing a VARYING clause establishes an
      *> independent temporary integer data item that shall be large
      *> enough to contain the maximum expected value."
      *>   cite.py: OK  §2023:13.18.64.4 GR1  (General rules)
      *> "For the first occurrence, the value of arithmetic-expression-1
      *> is moved to data-name-1."
      *>   cite.py: OK  §2023:13.18.64.4 GR3  (General rules)
      *> "For the second and subsequent occurrences, the value of
      *> arithmetic-expression-2 is added to data-name-1."
      *>   cite.py: OK  §2023:13.18.64.4 GR3  (General rules)
      *> "If the evaluation of arithmetic-expression-1 or
      *> arithmetic-expression-2 produces a noninteger value and the
      *> VARYING clause was specified in a report description entry,
      *> the EC-REPORT-VARYING exception condition is set to exist"
      *>   cite.py: OK  §2023:13.18.64.4 GR5  (General rules)
      *>
      *> DERIVATION.
      *> DET-A  FROM 2 * 3 - 5 BY 4 - 2: 1, then 1 + 2 = 3, then 5 ->
      *>        "1 3 5".
      *> DET-B  FROM 1 BY WS-F (PIC 9V9 VALUE 2.0 - scale 1, an integer
      *>        value): 1 3 5 -> "1 3 5".
      *> DET-C  FROM WS-D (COMP-2 VALUE 4, a float that is an integer)
      *>        BY 7 - 2 * 3: 4 5 6 -> "4 5 6".
      *> DET-D  FROM 7 / 2 = 3.5, a noninteger: EC-REPORT-VARYING is
      *>        raised (checking is ON), the declarative displays its
      *>        name, and RESUME AT NEXT STATEMENT continues after the
      *>        GENERATE, which was unsuccessful. Its print line is
      *>        undefined (GR5), so only lines 1-3 of the report file
      *>        (DET-A, DET-B, DET-C) are read back and displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1305V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1305v.txt".
           SELECT CHK ASSIGN TO "pb1305v.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-V.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-F    PIC 9V9 VALUE 2.0.
       01  WS-D    USAGE COMP-2 VALUE 4.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-V.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING K FROM 2 * 3 - 5
                   BY 4 - 2 SOURCE K.
       01  DET-B TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING J FROM 1 BY WS-F
                   SOURCE J.
       01  DET-C TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING L FROM WS-D
                   BY 7 - 2 * 3 SOURCE L.
       01  DET-D TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING M FROM 7 / 2
                   SOURCE M.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VX SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-VARYING.
       VX-P.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRT.
           INITIATE R-V.
           GENERATE DET-A.
           GENERATE DET-B.
           GENERATE DET-C.
           GENERATE DET-D.
           DISPLAY "AFTER DET-D".
           TERMINATE R-V.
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
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LN < 4
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:5) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
      *>--- test
      *> id: pb5624-present-when-ancestor-names-subordinate-counter
      *> rules: [SR-13.18.64.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5624 - "This definition of data-name-1 may be
      *> referenced only within the current entry or a subordinate
      *> entry." (§2023:13.18.64.3 SR2; cite.py OK). The PRESENT WHEN of
      *> the LINE entry is written on an entry ABOVE the one that
      *> defines R, so it names nothing: COBOL1639. (The line is
      *> composed with its subordinate entries' conditions, but each
      *> condition sees only the counters of the entry it is written on
      *> and of the entries enclosing that one.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5624NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5624ng.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-V TYPE DE.
           02  LINE PLUS 1 PRESENT WHEN R NOT = 2.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2
                   VARYING R SOURCE R.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-V.
           TERMINATE R-VR.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb3766-contained-report-varying-beside-global
      *> rules: [SR-13.18.64.3-2, GR-13.18.27.4-2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB3766, review finding R2-1. A contained program's report VARYING counter is not "defined
      *> elsewhere in the source element" because its container defines a GLOBAL data-name of the same spelling.
      *>
      *> THE RULE. ISO/IEC 1989:2023 13.18.64.3 SR2: "Data-name-1 shall not be defined elsewhere in the source
      *> element, except as data-name-1 in another VARYING clause of an entry not subordinate to the subject of
      *> the current entry." The container PB3766RO defines the GLOBAL data item K; the contained program
      *> PB3766RI is a different source element, whose entry DET-A names K in its VARYING clause. 8.4.6.2.1 3) a)
      *> makes the declaration in the contained program the referenced one: "If the name is declared in source
      *> element B, the item in source element B is the referenced item." The compiler inherited the container's
      *> GLOBAL names before the VARYING screen ran and refused the contained program with COBOL1559.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT. VARYING K FROM 2 BY 3 gives the three occurrences of the item at
      *> columns 1, 3 and 5 the values 2, 2 + 3 = 5 and 5 + 3 = 8 (13.18.64.4 3) a) and b)), printed as
      *> "2 5 8". The container's K is a different data item: it keeps its VALUE 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 GLOBAL VALUE 7.
       PROCEDURE DIVISION.
           CALL "PB3766RI"
           DISPLAY "OUTER K=" K
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766RI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb3766r.txt".
           SELECT CHK ASSIGN TO "pb3766r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-V.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-V.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING K FROM 2 BY 3
                   SOURCE K.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRT.
           INITIATE R-V.
           GENERATE DET-A.
           TERMINATE R-V.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           DISPLAY "LINE [" WS-LINE(1:5) "]".
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC NOT = X"0A" AND CHK-REC NOT = X"0D"
                   AND CHK-REC NOT = X"0C"
               ADD 1 TO WS-I
               MOVE CHK-REC TO WS-LINE(WS-I:1)
           END-IF.
       END PROGRAM PB3766RI.
       END PROGRAM PB3766RO.
      *>--- test
      *> id: pb5624-present-when-varying-counter
      *> rules: [SR-13.18.64.3-2, GR-13.18.64.4-4, GR-13.18.41.4-2, GR-13.18.38.4-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5624 - a report VARYING counter named in the PRESENT
      *> WHEN condition of its own entry or of a subordinate entry.
      *>
      *> "This definition of data-name-1 may be referenced only within
      *> the current entry or a subordinate entry." (§2023:13.18.64.3
      *> SR2; cite.py OK)
      *>
      *> "Each value of data-name-1, established in this way, persists
      *> throughout the processing of the associated occurrence of the
      *> data item or report item." (§2023:13.18.64.4 GR4; cite.py OK)
      *>
      *> "condition-1 of each PRESENT WHEN clause is evaluated before
      *> the processing of any LINE clauses for the report group."
      *> (§2023:13.18.41.4 GR2; cite.py OK)
      *>
      *> "If a VARYING clause is present, the action of these clauses
      *> may vary from one repetition to another." (§2023:13.18.38.4
      *> GR11; cite.py OK)
      *>
      *> Expected, from those rules: the condition is evaluated for
      *> each occurrence with the counter at that occurrence's value.
      *> DET-V: R = 1, 2, 3; the COLUMN 1 item is present unless R = 2:
      *> "A 1", "  2 02", "C 3 02" (the SUM entry of WS-N = 2 is
      *> absent at R = 1; VALUES go to successive repetitions, so
      *> the third operand stays with R = 3 although the second item is
      *> absent). DET-W: the LINE entry itself says PRESENT WHEN Q NOT
      *> = 3, so the third of four lines is absent: "1", "2 x" (the
      *> item present only when Q = 2), "4"; the STEP 2 row has K = 1,
      *> 2, 3 at columns 1, 3, 5, the item for K = 2 absent: "1   3".
      *>
      *> Each leg fails if the counter reads a stale or the first
      *> occurrence's value, or if the line entry's own condition is
      *> evaluated without its counter (the program is then refused:
      *> COBOL1639).
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5624PW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5624pw.txt".
           SELECT CHK ASSIGN TO "pb5624pw.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VR.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9 VALUE 2.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VR PAGE LIMIT 35 LINES.
       01  DET-V TYPE DE.
           02  LINE PLUS 1 OCCURS 3 TIMES VARYING R.
               03  COLUMN 1 PIC X(1) VALUES "A" "B" "C"
                   PRESENT WHEN R NOT = 2.
               03  COLUMN 3 PIC 9 SOURCE R.
               03  COLUMN 5 PIC 99 SUM WS-N
                   PRESENT WHEN R NOT = 1.
       01  DET-W TYPE DE.
           02  LINE PLUS 1 OCCURS 4 TIMES VARYING Q
                   PRESENT WHEN Q NOT = 3.
               03  COLUMN 1 PIC 9 SOURCE Q.
               03  COLUMN 3 PIC X VALUE "x" PRESENT WHEN Q = 2.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2
                   VARYING K SOURCE K
                   PRESENT WHEN K NOT = 2.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VR.
           GENERATE DET-V.
           GENERATE DET-W.
           TERMINATE R-VR.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB5624PW.
