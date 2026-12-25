*>--- conformance-case
*> id: SR-8_4_6_5-p2-factory-instance
*> rules: [SR-8.4.6.5-p2, 2014-SR-8.4.5.4-p2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> kb/Work PB946 -- an interface-name written twice in an IMPLEMENTS clause is legal and changes nothing.
*> ISO 11.8.2 / 11.4.2 print `IMPLEMENTS { interface-name-1 } ...` (a repetition), and 11.8.3 / 11.4.3
*> each carry exactly two syntax rules: SR1, interface-name-1 is specified in the class's REPOSITORY
*> paragraph (it is), and SR2, conformance to every implemented interface (a repeat adds no prototype).
*> Where the standard forbids a repeated name it says so -- 11.3.3 SR7 and 11.6.3 SR6, the two INHERITS
      *> clauses -- and it does not for IMPLEMENTS. The OBJECT paragraph and the FACTORY paragraph are the two
      *> arms of the one clause, so both repeat here. 11.8.4 GR2 a): the object implements PB946I-N; the output is
      *> the two SPEAK methods reached through the interface-typed reference.
*> Fails if one name in the factory and in the instance definition is refused, or if the other method is invoked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB946IMP-N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB946C-N
           INTERFACE PB946I-N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE PB946I-N.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB946C-N "NEW" RETURNING S.
           INVOKE S "SPEAK".
           SET S TO PB946C-N.
           INVOKE S "SPEAK".
           STOP RUN.
       END PROGRAM PB946IMP-N.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB946I-N.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE PB946I-N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB946C-N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB946I-N.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB946I-N PB946I-N.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY SPEAKS".
       END METHOD SPEAK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB946I-N PB946I-N.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT SPEAKS".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB946C-N.
