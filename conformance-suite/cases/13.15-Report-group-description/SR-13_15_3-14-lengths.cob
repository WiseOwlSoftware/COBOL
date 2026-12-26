      *>--- conformance-case
      *> id: SR-13_15_3-14-lengths
      *> rules: [2002-SR-13.13.2-14, 2014-SR-13.15.2-14,
      *>    SR-13.15.3-14]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR14 (§2014:13.15.2 SR14, §2002:13.13.2 SR14): a
      *> PICTURE clause is implied, "b) If the literal is boolean,
      *> 'PICTURE 1(length)'", "a) If the literal is alphanumeric,
      *> 'PICTURE X(length)'", "where length is the length of the
      *> literal". It is not the length of its text in the source.
      *> COLUMN PLUS 1 puts an item directly after the one before it.
      *> B"101" has three boolean characters: columns 1 to 3, and the Z
      *> is in column 4. X"4142" has two characters, the constant KC
      *> three, the concatenation "a" & "bcd" four: the second line has
      *> them in the columns 1-2, 3-5 and 6-9, and the Z in column 10.
      *> Fails if the prefix, the quotation marks, the hexadecimal
      *> digits or the operator count: the items after it move to the
      *> right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXC20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "fxc20.txt".
           SELECT CHK ASSIGN TO "fxc20.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  KC CONSTANT AS "xyz".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 VALUE B"101".
               05  COLUMN PLUS 1 VALUE "Z".
           03  LINE PLUS 1.
               05  COLUMN 1 VALUE X"4142".
               05  COLUMN PLUS 1 VALUE KC.
               05  COLUMN PLUS 1 VALUE "a" & "bcd".
               05  COLUMN PLUS 1 VALUE "Z".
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
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:12) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
