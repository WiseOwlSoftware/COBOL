      *>--- conformance-case
      *> id: user-function-as-a-receiving-operand
      *> rules: [SR-8.4.3.2.3-1, 2014-SR-8.4.2.2.2-1,
      *>    2002-SR-8.4.2.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: user-function-as-a-receiving-operand-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR1 (§2014:8.4.2.2.2 SR1, §2002:8.4.2.2.2 SR1):
      *> "A function-identifier shall not be specified as a receiving
      *> operand." UFRECVF is a user-defined function.
      *> Fails if a compiler asks the table of the intrinsic functions
      *> alone.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UFRECVF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
           ADD 1 TO A GIVING R.
           GOBACK.
       END FUNCTION UFRECVF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFRECV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UFRECVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 4.
       01 T PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE T TO FUNCTION UFRECVF (N).
           IF T = 5 DISPLAY "FIVE" END-IF.
           STOP RUN.
       END PROGRAM UFRECV.
