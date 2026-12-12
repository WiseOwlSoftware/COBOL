*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1295-sum-reset-between-groups
*> rules: [FMT-13.18.54.2]
*> portable: unverified
*>---
      *> kb/Work PB1295 - ISO 13.18.54.2: the SUM clause is { SUM OF { data-name-1 | identifier-1 | arithmetic-expression-1 } ... [ UPON { data-name-2 } ... ] } ...
      *> followed by [ RESET ON { data-name-3 | FINAL } ] [ rounded-phrase ]; the outer brace closes after the UPON phrase, so the RESET phrase and the
      *> rounded-phrase come once, after every SUM group (cite.py --check 13.18.54.2: the printed format; 13.18.54.3 SR1: "The whole clause is referred
      *> to as a SUM clause even though the SUM keyword may appear more than once").
      *> Here: RESET ON FINAL written between two SUM groups.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1295SUMRESETBETWEENGROUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMRESETBETWEENGROUP.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 10 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 SUM WK RESET ON FINAL SUM WK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1295-sum-rounded-between-groups
*> rules: [FMT-13.18.54.2]
*> portable: unverified
*>---
      *> kb/Work PB1295 - ISO 13.18.54.2: the SUM clause is { SUM OF { data-name-1 | identifier-1 | arithmetic-expression-1 } ... [ UPON { data-name-2 } ... ] } ...
      *> followed by [ RESET ON { data-name-3 | FINAL } ] [ rounded-phrase ]; the outer brace closes after the UPON phrase, so the RESET phrase and the
      *> rounded-phrase come once, after every SUM group (cite.py --check 13.18.54.2: the printed format; 13.18.54.3 SR1: "The whole clause is referred
      *> to as a SUM clause even though the SUM keyword may appear more than once").
      *> Here: ROUNDED written between two SUM groups.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1295SUMROUNDEDBETWEENGRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMROUNDEDBETWEENGRO.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 SUM WK ROUNDED SUM WK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb882-sum-counter-ambiguous
*> rules: [GR-13.18.54.4-1]
*> portable: unverified
*>---
      *> ISO 8.4.2.2.1 - "a statement shall contain a reference that uniquely
      *> identifies that resource".  13.18.54.4 GR1 establishes "an independent
      *> sum counter" for EACH entry containing a SUM clause, so the two CF-T
      *> entries below establish TWO counters that happen to share a name.
      *> DECLARING them that way is legal - the uniqueness requirement bites on a
      *> REFERENCE, which is exactly why tests/conformance/85/pb882_report_sum_
      *> counter_identity.cob compiles and prints two different totals from an
      *> identically shaped report description.  What is illegal is the
      *> REFERENCE: `MOVE CF-T TO WS-SEEN` names neither counter in particular,
      *> and the qualifiers a sum counter takes - the report group entries above
      *> it and its report-name (8.4.2.2.3 SR4, kb/Work PB1454) - are the SAME
      *> for both counters here (CFT OF R-1), so no qualification separates them.
      *> COBOL2145.  Before kb/Work PB840 the reference drew COBOL1639
      *> "is not defined" instead - the right verdict under the wrong rule, and
      *> one that would have gone on being right for the wrong reason the day
      *> GR5's name was published.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB882N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb882n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 11.
       01 WS-B PIC 99 VALUE 22.
       01 WS-SEEN PIC 9999 VALUE 0.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 CF-T COLUMN 1 PIC 9999 SUM WS-A.
          02 CF-T COLUMN 7 PIC 9999 SUM WS-B.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           MOVE CF-T TO WS-SEEN.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb6341_report_rolled_value_decimal_point_comma
*> rules: [GR-13.18.54.4-6, GR-12.3.7.4-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB6341 - ISO 13.18.54.4 GR6 with 12.3.7.4 GR14a: a rolled total of entries whose VALUE operand is a noninteger numeric
      *> literal written with the comma under DECIMAL-POINT IS COMMA.
      *> GR6: "If data-name-1 specifies an item whose entry has a SOURCE or VALUE clause, the value added is that of the operand of the
      *>   SOURCE or VALUE clause."   cite.py: OK  13.18.54.4 6)  (General rules)
      *> 12.3.7.4 GR14a: "The character written in numeric literals to represent the decimal separator shall be the comma."
      *>   cite.py: OK  12.3.7.4 14) a)  (General rules)
      *> DERIVATION. X (PIC 9V9) holds 1,5 = 1.5 and Y (PIC 9V99) holds 2,25 = 2.25; the picture's V is an implied point, so the detail
      *> line prints the digits `15` at column 1 and `225` at column 5: `15  225`. TOT, PIC 99V99 in the final control footing, SUMs X and Y
      *> (SR4: numeric items of another report group), adding the value of each VALUE operand once when DET is processed (GR7 a):
      *> 1.5 + 2.25 = 3.75, printed `0375`.
      *> Why it can fail: the rolled-value reader reads the VALUE literal as written, so `1,5` is no number a sum counter can add (the
      *> sum is refused, or 0 or 15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6341CMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB6341CMA.TXT".
           SELECT CHK ASSIGN TO "PB6341CMA.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL FINAL.
       01  DET TYPE DE LINE PLUS 1.
           05  X COLUMN 1 PIC 9V9 VALUE 1,5.
           05  Y COLUMN 5 PIC 9V99 VALUE 2,25.
       01  TF TYPE CF FINAL LINE PLUS 1.
           05  TOT COLUMN 1 PIC 99V99 SUM X Y.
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
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:16) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB6341CMA.
*>--- test
*> id: pb1294_report_rolled_varying
*> rules: [GR-13.18.54.4-6, GR-13.18.54.4-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1294 - ISO 13.18.54.4 GR6 with 13.18.64.4 GR3: a rolled total of an entry whose SOURCE operand is a
      *> VARYING counter. The value added is "that of the operand of the SOURCE ... clause" (GR6), and the operand is
      *> the counter, whose value is its occurrence's.
      *>   cite.py: OK  13.18.54.4 6)  (General rules)
      *> 13.18.64.4 GR3: "For the first occurrence, the value of arithmetic-expression-1 is moved to data-name-1 ... For
      *>   the second and subsequent occurrences, the value of arithmetic-expression-2 is added to data-name-1."
      *>   cite.py: OK  13.18.64.4 3)  (General rules)
      *> GR7 b): data-name-1 in the SAME report group description is added "during the processing of the current report
      *>   group before any of the report group's lines are printed".   cite.py: OK  13.18.54.4 7) b)  (General rules)
      *> SR4 b): the addend SEQ is a repeating item with one more level of repetition than the subject TOT.
      *>   cite.py: OK  13.18.54.3 4) b)  (Syntax rules)
      *>
      *> DERIVATION. SEQ is PIC 99, OCCURS 3 TIMES STEP 3, VARYING I FROM 4 BY 2, SOURCE I: its occurrences hold 4, 6, 8
      *> (FROM, then BY added each time), printed at columns 1, 4, 7. TOT, PIC 999 at column 12, SUMs SEQ in the same
      *> group, so each occurrence is added (GR8 b) when DET is processed: 4 + 6 + 8 = 18. The only line:
      *> `04 06 08   018`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1294VRY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1294VRY.TXT".
           SELECT CHK ASSIGN TO "PB1294VRY.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R.
       01  DET TYPE DE LINE PLUS 1.
           05  SEQ COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3
               VARYING I FROM 4 BY 2 SOURCE I.
           05  TOT COLUMN 12 PIC 999 SUM SEQ.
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
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:16) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1294VRY.
*>--- test
*> id: pb883-sum-expression-report-section
*> rules: [SR-13.18.54.3-1, SR-13.18.54.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.54.3 SR6 - "If the addend is arithmetic-expression-1, any
      *> identifiers it contains may reference entries in any section of the data
      *> division other than the report section."  The expression addend below
      *> names CF-T, a sum counter of this very report (13.18.54.4 GR5 - "the
      *> data-name is the name of the sum counter"), which is a report section
      *> entry and therefore outside what SR6 admits.  Note how narrowly the
      *> standard draws this: the SOURCE clause's twin rule, 13.18.53.3 SR4, DOES
      *> admit "a report counter identifier or a sum counter defined in the
      *> current report", and conformance-suite/cases/13.18.53-SOURCE/pb852_report_source_expression
      *> exercises that side.  Two clauses, two lines, and each is screened
      *> against its own rule (COBOL2144).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB883N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb883n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 11.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 CF-T COLUMN 1 PIC 9999 SUM WS-A.
          02 CF-V COLUMN 7 PIC 9999 SUM CF-T + 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1295-sum-entry-alphabetic
*> rules: [SR-13.18.54.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1295 - ISO 13.18.54.3 SR2: "The category of the subject of the entry shall be valid as the category of a receiving operand in a MOVE
      *> statement for a sending operand of the category numeric."   cite.py: OK  13.18.54.3 2)  (Syntax rules)
      *> 14.9.25.3 SR10, Table 16: a numeric operand does not move to an alphabetic item or to a boolean item.
      *> Here: PIC A(4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1295SUMENTRYALPHABETIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMENTRYALPHABETIC.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC A(4) SUM WK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1295-sum-entry-boolean
*> rules: [SR-13.18.54.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1295 - ISO 13.18.54.3 SR2: "The category of the subject of the entry shall be valid as the category of a receiving operand in a MOVE
      *> statement for a sending operand of the category numeric."   cite.py: OK  13.18.54.3 2)  (Syntax rules)
      *> 14.9.25.3 SR10, Table 16: a numeric operand does not move to an alphabetic item or to a boolean item.
      *> Here: PIC 1(4), a boolean item (COBOL-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1295SUMENTRYBOOLEAN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMENTRYBOOLEAN.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 1(4) SUM WK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1295-sum-entry-unprintable-alphabetic
*> rules: [SR-13.18.54.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1295 - ISO 13.18.54.3 SR2: "The category of the subject of the entry shall be valid as the category of a receiving operand in a MOVE
      *> statement for a sending operand of the category numeric."   cite.py: OK  13.18.54.3 2)  (Syntax rules)
      *> 14.9.25.3 SR10, Table 16: a numeric operand does not move to an alphabetic item or to a boolean item.
      *> Here: an unprintable SUM entry (no COLUMN clause), whose counter still takes the entry's PICTURE (13.18.54.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1295SUMENTRYUNPRINTABLEA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMENTRYUNPRINTABLEA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  SC PIC A(4) SUM WK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb883-sum-rounded-without-column
*> rules: [SR-13.18.54.3-3, GR-13.18.54.4-3]
*> portable: unverified
*>---
      *> ISO 13.18.54.3 SR3 - "The ROUNDED phrase may be specified in the SUM
      *> clause only if the COLUMN clause is specified for the subject of the
      *> entry."  The entry below carries a SUM clause with a ROUNDED phrase and
      *> no COLUMN clause, so it defines no printable item (13.18.14).  The rule
      *> exists because 13.18.54.4 GR4 is the phrase's only general rule and it
      *> opens "If the entry also contains a COLUMN clause, the sum counter acts
      *> as a source data item" - with nothing to deliver the counter to, the
      *> phrase would have nothing to round.  13.18.54.4 GR1 still establishes
      *> the counter (an unprintable SUM entry is legal), which is why only the
      *> ROUNDED phrase is refused and not the entry.  Before kb/Work PB883 the
      *> phrase had no grammar surface, so SR3 had nothing to screen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB883N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb883n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9V99 VALUE 1.55.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 CF-S PIC 9999 SUM WS-A ROUNDED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-chain-cycle
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4 e): "Any chain of reference shall terminate at an entry that does not contain
*>   a SUM clause referring to a data-name-1 defined in the report section." XA sums YB of report RB, and YB sums XA
*>   of report RA: the chain never terminates. (SR4 g) lifts the group-type restriction across the two reports, so
*>   nothing else is wrong with either clause.)
*>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N8.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRTA ASSIGN TO "PB1294N8A.TXT".
    SELECT PRTB ASSIGN TO "PB1294N8B.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRTA REPORT IS RA.
FD  PRTB REPORT IS RB.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
REPORT SECTION.
RD  RA CONTROL IS FINAL.
01  DA TYPE DE LINE PLUS 1.
    05  COLUMN 1 PIC 99 SOURCE WS-A.
01  CFA TYPE CF FINAL LINE PLUS 1.
    05  XA COLUMN 1 PIC 999 SUM YB OF RB.
RD  RB CONTROL IS FINAL.
01  DB TYPE DE LINE PLUS 1.
    05  COLUMN 1 PIC 99 SOURCE WS-A.
01  CFB TYPE CF FINAL LINE PLUS 1.
    05  YB COLUMN 1 PIC 999 SUM XA OF RA.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1294-sum-data-name-fewer-levels
*> rules: [SR-13.18.54.3-4]
*> portable: unverified
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4 c): in a DIFFERENT report group description data-name-1 "either shall not
*>   reference a repeating item or shall reference a repeating item that is subject to at least the same number of
*>   levels of repetition as the subject of the entry." CELL has one level (OCCURS 3) and COLT two (the enclosing
*>   OCCURS 2 and its own OCCURS 3).
*>   cite.py: OK  13.18.54.3 4) c)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N7.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N7.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
01  WS-B PIC 99 VALUE 0.
01  WS-C PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  CELL COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 SOURCE WS-A WS-B WS-C.
01  CFF TYPE CF FINAL.
    03  LINE PLUS 1 OCCURS 2 TIMES STEP 1.
        05  COLT COLUMN 1 PIC 999 OCCURS 3 TIMES STEP 4 SUM CELL.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
