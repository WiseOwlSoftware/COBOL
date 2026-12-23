*>--- conformance-case
*> id: pb6342-call-by-reference-restricted-address-unrestricted-formal
*> rules: [GR-14.8.2.3.2-4, 2014-SR-14.8.1.2.1-p2]
*> source-format: free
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
