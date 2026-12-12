*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1288-report-source-no-picture
*> rules: [SR-13.15.3-12]
*> portable: unverified
*>---
      *> kb/Work PB1288 - ISO 13.15.3 SR12: "A PICTURE clause shall be specified in every elementary entry that has a SOURCE or
      *> SUM clause."   cite.py: OK  13.15.3 12)  (Syntax rules)
      *> The last 05 entry is elementary, has a SOURCE clause and no PICTURE. It has no COLUMN clause either (so it prints nothing,
      *> 13.18.53.4 GR3), and SR12 has no COLUMN condition. The binder asked for the PICTURE only inside its printable-item branch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1288REPORTSOURCENO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1288REPORTSOURCENO.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE 1.
               05  COLUMN 1 PIC X SOURCE WA.
               05  SOURCE WB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1288-report-sum-no-picture
*> rules: [SR-13.15.3-12]
*> portable: unverified
*>---
      *> kb/Work PB1288 - ISO 13.15.3 SR12: "A PICTURE clause shall be specified in every elementary entry that has a SOURCE or
      *> SUM clause."   cite.py: OK  13.15.3 12)  (Syntax rules)
      *> S1 is an elementary entry with a SUM clause and no PICTURE. 13.18.54.4 GR1 sizes the sum counter from that PICTURE, so the
      *> compiler created a counter whose description the standard requires the programmer to supply.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1288REPORTSUMNOPIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1288REPORTSUMNOPIC.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 SOURCE WN.
       01  TYPE CF FINAL.
           03  LINE PLUS 1.
           05  S1 SUM WN.
           05  COLUMN 1 PIC X VALUE "T".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb853-report-value-without-column
