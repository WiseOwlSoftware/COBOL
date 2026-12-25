      *>--- conformance-case
      *> id: apply-commit-in-a-program-of-a-recursive-one
      *> rules: [SR-12.4.6.3.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-in-a-program-of-a-recursive-one-control
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.3 SR5: "This clause shall not be specified in a
      *> recursive source element." M420ACRI has no RECURSIVE clause of
      *> its own. It is contained in M420ACR, which has one, and
      *> §2023:11.10.4 GR4 says: "The RECURSIVE clause specifies that
      *> the program and any programs contained within it are
      *> recursive."
      *> Fails if only the RECURSIVE clause of the program that holds
      *> the APPLY COMMIT clause is looked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACR IS RECURSIVE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
<<         APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "I".
       PROCEDURE DIVISION.
       SUB-P.
           GOBACK.
       END PROGRAM M420ACRI.
       END PROGRAM M420ACR.
