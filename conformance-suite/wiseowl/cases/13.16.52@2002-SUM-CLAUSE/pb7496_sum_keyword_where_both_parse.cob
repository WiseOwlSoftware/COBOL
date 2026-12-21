      *>--- conformance-case
      *> id: pb7496_sum_keyword_where_both_parse
      *> rules: [2002-SR-13.16.52.2-1, 2002-GR-12.2.7.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back byte by byte and splits its lines at a
      *>   terminator the implementor chooses, since the record structure of a report file is
      *>   left to the implementor (§2002:13.3.4.3 GR4).
      *> WiseOwl COBOL's determination D-REPORT-SUM-KEYWORD (docs/conformance):
      *> where both readings of a bare SUM after a complete addend parse at
      *> COBOL 2002, the SUM begins a second SUM group (kb/Work PB7496).
      *> §2002:13.16.52.1 repeats SUM [OF] addend... [UPON ...], and
      *> §2002:12.2.7.3 GR13 lets a REPOSITORY-declared SUM drop FUNCTION,
      *> so SUM WA SUM (WB * WC) UPON DET2 reads either as
      *>   keyword:  SUM WA (added on every GENERATE, §2002:13.16.52.3
      *>             GR7c 1) and SUM (WB * WC) UPON DET2 (added only on a
      *>             GENERATE DET2, GR7c 2);
      *>   function: one SUM group, addends WA and SUM(WB * WC), both UPON
      *>             DET2.
      *> COBOL 2002 has no rule that chooses; 2014 and 2023 make the bare
      *> SUM the clause (§2014:13.18.54.2 SR9), and WiseOwl COBOL reads 2002
      *> the same way.
      *> DERIVATION.  WA = 1, WB = 10, WC = 100, one GENERATE DET and no
      *> GENERATE DET2.  Keyword: 1 + 0 => 0001.  The function reading
      *> would print 0000.  The DET2 line is never generated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7496SUMKW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       REPOSITORY.
           FUNCTION SUM INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7496sumkw.txt".
           SELECT CHK ASSIGN TO "pb7496sumkw.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WA      PIC 9(3)  VALUE 1.
       01  WB      PIC 9(3)  VALUE 10.
       01  WC      PIC 9(3)  VALUE 100.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(4) SUM WA SUM (WB * WC) UPON DET2.
       01  DET2 TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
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
