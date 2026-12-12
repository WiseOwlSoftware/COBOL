*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1830-report-sum-addend-index-item
*> rules: [SR-13.18.54.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1830 - ISO 13.18.54.3 SR5: "If the addend is identifier-1, it shall specify a numeric data item
      *> not defined in the report section." (cite.py --check 13.18.54.3 "it shall specify a numeric data item"). A
      *> USAGE INDEX item is class INDEX, never numeric (8.5.2.1 Table 2), so it is no SUM addend; its storage
      *> PICTURE (category numeric, zero digits) used to pass the screen. Expected: COBOL2045 at every edition
      *> that has the Report Writer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1830SI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1830.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  IX USAGE INDEX.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT 10 LINES.
       01  DL TYPE DETAIL LINE 1.
           05 COLUMN 1 PIC 9(4) SUM IX.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb482-sum-addend-not-numeric
*> rules: [SR-13.18.54.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.54.3 SR5 - "If the addend is identifier-1, it shall specify a
      *> numeric data item not defined in the report section."  WS-TXT is
      *> PIC X(6): alphanumeric, not numeric.  The rule exists because
      *> 13.18.54.4 GR3 adds the addend's content into the counter by an implicit
      *> ADD, and 14.7.7's arithmetic has no meaning for an alphanumeric operand.
      *> MEASURED BEFORE kb/Work PB482: no category screen existed anywhere, so
      *> this compiled clean and the generated addend delegate read the item's
      *> numeric face - with WS-TXT holding "123456" the PIC 9999 counter printed
      *> 6912 after two GENERATEs.  A silent wrong answer on illegal source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB482N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb482n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC X(6) VALUE "123456".
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 7 PIC 9999 SUM WS-TXT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb482-sum-addend-ref-modified
*> rules: [SR-13.18.54.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.54.3 SR5 - "If the addend is identifier-1, it shall specify a
      *> numeric data item not defined in the report section" - and ISO
      *> 8.4.3.3.4 GR6 c) - "the categories numeric and numeric-edited are
      *> considered class and category national if the usage is national;
      *> otherwise they are considered class and category alphanumeric".  So the
      *> unique data item reference modification creates over a USAGE DISPLAY
      *> numeric item is ALPHANUMERIC, and no reference-modified spelling can be
      *> the numeric data item SR5 requires.  The ref-mod itself is well formed
      *> (8.4.3.3.3 SR1 admits "a numeric data item of usage display"); it is the
      *> SUM clause that cannot take its result.
      *> MEASURED BEFORE kb/Work PB482: the capture kept only the base word and
      *> its qualifiers, so the modifier was DROPPED and the WHOLE six-digit item
      *> was summed - a silent wrong answer, with no diagnostic at any edition.
      *> The SUBSCRIPTED spelling is legal and is witnessed by
      *> 85/pb482_sum_addend_written_reference_85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB482N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb482n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(6) VALUE 123456.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 7 PIC 9999 SUM WS-NUM(1:2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb1295-sum-expression-subscripted-by-report-item
*> rules: [SR-13.18.54.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1295 - ISO 13.18.54.3 SR6: "If the addend is arithmetic-expression-1, any identifiers it contains may reference entries in any section of the data
      *> division other than the report section."   cite.py: OK  13.18.54.3 6)  (Syntax rules)
      *> The subscript DETU of TE(DETU) is an identifier the expression contains and an entry of the report section (an unprintable SOURCE entry,
      *> neither a sum counter nor a counter register, so 8.4.2.3.3 SR8 does not name it): ReportSectionNameIn never read the words of a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1295SUMEXPRESSIONSUBSCRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMEXPRESSIONSUBSCRI.rpt".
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
           03  DETU PIC 9 SOURCE WK.
           03  COLUMN 5 PIC 99 SUM WK + TE(DETU).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1295-sum-expression-subscripted-by-sum-counter
*> rules: [SR-13.18.54.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1295 - ISO 13.18.54.3 SR6: "If the addend is arithmetic-expression-1, any identifiers it contains may reference entries in any section of the data
      *> division other than the report section."   cite.py: OK  13.18.54.3 6)   The subscript SC of TE(SC) is an identifier the expression contains and a sum counter
      *> of this report (also 8.4.2.3.3 SR8, COBOL2751).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1295SUMEXPRESSIONSUBSCRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMEXPRESSIONSUBSCRI.rpt".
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
           03  SC COLUMN 1 PIC 9 SUM WK.
           03  COLUMN 5 PIC 9 SUM WK + TE(SC).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb6763-sum-line-counter-written-name
*> rules: [SR-13.18.54.3-6]
*> portable: unverified
*>---
      *> kb/Work PB6763. ISO 13.18.54.3 SR6: an identifier in an arithmetic-expression
      *> SUM addend may not reference an entry of the report section, and
      *> 8.4.3.15.3 SR1 allows LINE-COUNTER there only in a SOURCE clause.  The refusal
      *> (COBOL2144) names the counter as written, 'LINE-COUNTER OF R1', not with
      *> its words run together.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6763L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb6763L.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORTS ARE R1.
       WORKING-STORAGE SECTION.
       01 WAMT PIC 99 VALUE 5.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WAMT.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 999 SUM WAMT + LINE-COUNTER OF R1.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
*>--- test
*> id: pb6763-sum-page-counter-written-name
*> rules: [SR-13.18.54.3-6]
*> portable: unverified
*>---
      *> kb/Work PB6763. ISO 13.18.54.3 SR6: an identifier in an arithmetic-expression
      *> SUM addend may not reference an entry of the report section, and
      *> 8.4.3.15.3 SR1 allows PAGE-COUNTER there only in a SOURCE clause.  The refusal
      *> (COBOL2144) names the counter as written, 'PAGE-COUNTER OF R1', not with
      *> its words run together.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6763P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb6763P.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORTS ARE R1.
       WORKING-STORAGE SECTION.
       01 WAMT PIC 99 VALUE 5.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WAMT.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 999 SUM WAMT + PAGE-COUNTER OF R1.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
*>--- test
*> id: pb482-sum-upon-not-detail
*> rules: [SR-13.18.54.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.54.3 SR7 - "Data-name-2 shall be the name of a detail. It may
      *> be qualified only by a report-name."  CFT is a CONTROL FOOTING, and the
      *> rule bites because 13.18.54.4 GR7 c) 2) accumulates the addend
      *> "whenever any GENERATE statement is executed for a detail referenced by
      *> the UPON phrase" while 14.9.16.3 SR1 makes only a DETAIL the operand of
      *> a GENERATE statement: an UPON naming any other report group names an
      *> event that can never occur.
      *> MEASURED BEFORE kb/Work PB482: the UPON operand was reduced to its first
      *> word and never resolved at all, so this compiled clean and the counter
      *> printed 0000 - the addend was never added, silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB482N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb482n3.rpt".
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
          02 COLUMN 7 PIC 9999 SUM WS-A UPON CFT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb482-sum-upon-subscripted
*> rules: [SR-13.18.54.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.54.3 SR7 - "Data-name-2 shall be the name of a detail. It may
      *> be qualified only by a report-name."  A report group is NAMED, never
      *> indexed: ISO 8.4.2.3.3 SR2 permits a subscript only where the entry
      *> "contains an OCCURS clause or is subordinate to a data description entry
      *> that contains an OCCURS clause", which a report group description entry
      *> is not, and where a general format writes data-name-n the reference is a
      *> qualified-data-name, not an identifier - 8.4.3.3.3's NOTE: "Because the
      *> references to data items are restricted to identifiers, where
      *> data-name-n is used in a general format or syntax rule, then reference
      *> modification is not permitted."
      *> MEASURED BEFORE kb/Work PB482: the whole suffix was thrown away with the
      *> first-word reduction `up.cobolWord()?.GetText()`, so DET-A(2) bound as
      *> DET-A and this program ran as though the subscript had not been written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB482N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb482n4.rpt".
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
          02 COLUMN 7 PIC 9999 SUM WS-A UPON DET-A(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb205-sum-reset-operand-other-slice
*> rules: [SR-13.18.54.3-8]
*> portable: unverified
*>---
      *> ISO 13.18.54.3 SR8: "Data-name-3 may be qualified and reference-modified.
      *> Data-name-3 or FINAL shall be an operand of the CONTROL clause of the
      *> current report description. If data-name-3 is reference-modified,
      *> leftmost-position and length shall be integer literals." CX(4:3) is not
      *> an operand of a CONTROL clause whose only operand is CX(1:3).
      *> MEASURED BEFORE kb/Work PB205: accepted - RESET ON kept only the base
      *> word, so it matched the control level by NAME and reset the counter at a
      *> level the program never named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb205n6.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS CX(1:3).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       01 TYPE CF CX(1:3) LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-SRC RESET ON CX(4:3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
