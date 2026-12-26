      *>--- conformance-case
      *> id: pb8135_line_sequential_operand_size_depending
      *> rules: [GR-14.9.35.4-17, GR-14.9.51.4-14, GR-14.9.51.4-22,
      *>    GR-14.9.51.4-21]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.13,
      *>    A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if the size compared is not that of the operand of
      *> FROM.
      *> kb/Work PB8135 - WRITE FILE and REWRITE FILE FROM an operand
      *> whose size and the DEPENDING ON item's differ, on a line
      *> sequential file (an organization of 2023 alone).
      *> THE RULES (cite.py --check, each OK):
      *>   §2023:14.9.51.4 GR14 (ALL FILES): the operand's number of
      *>     bytes shall be in the RECORD IS VARYING range, else '44'.
      *>   §2023:14.9.51.4 GR22 "For a line sequential file with a file
      *>     description entry containing a RECORD clause with the
      *>     DEPENDING phrase, the record area is, if necessary, filled
      *>     to the right of the rightmost non-space character with one
      *>     or more space characters depending on the value of
      *>     data-name-1."
      *>   §2023:14.9.35.4 GR17b "If the number of bytes in the data
      *>     item referenced by identifier-1, the runtime
      *>     representation of literal-1, or the record referenced by
      *>     record-name-1 is greater than the number of bytes in the
      *>     record being replaced, the execution of the REWRITE
      *>     statement is unsuccessful and the I-O status in the
      *>     rewrite file connector is set to '44'"; GR17c: when less,
      *>     spaces are appended up to the replaced record's length.
      *>   §2023:13.18.43.4 GR13a, GR14a: the item is the number of
      *>     bytes in the record, '44' outside the range.
      *> EXPECTED:
      *>   W LONG operand 7, item 4: 44.  W LITERAL of 1: 44.
      *>   W SHORTER operand 3, item 4: 00, "ABC" and one space.
      *>   Then six records KEEP. Each READ sets the item to 4.
      *>   R AGREE operand 4, item 4: 00.
      *>   R LONG operand 5 and R LITERAL of 7, item 4: 44.
      *>   R SHORT operand 3, item 4: 00, "ABC" and one space.
      *>   R ITEM 5 operand 4, item 5: the record is greater than the
      *>   one replaced, 44.  R ITEM 7: outside the range, 44.
      *>   R SHORT LIT literal of 2, item 4: 00, "AB" and two spaces.
      *> WHY EACH LEG CAN FAIL: a compiler that measures the item alone
      *> gives 00 to W LONG, W LITERAL, R LONG and R LITERAL and stores
      *> ABCD (PB8135); one that measures the operand alone gives 00 to
      *> R ITEM 5 and R ITEM 7; one that applies the record sequential
      *> GR16 gives 44 to R SHORT; one that fills an identifier alone
      *> gives 44 to R SHORT LIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8135L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8135LS.DAT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L.
       01 R PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 L PIC 99 VALUE 4.
       01 W3 PIC X(3) VALUE "ABC".
       01 W4 PIC X(4) VALUE "ABCD".
       01 W5 PIC X(5) VALUE "ABCDE".
       01 W7 PIC X(7) VALUE "ABCDEFG".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON
               F.
       IO-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       IO-MAIN SECTION.
       MAIN.
           OPEN OUTPUT F
           WRITE FILE F FROM W7
           DISPLAY "W LONG     " FS
           WRITE FILE F FROM "X"
           DISPLAY "W LITERAL  " FS
           WRITE FILE F FROM W3
           DISPLAY "W SHORTER  " FS
           PERFORM 6 TIMES
               WRITE FILE F FROM "KEEP"
           END-PERFORM
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY L (1:) " [" R (1:L) "]"
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE FILE F FROM W4
           DISPLAY "R AGREE    " FS
           READ F
           REWRITE FILE F FROM W5
           DISPLAY "R LONG     " FS
           READ F
           REWRITE FILE F FROM "ABCDEFG"
           DISPLAY "R LITERAL  " FS
           READ F
           REWRITE FILE F FROM W3
           DISPLAY "R SHORT    " FS
           READ F
           MOVE 5 TO L
           REWRITE FILE F FROM W4
           DISPLAY "R ITEM 5   " FS
           READ F
           MOVE 7 TO L
           REWRITE FILE F FROM W4
           DISPLAY "R ITEM 7   " FS
           READ F
           REWRITE FILE F FROM "AB"
           DISPLAY "R SHORT LIT " FS
           CLOSE F
           OPEN INPUT F
           PERFORM 8 TIMES
               READ F
                   AT END
                       DISPLAY "END"
                   NOT AT END
                       DISPLAY L (1:) " [" R (1:L) "]"
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
