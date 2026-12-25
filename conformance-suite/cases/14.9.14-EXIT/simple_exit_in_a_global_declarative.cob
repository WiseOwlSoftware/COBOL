      *>--- conformance-case
      *> id: simple_exit_in_a_global_declarative
      *> rules: [SR-14.9.14.3-2, 2014-SR-14.9.13.2-2,
      *>    2002-SR-14.8.13.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR2 (§2014:14.9.13.2 SR2, §2002:14.8.13.2
      *> SR2): "The EXIT statement shall not be specified in a
      *> declarative procedure for which the GLOBAL phrase is specified
      *> in the associated USE statement." The rule stands under the
      *> heading of the EXIT PROGRAM, EXIT METHOD and EXIT FUNCTION
      *> formats, so the simple EXIT statement, whose own rule is SR1,
      *> is allowed in the declarative of USE GLOBAL of the called
      *> program. The READ at the end of the empty file runs it. Fails
      *> if the compiler refuses every EXIT statement there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10EXM.
       PROCEDURE DIVISION.
       M-P.
           CALL "M10EXS".
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM M10EXM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10EXS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M10EXS.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECLARATIVE " FS.
       EX-P.
           EXIT.
       END DECLARATIVES.
       M SECTION.
       S-P.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM M10EXS.
