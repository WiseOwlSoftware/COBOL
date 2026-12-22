      *>--- conformance-case
      *> id: pb7676_standard_method_conformance_checked
      *> rules: [2002-GR-14.8.22.3-7, 2002-GR-9.3.5-L2.1,
      *>     2002-GR-16.1.2.1-1]
      *> accept: [2002]
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7676 at COBOL-2002, the abnormal paths: New and
      *> FactoryObject, bound by name through a universal object
      *> reference (9.3.5, OK §2002:9.3.5 GRL2.1), owe the 14.7
      *> conformance, and with EC-OO checking enabled a violation
      *> sets EC-OO-UNIVERSAL, not EC-OO-METHOD. 14.8.22.3 GR7c (OK
      *> §2002:14.8.22.3 GR7c): "the rules for conformance specified
      *> in 14.7, Conformance for parameters and returning items,
      *> apply. If a violation of these rules is detected, the
      *> EC-OO-UNIVERSAL exception condition is set to exist if
      *> checking for it is enabled in both the invoked method and
      *> the activating runtime element" (the standard class has no
      *> source to disable it), and the method is not activated, so
      *> the receiving item keeps its NULL. GR7b (OK §2002:14.8.22.3
      *> GR7b) keeps EC-OO-METHOD for a name no class defines.
      *> The 14.7 rules each leg breaks:
      *>   14.7.2.2 rule 2 d) (OK §2002:14.7.2.2 SR2d): the
      *>   sending operand of an ACTIVE-CLASS item is the universal
      *>   identifier-1, which a SET into an item described with a
      *>   class-name does not take (OK §2002:14.8.35.2 SR12);
      *>   14.7.2 (OK §2002:14.7.2): "A returning item shall be
      *>   specified in the activating statement if and only if a
      *>   returning item is specified in the procedure division
      *>   header of the activated element";
      *>   14.7.1 (OK §2002:14.7.1): "The number of arguments in the
      *>   activating element shall be equal to the number of formal
      *>   parameters in the activated element" (New has none);
      *>   14.7.2.2 (OK §2002:14.7.2.2): "If either of the operands
      *>   is an object reference, the corresponding item shall be an
      *>   object reference".
      *> A leg fails if it raises EC-OO-METHOD where GR7c sets
      *> EC-OO-UNIVERSAL, if a violation lets New run, or if the
      *> conforming leg does not deliver.
      *> DERIVATION (each receiving item starts NULL):
      *>   t1 FACT "New" -> INST2 (class)  rule 2 d)  EC-OO-UNIVERSAL
      *>   t2 FACT "New", no RETURNING     14.7.2     EC-OO-UNIVERSAL
      *>   t3 FACT "New" USING X -> U      14.7.1     EC-OO-UNIVERSAL
      *>   t4 FACT "New" -> N (PIC 9)      14.7.2.2   EC-OO-UNIVERSAL
      *>   t5 FACT "New" -> U (universal)  conforms   P-INSTANCE
      *>   t6 U2 "FactoryObject" -> FB (FACTORY OF C7676Q)
      *>                                   rule 2 d)  EC-OO-UNIVERSAL
      *>   t7 FACT "NOSUCH"                GR7b       EC-OO-METHOD
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. C7676Q INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHAT.
       PROCEDURE DIVISION.
           DISPLAY "P-INSTANCE".
       END METHOD WHAT.
       END OBJECT.
       END CLASS C7676Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7676B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7676Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INST USAGE OBJECT REFERENCE C7676Q.
       01 INST2 USAGE OBJECT REFERENCE C7676Q.
       01 FB USAGE OBJECT REFERENCE FACTORY OF C7676Q.
       01 FACT USAGE OBJECT REFERENCE.
       01 U USAGE OBJECT REFERENCE.
       01 U2 USAGE OBJECT REFERENCE.
       01 X PIC X(3) VALUE "ABC".
       01 N PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE C7676Q "New" RETURNING INST
           INVOKE INST "FactoryObject" RETURNING FACT
           SET U2 TO INST
           INVOKE FACT "New" RETURNING INST2
           IF INST2 = NULL DISPLAY "t1 NULL" ELSE DISPLAY "t1 SET"
           END-IF
           INVOKE FACT "New"
           DISPLAY "t2 DONE"
           INVOKE FACT "New" USING X RETURNING U
           IF U = NULL DISPLAY "t3 NULL" ELSE DISPLAY "t3 SET"
           END-IF
           INVOKE FACT "New" RETURNING N
           DISPLAY "t4 N=" N
           INVOKE FACT "New" RETURNING U
           INVOKE U "WHAT"
           INVOKE U2 "FactoryObject" RETURNING FB
           IF FB = NULL DISPLAY "t6 NULL" ELSE DISPLAY "t6 SET"
           END-IF
           INVOKE FACT "NOSUCH"
           DISPLAY "END".
           STOP RUN.
       END PROGRAM P7676B.
