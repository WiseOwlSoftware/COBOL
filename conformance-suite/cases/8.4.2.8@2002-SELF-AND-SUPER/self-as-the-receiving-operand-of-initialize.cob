      *>--- conformance-case
      *> id: self-as-the-receiving-operand-of-initialize
      *> rules: [2002-SR-8.4.2.8.2-2, 2014-SR-8.4.2.8.2-2, SR-8.4.3.8.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: self-as-the-receiving-operand-of-initialize-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.8.2 SR2 (§2014:8.4.2.8.2 SR2, §2023:8.4.3.8.3 SR2)
      *> says of SELF and SUPER: "This identifier format shall not be
      *> specified as a receiving operand." INITIALIZE changes its
      *> operand, here SELF.
      *> Fails if SELF is refused as the receiving operand of SET alone.
       IDENTIFICATION DIVISION.
       CLASS-ID. SELFINIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. USEIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       USE-P.
           SET O TO SELF
<<         INITIALIZE SELF
           IF O = SELF
               DISPLAY "STILL SELF"
           ELSE
               DISPLAY "NULL"
           END-IF
           GOBACK.
       END METHOD USEIT.
       END OBJECT.
       END CLASS SELFINIC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELFINI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SELFINIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE SELFINIC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SELFINIC "NEW" RETURNING X
           INVOKE X "USEIT"
           STOP RUN.
       END PROGRAM SELFINI.
