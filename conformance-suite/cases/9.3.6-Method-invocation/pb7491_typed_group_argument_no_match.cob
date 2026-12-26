*>--- conformance-case
*> id: pb7491_typed_group_argument_no_match
*> rules: [GR-9.3.6-L3.3, SR-14.9.23.3-5, SR-14.8.2.2-1, GR-14.9.23.4-7,
*>    2014-GR-9.3.8.1.2-p2, 2014-SR-14.8.1.1-1, GR-14.6.13.1.6-T13.85,
*>    2014-GR-14.6.12.1.5-T14.60]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> kb/Work PB7491 - an INVOKE through an object reference described with a class-name, whose BY REFERENCE
      *> argument CONFORMS to its formal parameter but does not MATCH it, is legal source; it raises EC-OO-METHOD.
      *> LEGALITY. 14.9.23.3 SR5 c): "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3,
      *> Returning items apply" (cite.py --check "§2023:14.9.23.3 SR5c" -> OK). 14.8.2.1: "If both an argument and its
      *> corresponding formal parameters are elementary items, the conformance rules for elementary items apply;
      *> otherwise, the conformance rules for group items apply" (OK §2023:14.8.2.1). 14.8.2.2 rule 1: "that argument
      *> or the formal parameter corresponding to that argument shall be an alphanumeric group item or an elementary
      *> item of category alphanumeric, and the formal parameter shall be described with the same number or a smaller
      *> number of bytes as the corresponding argument" (OK §2023:14.8.2.2 SR1). A 3-byte group opposite PIC X(3), PIC X
      *> ANY LENGTH (its length is the argument's) or the reverse conforms, so every statement below compiles.
      *> RESOLUTION. 14.9.23.4 GR7 b): "The runtime system attempts to locate the method being invoked using the rules
      *> specified in ... 9.3.6, Method invocation" (OK §2023:14.9.23.4 GR7b). 9.3.6 match rule 3 e): the corresponding
      *> parameter "has the same ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and
      *> USAGE clauses" (OK §2023:9.3.6 GRL3.3e). A group has none of them, so it never matches an elementary formal and
      *> an elementary argument never matches a group formal; two groups match (no clause on either side). Method
      *> names are unique in a class, so no other method can match: "6) otherwise, the EC-OO-METHOD exception
      *> condition is set to exist" (OK §2023:9.3.6 GRL2.6) - the method does not run and the argument is unchanged.
      *> BY CONTENT the match is a MOVE's validity, 9.3.6 rule 4 d): "may be a receiving data item in a MOVE statement
      *> with the parameter of the invocation as a sending data item" (OK §2023:9.3.6 GRL3.4d) - a group into PIC X(3)
      *> is a valid MOVE, so the method runs on a copy. GR5: "If identifier-1 is null, the EC-OO-NULL exception
      *> condition is set to exist and execution of the INVOKE statement is terminated" (OK §2023:14.9.23.4 GR5) -
      *> before any method is located.
      *> Each leg fails if the typed lane refuses the program (the defect: COBOL0828 under 9.3.6 3 e)), if it calls a
      *> method that does not match (SHOW:/SHOWANY:/TAKEG:DEF/FR: printed, an argument changed), or if a null
      *> receiver reports EC-OO-METHOD ahead of GR5's EC-OO-NULL. COBOL-2002 binds by the method-name alone; its
      *> answer for this program is 14.8.22@2002-INVOKE-STATEMENT/pb7491_typed_group_argument_by_name.
      *> DERIVATION:
      *>   SHOW    group G "ABC" into PIC X(3): conforms, no match    -> HANDLED=EC-OO-METHOD, G=ABC
      *>   SHOWANY group G into PIC X ANY LENGTH: conforms, no match  -> HANDLED=EC-OO-METHOD, G=ABC
      *>   TAKEG   PIC X(3) "DEF" into a 3-byte group: no match       -> HANDLED=EC-OO-METHOD, X3=DEF
      *>   TAKEG   group into a 3-byte group: match, conforms         -> TAKEG:ABC, G=QRS
      *>   SHOW    BY CONTENT group G: rule 4 d) a valid MOVE         -> SHOW:QRS, G=QRS
      *>   FR      inline invocation, G into PIC X(3): no match       -> HANDLED=EC-OO-METHOD, X3=DEF
      *>   SHOW    through a null reference: GR5 first               -> HANDLED=EC-OO-NULL
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7491A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7491A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ  USAGE OBJECT REFERENCE C7491A.
       01 NOBJ USAGE OBJECT REFERENCE C7491A.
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
           INVOKE C7491A "NEW" RETURNING OBJ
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
       END PROGRAM P7491A.

       IDENTIFICATION DIVISION.
       CLASS-ID. C7491A INHERITS FROM BASE.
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
       END CLASS C7491A.
