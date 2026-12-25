      *>--- conformance-case
      *> id: returning-any-length-receiver-fixed-sender
      *> rules: [2002-SR-14.7.2.2-L3.4, 2014-SR-14.8.2.2-L3.4,
      *>    GR-14.8.3.3-L3.4]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; both operands are in the compilation group"}
      *> control: returning-any-length-receiver-fixed-sender-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: "If the receiving operand is described with the ANY
      *> LENGTH clause, the sending operand shall also be described with
      *> the ANY LENGTH clause." Both have PICTURE X, and only the
      *> receiving one is ANY LENGTH. The control removes the clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANYL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RANYL1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RANYL1C" AS NESTED USING A1
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANYL1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RANYL1K.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
       C-P.
           INVOKE RANYL1K "NEW" RETURNING O
<<         INVOKE O "GETC" RETURNING AL
           GOBACK.
       END PROGRAM RANYL1C.
       END PROGRAM RANYL1.
       IDENTIFICATION DIVISION.
       CLASS-ID. RANYL1K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE "B" TO R.
       END METHOD GETC.
       END OBJECT.
       END CLASS RANYL1K.

