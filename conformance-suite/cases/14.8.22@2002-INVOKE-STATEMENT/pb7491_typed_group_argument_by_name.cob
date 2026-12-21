*>--- conformance-case
*> id: pb7491_typed_group_argument_by_name
*> rules: [2002-SR-14.8.22.2-5, 2002-GR-14.8.22.3-7]
*> accept: [2002]
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7491 at COBOL-2002: an INVOKE through an object reference described with a class-name binds its
      *> method by the NAME. 9.3.5: "1) if a method with the method-name specified in the invocation is defined in the
      *> class of the object, that method is bound" (cite.py --check "§2002:9.3.5 GRL2.1" -> OK) - there is no
      *> signature match (that is 2014's 9.3.6, whose answer for this program is
      *> 9.3.6-Method-invocation/pb7491_typed_group_argument_no_match: EC-OO-METHOD). 14.8.22.2 SR5 c): "The rules for
      *> conformance as specified in 14.7, Conformance for parameters and returning items, apply" (OK §2002:14.8.22.2
      *> SR5c); 14.7.1.1 rule 1: "that argument or the formal parameter corresponding to that argument shall be an
      *> alphanumeric group item or an elementary item of category alphanumeric, and the formal parameter shall be
      *> described with the same number or a smaller number of bytes as the corresponding argument" (OK §2002:14.7.1.1
      *> SR1). Every pair below is a 3-byte alphanumeric group opposite a 3-byte (or ANY LENGTH) alphanumeric item or
      *> group, so each conforms, each method runs, and a BY REFERENCE store reaches the argument. GR5: "If
      *> identifier-1 is null, the EC-OO-NULL exception condition is set to exist and execution of the INVOKE
      *> statement is terminated" (OK §2002:14.8.22.3 GR5).
      *> A leg fails if the program is refused, if a method that binds by name does not run, or if a BY REFERENCE
      *> store does not reach its argument.
      *> DERIVATION:
      *>   SHOW    group G "ABC" into PIC X(3)                        -> SHOW:ABC, G=XYZ
      *>   SHOWANY group G into PIC X ANY LENGTH                      -> SHOWANY:XYZ, G=JKL
      *>   TAKEG   PIC X(3) "DEF" into a 3-byte group                 -> TAKEG:DEF, X3=QRS
      *>   TAKEG   group into a 3-byte group                          -> TAKEG:JKL, G=QRS
      *>   SHOW    BY CONTENT group G (a MOVE into the formal)        -> SHOW:QRS, G=QRS
      *>   FR      inline invocation, G into PIC X(3)                 -> FR:QRS, X3=RET
      *>   SHOW    through a null reference                           -> HANDLED=EC-OO-NULL
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7491B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7491B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ  USAGE OBJECT REFERENCE C7491B.
       01 NOBJ USAGE OBJECT REFERENCE C7491B.
       01 G.
          05 G1 PIC X(3) VALUE "ABC".
       01 X3 PIC X(3) VALUE "DEF".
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
           INVOKE C7491B "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING G
           DISPLAY "G=" G
           INVOKE OBJ "SHOWANY" USING G
           DISPLAY "G=" G
           INVOKE OBJ "TAKEG" USING X3
           DISPLAY "X3=" X3
           INVOKE OBJ "TAKEG" USING G
           DISPLAY "G=" G
           INVOKE OBJ "SHOW" USING BY CONTENT G
           DISPLAY "G=" G
           MOVE OBJ :: "FR" (G) TO X3
           DISPLAY "X3=" X3
           INVOKE NOBJ "SHOW" USING G
           DISPLAY "END".
           STOP RUN.
       END PROGRAM P7491B.

       IDENTIFICATION DIVISION.
       CLASS-ID. C7491B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "SHOW:" L
           MOVE "XYZ" TO L.
       END METHOD SHOW.
       METHOD-ID. SHOWANY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LA.
           DISPLAY "SHOWANY:" LA
           MOVE "JKL" TO LA.
       END METHOD SHOWANY.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LG1 PIC X(3).
       PROCEDURE DIVISION USING LG.
           DISPLAY "TAKEG:" LG
           MOVE "QRS" TO LG1.
       END METHOD TAKEG.
       METHOD-ID. FR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF PIC X(3).
       01 LR PIC X(3).
       PROCEDURE DIVISION USING LF RETURNING LR.
           DISPLAY "FR:" LF
           MOVE "RET" TO LR.
       END METHOD FR.
       END OBJECT.
       END CLASS C7491B.
