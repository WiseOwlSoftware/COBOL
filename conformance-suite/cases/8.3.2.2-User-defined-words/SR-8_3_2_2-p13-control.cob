      *>--- conformance-case
      *> id: SR-8_3_2_2-p13-control
      *> rules: [SR-8.3.2.2-p13, SR-8.3.2.2-L3.4,
      *>    2014-SR-8.3.1.1.1-L3.4, 2002-SR-8.3.1.1.1-L3.4,
      *>    2014-SR-8.3.1.1.1-p13, 2002-SR-8.3.1.1.1-p13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p13. Control: AS takes a literal, the externalized name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SUBX"
           CALL "SUBX"
           CANCEL "SUBX"
           CALL "SUBX"
           SET PP TO ADDRESS OF PROGRAM "SUBX"
           CALL PP
           CALL "SUB-PROG"
               ON EXCEPTION DISPLAY "WORD-NOT-FOUND"
           END-CALL
           STOP RUN.
       END PROGRAM CNMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB-PROG AS "SUBX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 N-E PIC Z.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N
           MOVE N TO N-E
           DISPLAY "SUBX " N-E
           GOBACK.
       END PROGRAM SUB-PROG.
