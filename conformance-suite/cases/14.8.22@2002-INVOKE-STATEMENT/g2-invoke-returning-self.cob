      *>--- conformance-case
      *> id: g2-invoke-returning-self
      *> rules: [2002-SR-14.8.22.2-21, 2002-SR-8.4.2.8.2-2,
      *>    2014-SR-8.4.2.8.2-2, SR-8.4.3.8.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-invoke-returning-self-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.8.2 SR2 (§2014:8.4.2.8.2 SR2, §2023:8.4.3.8.3 SR2)
      *> says of SELF and SUPER: "This identifier format shall not be
      *> specified as a receiving operand." §2002:14.8.22.2 SR21, of the
      *> RETURNING phrase of INVOKE: "Identifier-4 is a receiving
      *> operand."
      *> Fails if SELF is refused as the receiving operand of SET alone.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV4C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MKOBJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RO USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING RO.
       MK-P.
           SET RO TO SELF
           GOBACK.
       END METHOD MKOBJ.
       METHOD-ID. USEIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       USE-P.
           SET O TO NULL
<<         INVOKE SELF "MKOBJ" RETURNING SELF
           IF O = SELF
               DISPLAY "SELF RETURNED"
           ELSE
               DISPLAY "NOTHING RETURNED"
           END-IF
           GOBACK.
       END METHOD USEIT.
       END OBJECT.
       END CLASS G2INV4C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV4C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE G2INV4C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2INV4C "NEW" RETURNING X
           INVOKE X "USEIT"
           STOP RUN.
       END PROGRAM G2INV4.
