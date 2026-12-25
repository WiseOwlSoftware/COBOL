      *>--- conformance-case
      *> id: function-address-as-receiving-operand-of-set
      *> rules: [2014-SR-8.4.2.12.2-3, SR-8.4.3.12.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: function-address-as-receiving-operand-of-set-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.3 SR3 (§2014:8.4.2.12.2 SR3): "This identifier
      *> format shall not be specified as a receiving operand."
      *> FP and the address of the function have the same signature, so
      *> only SR3 refuses the marked line, in which the
      *> function-address-identifier is the receiving operand of SET.
      *> Fails if only INITIALIZE is checked, or if the line is taken
      *> as the SET that gives a based item its address.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADSTF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
           MOVE "R" TO L-R
           GOBACK.
       END FUNCTION FADSTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADSTM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADSTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FADSTF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET FP TO NULL
<<         SET ADDRESS OF FUNCTION FADSTF TO FP
           IF FP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "ADDRESS"
           END-IF
           STOP RUN.
       END PROGRAM FADSTM.
