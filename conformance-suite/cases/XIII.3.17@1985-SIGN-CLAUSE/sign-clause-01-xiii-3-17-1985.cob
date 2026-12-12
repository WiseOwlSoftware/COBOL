      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_17_2
      *> rules: [1985-FMT-XIII.3.17.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.17.2 (THE SIGN CLAUSE). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       77  W-NUM PIC S9(3) VALUE -12.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 1 PIC S9(3) SIGN LEADING SOURCE W-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_3_17_4-1
      *> rules: [1985-GR-XIII.3.17.4-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.17.4 GR1 (THE SIGN CLAUSE). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the witness-drafting pass (a
      *> rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "signgrp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-V    PIC S99 VALUE -12.
       01  WS-W    PIC S99 VALUE +34.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1 SIGN IS LEADING SEPARATE CHARACTER.
           02  COLUMN NUMBER IS 1 PIC S99
               SOURCE IS WS-V.
           02  COLUMN NUMBER IS 5 PIC S99
               SOURCE IS WS-W.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "REPORT WRITTEN".
           STOP RUN.
      *>--- test
      *> id: pb6842_report_default_operational_sign_85
      *> rules: [1985-GR-XIII.3.17.4-2]
      *> accept: [85]
      *>---
      *> kb/Work PB6842, the portable witness of the Report Writer row of pb803_sign_default_representation_85.
      *> §1985:XIII.3.17.4 GR2 (cite.py OK): "A numeric data description entry whose PICTURE contains the character
      *> 'S', but to which no optional SIGN clause applies, has an operational sign, but neither the representation
      *> nor, necessarily, the position of the operational sign is specified by the character 'S'." A report group
      *> item whose PICTURE holds 'S' and that has no SIGN clause therefore has an operational sign: the sum counter
      *> TOT (PIC S999, no SIGN clause) holds the algebraic sum of what it adds.
      *> DERIVATION. WS-A takes -5, -7 and 2 (a signed item with no SIGN clause); the final control footing's counter
      *> sums them: -5 + -7 + 2 = -10. The declarative shows it through the numeric-edited item E (PIC -999), which
      *> gives '-' and the digits of a negative value (§1985:VI.5.9.5 GR6, cite.py OK): "-010". TOT < 0 is true.
      *>   TOT=-010
      *>   NEGATIVE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB6842B.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC S99 VALUE 0.
       01  E    PIC -999.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  CFF TYPE CF FINAL LINE PLUS 1.
           02  TOT COLUMN 1 PIC S999 SUM WS-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CFF-USE SECTION.
           USE BEFORE REPORTING CFF.
       CFF-USE-P.
           MOVE TOT TO E
           DISPLAY "TOT=" E
           IF TOT < 0
              DISPLAY "NEGATIVE"
           ELSE
              DISPLAY "NOT-NEGATIVE"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           MOVE -5 TO WS-A. GENERATE D1.
           MOVE -7 TO WS-A. GENERATE D1.
           MOVE 2 TO WS-A. GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB6842B.
      *>--- test
      *> id: g85_f08_09
      *> rules: [1985-GR-XIII.3.17.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.17.4 GR3 - a SIGN clause in a report group
      *> description entry has SEPARATE CHARACTER, so: a. the sign is
      *> the leading (or trailing) character position, not a digit
      *> position; b. 'S' is counted in the size; c. the signs are '+'
      *> and '-'.
      *> Expected (derived): the detail line holds COLUMN 1 PIC S9(3)
      *> SIGN LEADING SEPARATE SOURCE WN (-5) -> "-005" in columns 1-4,
      *> COLUMN 5 PIC S99 SIGN TRAILING SEPARATE SOURCE WP (+7) -> "07+"
      *> in columns 5-7, and COLUMN 8 "|".  The columns are contiguous,
      *> so the line reads "-00507+|" only if each signed item has its
      *> digits plus one sign position.  The report file is read back
      *> one character per record (the pb537 precedent), collecting from
      *> the first sign or digit to the "|", spaces included.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0809.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85f0809.rpt".
           SELECT RDR ASSIGN TO "g85f0809.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  RDR.
       01  R-CHAR             PIC X.
       WORKING-STORAGE SECTION.
       01  WN                 PIC S9(3) VALUE -5.
       01  WP                 PIC S99 VALUE 7.
       01  EOF-SW             PIC 9 VALUE 0.
       01  ON-SW              PIC 9 VALUE 0.
       01  NIMG               PIC 99 VALUE 0.
       01  IMG                PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC S9(3) SIGN IS LEADING SEPARATE SOURCE WN.
           02  COLUMN 5 PIC S99 SIGN IS TRAILING SEPARATE SOURCE WP.
           02  COLUMN 8 PIC X VALUE "|".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT RDR.
           PERFORM UNTIL EOF-SW = 1
               READ RDR
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       IF R-CHAR IS NUMERIC OR R-CHAR = "-"
                          OR R-CHAR = "+"
                          OR (ON-SW = 1 AND R-CHAR = SPACE)
                           MOVE 1 TO ON-SW
                           ADD 1 TO NIMG
                           MOVE R-CHAR TO IMG (NIMG:1)
                       END-IF
                       IF R-CHAR = "|" AND ON-SW = 1
                           ADD 1 TO NIMG
                           MOVE R-CHAR TO IMG (NIMG:1)
                           MOVE 1 TO EOF-SW
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RDR.
           DISPLAY "IMG=[" IMG "]".
           EXIT PROGRAM.
       END PROGRAM G85F0809.
      *>--- test
      *> id: 1985-SR-XIII_3_17_3-1
      *> rules: [1985-SR-XIII.3.17.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.17.3 SR1 (THE SIGN CLAUSE). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2422 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(3) SIGN IS LEADING SEPARATE
               SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5790-report-sign-separate-blank-when-zero-85
      *> rules: [1985-SR-XIII.3.17.3-1, 1985-SR-XIII.3.9.3-11]
      *> accept: [85]
      *> output-file: {name: pb5790r.txt, expected: pb5790-report-sign-separate-blank-when-zero-85.exp}
      *>---
      *> kb/Work PB5790. Table 1 of §1985:XIII.3.9.3 SR11 ("Table 1
      *> below shows all permissible clause combinations for a format 3
      *> entry", cite.py: OK; page 605 rendered) marks BLANK WHEN ZERO
      *> and SIGN permitted together in its SOURCE row. The SIGN rule
      *> asks the PICTURE, "a numeric data description entry whose
      *> PICTURE contains the character 'S'" (§1985:XIII.3.17.3 SR1,
      *> cite.py: OK), which S9(3) is though BLANK WHEN ZERO makes the
      *> item numeric edited (§1985:VI.5.4.4 GR2). SEPARATE gives the
      *> sign its own leading or trailing position (§1985:VI.5.12.4
      *> GR6a), so each item is four positions: -12 prints -012, 7
      *> prints 007+, and zero prints nothing but spaces, the sign
      *> position too (§1985:VI.5.4.4 GR1). COBOL-2002 refuses S beside
      *> BLANK WHEN ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5790R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5790r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 WL PIC S9(3) VALUE -12.
       01 WT PIC S9(3) VALUE 7.
       REPORT SECTION.
       RD RPT.
       01 DETL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE
             BLANK WHEN ZERO SOURCE WL.
          05 COLUMN 6 PIC S9(3) SIGN TRAILING SEPARATE
             BLANK WHEN ZERO SOURCE WT.
          05 COLUMN 11 PIC X VALUE "X".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE RPT.
           GENERATE DETL.
           MOVE 0 TO WL WT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE PRTF.
           DISPLAY "RAN".
           EXIT PROGRAM.
       END PROGRAM PB5790R.
      *>--- test
      *> id: 1985-SR-XIII_3_17_3-2
      *> rules: [1985-SR-XIII.3.17.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.17.3 SR2 (THE SIGN CLAUSE): "The numeric data
      *> description entries to which the SIGN clause applies must be
      *> described, implicitly or explicitly, as USAGE IS DISPLAY."
      *> A refusal: the SIGN clause below applies to an entry whose
      *> usage is COMPUTATIONAL, and WiseOwl refuses it at 85 with
      *> COBOL2422, the diagnostic of THIS rule, at that entry's line.
      *> Every such entry in a report group also breaks §1985:XIII.3.21.3
      *> SR3 ("The USAGE clause for a report group item can specify only
      *> USAGE IS DISPLAY"), so COBOL2198 is reported there too: the
      *> harness pins a code at a line without requiring it to be the
      *> only one, and pins COBOL2422 so that a compiler which reported
      *> only the other rule's code would fail this test (kb/Work PB5373
      *> class 6). SEPARATE CHARACTER is written because §1985:XIII.3.17.3
      *> SR3 requires it in a report group entry, and PIC S9(3) because
      *> SR1 requires an S, so those two rules are kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNUSG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC S9(3) COMPUTATIONAL
               SIGN IS LEADING SEPARATE CHARACTER
               SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5993-report-sign-usage-cites-1985-85
      *> rules: [1985-SR-XIII.3.17.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5993. A refusal at 85. §1985:XIII.3.17.3 SR2 (cite.py:
      *> OK): "The numeric data description entries to which the SIGN
      *> clause applies must be described, implicitly or explicitly, as
      *> USAGE IS DISPLAY." The report entry writes SIGN LEADING SEPARATE
      *> CHARACTER on a COMP item, so the SIGN clause is refused
      *> (COBOL2422). The refusal cites the Report Writer module's rule,
      *> §1985:XIII.3.17.3, not the Nucleus data description entry's
      *> (§1985:VI.5.12.3) and not §2023:13.18.52.3, and says "display"
      *> alone (NATIONAL is COBOL-2002). A compiler that accepts the
      *> clause, or a refusal citing another clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5993S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "p5993s.lst".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3).
       REPORT SECTION.
       RD R1 PAGE LIMIT 60 LINES.
       01 TYPE DETAIL LINE 1.
          05 COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE CHARACTER
                USAGE COMP SOURCE W.
       PROCEDURE DIVISION.
       P-1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_17_3-3
      *> rules: [1985-SR-XIII.3.17.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.17.3 SR3 (THE SIGN CLAUSE). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 1 PIC S9(3) SOURCE WS-NUM SIGN LEADING.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
