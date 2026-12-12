*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1316-source-alphanumeric-constant
*> rules: [FMT-13.18.53.2]
*> portable: unverified
*>---
      *> kb/Work PB1316 - ISO 13.10.3 SR2: constant-name-1 may be used "anywhere that a format specifies a literal of the
      *> class and category of constant-name-1". The SOURCE operand is `{ identifier-1 | arithmetic-expression-1 }`
      *> (13.18.53.2); a constant-name is not an identifier, and an arithmetic-expression-1 operand may be a NUMERIC
      *> literal only (8.8.1.1), so the ALPHANUMERIC constant KS is no SOURCE operand - and 13.18.53.3 SR3 asks the
      *> entry of an arithmetic-expression-1 for a numeric item, which PIC X(2) is not. COBOL2141.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1316N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1316n1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KS CONSTANT AS "AB".
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) SOURCE KS.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb3964-report-source-rounded-85
*> rules: [GR-13.18.53.4-2]
*> portable: unverified
*>---
      *> kb/Work PB3964 - ANSI X3.23-1985's SOURCE clause has no rounded phrase. ISO/IEC 1989:2002 Annex F.2 item 115
      *> (post-ballot text v200112.txt line 44272): "SOURCE allows arithmetic expressions and functions and a ROUNDED
      *> phrase". SOURCE WN ROUNDED below writes the phrase over a bare identifier, so at --std 85 it is refused with
      *> COBOL0900 (construct report-source-rounded-2002, VCR row 7.45) and ONLY for the phrase: the operand is the
      *> identifier-1 the 1985 format has. The 2023 text, 13.18.53.2, ends the format with "[ rounded-phrase ]" and
      *> 13.18.53.4 GR2 gives the implicit COMPUTE its ROUNDED phrase; the 2002 positive is
      *> 13.18.53-SOURCE/pb852_report_source_expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3964N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB3964N4.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN      PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC S9(3) SOURCE WN ROUNDED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1294_report_rolled_totals
