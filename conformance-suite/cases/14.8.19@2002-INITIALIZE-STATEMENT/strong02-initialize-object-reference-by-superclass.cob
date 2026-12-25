      *>--- conformance-case
      *> id: strong02-initialize-object-reference-by-superclass
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong02_initialize_replacing_by_valid_senders
      *> source-format: fixed
      *>---
      *> §2002:14.8.19.2 SR3 (§2014:14.9.19.2 SR3, §2023:14.9.20.3
      *> SR4): for the category object-reference "a SET statement with
      *> identifier-2 as the sending operand and an item of the
      *> specified category as the receiving operand shall be valid".
      *> O2 references an object of BASE, and O1 only objects of S02IOC,
      *> which inherits from BASE: SET O1 TO O2 is not valid.
      *> Fails if the marked line is accepted in silence.
       CLASS-ID. S02IOC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S02IOC.
       PROGRAM-ID. S02IOP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS S02IOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE S02IOC.
       01 O2 USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE BASE "NEW" RETURNING O2
<<         INITIALIZE O1 REPLACING OBJECT-REFERENCE DATA BY O2
           DISPLAY "END"
           STOP RUN.
       END PROGRAM S02IOP.
