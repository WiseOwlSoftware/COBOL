*>--- conformance-case
*> id: pb6342-call-content-unrestricted-address-restricted-formal
*> rules: [SR-14.9.39.3-22, GR-14.8.2.3.3-2]
*> source-format: free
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