*> rules: [GR-13.18.53.4-3, SR-13.18.54.3-4, GR-13.18.54.4-6, GR-13.18.54.4-7, GR-13.18.54.4-9, GR-13.18.54.4-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1294 - ISO 13.18.54: a SUM clause's data-name-1 names an entry of the REPORT SECTION (a rolled
      *> total). Before this it was refused (COBOL0899 report-sum-rolled-total) and 13.18.53.4 GR3's exception
      *> for an unprintable SOURCE entry was unreachable.
      *> 13.18.54.3 SR4: "Data-name-1 shall be the name of a numeric data item in the report section."
      *>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
      *> 13.18.54.4 GR6: "If data-name-1 specifies an item whose entry contains a SUM clause, the value added is that
      *>   of the corresponding sum counter. ... If data-name-1 specifies an item whose entry has a SOURCE or VALUE
      *>   clause, the value added is that of the operand of the SOURCE or VALUE clause."
      *>   cite.py: OK  13.18.54.4 6)  (General rules)
      *> GR7 a): "If data-name-1 is the name of an entry in a different report group description, adding takes place
      *>   when the report group description containing data-name-1 is processed."
      *>   cite.py: OK  13.18.54.4 7) a)  (General rules)
      *> GR11: "If the operand is data-name-1 and is declared to be absent as a result of a PRESENT WHEN clause ...
      *>   data-name-1 is not added into the sum counter during the processing of that instance of the report group
      *>   in which data-name-1 is defined."
      *>   cite.py: OK  13.18.54.4 11)  (General rules)
      *> 13.18.53.4 GR3: "If the entry containing the SOURCE clause contains no COLUMN clause and therefore defines an
      *>   unprintable item, the SOURCE clause causes no action, except where the entry is referred to by means of a
      *>   SUM clause."
      *>   cite.py: OK  13.18.53.4 3)  (General rules)
      *> 13.18.54.4 GR2: a counter is "reset to zero ... at the end of the processing of the report group in which it
      *>   is printed".   cite.py: OK  13.18.54.4 2)  (General rules)
      *> 14.9.16.4 GR5: a GENERATE after the first "causes the following actions to take place in order: a) ... each
      *>   control footing and control heading is printed ... up to the level of the control break. b) The specified
      *>   detail is printed".   cite.py: OK  14.9.16.4 5)  (General rules)
      *>
      *> DERIVATION. CONTROLS ARE FINAL WS-C (FINAL major, WS-C minor). Records (WS-C, WS-AMT): (A,4) (A,8) (B,2) (B,9).
      *> The detail DET has: DA (printable, SOURCE WS-AMT), DU (UNPRINTABLE, SOURCE WS-AMT), DV (printable, VALUE 3) and
      *> DP (printable, SOURCE WS-AMT, PRESENT WHEN WS-AMT > 5). CF1 (WS-C) sums DA, DU, DV, DP into T1..T4; the FINAL
      *> footing sums T1 (a SUM entry of a LOWER level footing: SR4 f) permits it) and DA (an entry of a detail).
      *> Each DET processing adds its entries' values to the counters that name them (GR7 a)): A: DA 4+8=12, DU 12, DV
      *> 3+3=6, DP 8 (the record 4 is not > 5, so DP is absent and adds nothing: GR11). The break at the first (B,2)
      *> record processes CF1 BEFORE the detail (14.9.16.4 GR5): it prints 012 012 006 008 at columns 1, 5, 9, 13 and,
      *> being processed, adds T1 = 12 into G1 (GR7 a)); its counters reset at its end (GR2). B: DA 2+9=11, DU 11,
      *> DV 6, DP 9 -> CF1 prints 011 011 006 009 at TERMINATE and adds 11 to G1 = 23. G2 sums DA over all four details:
      *> 4+8+2+9 = 23. The FINAL footing prints G1 and G2 at columns 1 and 6: 0023 0023.
      *> T5 (column 17) writes TWO addends, `SUM DA WS-AMT`: DA is data-name-1 (a rolled total, added when DET is
      *> processed) and WS-AMT is identifier-1 (added on every GENERATE, GR7 c) 1.). GR9: "If the SUM clause specifies
      *> more than one addend, the result is the same as when all the addends were summed separately according to the
      *> above rules and the results added together." Each record therefore adds its WS-AMT twice: A: 2 x (4+8) = 024,
      *> B: 2 x (2+9) = 022.   cite.py: OK  13.18.54.4 9)  (General rules)
      *> Lines (unpaged, each group LINE PLUS 1): 1 DET(A,4) `04  3`; 2 DET(A,8) `08  3  08`; 3 CF1(A) `012 012 006 008
      *> 024`; 4 DET(B,2) `02  3`; 5 DET(B,9) `09  3  09`; 6 CF1(B) `011 011 006 009 022`; 7 FINAL `0023 0023`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1294ROLL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1294ROLL.TXT".
           SELECT CHK ASSIGN TO "PB1294ROLL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-C    PIC X     VALUE SPACE.
       01  WS-AMT  PIC 99    VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROLS ARE FINAL WS-C.
       01  DET TYPE DE LINE PLUS 1.
           05  DA COLUMN 1 PIC 99 SOURCE WS-AMT.
           05  DU PIC 99 SOURCE WS-AMT.
           05  DV COLUMN 5 PIC 9 VALUE 3.
           05  DP COLUMN 8 PIC 99 SOURCE WS-AMT PRESENT WHEN WS-AMT > 5.
       01  CF1 TYPE CF WS-C LINE PLUS 1.
           05  T1 COLUMN 1 PIC 999 SUM DA.
           05  T2 COLUMN 5 PIC 999 SUM DU.
           05  T3 COLUMN 9 PIC 999 SUM DV.
           05  T4 COLUMN 13 PIC 999 SUM DP.
           05  T5 COLUMN 17 PIC 999 SUM DA WS-AMT.
       01  CFF TYPE CF FINAL LINE PLUS 1.
           05  G1 COLUMN 1 PIC 9999 SUM T1.
           05  G2 COLUMN 6 PIC 9999 SUM DA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE "A" TO WS-C.
           MOVE 4 TO WS-AMT.
           GENERATE DET.
           MOVE 8 TO WS-AMT.
           GENERATE DET.
           MOVE "B" TO WS-C.
           MOVE 2 TO WS-AMT.
           GENERATE DET.
           MOVE 9 TO WS-AMT.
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
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:20) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1294ROLL.
*>--- test
*> id: pb506_report_value_operand_list
*> rules: [SR-13.18.53.3-1, GR-13.18.53.4-4, SR-13.18.63.3-34, SR-13.18.63.3-35, GR-13.18.63.4-21, GR-13.18.63.4-23, FMT-13.18.53.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ⛔ A REPORT-SECTION VALUE CLAUSE IS AN OPERAND LIST, AND A VALUE IS AN INITIALIZATION — NOT A MOVE
      *> (kb/Work PB506).  Two rules, one lane, and both of them used to be wrong.
      *>
      *> (1) THE OPERAND LIST.  ISO §2023:13.18.63.2 format 4 is `{ VALUE IS | VALUES ARE } { literal-1 } …`, so the
      *> clause takes one or MORE literals, and §2023:13.18.63.4 GR23 distributes them: "If the VALUE clause has more
      *> than one operand, successive operands are assigned to successive repeating printable items, horizontally
      *> and then vertically, as applicable, in that hierarchy.  If no further operands remain, assignment begins
      *> again from the first operand."  §2023:13.18.63.3 SR35 confines the multi-operand form to a repeating entry
      *> and fixes the count: "The number of operands of the VALUE clause shall be equal to the number of
      *> repetitions of the repeating entry or the same number multiplied by the number of repetitions of any
      *> number of successive repeating entries at higher levels than the repeating entry."  §2023:13.15.4 GR3 says
      *> what a repeating entry is: "An entry that contains either an OCCURS clause or a LINE or COLUMN clause
      *> with more than one operand is said to be a repeating entry, and the number of repetitions is defined to
      *> be integer-2 of the OCCURS clause or the number of operands of the LINE or COLUMN clause, whichever is
      *> applicable."  The SOURCE clause carries the SAME two rules verbatim — §2023:13.18.53.3 SR6 and §2023:13.18.53.4
      *> GR4 — so both clauses ride one operand list and one cycling reader.
      *>
      *> (2) THE VALUE IS NOT A MOVE.  §2023:13.18.63.4 GR21 imports GR7 into format 4: "Each literal is aligned in
      *> the associated data item in accordance with 14.6.8, Alignment and transfer of data into data items,
      *> except that initialization is not affected by a JUSTIFIED clause and no editing takes place", and GR8
      *> ("When a numeric-edited data description includes the BLANK WHEN ZERO clause and the VALUE clause uses
      *> either an alphanumeric or national literal, the BLANK WHEN ZERO clause has no effect on initialization").
      *> §2023:13.18.63.3 SR34 imports SR11, whose second sentence is "Editing characters in a picture character-string
      *> for an alphanumeric-edited or national-edited data item do not cause editing of the initial value when
      *> the data item is initialized."  The report emitter used to push a VALUE operand through the SOURCE
      *> clause's implicit MOVE (§2023:13.18.53.4 GR1), which applies exactly the three transforms those rules
      *> exclude.  EVERY printable item below has its IDENTICAL twin in WORKING-STORAGE, and the program prints
      *> both: the two lanes are one rule and shall answer alike.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  One TYPE DE group, one LINE, six printable entries; §2023:13.18.14.4
      *> GR1/GR2 place each field's leftmost character at its COLUMN.
      *>   cols  1/ 6/11  PIC X(3) VALUE "AAA" "BBB" "CCC"  — GR23 sentence 1: AAA, BBB, CCC in that order.
      *>   cols 16/21     PIC X(3) SOURCES ARE WS-P WS-Q    — §2023:13.18.53.4 GR4, the same rule for SOURCE: PPP, QQQ.
      *>   col  26        PIC XXBXX VALUE "AB CD"           — SR34→SR11 / GR21→GR7: stored as written, `AB CD`
      *>                                                      (the MOVE would edit it to `AB  C`).
      *>   col  34        PIC X(5) JUSTIFIED VALUE "AB"     — GR7: JUSTIFIED does not affect initialization, so
      *>                                                      `AB   ` (the MOVE would right-justify to `   AB`).
      *>   col  40        PIC ZZZ9 BLANK WHEN ZERO
      *>                           VALUE "0000"             — GR8: an alphanumeric literal, BWZ has no effect, so
      *>                                                      `0000` (the MOVE would blank it).
      *>   col  46        PIC ZZ9  VALUE 12                 — SR11 sentence 1 / SR6: a numeric literal into a
      *>                                                      numeric-edited item IS edited, so ` 12`.
      *> The check paragraph reads the report file back and displays the windows, then displays the five
      *> working-storage twins, which §2023:13.18.63.4 GR7/GR8 and §2023:13.18.63.3 SR11 give the same values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506RVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506rvl.txt".
           SELECT CHK ASSIGN TO "pb506rvl.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VL.
       FD  CHK.
       01  CHK-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-P    PIC X(3)  VALUE "PPP".
       01  WS-Q    PIC X(3)  VALUE "QQQ".
      *> The working-storage twins of the five non-list printable items (format 1 of the same clause).
       01  WS-AE   PIC XXBXX VALUE "AB CD".
       01  WS-J    PIC X(5)  JUSTIFIED RIGHT VALUE "AB".
       01  WS-BZ   PIC ZZZ9  BLANK WHEN ZERO VALUE "0000".
       01  WS-NE   PIC ZZ9   VALUE 12.
       REPORT SECTION.
       RD  R-VL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 6 11 PIC X(3) VALUES ARE "AAA" "BBB" "CCC".
           03  COLUMNS ARE 16 21  PIC X(3) SOURCES ARE WS-P WS-Q.
           03  COLUMN 26 PIC XXBXX VALUE "AB CD".
           03  COLUMN 34 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
           03  COLUMN 40 PIC ZZZ9 BLANK WHEN ZERO VALUE "0000".
           03  COLUMN 46 PIC ZZ9 VALUE 12.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VL.
           GENERATE DET.
           TERMINATE R-VL.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM SHOW-LINE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           DISPLAY "WS AE=[" WS-AE "] J=[" WS-J "] BZ=[" WS-BZ
               "] NE=[" WS-NE "]".
           GOBACK.
       SHOW-LINE.
           IF CHK-REC NOT = SPACES
               DISPLAY "V=[" CHK-REC(1:3) "][" CHK-REC(6:3) "]["
                   CHK-REC(11:3) "]"
               DISPLAY "S=[" CHK-REC(16:3) "][" CHK-REC(21:3) "]"
               DISPLAY "E=[" CHK-REC(26:5) "] J=[" CHK-REC(34:5)
                   "] BZ=[" CHK-REC(40:4) "] NE=[" CHK-REC(46:3) "]"
           END-IF.
END PROGRAM PB506RVL.
*>--- test
*> id: pb1293_report_source_move_valid
*> rules: [SR-13.18.53.3-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1293 - ISO 13.18.53.3 SR2 and 13.18.53.4 GR1: a SOURCE clause identifier-1 (without ROUNDED) is the sending operand of an implicit MOVE to the
      *> printable item, so every pairing 14.9.25.3 Table 16 marks valid compiles and moves by the MOVE rules.  The negative twins
      *> (pb1293-source-numeric-to-alphabetic, pb1293-source-alphabetic-to-numeric) are the pairings the table forbids.
      *>   col  1  PIC X(3)  SOURCE WS-N (PIC 9(3) = 42)   numeric integer -> alphanumeric: valid; 14.6.8 alignment of the digits "042".
      *>   col  5  PIC 9(2)  SOURCE WS-T (PIC X(2) = "17") alphanumeric -> numeric: valid; the characters "17" are the value 17.
      *>   col  8  PIC ZZ9   SOURCE WS-N                   numeric -> numeric-edited: valid; 42 edited " 42".
      *> The program reads the report file back and shows each window.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1293SRCMOVEOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1293src.txt".
           SELECT CHK ASSIGN TO "pb1293src.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-N   PIC 9(3) VALUE 42.
       01  WS-T   PIC X(2) VALUE "17".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) SOURCE WS-N.
           03  COLUMN 5 PIC 9(2) SOURCE WS-T.
           03  COLUMN 8 PIC ZZ9 SOURCE WS-N.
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
                   NOT AT END PERFORM SHOW-LINE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           GOBACK.
       SHOW-LINE.
           IF CHK-REC NOT = SPACES
               DISPLAY "X=[" CHK-REC(1:3) "] 9=[" CHK-REC(5:2)
                   "] Z=[" CHK-REC(8:3) "]"
           END-IF.
END PROGRAM W13PPB1293SRCMOVEOK.
*>--- test
*> id: pb3964-report-source-expression-85
*> rules: [SR-13.18.53.3-3]
*> portable: unverified
*>---
      *> kb/Work PB3964 - ANSI X3.23-1985's SOURCE clause is "SOURCE IS identifier-1". ISO/IEC 1989:2002 Annex F.2
      *> item 115 (post-ballot text v200112.txt line 44272): "SOURCE allows arithmetic expressions and functions and a
      *> ROUNDED phrase". SOURCE WN + 1 below is an arithmetic expression, so at --std 85 it is refused with COBOL0900
      *> (construct report-source-expression-2002, VCR row 7.45). The 2023 text, 13.18.53.2, prints "{ identifier-1 |
      *> arithmetic-expression-1 }" and 13.18.53.3 SR3 (cite.py: OK 13.18.53.3 3) requires a numeric or
      *> numeric-edited item for it; the 2002 positive is 13.18.53-SOURCE/pb852_report_source_expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3964N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB3964N3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN      PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC S9(3) SOURCE WN + 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb852-source-expression-not-numeric
*> rules: [SR-13.18.53.3-3]
*> portable: unverified
*>---
      *> ISO 13.18.53.3 SR3 - "If arithmetic-expression-1 or the ROUNDED phrase
      *> is specified, the entry shall define either a numeric data item or a
      *> numeric-edited data item."  The entry below defines PIC X(5) -
      *> alphanumeric - and writes an arithmetic-expression operand.  The rule
      *> exists because 13.18.53.4 GR2 makes that operand the sending side of an
      *> implicit COMPUTE whose receiving operand IS this item, and a COMPUTE has
      *> no receiving category outside numeric and numeric-edited (14.9.8.3 SR1).
      *> Before kb/Work PB852 the expression operand had no grammar surface at
      *> all, so SR3 had no reachable population to screen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB852N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb852n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 999 VALUE 100.
       01 WS-B PIC 999 VALUE 23.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC X(5) SOURCE IS WS-A + WS-B.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1292-source-names-report-section-item
*> rules: [SR-13.18.53.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1292 - ISO 13.18.53.3 SR4: "If identifier-1 specifies a report section item, it shall be a report
      *> counter identifier or a sum counter defined in the current report." DET-AMT is a printable item of a detail
      *> group - a report section item that is neither - so naming it as the SOURCE of another item is refused:
      *> COBOL2144 (the report-section-name screen both SOURCE operand forms share).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1292N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1292n1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-K PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           02  DET-AMT COLUMN 1 PIC 99 SOURCE WS-K.
           02  COLUMN 5 PIC 99 SOURCE DET-AMT.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb506-report-source-operand-count
*> rules: [SR-13.18.53.3-6]
*> portable: unverified
*>---
      *> ISO §2023:13.18.53.3 SR6 — the SOURCE clause's twin of §2023:13.18.63.3 SR35, written for the other clause: "If
      *> the SOURCE clause has more than one operand, the entry shall be a repeating entry or shall be
      *> subordinate to a repeating entry, and the number of operands of the SOURCE clause shall be equal to the
      *> number of repetitions of the repeating entry or the same number multiplied by the number of repetitions
      *> of any number of successive repeating entries at higher levels than the repeating entry."  The entry
      *> below is a repeating entry with TWO repetitions (§2023:13.15.4 GR3 — a COLUMN clause with two operands) and
      *> writes THREE SOURCE operands, which is neither two nor two times anything.
      *> ⛔ THIS IS THE ARM THAT WAS NEVER THERE (kb/Work PB506).  Before it, `reportSourceClause` was
      *> `SOURCE IS? dataReference` — ONE operand, no SOURCES spelling — so a conforming multi-operand SOURCE
      *> clause was a raw parse error and SR6 had nothing at all to screen.  The two rules are now screened by
      *> ONE reader, with a diagnostic per clause so the reader is sent to the subclause actually written.
      *> SR6 carries no version proviso, so it is reported at all four editions; at 85 the two COBOL0900
      *> introduction gates this program trips - the multiple COLUMN clause and the multi-operand SOURCE /
      *> SOURCES spelling - are reported ALONGSIDE it, not instead of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506n3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N3.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(3) VALUE "AAA".
       01  WS-B PIC X(3) VALUE "BBB".
       01  WS-C PIC X(3) VALUE "CCC".
       REPORT SECTION.
       RD  R-N3 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 6 PIC X(3) SOURCES ARE WS-A WS-B WS-C.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-N3.
           GENERATE DET.
           TERMINATE R-N3.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb852-source-operand-parens
*> rules: [SR-13.18.53.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.53.3 SR7 - "If the SOURCE clause has more than one operand of
      *> which at least one is an arithmetic-expression, each operand shall be
      *> enclosed in parentheses."  This clause writes TWO operands, the first an
      *> arithmetic-expression, and neither is parenthesized.  The rule is what
      *> makes an operand LIST readable at all: operands are separated by nothing
      *> but a space (13.18.53.2's ellipsis repeats the brace pair), so
      *> `SOURCES ARE WS-A + WS-B WS-B` has two readings - one operand or two -
      *> and the standard removes the choice by requiring `(WS-A + WS-B) (WS-B)`.
      *> The rule is ENFORCED (COBOL2142) rather than inferred from the
      *> grammar's greedy shape, which would silently pick one reading.
      *> 2002 and above only: SR7 bites on a MULTI-operand clause, which SR6
      *> confines to a repeating entry, and 13.15.4 GR3's repetition vehicles
      *> (multiple COLUMN / LINE, report-group OCCURS) are 2002 introductions -
      *> at 85 the clause is refused for that reason instead (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB852N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb852n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 999 VALUE 100.
       01 WS-B PIC 999 VALUE 23.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          03 COLUMNS ARE 1 5 PIC 9(3) SOURCES ARE WS-A + WS-B WS-B.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb852_report_source_operand_parens
*> rules: [SR-13.18.53.3-7, GR-13.18.53.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ⛔ ISO 13.18.53.3 SR7 — THE PARENTHESIZED OPERAND LIST (kb/Work PB852).  "If the SOURCE clause has more
      *> than one operand of which at least one is an arithmetic-expression, each operand shall be enclosed in
      *> parentheses."  Operands of a SOURCE clause are separated by nothing but a space (13.18.53.2's ellipsis
      *> repeats the brace pair), so once an operand may itself contain operators the list has two readings and
      *> the standard removes the choice by requiring the parentheses — on EVERY operand, the bare identifiers
      *> included.  The rule is ENFORCED (COBOL2142), never inferred from the grammar's shape; its negative
      *> twin is conformance-suite/cases/13.18.53-SOURCE/pb852-source-operand-parens.cob.
      *>
      *> WHY THIS COPY IS AT 2002 AND THE REST OF PB852 AT 85.  SR7 only bites on a multi-operand clause, which
      *> SR6 confines to a repeating entry ("the entry shall be a repeating entry or shall be subordinate to a
      *> repeating entry"), and 13.15.4 GR3's repetition vehicles — a multiple COLUMN or LINE clause, or a
      *> report-group OCCURS — are COBOL-2002 introductions.  The ROUNDED phrase and the expression operand
      *> themselves are witnessed at 85 by conformance-suite/cases/13.18.53-SOURCE/pb852_report_source_expression.cob.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  WS-A = 100, WS-B = 23, WS-N = 2.  One TYPE DE group, one GENERATE.
      *> The entry writes COLUMNS ARE 1 5 — two repetitions (13.15.4 GR3) — and two SOURCE operands, so
      *> 13.18.53.4 GR4 assigns "successive operands to successive repeating printable items, horizontally and
      *> then vertically": operand 1 to COLUMN 1, operand 2 to COLUMN 5.
      *>   (WS-A)            => 100
      *>   (WS-B * WS-N)     => 23 × 2 = 46, into PIC 9(3) => 046
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB852ROP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb852rop.txt".
           SELECT CHK ASSIGN TO "pb852rop.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-OP.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-A    PIC 999   VALUE 100.
       01  WS-B    PIC 999   VALUE 23.
       01  WS-N    PIC 9     VALUE 2.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-OP PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 5 PIC 9(3)
               SOURCES ARE (WS-A) (WS-B * WS-N).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-OP.
           GENERATE DET.
           TERMINATE R-OP.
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
           ELSE
               IF CHK-REC NOT = X"0D"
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
END PROGRAM PB852ROP.
*>--- test
*> id: pb1293-source-variable-length-group
*> rules: [SR-13.18.53.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1293 - ISO 13.18.53.3 SR8: "Identifier-1 shall not reference a variable-length group."   cite.py: OK  13.18.53.3 8)  (Syntax rules)
      *> 8.5.1.12.1: a group with a DYNAMIC LENGTH member is a variable-length group.  Before the screen this reached GENERATE and aborted with a
      *> NotImplementedCobolFeatureException (no whole-group image of a dynamic-length group).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1293SRCVARGROUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W13PPB1293SRCVARGROUP.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  VG.
           05  VD PIC X DYNAMIC LENGTH.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE VG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