*> rules: [SR-13.15.3-13]
*> portable: unverified
*>---
      *> AN ELEMENTARY REPORT ENTRY WITH A VALUE CLAUSE NEEDS A COLUMN CLAUSE (kb/Work PB853's sweep).
      *> ISO/IEC 1989:2023 §2023:13.15.3 SR13: "A COLUMN clause shall be specified in each elementary entry that
      *> has a VALUE clause." The column-less VALUE entry below printed nothing, in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB853VWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb853vwc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 DET TYPE DE.
          02 LINE 1.
             03 PIC X(3) VALUE "NOC".
             03 COLUMN 10 PIC X(3) VALUE "YES".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb853-report-justified-without-column
*> rules: [SR-13.15.3-15]
*> portable: unverified
*>---
      *> JUSTIFIED OR BLANK WHEN ZERO IN A REPORT ENTRY NEEDS A COLUMN CLAUSE (kb/Work PB853's sweep).
      *> ISO/IEC 1989:2023 §2023:13.15.3 SR15: "If BLANK WHEN ZERO or JUSTIFIED is specified, a COLUMN clause
      *> shall also be specified." The 03 below is a legal non-printable SOURCE entry except for JUSTIFIED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB853JWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb853jwc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD RPT.
       01 DET TYPE DE.
          02 LINE 1.
             03 PIC X(3) JUSTIFIED SOURCE WS-A.
             03 COLUMN 10 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb1289-present-when-on-printless-group
*> rules: [SR-13.15.3-16]
*> portable: unverified
*>---
      *> kb/Work PB1289 - ISO 13.15.3 SR16: "Condition-1 shall not reference any sum counter, LINE-COUNTER, PAGE-COUNTER, or
      *> other report section data item."   cite.py: OK  13.15.3 16)  (Syntax rules)
      *> D2 has a PRESENT WHEN clause naming LINE-COUNTER and produces no line, no printable item and no counter. The binder
      *> scanned only the conditions of what the walk produced, so the written clause was never read; the same condition on an
      *> entry that carries a line was refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1289PRESENTWHENONP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1289PRESENTWHENONP.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE 1.
               05  COLUMN 1 PIC 9 SOURCE WN.
       01  D2 TYPE DE PRESENT WHEN LINE-COUNTER > 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222_report_arrangement_present_when
*> rules: [SR-13.15.3-16, SR-13.18.14.3-7, SR-13.18.14.3-10, SR-13.18.35.3-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1222 - the PRESENT WHEN escape of ISO 13.18.14.3 SR7/SR8 a) and 13.18.35.3 SR6 a)-e): items and lines that
      *> break the arrangement rules are legal when each is "subject to a different PRESENT WHEN clause". PRESENT WHEN is a
      *> COBOL 2002 clause (13.18.41), so this is the introducing-edition witness; conformance:negative/pb1222-* are the refused side
      *> (the same arrangements with no clause, all four editions).
      *> SR7: "any two or more absolute items defined using column numbers that are not in increasing numerical order shall be
      *>   subject to a different PRESENT WHEN clause."   cite.py: OK  13.18.14.3 7)  (Syntax rules)
      *> SR8 a): "If any two or more items overlap each other, they shall each be subject to a different PRESENT WHEN clause."
      *>   cite.py: OK  13.18.14.3 8) a)  (Syntax rules)
      *> SR10 b): "All the occurrences of integer-1 shall be in increasing order of magnitude."   cite.py: OK  13.18.14.3 10) b)
      *> SR6 a): "If any two or more absolute lines are defined using line numbers that are not in increasing numerical order, they
      *>   shall each be subject to a different PRESENT WHEN clause."   cite.py: OK  13.18.35.3 6) a)  (Syntax rules)
      *> SR6 e): "If the description of any absolute line appears later than that of a relative line, they shall each be subject to a
      *>   different PRESENT WHEN clause."   cite.py: OK  13.18.35.3 6) e)  (Syntax rules)
      *> DERIVATION. PAGE LIMIT 10, HEADING 1, FIRST DETAIL 3, LAST DETAIL 6, FOOTING 6 (LAST DETAIL = FOOTING, equality allowed).
      *> W1 = 1 (true) and W2 = 0 (false). D1 has four lines, each under its own PRESENT WHEN clause: LINE PLUS 1 (W2: absent), then
      *> LINE 5 (W1: present), LINE 4 (W2: absent) and LINE 6 (W1: present) - the absolute lines are out of order and described after
      *> a relative line, which the different clauses permit; all are within the detail's limits 3 and 6 (13.18.57.4 GR7 c, GR8 e).
      *> On line 5 the items are A at COLUMN 20 (W1), B at COLUMN 10 (W1), C at COLUMN 1, twelve wide (W2) and M at COLUMN 25 30: A
      *> and B are out of order, C overlaps B and is out of order with both, each under a different clause; the multiple COLUMN
      *> clause is in increasing order and, being a repeating entry, prints M at 25 and at 30 (13.15.4 GR3). C is absent. The page
      *> heading PH on line 2 is ON its lower limit, FIRST DETAIL - 1 = 2 (GR8 c); the page footing PF on line 7 is ON its upper
      *> limit, FOOTING + 1 = 7 (GR7 e).
      *> D2 is never generated: it is here for the compiler to accept (13.18.35.3 SR6 d: an unconditional absolute LINE 4, then
      *> two relative lines under different clauses - together they would reach line 7, past the lower limit 6, but "this rule
      *> applies only to the largest of them": LINE PLUS 2 alone is line 6, on the limit).
      *> Line 5: columns 1-9 blank, B in 10, blank 11-19, A in 20, blank 21-24, M in 25, blank 26-29, M in 30. Line 6: "L6".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1222P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1222P.TXT".
           SELECT CHK ASSIGN TO "PB1222P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       01  W2 PIC 9 VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 6 FOOTING 6.
       01  PH1 TYPE PH LINE 2.
           03  COLUMN 1 PIC X(2) VALUE "PH".
       01  D1 TYPE DE.
           03  LINE PLUS 1 PRESENT WHEN W2 = 1.
               05  COLUMN 1 PIC X VALUE "R".
           03  LINE 5 PRESENT WHEN W1 = 1.
               05  COLUMN 20 PIC X VALUE "A" PRESENT WHEN W1 = 1.
               05  COLUMN 10 PIC X VALUE "B" PRESENT WHEN W1 = 1.
               05  COLUMN 1 PIC X(12) VALUE "CCCCCCCCCCCC"
                   PRESENT WHEN W2 = 1.
               05  COLUMN 25 30 PIC X VALUE "M".
           03  LINE 4 PRESENT WHEN W2 = 1.
               05  COLUMN 1 PIC X VALUE "X".
           03  LINE 6 PRESENT WHEN W1 = 1.
               05  COLUMN 1 PIC X(2) VALUE "L6".
       01  D2 TYPE DE.
           03  LINE 4.
               05  COLUMN 1 PIC X VALUE "P".
           03  LINE PLUS 1 PRESENT WHEN W1 = 1.
               05  COLUMN 1 PIC X VALUE "Q".
           03  LINE PLUS 2 PRESENT WHEN W2 = 1.
               05  COLUMN 1 PIC X VALUE "S".
       01  PF1 TYPE PF LINE 7.
           03  COLUMN 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:30) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1222P.
*>--- test
*> id: present-when-group-indicate
*> rules: [SR-13.15.3-17]
*> portable: unverified
*>---
      *> ISO §2023:13.15.3 SR17 — the GROUP INDICATE clause shall not be specified
      *> in an entry in which the PRESENT WHEN clause is specified (GROUP
      *> INDICATE IS a fixed-condition PRESENT WHEN, §2023:13.18.28.4 GR1 —
      *> COBOL1559).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPWGIP10RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rwpwgi-p10rp.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 W-F PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1.
       01 D-1 TYPE DE.
          03 LINE PLUS 1.
             05 COLUMN 1 PIC X(2) VALUE "GI"
                GROUP INDICATE
                PRESENT WHEN W-F = 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE D-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: l1m8-report-first-entry-not-level-1
