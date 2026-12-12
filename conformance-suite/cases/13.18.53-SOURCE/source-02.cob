      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5807_report_source_group_sender
      *> rules: [SR-13.18.53.3-2, GR-13.18.53.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5807 - a report SOURCE clause whose identifier-1 is a GROUP item.  Identifier-1 "specifies the sending data
      *> item of the implicit MOVE statement" (§1985:XIII.3.18.3 SR2; §2023:13.18.53.4 GR1), and a move whose sender is a group
      *> is "treated exactly as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion
      *> of data from one form of internal representation to another" (§1985:VI.6.19.4 GR5; §2023:14.9.25.4 GR4).  So the
      *> printable item never converts the group's characters by ITS category: a numeric printable item prints them as they
      *> are, a numeric-edited one applies no editing, and the alphanumeric move's alignment (left-justified, space fill on the
      *> right, truncation on the right) fits them to the item's size.
      *>   col  1  PIC 999    SOURCE WS-G  (WS-G = "4X7")   numeric printable item   -> 4X7 (a numeric conversion printed 047)
      *>   col  5  PIC ZZ9    SOURCE WS-G                    numeric-edited, no editing -> 4X7
      *>   col  9  PIC 9(5)   SOURCE WS-G                    longer than the group       -> 4X7 and two spaces on the right
      *>   col 15  PIC XX     SOURCE WS-G                    shorter than the group      -> 4X (truncated on the right)
      *>   col 18  PIC 9(4)   SOURCE WS-H  (12 and "AB")    a group of two leaves        -> 12AB
      *> Each window can fail: a numeric conversion of the group changes the first three windows, and a width that ignores the
      *> alphanumeric fit changes the third and fourth.  The line is `4X7 4X7 4X7   4X 12AB`.
      *> THE READ-BACK IS BYTE-WISE: a one-character record on a second SELECT over the report file is legal at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB5807GRPSRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5807src.txt".
           SELECT CHK ASSIGN TO "pb5807src.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-G.
           05  WS-G1 PIC X(3) VALUE "4X7".
       01  WS-H.
           05  WS-H1 PIC 99 VALUE 12.
           05  WS-H2 PIC XX VALUE "AB".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 999 SOURCE WS-G.
           03  COLUMN 5 PIC ZZ9 SOURCE WS-G.
           03  COLUMN 9 PIC 9(5) SOURCE WS-G.
           03  COLUMN 15 PIC XX SOURCE WS-G.
           03  COLUMN 18 PIC 9(4) SOURCE WS-H.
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
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           EXIT PROGRAM.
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
       END PROGRAM W13PPB5807GRPSRC.
      *>--- test
      *> id: pb5188-source-index-data-item
      *> rules: [SR-13.18.53.3-2, SR-13.18.60.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5188. §2023:13.18.53.3 SR2: identifier-1 "shall be described such that a MOVE statement is valid
      *> with identifier-1 as the sending operand", and §2023:14.9.25.3 SR1: "The class of identifier-1 or
      *> identifier-2 shall not be index, message-tag, object, or pointer". SOURCE IS IX names an index data item,
      *> which §2023:13.18.60.3 SR10 (and §1985:VI.5.14.3 SR5) admit in no SOURCE clause, so it is refused (COBOL2770)
      *> at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5188S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5188SR".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  IX USAGE IS INDEX.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           10  COLUMN 1 PIC 9(4) SOURCE IS IX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb6075-source-index-cites-1985
      *> rules: [SR-13.18.53.3-2, SR-13.18.60.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB6075. §1985:XIII.3.18.3 SR2: "Identifier-1 must be defined such that it conforms to the rules for sending items in the MOVE
      *> statements", and §1985:VI.6.19.3 SR4: "An index data item must not appear as an operand of a MOVE statement".
      *> SOURCE IS IX is refused (COBOL2770) on SR4 alone: §1985:VI.5.14.3 SR5 limits Procedure Division statements
      *> (§1985:IV.4.4.1) and is not cited for a Report Section clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6075S85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB6075S85".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  IX USAGE IS INDEX.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           10  COLUMN 1 PIC 9(4) SOURCE IS IX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb6075-source-index-cites-2002
      *> rules: [SR-13.18.53.3-2, SR-13.18.60.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB6075. §2002:13.16.51.2 SR2: identifier-1 "shall be described such that a MOVE statement is valid", and
      *> §2002:14.8.24.2 SR1: "The class of identifier-1 or identifier-2 shall not be index, object, or pointer".
      *> SOURCE IS IX is refused (COBOL2770) and the message names the 2002 rules, not COBOL-2023's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6075S02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB6075S02".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  IX USAGE IS INDEX.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           10  COLUMN 1 PIC 9(4) SOURCE IS IX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb6075-source-index-cites-2014
      *> rules: [SR-13.18.53.3-2, SR-13.18.60.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB6075. §2014:13.18.53.2 SR2: identifier-1 "shall be described such that a MOVE statement is valid", and
      *> §2014:14.9.24.2 SR1: "The class of identifier-1 or identifier-2 shall not be index, object, or pointer".
      *> SOURCE IS IX is refused (COBOL2770) and the message names the 2014 rules, not COBOL-2023's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6075S14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB6075S14".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  IX USAGE IS INDEX.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           10  COLUMN 1 PIC 9(4) SOURCE IS IX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb852_report_source_expression
      *> rules: [SR-13.18.53.3-3, SR-13.18.53.3-5, GR-13.18.53.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ⛔ THE SOURCE CLAUSE'S OTHER OPERAND FORM, AND ITS ROUNDED PHRASE (kb/Work PB852).  ISO 13.18.53.2's
      *> general format (PDF p485 rendered) writes
      *>     { SOURCE IS | SOURCES ARE } { identifier-1 | arithmetic-expression-1 } … [ rounded-phrase ]
      *> — the ellipsis follows the OPERAND brace pair, and the rounded-phrase sits OUTSIDE it, governing the
      *> whole clause.  WiseOwl COBOL's grammar was `(SOURCE|SOURCES) (IS|ARE)? dataReference+`: neither the
      *> expression operand nor the ROUNDED phrase had any surface, so 13.18.53.3 SR3/SR5/SR7 and 13.18.53.4 GR2
      *> had no reachable population at all and `SOURCE IS (WS-A + WS-B)` was a raw parse error.
      *>
      *> THE RULES.  13.18.53.4 GR2: "Arithmetic-expression-1 specifies the operand of an implicit COMPUTE
      *> statement that is executed implicitly whenever the associated item is printed.  If the ROUNDED phrase is
      *> specified, the implicit COMPUTE statement has the corresponding ROUNDED phrase."  13.18.53.3 SR5: "If
      *> identifier-1 is specified with the ROUNDED phrase, it is considered to be an arithmetic-expression" — so
      *> the phrase turns even a bare identifier operand into GR2's COMPUTE, which is why one classifier decides
      *> the form for both clauses.  SR7: "If the SOURCE clause has more than one operand of which at least one is
      *> an arithmetic-expression, each operand shall be enclosed in parentheses" — the rule that makes an operand
      *> LIST readable once an operand may itself contain operators, and it is ENFORCED (COBOL2142), not
      *> assumed from the grammar's shape.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  WS-A = 100, WS-B = 23, WS-F = 1.55, WS-N = 2.  One TYPE DE group, one
      *> GENERATE; 13.18.14.4 GR1/GR2 place each field's leftmost character at its COLUMN.
      *>   COLUMN 1  PIC 9(3) SOURCE IS WS-A + WS-B   — GR2's COMPUTE: 100 + 23                        => 123
      *>   COLUMN 5  PIC 9(3) SOURCE IS WS-F ROUNDED  — SR5 makes it an expression, GR2 gives the COMPUTE
      *>                                                the ROUNDED phrase; 14.7.4.3 rule 1 with no
      *>                                                DEFAULT ROUNDED MODE clause is NEAREST-AWAY-FROM-ZERO,
      *>                                                so 1.55 into a scale-0 item                     => 002
      *>   COLUMN 9  PIC 9(3) SOURCE IS WS-F          — no phrase: GR1's implicit MOVE, which truncates
      *>                                                (14.6.8.2 rule 4)                               => 001
      *> SR7's multi-operand form needs a REPEATING entry (SR6), whose only vehicles — a multiple COLUMN or LINE
      *> clause, or a report-group OCCURS — are COBOL-2002 introductions, so it is witnessed by the 2002 sibling
      *> conformance-suite/cases/13.18.53-SOURCE/pb852_report_source_operand_parens.cob and its negative twin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB852RSX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb852rsx.txt".
           SELECT CHK ASSIGN TO "pb852rsx.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SX.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-A    PIC 999   VALUE 100.
       01  WS-B    PIC 999   VALUE 23.
       01  WS-N    PIC 9     VALUE 2.
       01  WS-F    PIC 9V99  VALUE 1.55.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-SX PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A + WS-B.
           03  COLUMN 5  PIC 9(3) SOURCE IS WS-F ROUNDED.
           03  COLUMN 9  PIC 9(3) SOURCE IS WS-F.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-SX.
           GENERATE DET.
           TERMINATE R-SX.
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
       END PROGRAM PB852RSX.
      *>--- test
      *> id: pb5079-source-control-name-in-page-heading
      *> rules: [SR-13.18.53.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.20.3 SR5, last sentence: "In page heading and page footing report groups, SOURCE clauses and USE
      *> statements must not reference control data-names." (cite.py: OK). The page heading SOURCEs WS-KEY, the report's control. COBOL-2002
      *> and later carry no such rule.
      *> conformance:pb5079-source-control-name-in-page-heading-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079DN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079DN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC XXX VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3.
       01  PHD TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC XXX SOURCE WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-source-control-name-in-page-heading-legal
      *> rules: [SR-13.18.53.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.20.3 SR5, last sentence: "In page heading and page footing report groups, SOURCE clauses and USE
      *> statements must not reference control data-names." (cite.py: OK). The page heading SOURCEs WS-KEY, the report's control. COBOL-2002
      *> and later carry no such rule.
      *> conformance:pb5079-source-control-name-in-page-heading is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079DL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079DL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC XXX VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3.
       01  PHD TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC XXX SOURCE WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079DL.
      *>--- test
      *> id: pb5079-source-group-of-control-in-footing
      *> rules: [SR-13.18.53.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.20.3 SR5 a: in a control footing SOURCE clauses must not reference "Group data items containing a
      *> control data item." (cite.py: OK). WS-G holds the control data item WS-KEY. COBOL-2002 and later carry no such rule.
      *> conformance:pb5079-source-group-of-control-in-footing-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079EN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079EN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  WS-KEY PIC XXX VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XXX SOURCE WS-G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-source-group-of-control-in-footing-legal
      *> rules: [SR-13.18.53.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.20.3 SR5 a: in a control footing SOURCE clauses must not reference "Group data items containing a
      *> control data item." (cite.py: OK). WS-G holds the control data item WS-KEY. COBOL-2002 and later carry no such rule.
      *> conformance:pb5079-source-group-of-control-in-footing is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079EL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079EL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  WS-KEY PIC XXX VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XXX SOURCE WS-G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079EL.
