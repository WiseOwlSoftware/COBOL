      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_2_7_4-3
      *> rules: [1985-GR-VII.2.7.4-3]
      *> accept: [85]
      *>---
      *> §1985:VII.2.7.4 GR3 (THE PADDING CHARACTER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO PADDISK
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-CHAR.
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE
           BLOCK CONTAINS 3 RECORDS.
       01  PREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC X VALUE "*".
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "#" TO PAD-CHAR.
           OPEN OUTPUT PFILE.
           MOVE "*" TO PAD-CHAR.
           MOVE "AAAAA" TO PREC.
           WRITE PREC.
           MOVE "BBBBB" TO PREC.
           WRITE PREC.
           CLOSE PFILE.
           MOVE "#" TO PAD-CHAR.
           OPEN INPUT PFILE.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ PFILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY PREC
               END-READ
           END-PERFORM.
           CLOSE PFILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PADTST.
      *>--- test
      *> id: 1985-GR-VII_2_7_4-4
      *> rules: [1985-GR-VII.2.7.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.2.7.4 GR4 (THE PADDING CHARACTER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           BLOCK CONTAINS 4 RECORDS
           CODE-SET IS ASC.
       01  R1 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDE" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY R1.
           READ F1 AT END DISPLAY "EOF".
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PADCS.
