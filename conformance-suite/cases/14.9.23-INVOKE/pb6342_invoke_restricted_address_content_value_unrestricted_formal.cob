*>--- conformance-case
*> id: pb6342_invoke_restricted_address_content_value_unrestricted_formal
*> rules: [SR-14.9.23.3-5, GR-14.8.2.3.3-2, SR-14.9.39.3-22]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6342 - the INVOKE twin of pb6342_restricted_address_content_value_unrestricted_formal: the INVOKE
      *> argument lane hands the passing mode to the same program-pointer store predicate the CALL lane asks.
      *> 14.9.23.3 SR5c: "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items
      *>   apply."   cite.py: OK  14.9.23.3 SR5c
      *> 14.8.2.3.3 GR2: "the conformance rules shall be the same as if a SET statement were performed"
      *>   cite.py: OK  14.8.2.3.3 GR2
      *> 14.9.39.3 SR22: "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined
      *>   address NULL ..."   cite.py: OK  14.9.39.3 SR22
      *> ADDRESS OF PROGRAM PBT6342I names a program-prototype, so it is a program-pointer restricted to it. Passed
      *> BY CONTENT (to MC's implied BY REFERENCE formal, SR5a) and BY VALUE (implied by MV's BY VALUE formal), each is
      *> the SET of GR2, and SR22 constrains only a RESTRICTED receiver: the unrestricted formals UF and VF take it, and
      *> each method sees the address of the program compiled below (8.4.3.13.4 GR2), so each prints SET. The BY
      *> REFERENCE regime, which refuses the same pair, is the refused witness
      *> wiseowl/diagnostics/pb6342-invoke-by-reference-restricted-address-unrestricted-formal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342I IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT6342I.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB6342K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING UF.
           IF UF = NULL
               DISPLAY "content: NULL"
           ELSE
               DISPLAY "content: SET"
           END-IF.
       END METHOD MC.
       IDENTIFICATION DIVISION.
       METHOD-ID. MV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 VF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY VALUE VF.
           IF VF = NULL
               DISPLAY "value: NULL"
           ELSE
               DISPLAY "value: SET"
           END-IF.
       END METHOD MV.
       END OBJECT.
       END CLASS PB6342K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6342K
           PROGRAM PBT6342I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB6342K.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6342K "NEW" RETURNING O
           INVOKE O "MC" USING BY CONTENT ADDRESS OF PROGRAM PBT6342I
           INVOKE O "MV" USING ADDRESS OF PROGRAM PBT6342I
           STOP RUN.
       END PROGRAM PB6342I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT6342I.
