*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6342-call-by-reference-restricted-address-unrestricted-formal
*> rules: [GR-14.8.2.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB6342 - the BY REFERENCE regime is symmetric where the SET regime is not.
      *> 14.8.2.3.2 GR4b: "If either the argument or the formal parameter is of class pointer, the corresponding formal
      *>   parameter or argument shall be of class pointer and the corresponding items shall be of the same category. If
      *>   either is a restricted pointer, both shall be restricted and of the same type."   cite.py: OK  14.8.2.3.2 GR4b
      *> ADDRESS OF PROGRAM PBT6342R names a program-prototype, so it is a program-pointer restricted to it (8.4.3.13.4
      *> GR3); the formal UF is unrestricted, so only one of the two is restricted and BY REFERENCE the CALL is refused
      *> COBOL1688, although the same pair passed BY CONTENT is legal (the SET rules of 14.8.2.3.3 GR2 constrain only a
      *> restricted receiver: pb6342_restricted_address_content_value_unrestricted_formal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342R IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT6342R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT6342R.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB6342T" AS NESTED USING BY REFERENCE
               ADDRESS OF PROGRAM PBT6342R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY REFERENCE UF.
           GOBACK.
       END PROGRAM PB6342T.
       END PROGRAM PB6342O.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT6342R.
*>--- test
*> id: pb3686_returning_external_prototype_pointer
*> rules: [SR-14.9.39.3-22, GR-14.8.2.3.2-4, GR-14.8.3.3-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB3686, re-verdicted by kb/Work PB4107 - a CALL's RETURNING item compares two restricted
      *> program-pointers by their USAGE clauses, never by the SET relation's signature: the TO phrase is compared by the
      *> prototype it names, so two prototypes of ONE signature are still two names.
      *> 14.8.3.3: "If the sending operand is not an object reference, the receiving operand shall have the same ALIGN,
      *>   BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses"   cite.py: OK  14.8.3.3 2)
      *> 13.18.60.4 GR25: "A restricted program-pointer shall contain only the predefined address NULL or the address of
      *>   a program with the same signature" - what the pointer may CONTAIN, which a SET asks (14.9.39.3 SR22), not its
      *>   USAGE clause.   cite.py: OK  13.18.60.4 25)
      *> X3686A and X3686B are program prototype definitions of ONE signature (12.3.8.4 GR10 b); kb/Work PB2103 made every
      *> prototype carry its signature, so the "signature only the run unit knows" this case first named is gone). U3686
      *> is called by literal name, so the check is 14.9.4.4 GR3 d)'s at the activation. U3686's returning item is USAGE
      *> PROGRAM-POINTER TO X3686B and the activating element's receiving item USAGE PROGRAM-POINTER TO X3686A: two USAGE
      *> clauses, whatever the two signatures, so the CALL sets EC-PROGRAM-ARG-MISMATCH (kb/Work PB3686 had admitted it).
      *> The control: an UNRESTRICTED program-pointer receives the same returning item opposite a different USAGE clause,
      *> so 14.9.4.4 GR3 d) sets EC-PROGRAM-ARG-MISMATCH.   cite.py: OK  14.9.4.4 3) d)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X3686A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM X3686A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X3686B IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM X3686B.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T3686.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM X3686A
           PROGRAM X3686B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF USAGE PROGRAM-POINTER TO X3686A.
       01 PA TYPE TA.
       01 PU USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           CALL "U3686" RETURNING PA
               ON EXCEPTION DISPLAY "dyn exc " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "dyn ok"
           END-CALL
           CALL "U3686" RETURNING PU
               ON EXCEPTION DISPLAY "unrestricted exc " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "unrestricted ok"
           END-CALL
           GOBACK.
       END PROGRAM T3686.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U3686.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM X3686B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO X3686B.
       LINKAGE SECTION.
       01 R TYPE TB.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "in sub"
           GOBACK.
       END PROGRAM U3686.
