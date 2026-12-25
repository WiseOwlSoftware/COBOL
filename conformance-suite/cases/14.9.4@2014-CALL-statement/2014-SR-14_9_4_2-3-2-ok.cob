      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-3-2-ok
      *> rules: [2014-SR-14.9.4.2-3, 2002-SR-14.8.4.2-3, SR-14.9.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_4_2-3-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. CSR3-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CSR3-C.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sr3f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 OBJ-R PIC X(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           MOVE "data" TO OBJ-R
           CALL "SUB-C" USING BY CONTENT OBJ-R
           CLOSE F
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS CSR3-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3P-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CSR3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CSR3-C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CSR3-C "NEW" RETURNING O
           INVOKE O "M1"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM SR3P-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       S1.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM SUB-C.
