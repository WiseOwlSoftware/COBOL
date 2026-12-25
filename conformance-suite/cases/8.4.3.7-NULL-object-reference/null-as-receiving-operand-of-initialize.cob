      *>--- conformance-case
      *> id: null-as-receiving-operand-of-initialize
      *> rules: [2002-SR-8.4.2.7.2-1, 2014-SR-8.4.2.7.2-1,
      *>    SR-8.4.3.7.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: null-as-receiving-operand-of-initialize-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.7.3 SR1 (§2002:8.4.2.7.2 SR1, §2014:8.4.2.7.2
      *> SR1): "NULL shall not be specified as a receiving operand."
      *> The operand of INITIALIZE is a receiving operand and may be of
      *> class object (§2023:14.9.20.3 SR1 and SR7). NULL is the object
      *> reference here, because the REPLACING phrase names that
      *> category. Fails if only the receiving operands of SET are
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NLINIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NLINIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 V USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE NLINIC "NEW" RETURNING U
           SET V TO NULL
<<         INITIALIZE NULL
               REPLACING OBJECT-REFERENCE DATA BY V
           IF U = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM NLINIM.
       IDENTIFICATION DIVISION.
       CLASS-ID. NLINIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS NLINIC.
