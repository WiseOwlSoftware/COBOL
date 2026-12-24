      *>--- conformance-case
      *> id: pb7496_sum_function_after_addend
      *> rules: [2002-SR-13.16.52.2-1, 2002-GR-12.2.7.3-13]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back byte by byte and splits its lines at a
      *>   terminator the implementor chooses, since the record structure of a report file is
      *>   left to the implementor (§2002:13.3.4.3 GR4).
      *> A REPOSITORY-declared SUM intrinsic written without FUNCTION after
      *> a complete addend of a SUM clause, where the parenthesis holds what
      *> no arithmetic expression can (kb/Work PB7496).
      *> §2002:12.2.7.3 GR13 - "Within the scope of the containing
      *> environment division, intrinsic-function-name-1 may be specified
      *> in a function-identifier without being preceded by the word
      *> FUNCTION."  §2002:8.4.2.2.2 SR4 - "If a function's definition
      *> permits arguments and a left parenthesis immediately follows
      *> function-prototype-name-1 or intrinsic-function-name-1, the left
      *> parenthesis is always treated as the left parenthesis of that
      *> function's arguments".  The format of §2002:13.16.52.1 repeats
      *> SUM [OF] addend..., so after a complete addend a SUM either begins
      *> a second SUM group or calls the function as a further addend.
      *> In each leg the parenthesis after the second SUM holds two
      *> operands with no operator between them, which is no arithmetic
      *> expression, so the second SUM group has no valid parse and the
      *> function is the only reading.  COBOL 2002 has no rule that makes a
      *> bare SUM in a report entry the clause (that is SR9 of the 2014
      *> SUM clause).
      *> §2002:13.16.52.2 SR1 - "Each data-name-1, identifier-1 or
      *> arithmetic-expression-1 is an addend."
      *> DERIVATION.  WA = 1, WB = 10, WC = 100, so SUM(WB WC) = 110.
      *> One GENERATE DET, no UPON: every addend is added when the
      *> GENERATE executes (§2002:13.16.52.3 GR7c), and several addends
      *> add as though summed separately (§2002:13.16.52.3 GR9).
      *>  A  SUM WA SUM (WB WC)              1 + 110         => 0111
      *>  B  SUM WA SUM (WB, WC) WA          1 + 110 + 1     => 0112
      *>  C  SUM WA SUM ((WB) WC)            1 + 110         => 0111
      *>  D  SUM WA SUM (WB WC) SUM WB       1 + 110 + 10    => 0121
      *> A leg fails if the second SUM is read as the clause (the entry
      *> does not compile) or if a sum is formed wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7496SUMFN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       REPOSITORY.
           FUNCTION SUM INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7496sumfn.txt".
           SELECT CHK ASSIGN TO "pb7496sumfn.txt".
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
           03  COLUMN 1  PIC 9(4) SUM WA SUM (WB WC).
           03  COLUMN 6  PIC 9(4) SUM WA SUM (WB, WC) WA.
           03  COLUMN 11 PIC 9(4) SUM WA SUM ((WB) WC).
           03  COLUMN 16 PIC 9(4) SUM WA SUM (WB WC) SUM WB.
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