*> rules: [SR-13.15.3-4, GR-13.18.33.4-1]
*> portable: unverified
*>---
      *> ISO §2023:13.15.3 SR4 — the first entry after an RD shall be level 1
      *> Rule: "The first entry that follows a report description entry
      *>   shall be a level 1 entry."
      *>   cite.py: OK  §2023:13.15.3 SR4  (Syntax rules)
      *> The entry that follows RD R-1 is a level-03 LINE entry with a
      *> level-05 COLUMN entry beneath it, so §2023:13.15.3 SR9 ("Every
      *> elementary entry with a COLUMN clause but no LINE clause shall
      *> be subordinate to an entry with a LINE clause", OK 9)) and 10)
      *> (a SOURCE clause is present, OK 10)) hold. The level-01 detail
      *> DET-1 after it is complete and is the group the program
      *> GENERATEs; the only defect is the leading entry not being
      *> level 1.
      *> Expected diagnostic: the report-group arm (ReportGroupBefore01).
      *> Its code is the COBOL0899 "recognized but not implemented"
      *> band, a misfiling owned by kb/Work PB1559, so the .err pins the
      *> message head only, never the code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8NF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "l1m8nf.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WA PIC X VALUE "A".
       REPORT SECTION.
       RD R-1.
          03 LINE PLUS 1.
             05 COLUMN 1 PIC X SOURCE WA.
       01 DET-1 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC X SOURCE WA.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1288-report-level1-no-type
*> rules: [SR-13.15.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1288 - ISO 13.15.3 SR5, second half: "The TYPE clause may be specified only in a level 1 entry and shall be
      *> specified in every level 1 entry."   cite.py: OK  13.15.3 5)  (Syntax rules)
      *> D1 is a level 1 entry with no TYPE clause. The binder used to give every group a detail default, so this compiled and
      *> printed A; the rule has no default, it requires the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1288REPORTLEVEL1NO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1288REPORTLEVEL1NO.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1.
           03  LINE 1.
               05  COLUMN 1 PIC X SOURCE WA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1288-report-type-below-level1
*> rules: [SR-13.15.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1288 - ISO 13.15.3 SR5, first half: "The TYPE clause may be specified only in a level 1 entry and shall be
      *> specified in every level 1 entry."   cite.py: OK  13.15.3 5)  (Syntax rules)
      *> The 03 entry writes TYPE RH. The binder used to honour a TYPE clause at any level and retype the enclosing group, so the
      *> group silently became a report heading and failed only at GENERATE, under an unrelated rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1288REPORTTYPEBELO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1288REPORTTYPEBELO.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE 1 TYPE RH.
               05  COLUMN 1 PIC X SOURCE WA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb957-next-group-not-level-1
*> rules: [SR-13.15.3-6]
*> portable: unverified
*>---
      *> A NEXT GROUP CLAUSE ON A LEVEL 2 ENTRY (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.15.3 SR6: "The NEXT GROUP clause may be specified only in a level 1 entry."
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nl1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 NEXT GROUP PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
*>--- test
*> id: pb4226-rd-occurs-depending-names-nearer-report-entry
*> rules: [SR-13.15.3-7, GR-8.4.6.2.1-3]
*> portable: unverified
*>---
*> kb/Work PB4226 arm 2 - ISO 13.15.3 SR7: an entry's data-name "shall not be referenced in any other way" than in a
*> GENERATE statement, a USE BEFORE REPORTING statement, as a qualifier for a SUM counter, in the UPON phrase of the SUM
*> clause, or as an operand in a SUM clause. PB4226E declares the GLOBAL item N; PB4226F, contained in it, declares its
*> own report entry N and names N in an RD OCCURS ... DEPENDING ON. By ISO 8.4.6.2.1 3) a) the nearer report entry is
*> the referenced item, and the clause may not name it (COBOL5092). Fails if the clause binds the container's N, or is
*> told N is "declared, but not under the given qualifiers" (COBOL1639) when no qualifier is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4226E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G IS GLOBAL.
          05 N PIC 99 VALUE 2.
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4226F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "PB4226F.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 DL TYPE DETAIL.
          05 LINE PLUS 1.
             10 N COLUMN 1 PIC 99 SOURCE 5.
             10 COLUMN 5 PIC X VALUE "A"
                OCCURS 1 TO 3 DEPENDING ON N STEP 2.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB4226F.
       END PROGRAM PB4226E.
