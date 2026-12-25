      *>--- conformance-case
      *> id: exception-object-as-receiving-operand-of-initialize
      *> rules: [2002-SR-8.4.2.6.2-1, 2014-SR-8.4.2.6.2-1,
      *>    SR-8.4.3.6.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exception-object-as-receiving-operand-of-initialize-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.6.3 SR1 (§2002:8.4.2.6.2 SR1, §2014:8.4.2.6.2
      *> SR1): "EXCEPTION-OBJECT shall not be specified as a receiving
      *> operand."
      *> The operand of INITIALIZE is a receiving operand and may be of
      *> class object (§2023:14.9.20.3 SR1 and SR7), as
      *> EXCEPTION-OBJECT is, so only SR1 refuses the marked line.
      *> Fails if only the receiving operands of SET are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOINIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EOINIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE EOINIC "NEW" RETURNING U
<<         INITIALIZE EXCEPTION-OBJECT
           IF U = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM EOINIM.
       IDENTIFICATION DIVISION.
       CLASS-ID. EOINIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EOINIC.
