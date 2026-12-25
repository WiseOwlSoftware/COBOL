      *>--- conformance-case
      *> id: returning-comma-symbol-comma-clause-in-the-program-alone
      *> rules: [2002-SR-14.7.2.2-L2.3, 2014-SR-14.8.2.2-L2.3,
      *>    GR-14.8.3.3-L2.3]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; the source of both elements is in the compilation
      *>    group"}
      *> control: 2002-SR-14_7_2_2-L2_3-2-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: "Comma picture symbols match if and only if the
      *> DECIMAL-POINT IS COMMA clause is in effect for both the
      *> activating and the activated runtime elements or for neither of
      *> them." Here only the activating one has it. The control gives
      *> it to both. Fails if the marked line is accepted in silence, as
      *> by a compiler that looks for the clause only in the activated
      *> element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504CSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS M504CSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M504CSC.
       01 RES PIC Z9,99.
       PROCEDURE DIVISION.
           INVOKE M504CSC "NEW" RETURNING O
<<         INVOKE O "GETV" RETURNING RES
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM M504CSA.
       IDENTIFICATION DIVISION.
       CLASS-ID. M504CSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC Z9,99.
       PROCEDURE DIVISION RETURNING LV.
           MOVE 12 TO LV
           GOBACK.
       END METHOD GETV.
       END OBJECT.
       END CLASS M504CSC.
