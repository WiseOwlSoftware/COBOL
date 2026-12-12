*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1456_counter_in_source_expression
*> rules: [SR-8.4.2.2.3-10, SR-8.4.3.15.3-2, FMT-8.4.3.15.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1456 - a report counter inside a SOURCE arithmetic-expression-1 (ISO 13.18.53), at the rule's
      *> INTRODUCING edition (the expression operand is 2002), in a program with TWO reports.
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.18.53.3 SR4: "If identifier-1 specifies a report section item, it shall be a report counter identifier or
      *> a sum counter defined in the current report. This same Syntax rule applies to any identifier appearing in
      *> arithmetic-expression-1."
      *> 8.4.2.2.3 SR10: "PAGE-COUNTER shall be qualified each time it is referenced in the procedure division if more
      *> than one report description entry is specified in the source element. In the report section, an unqualified
      *> reference to PAGE-COUNTER is qualified implicitly by the name of the report in whose report description entry
      *> the reference is made. Whenever the PAGE-COUNTER of a different report is referenced, PAGE-COUNTER shall be
      *> qualified explicitly by the report-name associated with the different report."
      *> 13.18.53.4 GR2: arithmetic-expression-1 is the operand of an implicit COMPUTE executed whenever the item is
      *> printed.
      *>
      *> DERIVATION (R2's detail prints two expressions; R1 has printed one line, so R1's PAGE-COUNTER is 1 and R2's
      *> own PAGE-COUNTER is 1):
      *>   (PAGE-COUNTER OF R1 + 100) = 101 at column 1; the UNQUALIFIED (PAGE-COUNTER + 100) names R2's own counter,
      *>   the report in whose RD the reference is made, even though the program has two reports: 101 at column 5
      *>   => `101 101`. After MOVE 40 TO PAGE-COUNTER OF R1 the first expression is 140 => `140 101`.
      *> Fails (COBOL2144 'neither a report counter nor a sum counter of this report' for the qualified form and
      *> COBOL0899 'unqualified PAGE-COUNTER with more than one report' for the unqualified one) on a binder that
      *> resolves a counter inside an expression by the procedure division's 'exactly one report' rule.
      *>
      *> THE READ-BACK IS BYTE-WISE (see pb565_report_repeating_entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1456CE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb1456cea.txt".
           SELECT P2 ASSIGN TO "pb1456ceb.txt".
           SELECT C2 ASSIGN TO "pb1456ceb.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 REPORT IS R2.
       FD  C2.
       01  C2-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER.
       RD  R2 PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 999 SOURCE (PAGE-COUNTER OF R1 + 100).
           02  COLUMN 5 PIC 999 SOURCE (PAGE-COUNTER + 100).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           GENERATE D1.
           GENERATE D2.
           MOVE 40 TO PAGE-COUNTER OF R1.
           GENERATE D2.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           OPEN INPUT C2.
           PERFORM UNTIL WS-EOF = "Y"
               READ C2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE C2.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF C2-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF C2-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE C2-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
END PROGRAM PB1456CE.
*>--- test
*> id: pb1454-sum-counter-qualifier-not-above
*> rules: [SR-8.4.2.2.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1454 - ISO/IEC 1989:2023 section 8.4.2.2.3 SR4: "Each data-name-2 shall be the name associated
      *> with a level number to which the item being qualified is subordinate."
      *>   cite.py: OK  8.4.2.2.3 4)  (Syntax rules)
      *> TOT2 is subordinate to CF1 and to R1, never to RF1, so TOT2 OF RF1 names no sum counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1454N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1454n.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WX PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC 99 SOURCE WX.
       01  CF1 TYPE CF FINAL.
           02 LINE PLUS 1.
              03 TOT2 COLUMN 5 PIC 99 SUM WX UPON D1.
       01  RF1 TYPE REPORT FOOTING.
           02 LINE PLUS 1.
              03 TOT1 COLUMN 1 PIC 99 SUM WX UPON D1.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           DISPLAY TOT2 OF RF1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: qualified-ambiguous-match
*> rules: [SR-8.4.2.2.3-4]
*> portable: unverified
*>---
      *> kb/Work R31's other arm: TWO declarations of Y each sit under an X, so Y IN X matches
      *> twice and no qualifier set written here establishes uniqueness (ISO 8.4.2.2 -
      *> "uniqueness shall be established through qualification"). COBOL1639's
      *> multiple-match message names the count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R31NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
         02 X.
           03 Y PIC X VALUE "A".
       01 G2.
         02 X.
           03 Y PIC X VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY Y IN X.
           STOP RUN.
*>--- test
*> id: pb567-condition-name-misqualified
*> rules: [SR-8.4.2.2.3-4, SR-8.4.2.2.3-5, SR-13.16.3-23]
*> portable: unverified
*>---
      *> kb/Work PB567 - the NEGATIVE side of ISO 13.16.3 SR23 ("Each condition-name is subordinate to the
      *> data-name with which it is associated") with 8.4.2.2.3 SR4/SR5: IS-A's conditional variable S is
      *> subordinate to G1 only, so qualifying it by the unrelated record H1 identifies NO condition-name.
      *> Before the fix this was reported as "'IS-A' is not defined - no declaration gives the name", and in
      *> EVALUATE as a Table-15 pairing error about an identifier. Edition-independent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB567NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 S PIC X VALUE "A".
             88 IS-A VALUE "A".
       01 H1.
          05 HX PIC X.
       PROCEDURE DIVISION.
       MAIN.
           IF IS-A OF H1 DISPLAY "H1" END-IF
           STOP RUN.
*>--- test
*> id: pb466-paragraph-name-duplicated-in-section
*> rules: [SR-8.4.2.2.3-7]
*> portable: unverified
*>---
*> kb/Work PB466 - the OTHER uniqueness rule, and the one qualification cannot repair. ISO 8.4.2.2.3 SR7:
*> "If explicitly referenced, a paragraph-name shall not be duplicated within a section. A paragraph-name need
*> not be qualified when referred to from within the same section." Both halves are load-bearing here: the
*> second is the 8.4.2.2.1 rule-6 excuse that lets an unqualified DUP-P resolve inside S-ONE at all, and the
*> first is what makes THIS program non-conforming, because S-ONE declares DUP-P twice. No qualifier can
*> separate them - 8.4.2.2.2 format 4 offers a paragraph-name only its section-name, and both declarations
*> carry S-ONE - so the diagnostic must say "rename", not "qualify". That is why it is a distinct code from
*> the rule-1 ambiguity of pb466-ambiguous-procedure-name.
*> SR7 is conditioned on "if explicitly referenced", so the check belongs at the REFERENCE: a duplicated
*> paragraph-name that nothing mentions is conforming and compiles, which the positive witness
*> conformance-suite/cases/8.4.2.2-Qualification/pb466_procedure_name_uniqueness.cob measures. Rejected at all four editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB466SR7.
       PROCEDURE DIVISION.
       S-ONE SECTION.
       P-REF.
           DISPLAY "START".
           GO TO DUP-P.
       DUP-P.
           DISPLAY "FIRST".
           STOP RUN.
       DUP-P.
           DISPLAY "SECOND".
           STOP RUN.
*>--- test
*> id: pb6488-s2-para-dup-2002
*> rules: [SR-8.4.2.2.3-7]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb466-paragraph-name-duplicated-in-section, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> kb/Work PB466 - the OTHER uniqueness rule, and the one qualification cannot repair. ISO 8.4.2.2.3 SR7:
*> "If explicitly referenced, a paragraph-name shall not be duplicated within a section. A paragraph-name need
*> not be qualified when referred to from within the same section." Both halves are load-bearing here: the
*> second is the 8.4.2.2.1 rule-6 excuse that lets an unqualified DUP-P resolve inside S-ONE at all, and the
*> first is what makes THIS program non-conforming, because S-ONE declares DUP-P twice. No qualifier can
*> separate them - 8.4.2.2.2 format 4 offers a paragraph-name only its section-name, and both declarations
*> carry S-ONE - so the diagnostic must say "rename", not "qualify". That is why it is a distinct code from
*> the rule-1 ambiguity of pb466-ambiguous-procedure-name.
*> SR7 is conditioned on "if explicitly referenced", so the check belongs at the REFERENCE: a duplicated
*> paragraph-name that nothing mentions is conforming and compiles, which the positive witness
*> conformance-suite/cases/8.4.2.2-Qualification/pb466_procedure_name_uniqueness.cob measures. Rejected at all four editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2PARADUP2002.
       PROCEDURE DIVISION.
       S-ONE SECTION.
       P-REF.
           DISPLAY "START".
           GO TO DUP-P.
       DUP-P.
           DISPLAY "FIRST".
           STOP RUN.
       DUP-P.
           DISPLAY "SECOND".
           STOP RUN.
*>--- test
*> id: pb6751-linage-counter-qualified-by-report-name
*> rules: [SR-8.4.2.2.3-8, SR-8.4.3.14.3-3]
*> portable: unverified
*>---
      *> kb/Work PB6751 - ISO 8.4.3.14 general format: LINAGE-COUNTER is qualified by a file-name (8.4.2.2.3 SR8). R1 is a REPORT-name,
      *> so the reference is refused with COBOL0863, worded as a report-name that cannot qualify LINAGE-COUNTER rather than as a
      *> GLOBAL file-scope fault.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6751N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6751n1a.txt".
           SELECT P2 ASSIGN TO "pb6751n1b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 LINAGE IS 10 LINES.
       01  P2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE LINAGE-COUNTER OF R1 TO WS-X.
           STOP RUN.
*>--- test
*> id: pb6762-linage-counter-qualified-by-paragraph-name
*> rules: [SR-8.4.2.2.3-8, SR-8.4.3.14.3-3]
*> portable: unverified
*>---
      *> kb/Work PB6762 - ISO 8.4.3.14 general format: LINAGE-COUNTER is qualified by a file-name (8.4.2.2.3 SR8). MAIN-PARA is a paragraph-name,
      *> so the reference is refused with COBOL0863, worded as a procedure-name that cannot qualify LINAGE-COUNTER rather than as a
      *> GLOBAL file-scope fault.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6762N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6762n1a.txt".
           SELECT P2 ASSIGN TO "pb6762n1b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 LINAGE IS 10 LINES.
       01  P2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE LINAGE-COUNTER OF MAIN-PARA TO WS-X.
           STOP RUN.
*>--- test
*> id: pb1049-unqualified-counter-two-reports
*> rules: [SR-8.4.2.2.3-9, SR-8.4.2.2.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1049 - ISO 8.4.2.2.3 SR10: "PAGE-COUNTER shall be qualified each time it is referenced in the procedure
      *> division if more than one report description entry is specified in the source element." Two RDs, and the
      *> procedure division MOVEs an unqualified PAGE-COUNTER: a qualification violation, COBOL2729 - not the
      *> recognized-but-not-implemented code COBOL0899, which tells the reader a legal program is unsupported.
      *> (In the report section the same unqualified counter is legal: the enclosing RD qualifies it implicitly.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1049N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb1049n1a.txt".
           SELECT P2 ASSIGN TO "pb1049n1b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 99 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER.
       RD  R2 PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           MOVE PAGE-COUNTER TO WS-N.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           STOP RUN.
*>--- test
*> id: pb1456-counter-qualified-by-report-group
*> rules: [SR-8.4.2.2.3-9, SR-8.4.3.15.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1456 - ISO 8.4.2.2.3 SR9: "Whenever the LINE-COUNTER of a different report is referenced, LINE-COUNTER
      *> shall be qualified explicitly by the report-name associated with the different report." The qualifier D2 names a
      *> report GROUP, not a report, so the reference is a qualification violation: COBOL2729 (the report counter
      *> qualification rule, not the not-yet-implemented band the legal qualified form used to draw).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1456N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb1456n1a.txt".
           SELECT P2 ASSIGN TO "pb1456n1b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF D2.
       RD  R2 PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
           GENERATE D1.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           STOP RUN.
*>--- test
*> id: pb6713-counter-qualified-by-file-name
*> rules: [SR-8.4.2.2.3-9, SR-8.4.3.15.3-2]
*> portable: unverified
*>---
      *> kb/Work PB6713 - ISO 8.4.2.2.3 SR9: the qualifier of LINE-COUNTER shall be a report-name (1985 XIII.3.5.3 SR3: report-name-1
      *> is the highest permissible qualifier). P1 is a FILE-name, so the reference is a qualification violation, COBOL2729, whose
      *> message says a file-name cannot qualify the counter rather than explaining GLOBAL report scope.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6713N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6713n1a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF P1.
       PROCEDURE DIVISION.
           OPEN OUTPUT P1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE P1.
           STOP RUN.
