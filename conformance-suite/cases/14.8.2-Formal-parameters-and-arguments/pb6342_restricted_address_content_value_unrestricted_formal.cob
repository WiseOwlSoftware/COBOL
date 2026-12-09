*>--- conformance-case
*> id: pb6342_restricted_address_content_value_unrestricted_formal
*> rules: [SR-14.9.39.3-22, GR-14.8.2.3.3-2]
*> accept: [2002]
*> source-format: free
*> portable: unverified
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