*>--- test
*> id: pb3162_external_prototype_pointer_set_and_pass
*> rules: [SR-14.9.39.3-22, GR-14.8.2.3.3-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB3162 - a SET of one restricted program-pointer into another and the BY CONTENT passing of the same
      *> pointer to a formal of the receiver's type answer the same question (the SET's), so they give the same answer.
      *> The BY REFERENCE passing asks another one (kb/Work PB4107; its witness is
      *> pb4107_restricted_pointer_identity_and_signature, since a Format 1 CALL passes no pointer BY REFERENCE, 14.9.4.3
      *> SR10, and a Format 2 CALL of a prototype checks the type at compile time).
      *> 14.9.39.3 SR22: "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined
      *>   address NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *>   identifier-8 shall have the same signature."   cite.py: OK  14.9.39.3 22)
      *> 14.8.2.3.3: "If the formal parameter is of class pointer or an object reference described without the
      *>   ACTIVE-CLASS phrase, the conformance rules shall be the same as if a SET statement were performed in the
      *>   activating runtime element with the argument as the sending operand and the corresponding formal parameter as
      *>   the receiving operand."   cite.py: OK  14.8.2.3.3
      *> 14.8.2.3.2: "If either is a restricted pointer, both shall be restricted and of the same type."
      *>   cite.py: OK  14.8.2.3.2
      *> 14.9.4.4 GR3 d): "If a violation of these rules is detected, the EC-PROGRAM-ARG-MISMATCH exception condition is
      *>   set to exist"   cite.py: OK  14.9.4.4 3) d)
      *> X3162A and X3162B are program prototype definitions of ONE signature (12.3.8.4 GR10 b); no program of either name
      *> is compiled here, and every prototype carries its signature: a specifier no provider answers is refused, kb/Work
      *> PB2103). The two signatures are the same, so the SET is admitted, and so is the BY CONTENT CALL to U3162's formal
      *> of type TB (before kb/Work PB3162 it raised EC-PROGRAM-ARG-MISMATCH under checking). Each CALL names U3162 by
      *> literal, so the check is GR3 d)'s at the activation. The control: an UNRESTRICTED program-pointer passed BY
      *> CONTENT to the same formal is refused at run time too (SR22's "shall reference a program-pointer and the
      *> program-prototypes associated with" both: an unrestricted pointer has none), EC-PROGRAM-ARG-MISMATCH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X3162A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM X3162A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X3162B IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM X3162B.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T3162.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM X3162A
           PROGRAM X3162B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF USAGE PROGRAM-POINTER TO X3162A.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO X3162B.
       01 PA TYPE TA.
       01 PB TYPE TB.
       01 PU USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PB TO PA
           DISPLAY "set ok"
           CALL "U3162" USING BY CONTENT PA
               ON EXCEPTION DISPLAY "content exc " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "content ok"
           END-CALL
           CALL "U3162" USING BY CONTENT PU
               ON EXCEPTION DISPLAY "unrestricted exc " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "unrestricted ok"
           END-CALL
           GOBACK.
       END PROGRAM T3162.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U3162.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM X3162B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO X3162B.
       LINKAGE SECTION.
       01 F TYPE TB.
       PROCEDURE DIVISION USING F.
           DISPLAY "in sub"
           GOBACK.
       END PROGRAM U3162.
*>--- test
*> id: pb6342-call-content-unrestricted-address-restricted-formal
*> rules: [SR-14.9.39.3-22, GR-14.8.2.3.3-2]
*> portable: unverified
*>---
      *> kb/Work PB6342 - the SET regime refuses what SR22 refuses. A program-address-identifier written with a program
      *> NAME (literal-1, 8.4.3.13.4 GR1) is an UNRESTRICTED program-pointer: only the program-prototype-name arm is
      *> restricted (GR3). Passed BY CONTENT it is the sending operand of the SET 14.8.2.3.3 GR2 applies:
      *> 14.9.39.3 SR22: "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined
      *>   address NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *>   identifier-8 shall have the same signature."   cite.py: OK  14.9.39.3 SR22
      *> and the formal RPF is a restricted program-pointer whose sender is associated with no program-prototype, so the
      *> two cannot have the same signature: the CALL is refused COBOL1688. (The accepted counterpart, an unrestricted
      *> formal taking a restricted address, is pb6342_restricted_address_content_value_unrestricted_formal.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342Q IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT6342Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT6342Q.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB6342S" AS NESTED USING BY CONTENT
               ADDRESS OF PROGRAM "PBT6342Q"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT6342Q.
       01 RPF TYPE PPT.
       PROCEDURE DIVISION USING RPF.
           GOBACK.
       END PROGRAM PB6342S.
       END PROGRAM PB6342N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT6342Q.
*>--- test
*> id: pb6342_restricted_address_content_value_unrestricted_formal
*> rules: [SR-14.9.39.3-22, GR-14.8.2.3.3-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6342 - a program-address-identifier naming a program-prototype (8.4.3.13.4 GR3) is a program-pointer
      *> RESTRICTED to it, and passing it BY CONTENT or BY VALUE is the SET the standard names, so only SR22's condition
      *> (a restricted RECEIVER) can refuse it.
      *> 14.8.2.3.3 GR2: "If the formal parameter is of class pointer or an object reference described without the
      *>   ACTIVE-CLASS phrase, the conformance rules shall be the same as if a SET statement were performed in the
      *>   activating runtime element with the argument as the sending operand and the corresponding formal parameter as
      *>   the receiving operand."   cite.py: OK  14.8.2.3.3
      *> 14.9.39.3 SR22: "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined
      *>   address NULL or shall reference a program-pointer and the program-prototypes associated with identifier-7 and
      *>   identifier-8 shall have the same signature."   cite.py: OK  14.9.39.3 SR22
      *> So an UNRESTRICTED formal (UF and VF below) meets no condition of SR22 and takes the restricted argument BY CONTENT
      *> and BY VALUE (SET UF TO ADDRESS OF PROGRAM PBT6342P is legal), and a restricted formal RPF of the same signature
      *> takes it too. A formal that is refused would print nothing: the leg fails to translate. The address is that of the
      *> program PBT6342P compiled below (8.4.3.13.4 GR2), so no callee sees NULL and each prints SET. The BY REFERENCE
      *> regime, which refuses a restricted argument to an unrestricted formal, is the refused witness
      *> wiseowl/diagnostics/pb6342-call-by-reference-restricted-address-unrestricted-formal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342P IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT6342P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT6342P.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB6342U" AS NESTED USING BY CONTENT
               ADDRESS OF PROGRAM PBT6342P
           CALL "PB6342V" AS NESTED USING BY VALUE
               ADDRESS OF PROGRAM PBT6342P
           CALL "PB6342R" AS NESTED USING BY CONTENT
               ADDRESS OF PROGRAM PBT6342P
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342U.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING UF.
           IF UF = NULL
               DISPLAY "content: NULL"
           ELSE
               DISPLAY "content: SET"
           END-IF
           GOBACK.
       END PROGRAM PB6342U.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 VF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY VALUE VF.
           IF VF = NULL
               DISPLAY "value: NULL"
           ELSE
               DISPLAY "value: SET"
           END-IF
           GOBACK.
       END PROGRAM PB6342V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT6342P.
       01 RPF TYPE PPT.
       PROCEDURE DIVISION USING RPF.
           IF RPF = NULL
               DISPLAY "restricted: NULL"
           ELSE
               DISPLAY "restricted: SET"
           END-IF
           GOBACK.
       END PROGRAM PB6342R.
       END PROGRAM PB6342M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT6342P.
