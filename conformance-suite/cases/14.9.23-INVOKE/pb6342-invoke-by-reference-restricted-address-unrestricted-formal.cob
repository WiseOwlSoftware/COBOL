*>--- conformance-case
*> id: pb6342-invoke-by-reference-restricted-address-unrestricted-formal
*> rules: [SR-14.9.23.3-5, GR-14.8.2.3.2-4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6342 - the INVOKE twin of pb6342-call-by-reference-restricted-address-unrestricted-formal: BY
      *> REFERENCE the INVOKE argument lane asks the symmetric regime.
      *> 14.9.23.3 SR5c: "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items
      *>   apply."   cite.py: OK  14.9.23.3 SR5c
      *> 14.8.2.3.2 GR4b: "If either is a restricted pointer, both shall be restricted and of the same type."
      *>   cite.py: OK  14.8.2.3.2 GR4b
      *> ADDRESS OF PROGRAM PBT6342J names a program-prototype, so it is a program-pointer restricted to it; MR's formal
      *> UF is unrestricted, so only one of the two is restricted and the INVOKE BY REFERENCE is refused, although the
      *> same pair passed BY CONTENT is legal (pb6342_invoke_restricted_address_content_value_unrestricted_formal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342J IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT6342J.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB6342L INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING UF.
           GOBACK.
       END METHOD MR.
       END OBJECT.
       END CLASS PB6342L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6342L
           PROGRAM PBT6342J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB6342L.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6342L "NEW" RETURNING O
           INVOKE O "MR" USING BY REFERENCE ADDRESS OF PROGRAM PBT6342J
           STOP RUN.
       END PROGRAM PB6342J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342J.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT6342J.
