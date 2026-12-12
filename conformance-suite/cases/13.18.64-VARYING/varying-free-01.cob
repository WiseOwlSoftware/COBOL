*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1305_report_varying_standard_decimal
*> rules: [GR-13.18.64.4-5, FMT-13.18.64.2]
*> accept: [2014]
*> portable: unverified
*>---
       >>TURN EC-REPORT-VARYING CHECKING ON
      *> kb/Work PB1305 - the standard-decimal lane of a report VARYING
      *> FROM / BY expression. Under ARITHMETIC IS STANDARD-DECIMAL an
      *> arithmetic expression is a standard-decimal intermediate
      *> (§2023:11.9.5.2 GR3), and the VARYING clause's noninteger test
      *> (§2023:13.18.64.4 GR5) applies to it as to any other value.
      *> "If the STANDARD-DECIMAL phrase is specified, the techniques
      *> used in handling arithmetic expressions, arithmetic statements,
      *> the SUM clause, and integer and numeric functions shall be as
      *> described for standard-decimal arithmetic"
      *>   cite.py: OK  §2023:11.9.5.2 GR3  (General rules)
      *> "Each entry containing a VARYING clause establishes an
      *> independent temporary integer data item that shall be large
      *> enough to contain the maximum expected value."
      *>   cite.py: OK  §2023:13.18.64.4 GR1  (General rules)
      *> "If the evaluation of arithmetic-expression-1 or
      *> arithmetic-expression-2 produces a noninteger value and the
      *> VARYING clause was specified in a report description entry,
      *> the EC-REPORT-VARYING exception condition is set to exist"
      *>   cite.py: OK  §2023:13.18.64.4 GR5  (General rules)
      *>
      *> DERIVATION.
      *> DET-A  FROM 12 / 4 = 3 BY 6 / 3 = 2 (integers): 3 5 7 ->
      *>        "3 5 7".
      *> DET-B  BY 7 / 2 = 3.5, a noninteger: EC-REPORT-VARYING is
      *>        raised, the declarative displays its name, and RESUME AT
      *>        NEXT STATEMENT continues after the unsuccessful GENERATE.
      *>        Its print line is undefined, so only line 1 is shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1305S.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1305s.txt".
           SELECT CHK ASSIGN TO "pb1305s.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-V.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-V.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING K FROM 12 / 4
                   BY 6 / 3 SOURCE K.
       01  DET-B TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS 1 3 5 PIC 9 VARYING M FROM 1 BY 7 / 2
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
           DISPLAY "AFTER DET-B".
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
           GOBACK.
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
           IF WS-LN = 1
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:5) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1305S.
*>--- test
*> id: report-varying-no-repetition
*> rules: [SR-13.18.64.3-1]
*> portable: unverified
*>---
      *> ISO §2023:13.18.64.3 SR1 — an entry containing a VARYING clause shall also
      *> contain an OCCURS clause or, in a report group description entry, a
      *> multiple LINE or multiple COLUMN clause. A single-operand COLUMN entry
      *> gives the counter nothing to repeat over (COBOL1559).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVYSR1P10RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rwvysr1-p10rp.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 D-1 TYPE DE.
          03 LINE PLUS 1.
             05 COLUMN 1 PIC 9 SOURCE IS RV-A
                VARYING RV-A FROM 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE D-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1306-varying-counter-referenced-outside-its-entry
*> rules: [SR-13.18.64.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1306 - ISO 13.18.64.3 SR2: "This definition of data-name-1 may be referenced only within the current
      *> entry or a subordinate entry." The second LINE entry is neither the entry that defines K nor subordinate to
      *> it, so its SOURCE K names nothing: COBOL1639 (the name is not defined there).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n3.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING K SOURCE K.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1306-varying-name-defined-twice-in-entry
*> rules: [SR-13.18.64.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1306 - ISO 13.18.64.3 SR2: "Data-name-1 shall not be defined elsewhere in the source element, except as
      *> data-name-1 in another VARYING clause of an entry not subordinate to the subject of the current entry."
      *> A second K in the SAME VARYING clause is neither: it is a second definition inside the one entry.
      *> COBOL1559.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING K FROM 1 K FROM 2 SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1306-varying-name-reused-in-subordinate
*> rules: [SR-13.18.64.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1306 - ISO 13.18.64.3 SR2: "Data-name-1 shall not be defined elsewhere in the source element, except as
      *> data-name-1 in another VARYING clause of an entry not subordinate to the subject of the current entry."
      *> The 04 entry is SUBORDINATE to the 03 entry whose VARYING clause already defines K, so the second VARYING K
      *> is not the permitted reuse (an entry NOT subordinate, whose counter would be an independent data item).
      *> COBOL1559 (the report group clause rule family, 13.15.3 / 13.18.64.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  OCCURS 2 TIMES STEP 10 VARYING K FROM 1 BY 1.
                   04  COLUMN 1 PIC 9 OCCURS 2 TIMES STEP 3
                       VARYING K FROM 3 SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1306-varying-from-names-its-own-counter
*> rules: [SR-13.18.64.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1306 - ISO 13.18.64.3 SR3: "Data-name-1 shall not be referenced in arithmetic-expression-1 of the same
      *> VARYING clause, but may be referenced in arithmetic-expression-2 of the same VARYING clause or in
      *> arithmetic-expression-1 or arithmetic-expression-2 of a VARYING clause in a subordinate entry."
      *> FROM K defines K from itself. COBOL1559. (The BY form, `BY K`, is the legal half - see
      *> conformance:cases/8.4.2.2-Qualification/pb1306_varying_scope.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n4.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING K FROM K SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
