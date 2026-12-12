      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_3_6_3-3
      *> rules: [1985-GR-VII.3.6.3-3]
      *> accept: [85]
      *>---
      *> §1985:VII.3.6.3 GR3 (THE LABEL RECORDS CLAUSE). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LBLTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LBLFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "HELLO" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1
               AT END MOVE SPACES TO F1-REC.
           IF F1-REC = "HELLO"
               DISPLAY "LABEL OK"
           ELSE
               DISPLAY "LABEL BAD".
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM LBLTST.
      *>--- test
      *> id: 1985-GR-VII_3_6_3-4
      *> rules: [1985-GR-VII.3.6.3-4]
      *> accept: [85]
      *>---
      *> §1985:VII.3.6.3 GR4 (THE LABEL RECORDS CLAUSE). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTF ASSIGN TO EXTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTF IS EXTERNAL
           LABEL RECORDS ARE STANDARD.
       01  EXT-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT EXTF.
           MOVE "HELLO" TO EXT-REC.
           WRITE EXT-REC.
           CLOSE EXTF.
           CALL "SUBP".
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTF ASSIGN TO EXTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTF IS EXTERNAL
           LABEL RECORDS ARE STANDARD.
       01  EXT-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN INPUT EXTF.
           READ EXTF AT END DISPLAY "EOF".
           DISPLAY EXT-REC.
           CLOSE EXTF.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: pb5300-external-fd-clauses-agree
      *> rules: [1985-GR-VII.3.6.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5300. The agreement rules of an external connector's file
      *> description entries speak of the clauses the entries WRITE ("all LABEL
      *> RECORDS clauses in the run unit which are associated with this file
      *> connector", §1985:VII.3.6.3 GR4; likewise BLOCK CONTAINS, §1985:VII.3.3.3
      *> GR5, and VALUE OF, §1985:VII.3.9.4 GR2). MAIN and the program it calls
      *> write LABEL RECORDS STANDARD and BLOCK CONTAINS 5 both ways, MAIN
      *> writes VALUE OF FILE-ID "A" and the other entry writes none: they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5300X6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x6.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LABEL RECORDS ARE STANDARD
           BLOCK CONTAINS 5 RECORDS
           VALUE OF FILE-ID "A".
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5300X6S"
           CLOSE SF
           DISPLAY "DONE"
           EXIT PROGRAM.
       END PROGRAM MP5300X6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5300X6S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x6.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LABEL RECORDS ARE STANDARD
           BLOCK CONTAINS 5 RECORDS.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5300X6S.
      *>--- test
      *> id: pb5300-external-label-records-differ
      *> rules: [1985-GR-VII.3.6.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5300. §1985:VII.3.6.3 GR4: "all LABEL RECORDS clauses in
      *> the run unit which are associated with this file connector must
      *> have the same specification". MAIN says STANDARD and the program it
      *> calls says OMITTED for the one external connector: refused (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5300X1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LABEL RECORDS ARE STANDARD.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5300X1S"
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5300X1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5300X1S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LABEL RECORDS ARE OMITTED.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5300X1S.
