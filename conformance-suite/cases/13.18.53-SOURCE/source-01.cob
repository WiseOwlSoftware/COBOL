      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5240-source-numeric-function-85
      *> rules: [FMT-13.18.53.2]
      *>---
      *> kb/Work PB5240 - the sibling of pb5240_source_function_identifier
      *> that 1985 refuses. A function-identifier written as the whole
      *> SOURCE operand is identifier-1, but X3.23-1985 Amendment 1 says
      *> "A function-identifier which references an integer or numeric
      *> function may be used only in an arithmetic expression" (IV
      *> 4.3.8.3.3 SR4), and the 1985 SOURCE operand is identifier-1
      *> alone (XIII 3.18.2); ISO/IEC 1989:2002 Annex F.2 item 115:
      *> "SOURCE allows arithmetic expressions and functions". So at 85
      *> FUNCTION LENGTH(WS-T) is refused with COBOL0900 (construct
      *> report-source-expression-2002), decided by the function's bound
      *> category; from 2002 it is the implicit MOVE's sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5240N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5240n.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-FN.
       WORKING-STORAGE SECTION.
       01  WS-T   PIC X(5) VALUE "hello".
       REPORT SECTION.
       RD  R-FN PAGE LIMIT 20 LINES.
       01  DET-A TYPE DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9(3) SOURCE FUNCTION LENGTH(WS-T).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-FN.
           GENERATE DET-A.
           TERMINATE R-FN.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5240_source_function_identifier
      *> rules: [FMT-13.18.53.2, GR-13.18.53.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5240 - a function-identifier written as the whole
      *> SOURCE operand is identifier-1, never arithmetic-expression-1.
      *> A function-identifier is an identifier (ISO 8.4.3.1.2 Format
      *> 1); ISO 15.2: a function "may be used anywhere a sending data
      *> item of that class and category may be specified"; X3.23-1985
      *> Amendment 1 (IV 4.3.8.3.3 SR3): "A function-identifier which
      *> references an alphanumeric function may be specified anywhere
      *> in the general formats that an identifier is permitted", and
      *> the 1985 SOURCE operand is identifier-1 (XIII 3.18.2). So each
      *> operand below is the sending operand of the implicit MOVE of
      *> 13.18.53.4 GR1 to an alphanumeric printable item. It was
      *> refused at every edition as an arithmetic expression whose
      *> entry is not numeric (COBOL2141, COBOL0844; at 85 COBOL0900).
      *> ISO/IEC 1989:2002 Annex F.2 item 127 lists "The sending operand
      *> may be a function-identifier" as a 2002 change; the annex is
      *> informative, and no 1985 SOURCE rule prohibits a function, so
      *> SR3's normative text decides at 85.
      *> DERIVATION (WS-T = "hello", WS-P = "AB", WS-Q = "CD"):
      *>   col 1  UPPER-CASE(WS-T)        = HELLO
      *>   col 7  REVERSE(WS-T)           = olleh
      *>   col 13 UPPER-CASE(WS-T)(2:3)   = ELL (IV 4.3.8.3.3 SR2 lets
      *>          an alphanumeric function be reference-modified)
      *>   col 17 MAX(WS-P WS-Q)          = CD (alphanumeric arguments
      *>          make an alphanumeric result, A.2.23)
      *> One GENERATE prints `HELLO olleh ELL CD`. The read-back is
      *> byte-wise (see pb1292_source_forms_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5240S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5240s.txt".
           SELECT CHK ASSIGN TO "pb5240s.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-FN.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-T   PIC X(5) VALUE "hello".
       01  WS-P   PIC X(2) VALUE "AB".
       01  WS-Q   PIC X(2) VALUE "CD".
       REPORT SECTION.
       RD  R-FN PAGE LIMIT 20 LINES.
       01  DET-A TYPE DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) SOURCE FUNCTION UPPER-CASE(WS-T).
               03  COLUMN 7 PIC X(5) SOURCE FUNCTION REVERSE(WS-T).
               03  COLUMN 13 PIC X(3)
                   SOURCE FUNCTION UPPER-CASE(WS-T)(2:3).
               03  COLUMN 17 PIC X(2) SOURCE FUNCTION MAX(WS-P WS-Q).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-FN.
           GENERATE DET-A.
           TERMINATE R-FN.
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
       END PROGRAM PB5240S.
      *>--- test
      *> id: pb3990_report_source_rounded_edited
      *> rules: [GR-13.18.53.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> PB3990 (review finding R1-1's sibling) - a SOURCE clause's
      *> ROUNDED phrase into a NUMERIC-EDITED printable item.
      *>
      *> ISO 13.18.53.4 GR2: "If the ROUNDED phrase is specified, the
      *> implicit COMPUTE statement has the corresponding ROUNDED
      *> phrase." With no MODE phrase 14.7.4.3 rule 1 defers to the
      *> DEFAULT ROUNDED clause, and 11.9.6.3 rule 2: "If the DEFAULT
      *> ROUNDED clause is not specified, DEFAULT ROUNDED MODE IS
      *> NEAREST-AWAY-FROM-ZERO is implied"; 14.7.4.3 rule 4 rounds
      *> "to the nearest value that can be represented in the resultant
      *> identifier. If two such values are equally near, the value
      *> farther from zero is chosen." A floating-point edited item
      *> represents its significand's digits (kb/Work PB2638). Without
      *> the phrase GR1's MOVE truncates (14.6.8.2 rule 4). The leg
      *> fails if an edited item truncates under ROUNDED: the native
      *> lane handed the edit its sender unrounded, so 1.55 printed 1
      *> into Z9 and 1.5 into Z9.9, and the floating-point form always
      *> truncated.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE RULE. WS-F = 1.55,
      *> WS-G = 1.2355.
      *>   COL 1  Z9        WS-F ROUNDED: 1.55 to scale 0      =>  2
      *>   COL 4  Z9.9      WS-F ROUNDED: a tie, away from zero =>  1.6
      *>   COL 9  Z9        WS-F, no phrase: truncated         =>  1
      *>   COL 12 +9.99E+99 WS-G ROUNDED: three digits, 1.2355 => +1.24E+00
      *>   COL 23 +9.99E+99 WS-G, no phrase: truncated         => +1.23E+00
      *>   COL 34 Z9.9      WS-G ROUNDED: 1.2355 is nearer 1.2 =>  1.2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3990RE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb3990re.txt".
           SELECT CHK ASSIGN TO "pb3990re.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-RE.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X       VALUE "N".
       01  WS-F    PIC 9V99    VALUE 1.55.
       01  WS-G    PIC 9V9(4)  VALUE 1.2355.
       01  WS-I    PIC 99      VALUE 0.
       01  WS-LINE PIC X(40)   VALUE SPACES.
       REPORT SECTION.
       RD  R-RE PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC Z9        SOURCE IS WS-F ROUNDED.
           03  COLUMN 4  PIC Z9.9      SOURCE IS WS-F ROUNDED.
           03  COLUMN 9  PIC Z9        SOURCE IS WS-F.
           03  COLUMN 12 PIC +9.99E+99 SOURCE IS WS-G ROUNDED.
           03  COLUMN 23 PIC +9.99E+99 SOURCE IS WS-G.
           03  COLUMN 34 PIC Z9.9      SOURCE IS WS-G ROUNDED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-RE.
           GENERATE DET.
           TERMINATE R-RE.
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
       END PROGRAM PB3990RE.
      *>--- test
      *> id: pb3990_report_source_prohibited_keeps_the_item
      *> rules: [GR-13.18.53.4-2, GR-14.7.4.3-7, GR-13.18.53.4-4, DOC-A.1-70]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> PB3990 (review finding R1-1) - ROUNDED MODE IS PROHIBITED in a
      *> report SOURCE clause, whose implicit COMPUTE has no SIZE ERROR
      *> phrase and runs with EC-SIZE checking off.
      *>
      *> ISO 13.18.53.4 GR2: "Arithmetic-expression-1 specifies the
      *> operand of an implicit COMPUTE statement that is executed
      *> implicitly whenever the associated item is printed. If the
      *> ROUNDED phrase is specified, the implicit COMPUTE statement has
      *> the corresponding ROUNDED phrase." 14.7.4.3 rule 7: "If the
      *> PROHIBITED phrase is specified, and the arithmetic value cannot
      *> be represented exactly in the resultant identifier, the
      *> EC-SIZE-TRUNCATION exception condition is set to exist, the
      *> size error condition exists, and the content of the resultant
      *> identifier is unchanged". The resultant is the printable item;
      *> with checking off 14.6.13.1.3 item 8 leaves whether execution
      *> continues to the implementor, and CONFORMANCE.md DOC-A.1-70
      *> continues, exactly as the COMPUTE statement does (golden
      *> 14.7.4-ROUNDED/pb3990_prohibited_unchecked_keeps_the_resultant).
      *> The unchanged printable item is SPACES: 13.8.6.2.3 makes a
      *> printable item a horizontal division of a report line whose
      *> value "is determined solely by a SOURCE, SUM, or VALUE clause",
      *> and each presentation composes the line from spaces. The leg
      *> fails if the raise ends the run unit (the branch before the
      *> fix), if the value is stored cut (main: 001 and 1.5 on line
      *> 2), or if a kept item leaks the previous presentation's value.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE RULE. WS-A = 100,
      *> WS-B = 23. GENERATE 1 with WS-F = 2.00 (every value exact),
      *> GENERATE 2 with WS-F = 1.55, so a kept item that leaked the
      *> first presentation's value would show it on line 2.
      *>   COL 1  9(3)  WS-A + WS-B PROHIBITED: 123 exact => 123 / 123
      *>   COL 5  9(3)  WS-F PROHIBITED  => 002 / 1.55 inexact: spaces
      *>   COL 9  9.9   WS-F PROHIBITED  => 2.0 / 1.55 inexact: spaces
      *>   COL 13 9(3)  WS-F, no phrase: the GR1 MOVE  => 002 / 001
      *>   COL 17 9.99  WS-F PROHIBITED: exact        => 2.00 / 1.55
      *>   COLS 22 26 9(3) SOURCES (WS-F) (WS-A) PROHIBITED, GR4 one
      *>          operand per repetition: 002 100 / spaces, then 100.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3990RP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb3990rp.txt".
           SELECT CHK ASSIGN TO "pb3990rp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-PX.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-A    PIC 999   VALUE 100.
       01  WS-B    PIC 999   VALUE 23.
       01  WS-F    PIC 9V99  VALUE 2.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-PX PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A + WS-B
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMN 5  PIC 9(3) SOURCE IS WS-F
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMN 9  PIC 9.9  SOURCE IS WS-F
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMN 13 PIC 9(3) SOURCE IS WS-F.
           03  COLUMN 17 PIC 9.99 SOURCE IS WS-F
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMNS ARE 22 26 PIC 9(3)
                   SOURCES ARE (WS-F) (WS-A)
                   ROUNDED MODE IS PROHIBITED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-PX.
           GENERATE DET.
           MOVE 1.55 TO WS-F.
           GENERATE DET.
           TERMINATE R-PX.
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
       END PROGRAM PB3990RP.
      *>--- test
      *> id: pb4031_report_source_prohibited_checked
      *> rules: [GR-13.18.53.4-2, GR-14.7.4.3-7, GR-7.3.25.4-6, DOC-A.1-70]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> PB4031 - ROUNDED MODE IS PROHIBITED in a report SOURCE clause
      *> under the EC-SIZE-TRUNCATION checking of the statement that
      *> PRINTS the item.
      *>
      *> ISO 13.18.53.4 GR2: the SOURCE expression is "the operand of an
      *> implicit COMPUTE statement that is executed implicitly whenever
      *> the associated item is printed. If the ROUNDED phrase is
      *> specified, the implicit COMPUTE statement has the corresponding
      *> ROUNDED phrase." 14.7.4.3 rule 7: "If the PROHIBITED phrase is
      *> specified, and the arithmetic value cannot be represented
      *> exactly in the resultant identifier, the EC-SIZE-TRUNCATION
      *> exception condition is set to exist, the size error condition
      *> exists, and the content of the resultant identifier is
      *> unchanged". 7.3.25.4 GR6 scopes checking to "the procedure
      *> division statements ... that follow", so the GENERATE's own
      *> TURN state decides. With checking off the item keeps its
      *> unchanged content, spaces, and the run goes on (CONFORMANCE.md
      *> DOC-A.1-70, golden pb3990_report_source_prohibited_keeps_the_
      *> item); with checking on the condition is processed as a fatal
      *> one (14.6.13.1.3) and reaches the USE declarative. The leg
      *> fails if the keep swallows the condition under checking (main
      *> before the fix), if the checking-off GENERATE raises, or if an
      *> exact value raises.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE RULE. Item 9.9.
      *>   STEP 1 checking off, WS-F = 1.55: inexact, kept: spaces
      *>   STEP 2 checking on,  WS-F = 2.50: exact: 2.5
      *>   STEP 3 checking on,  WS-F = 1.55: inexact: raises (in a
      *>          second report, R-PX, whose file is not read back: the
      *>          raise interrupts its presentation)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4031RP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb4031rp.txt".
           SELECT PRX ASSIGN TO "pb4031rq.txt".
           SELECT CHK ASSIGN TO "pb4031rp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-PC.
       FD  PRX REPORT IS R-PX.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF    PIC X     VALUE "N".
       01  WS-F      PIC 9V99  VALUE 1.55.
       01  WS-STEP   PIC 9     VALUE 0.
       01  WS-I      PIC 99    VALUE 0.
       01  WS-LINE   PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-PC PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC X    VALUE "<".
           03  COLUMN 2  PIC 9.9  SOURCE IS WS-F
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMN 5  PIC X    VALUE ">".
       RD  R-PX PAGE LIMIT 20 LINES.
       01  DET-X TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9.9  SOURCE IS WS-F
                   ROUNDED MODE IS PROHIBITED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       SZ-1.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
               " AT STEP " WS-STEP.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT PRT PRX.
           INITIATE R-PC R-PX.
           MOVE 1 TO WS-STEP.
           GENERATE DET.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           MOVE 2.5 TO WS-F.
           MOVE 2 TO WS-STEP.
           GENERATE DET.
           MOVE 1.55 TO WS-F.
           MOVE 3 TO WS-STEP.
           GENERATE DET-X.
       >>TURN EC-SIZE-TRUNCATION CHECKING OFF
           TERMINATE R-PC R-PX.
           CLOSE PRT PRX.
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
       END PROGRAM PB4031RP.
      *>--- test
      *> id: pb4031_report_source_size_checking
      *> rules: [GR-13.18.53.4-2, GR-7.3.25.4-6, GR-14.7.5-4, GR-14.7.5-3, DOC-A.1-70]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> PB4031 - a report SOURCE expression's implicit COMPUTE under the
      *> EC-SIZE-TRUNCATION checking of the statement that PRINTS it.
      *>
      *> ISO 13.18.53.4 GR2: "Arithmetic-expression-1 specifies the
      *> operand of an implicit COMPUTE statement that is executed
      *> implicitly whenever the associated item is printed." 14.7.5:
      *> "The size error condition may occur as a result of the
      *> execution of an ADD, COMPUTE, DIVIDE, GENERATE, MULTIPLY, and
      *> SUBTRACT statement", and with no SIZE ERROR phrase (rule 4)
      *> "if the result of the arithmetic statement is a value further
      *> from zero than permitted for the associated resultant data
      *> item, the EC-SIZE-TRUNCATION exception condition is set to
      *> exist". 7.3.25.4 GR6: checking "is enabled for the procedure
      *> division statements and procedure division headers that follow
      *> in the compilation group", so the TURN in force at the
      *> GENERATE or TERMINATE that prints the item decides, not one at
      *> the REPORT SECTION entry. The leg fails if the compose ignores
      *> the presenting statement's checking (main before the fix: no
      *> RAISED line, the run went on), if it raises while that
      *> statement's checking is off, or if it raises on a value the
      *> item can hold.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE RULE. WS-B = 100.
      *>   STEP 1 GENERATE SC-N, checking off, 100 x 100 into 9(3):
      *>          the low-order digits (CONFORMANCE.md DOC-A.1-70) 000
      *>   STEP 2 GENERATE SC-E, checking off, the same into ZZ9:   0
      *>   STEP 3/4 checking on, WS-A = 5: 500 fits both items, no
      *>          raise: 500 and 500
      *>   STEP 5 GENERATE RX-N, WS-A = 100: 10000 into 9(3) raises
      *>   STEP 6 GENERATE RX-E: the same into ZZ9 raises
      *>   STEP 7 GENERATE RX-F, WS-D = 1.0E200: WS-D x WS-D is past
      *>          binary64, an intermediate the arithmetic cannot form,
      *>          so the condition is rule 3's EC-SIZE-OVERFLOW, as in a
      *>          COMPUTE statement, not the final transfer's truncation
      *>   STEP 8 TERMINATE R-RX prints its CONTROL FOOTING FINAL,
      *>          10000 into 9(3): raises
      *>   STEP 9 TERMINATE R-SC, checking off: R-SC has no footing
      *> The TURN names the level-2 EC-SIZE (7.3.25.4 GR3: as if every
      *> subordinate name were specified). Each raise reaches the USE
      *> AFTER EXCEPTION CONDITION EC-SIZE declarative, which RESUMEs at
      *> the next
      *> statement; R-SC's file is read back (R-RX's is not: the raises
      *> interrupt its presentation).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4031RS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb4031rs.txt".
           SELECT PRX ASSIGN TO "pb4031rx.txt".
           SELECT CHK ASSIGN TO "pb4031rs.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SC.
       FD  PRX REPORT IS R-RX.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF    PIC X     VALUE "N".
       01  WS-A      PIC 999   VALUE 100.
       01  WS-B      PIC 999   VALUE 100.
       01  WS-D      COMP-2    VALUE 1.0E200.
       01  WS-STEP   PIC 9     VALUE 0.
       01  WS-RAISED PIC 9     VALUE 0.
       01  WS-I      PIC 99    VALUE 0.
       01  WS-LINE   PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-SC PAGE LIMIT 20 LINES.
       01  SC-N TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A * WS-B.
       01  SC-E TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC ZZ9  SOURCE IS WS-A * WS-B.
       RD  R-RX CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  RX-N TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A * WS-B.
       01  RX-E TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC ZZ9  SOURCE IS WS-A * WS-B.
       01  RX-F TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-D * WS-D.
       01  TYPE CF FINAL LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A * WS-B.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           ADD 1 TO WS-RAISED.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
               " AT STEP " WS-STEP.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT PRT PRX.
           INITIATE R-SC R-RX.
           MOVE 1 TO WS-STEP.
           GENERATE SC-N.
           MOVE 2 TO WS-STEP.
           GENERATE SC-E.
       >>TURN EC-SIZE CHECKING ON
           MOVE 5 TO WS-A.
           MOVE 3 TO WS-STEP.
           GENERATE SC-N.
           MOVE 4 TO WS-STEP.
           GENERATE SC-E.
           MOVE 100 TO WS-A.
           MOVE 5 TO WS-STEP.
           GENERATE RX-N.
           MOVE 6 TO WS-STEP.
           GENERATE RX-E.
           MOVE 7 TO WS-STEP.
           GENERATE RX-F.
           MOVE 8 TO WS-STEP.
           TERMINATE R-RX.
       >>TURN EC-SIZE CHECKING OFF
           MOVE 9 TO WS-STEP.
           TERMINATE R-SC.
           CLOSE PRT PRX.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           DISPLAY "RAISED " WS-RAISED " TIMES".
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
       END PROGRAM PB4031RS.
      *>--- test
      *> id: pb1294_report_rolled_unprintable_source
      *> rules: [GR-13.18.53.4-3, GR-13.18.54.4-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1294 - ISO 13.18.54.4 GR6 with 13.18.53.4 GR3: a SUM clause names an UNPRINTABLE SOURCE entry.
      *> 13.18.53.4 GR3: "If the entry containing the SOURCE clause contains no COLUMN clause and therefore defines an
      *>   unprintable item, the SOURCE clause causes no action, except where the entry is referred to by means of a
      *>   SUM clause."   cite.py: OK  13.18.53.4 3)  (General rules)
      *> 13.18.54.3 SR4: "Data-name-1 shall be the name of a numeric data item in the report section."
      *>   cite.py: OK  13.18.54.3 4)  (Syntax rules)
      *> 13.18.54.4 GR6: "If data-name-1 specifies an item whose entry has a SOURCE or VALUE clause, the value added is
      *>   that of the operand of the SOURCE or VALUE clause."   cite.py: OK  13.18.54.4 6)  (General rules)
      *> GR7 a): data-name-1 in a different report group description is added "when the report group description
      *>   containing data-name-1 is processed".   cite.py: OK  13.18.54.4 7) a)  (General rules)
      *> The report writer's SUM data-name-1 is no later addition: the rule is the same at every edition, so this
      *> program (nothing in it is newer than COBOL-85) is the introducing-edition witness and the 2002 programs
      *> pb1294_report_rolled_* the later-construct ones.
      *>
      *> DERIVATION. The detail DET has UNP (no COLUMN: unprintable, SOURCE WS-AMT) and PRN (COLUMN 23, SOURCE
      *> WS-AMT). The FINAL control footing sums both. WS-AMT is 5 for the first GENERATE and 7 for the second, so each
      *> counter holds 5 + 7 = 12 when TERMINATE prints the footing (UNP prints nothing itself: GR3). Line 1 DET(5)
      *> prints PRN PIC 9(4) at column 23: `0005`; line 2 DET(7): `0007`; line 3, the footing, prints both counters,
      *> PIC 9(5) at columns 1 and 7: `00012 00012`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1294UNP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1294UNP.TXT".
           SELECT CHK ASSIGN TO "PB1294UNP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-AMT  PIC 99 VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R2 CONTROL IS FINAL.
       01  DET TYPE DE LINE PLUS 1.
           05  UNP PIC 9(3) SOURCE WS-AMT.
           05  PRN COLUMN 23 PIC 9(4) SOURCE WS-AMT.
       01  CFT TYPE CF FINAL LINE PLUS 1.
           05  COLUMN 1 PIC 9(5) SUM UNP.
           05  COLUMN 7 PIC 9(5) SUM PRN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R2.
           MOVE 5 TO WS-AMT.
           GENERATE DET.
           MOVE 7 TO WS-AMT.
           GENERATE DET.
           TERMINATE R2.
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
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:28) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1294UNP.
      *>--- test
      *> id: pb4092_report_compose_per_name
      *> rules: [GR-14.7.5-3, GR-14.7.5-4, GR-7.3.25.4-6, GR-13.18.53.4-2, GR-13.18.41.4-2, DOC-A.1-70]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> PB4092 - the report compose takes the PRESENTING statement's
      *> EC-SIZE enablement PER NAME (the sibling of
      *> pb4031_report_overflow_checking, which enables the family).
      *>
      *> ISO 14.6.13.1.1 NOTE 3: "An exception condition is set to
      *> exist only if checking for that condition is enabled".
      *> 14.7.5 names GENERATE among the statements the size error
      *> condition "may occur as a result of", and 7.3.25.4 GR6 enables
      *> checking "for the procedure division statements ... that follow
      *> in the compilation group", so the TURN in force at the GENERATE
      *> decides, name by name, for every arithmetic expression the
      *> presentation evaluates: a SOURCE expression (13.18.53.4 GR2's
      *> implicit COMPUTE) and a PRESENT WHEN condition (13.18.41.4
      *> GR2). A condition whose checking is not enabled takes
      *> 14.6.13.1.3 item 8's not-enabled disposition, which
      *> CONFORMANCE.md DOC-A.1-70 documents: execution continues, a
      *> value the printable item cannot hold prints as its low-order
      *> digits, and a binary64 intermediate past its range is the IEEE
      *> value (DOC-A.1-179).
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THAT RULE. WS-D = 1.0E200
      *> so WS-D x WS-D is IEEE +Infinity, which is > 0; WS-A x WS-A =
      *> 10000 does not fit the printable item PIC 9(3): 000.
      *>   STEP 1 EC-SIZE-TRUNCATION on, GENERATE PP-P (PRESENT WHEN
      *>          WS-D * WS-D > 0): the overflow is not enabled, so the
      *>          condition is true and the line prints: PW
      *>   STEP 2 EC-SIZE-OVERFLOW on, GENERATE PP-F (SOURCE IS
      *>          WS-A * WS-A): the truncation is not enabled, so the
      *>          line prints the low-order digits: 000
      *>   STEP 3 EC-SIZE-OVERFLOW on, GENERATE PP-Q (PRESENT WHEN
      *>          WS-D * WS-D > 0): EC-SIZE-OVERFLOW is raised
      *>   STEP 4 EC-SIZE-TRUNCATION on, GENERATE PP-G (SOURCE IS
      *>          WS-A * WS-A): EC-SIZE-TRUNCATION is raised
      *> Each raise reaches the USE AFTER EXCEPTION CONDITION EC-SIZE
      *> declarative, which RESUMEs at the next statement. R-OK's file
      *> is read back (R-RZ's is not: the raises interrupt it). The leg
      *> fails if step 1 raises EC-SIZE-OVERFLOW (the family-wide
      *> checked kernels did) or if step 2 raises, or prints anything
      *> but 000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4092RC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRK ASSIGN TO "pb4092ok.txt".
           SELECT PRZ ASSIGN TO "pb4092rz.txt".
           SELECT CHK ASSIGN TO "pb4092ok.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRK REPORT IS R-OK.
       FD  PRZ REPORT IS R-RZ.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF    PIC X     VALUE "N".
       01  WS-A      PIC 999   VALUE 100.
       01  WS-D      COMP-2    VALUE 1.0E200.
       01  WS-STEP   PIC 9     VALUE 0.
       01  WS-RAISED PIC 9     VALUE 0.
       01  WS-I      PIC 99    VALUE 0.
       01  WS-LINE   PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-OK PAGE LIMIT 20 LINES.
       01  PP-P TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC X(2) VALUE "PW"
                         PRESENT WHEN WS-D * WS-D > 0.
       01  PP-F TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A * WS-A.
       RD  R-RZ PAGE LIMIT 20 LINES.
       01  PP-Q TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC X(2) VALUE "PW"
                         PRESENT WHEN WS-D * WS-D > 0.
       01  PP-G TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A * WS-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           ADD 1 TO WS-RAISED.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
               " AT STEP " WS-STEP.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT PRK PRZ.
           INITIATE R-OK R-RZ.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           MOVE 1 TO WS-STEP.
           GENERATE PP-P.
       >>TURN EC-SIZE-TRUNCATION CHECKING OFF
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
           MOVE 2 TO WS-STEP.
           GENERATE PP-F.
           MOVE 3 TO WS-STEP.
           GENERATE PP-Q.
       >>TURN EC-SIZE-OVERFLOW CHECKING OFF
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           MOVE 4 TO WS-STEP.
           GENERATE PP-G.
       >>TURN EC-SIZE-TRUNCATION CHECKING OFF
           TERMINATE R-OK R-RZ.
           CLOSE PRK PRZ.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           DISPLAY "RAISED " WS-RAISED " TIMES".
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
       END PROGRAM PB4092RC.
      *>--- test
      *> id: pb4031_report_overflow_checking
      *> rules: [GR-14.7.5-3, GR-7.3.25.4-6, GR-13.18.53.4-2, GR-13.18.41.4-2, GR-13.18.64.4-3, DOC-A.1-70]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> PB4031 (review finding R1-1) - the report compose's arithmetic
      *> under EC-SIZE-OVERFLOW checking alone, enabled at the GENERATE
      *> that presents the group.
      *>
      *> ISO 14.7.5 no-phrase rule 3: "If an arithmetic operation on an
      *> intermediate data item of the form corresponding to the mode of
      *> arithmetic currently in effect would cause the new nonzero
      *> value to be farther from zero or nearer to zero than is allowed
      *> for the intermediate data item, the applicable EC-SIZE
      *> exception condition, either EC-SIZE-OVERFLOW or
      *> EC-SIZE-UNDERFLOW, is set to exist". 14.7.5 names GENERATE
      *> among the statements the size error condition "may occur as a
      *> result of", and 7.3.25.4 GR6 enables checking "for the procedure
      *> division statements and procedure division headers that follow
      *> in the compilation group", so the TURN in force at the GENERATE
      *> decides for every arithmetic expression the presentation
      *> evaluates: a SOURCE expression (13.18.53.4 GR2's implicit
      *> COMPUTE), a PRESENT WHEN condition (13.18.41.4 GR2, evaluated
      *> "before the processing of any LINE clauses for the report
      *> group") and a VARYING BY expression (13.18.64.4 GR3 b), "the
      *> value of arithmetic-expression-2 is added to data-name-1").
      *> The leg fails if the compose ignores the presenting statement's
      *> EC-SIZE-OVERFLOW (the branch before the fix: it honored
      *> EC-SIZE-TRUNCATION only, and no RAISED line appeared), if it
      *> raises while that statement's checking is off, or if it raises
      *> EC-SIZE-TRUNCATION, whose checking the line does not enable.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE RULE. WS-D = 1.0E200,
      *> so WS-D x WS-D is past the binary64 intermediate.
      *>   STEP 1/2 checking off: GENERATE OV-F and OV-P raise nothing
      *>          (14.6.13.1.1: a condition whose checking is not
      *>          enabled is not raised)
      *>   STEP 3 EC-SIZE-OVERFLOW on, GENERATE OK-T: 100 x 100 is an
      *>          intermediate the arithmetic forms; its truncation into
      *>          9(3) is EC-SIZE-TRUNCATION, not enabled, so no raise
      *>          and the low-order digits print (CONFORMANCE.md
      *>          DOC-A.1-70): 000
      *>   STEP 4 GENERATE OV-F, SOURCE IS WS-D * WS-D: EC-SIZE-OVERFLOW
      *>   STEP 5 GENERATE OV-P, PRESENT WHEN WS-D * WS-D > 0:
      *>          EC-SIZE-OVERFLOW
      *>   STEP 6 GENERATE OV-V, the second occurrence adds
      *>          BY WS-D * WS-D: EC-SIZE-OVERFLOW
      *>   STEP 7 TERMINATE both reports, checking off: no footing
      *> Each raise reaches the USE AFTER EXCEPTION CONDITION EC-SIZE
      *> declarative, which RESUMEs at the next statement. R-OK's file
      *> is read back (R-OV's is not: the raises interrupt it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4031RO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRK ASSIGN TO "pb4031ok.txt".
           SELECT PRV ASSIGN TO "pb4031ov.txt".
           SELECT CHK ASSIGN TO "pb4031ok.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRK REPORT IS R-OK.
       FD  PRV REPORT IS R-OV.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF    PIC X     VALUE "N".
       01  WS-A      PIC 999   VALUE 100.
       01  WS-B      PIC 999   VALUE 100.
       01  WS-K      PIC 9     VALUE 1.
       01  WS-D      COMP-2    VALUE 1.0E200.
       01  WS-STEP   PIC 9     VALUE 0.
       01  WS-RAISED PIC 9     VALUE 0.
       01  WS-I      PIC 99    VALUE 0.
       01  WS-LINE   PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-OK PAGE LIMIT 20 LINES.
       01  OK-T TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A * WS-B.
       RD  R-OV PAGE LIMIT 20 LINES.
       01  OV-F TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-D * WS-D.
       01  OV-P TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC X(2) VALUE "PW"
                         PRESENT WHEN WS-D * WS-D > 0.
       01  OV-V TYPE DE LINE PLUS 1.
           03  COLUMN 1 5 PIC 9(3) SOURCE IS VC
                         VARYING VC FROM WS-K BY WS-D * WS-D.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           ADD 1 TO WS-RAISED.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
               " AT STEP " WS-STEP.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT PRK PRV.
           INITIATE R-OK R-OV.
           MOVE 1 TO WS-STEP.
           GENERATE OV-F.
           MOVE 2 TO WS-STEP.
           GENERATE OV-P.
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
           MOVE 3 TO WS-STEP.
           GENERATE OK-T.
           MOVE 4 TO WS-STEP.
           GENERATE OV-F.
           MOVE 5 TO WS-STEP.
           GENERATE OV-P.
           MOVE 6 TO WS-STEP.
           GENERATE OV-V.
       >>TURN EC-SIZE-OVERFLOW CHECKING OFF
           MOVE 7 TO WS-STEP.
           TERMINATE R-OK R-OV.
           CLOSE PRK PRV.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           DISPLAY "RAISED " WS-RAISED " TIMES".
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
       END PROGRAM PB4031RO.
      *>--- test
      *> id: pb4031-report-turn-size-85
      *> rules: [GR-7.3.25.4-6, GR-13.18.53.4-2]
      *> portable: unverified
      *>---
      *> PB4031 - the edition boundary of
      *> pb4031_report_source_size_checking: COBOL-85 has no compiler
      *> directives and no exception checking, so a >>TURN EC-SIZE
      *> directive governing a GENERATE is refused there (ISO 7.3.25,
      *> the TURN directive, is new in COBOL 2002); the report itself,
      *> a SOURCE identifier, is COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4031T85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb4031t85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-T.
       WORKING-STORAGE SECTION.
       01  WS-A      PIC 9(5)  VALUE 10000.
       REPORT SECTION.
       RD  R-T PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-A.
       PROCEDURE DIVISION.
       M-1.
           OPEN OUTPUT PRT.
           INITIATE R-T.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           GENERATE DET.
           TERMINATE R-T.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb1293-source-alphabetic-to-numeric
      *> rules: [SR-13.18.53.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1293 - ISO 13.18.53.3 SR2: "If identifier-1 is specified without the ROUNDED phrase, identifier-1 shall be described such that a MOVE statement
      *> is valid with identifier-1 as the sending operand and the printable item as the receiving operand."   cite.py: OK  13.18.53.3 2)  (Syntax rules)
      *> 14.9.25.3 SR10, Table 16: an alphabetic operand does not move to a numeric item.  Here: SOURCE WA (PIC A(3)) into PIC 9(2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1293SRCALPHATONUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W13PPB1293SRCALPHATONUM.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC A(3) VALUE "ABC".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(2) SOURCE WA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb1293-source-numeric-to-alphabetic
      *> rules: [SR-13.18.53.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1293 - ISO 13.18.53.3 SR2: "If identifier-1 is specified without the ROUNDED phrase, identifier-1 shall be described such that a MOVE statement
      *> is valid with identifier-1 as the sending operand and the printable item as the receiving operand."   cite.py: OK  13.18.53.3 2)  (Syntax rules)
      *> 14.9.25.3 SR10, Table 16: a numeric operand does not move to an alphabetic item.  Here: SOURCE WK (PIC 9(3)) into PIC A(2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1293SRCNUMTOALPHA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W13PPB1293SRCNUMTOALPHA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC A(2) SOURCE WK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
