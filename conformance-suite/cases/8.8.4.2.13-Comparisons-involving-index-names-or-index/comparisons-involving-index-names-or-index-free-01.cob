*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4765-index-name-paren-counter
*> rules: [GR-8.8.4.2.13-2]
*> portable: unverified
*>---
      *> kb/Work PB4765: 8.8.4.2.13 row 2 admits an index-name against "a numeric data item or numeric literal". (LINAGE-COUNTER) is
      *> "an arithmetic expression enclosed in parentheses" (8.8.1.1), not the data item (8.4.3.2.1; 8.4.3.14.4 GR1) it encloses, and the
      *> expression binder drops the parentheses, so the tree is the sole form's. The relation of IX with the plain (N) was refused;
      *> this one was accepted. COBOL2533 at every edition.
      *>   cite.py --check 8.8.4.2.13 "Relation tests may be made only between" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG4765B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "n4765b.tmp"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PRT LINAGE IS 66 LINES.
       01 PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 N PIC S9(3) VALUE -5.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       PROCEDURE DIVISION.
           SET IX TO 5
           IF IX = (LINAGE-COUNTER)
               DISPLAY "EQ"
           END-IF
           STOP RUN.
*>--- test
*> id: pb4765-index-name-paren-function
*> rules: [GR-8.8.4.2.13-2]
*> portable: unverified
*>---
      *> kb/Work PB4765: 8.8.4.2.13 row 2 admits an index-name against "a numeric data item or numeric literal". (FUNCTION ABS (N)) is
      *> "an arithmetic expression enclosed in parentheses" (8.8.1.1), not the data item (8.4.3.2.1; 15.2 items 4 and 5) it encloses, and the
      *> expression binder drops the parentheses, so the tree is the sole form's. The relation of IX with the plain (N) was refused;
      *> this one was accepted. COBOL2533 at every edition.
      *>   cite.py --check 8.8.4.2.13 "Relation tests may be made only between" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG4765A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3) VALUE -5.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       PROCEDURE DIVISION.
           SET IX TO 5
           IF IX = (FUNCTION ABS (N))
               DISPLAY "EQ"
           END-IF
           STOP RUN.
*>--- test
*> id: pb4765-index-name-sole-function
*> rules: [GR-8.8.4.2.13-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4765 control: 8.8.4.2.13 2) admits "an index-name and a numeric data item or numeric literal", and a
      *> function-identifier "references the unique data item that results from the evaluation of a function" (8.4.3.2.1)
      *> whose class and category are numeric (15.2 items 4 and 5), so IX = FUNCTION ABS (N) is defined and compares the
      *> occurrence number 5 with 5. The same function enclosed in parentheses is an arithmetic expression (8.8.1.1) and is
      *> refused (pb4765-index-name-paren-function).
      *>   cite.py --check 8.8.4.2.13 "Relation tests may be made only between" -> OK
      *> Derivation: IX = 5, ABS (-5) = 5, so EQ is displayed; ABS (-4) = 4, so the second test is false and NE is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POS4765.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3) VALUE -5.
       01 M PIC S9(3) VALUE -4.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       PROCEDURE DIVISION.
           SET IX TO 5
           IF IX = FUNCTION ABS (N)
               DISPLAY "EQ"
           END-IF
           IF IX = FUNCTION ABS (M)
               DISPLAY "WRONG"
           ELSE
               DISPLAY "NE"
           END-IF
           GOBACK.
END PROGRAM POS4765.
