      *>--- conformance-case
      *> id: pb7872_source_rounded_operands_parens
      *> rules: [SR-13.18.53.3-5, SR-13.18.53.3-7,
      *>     2002-SR-13.16.51.2-5, 2002-SR-13.16.51.2-7,
      *>     2014-SR-13.18.53.2-5, 2014-SR-13.18.53.2-7,
      *>     2014-GR-13.18.53.3-2, 2002-SR-13.16.51.2-1,
      *>    2014-SR-13.18.53.2-1, SR-13.18.53.3-1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7872. §2023:13.18.53.3 SR5 (§2002:13.16.51.2 SR5,
      *> §2014:13.18.53.2 SR5): "If identifier-1 is specified with the
      *> ROUNDED phrase, it is considered to be an
      *> arithmetic-expression." SR7 (SR7 at each edition): "If the
      *> SOURCE clause has more than one operand of which at least one
      *> is an arithmetic-expression, each operand shall be enclosed in
      *> parentheses." The two operands are in parentheses, so the
      *> program is legal, and GR2 executes a COMPUTE with the ROUNDED
      *> phrase for each column: 1.55 is 002 and 2.55 is 003. The
      *> second line has no ROUNDED phrase and no parentheses, because
      *> SR7 asks nothing of two bare identifiers: GR1's MOVE
      *> truncates, 001 and 002. The program reads the print file back
      *> and shows each line that is not blank, without the characters
      *> that end a line or a page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7872A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7872a.txt".
           SELECT CHK ASSIGN TO "pb7872a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(16) VALUE SPACES.
       01  WA PIC 9V99 VALUE 1.55.
       01  WB PIC 9V99 VALUE 2.55.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMNS ARE 1 5 PIC 9(3)
                   SOURCES ARE (WA) (WB) ROUNDED.
           02  LINE PLUS 1.
               03  COLUMNS ARE 1 5 PIC 9(3)
                   SOURCES ARE WA WB.
       PROCEDURE DIVISION.
       MAIN.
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
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 16
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
