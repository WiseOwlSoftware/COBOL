      *>--- conformance-case
      *> id: r85-declarative-for-another-file-does-not-qualify
      *> rules: [1985-GR-X.5.5.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.5.4 GR1: "only the first qualifying declarative will
      *> be selected for execution. The declarative which is selected
      *> for execution must satisfy the rules for execution of that
      *> declarative." GR1a examines the program with the statement,
      *> GR1b the GLOBAL declarative of the program that contains it.
      *> R10QB has a declarative, for its own file LF. Its second READ
      *> of GF is the at end condition (I-O status 10) of another file,
      *> so that declarative does not qualify and the GLOBAL one of
      *> R10QA is executed: OUTER GF 10. The second READ of LF then
      *> executes the declarative of R10QB: INNER LF 10.
      *> Fails if a program that has declaratives of its own is not
      *> searched past, or its declarative is taken for any file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10QA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "r10qg.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  GF GLOBAL.
       01  GF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  GF-ST PIC XX GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       O-GF SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
       O-GF-P.
           DISPLAY "OUTER GF " GF-ST.
       END DECLARATIVES.
       O-MAIN SECTION.
       O-1.
           OPEN OUTPUT GF.
           MOVE "G001" TO GF-REC.
           WRITE GF-REC.
           CLOSE GF.
           CALL "R10QB".
           DISPLAY "END".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10QB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "r10ql.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS LF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  LF.
       01  LF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  LF-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       I-LF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON LF.
       I-LF-P.
           DISPLAY "INNER LF " LF-ST.
       END DECLARATIVES.
       I-MAIN SECTION.
       I-1.
           OPEN OUTPUT LF.
           MOVE "L001" TO LF-REC.
           WRITE LF-REC.
           CLOSE LF.
           OPEN INPUT GF.
           READ GF.
           READ GF.
           CLOSE GF.
           OPEN INPUT LF.
           READ LF.
           READ LF.
           CLOSE LF.
           EXIT PROGRAM.
       END PROGRAM R10QB.
       END PROGRAM R10QA.
