      *>--- conformance-case
      *> id: returning-period-symbol-comma-clause-in-the-method-alone
      *> rules: [2002-SR-14.7.2.2-L2.2, 2014-SR-14.8.2.2-L2.2,
      *>    GR-14.8.3.3-L2.2, 2002-SR-14.7.2.2-p2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; the source of both elements is in the compilation
      *>    group"}
      *> control: 2002-SR-14_7_2_2-L2_2-2-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: "Period picture symbols match if and only if the
      *> DECIMAL-POINT IS COMMA clause is in effect for both the
      *> activating and the activated runtime elements or for neither of
      *> them." Here only the activated one has it. In the control
      *> neither has it. Fails if the marked line is accepted in
      *> silence, as by a compiler that looks for the clause only in the
      *> activating element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504PSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M504PSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M504PSC.
       01 RES PIC Z9.99.
       PROCEDURE DIVISION.
           INVOKE M504PSC "NEW" RETURNING O
<<         INVOKE O "GETV" RETURNING RES
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM M504PSA.
       IDENTIFICATION DIVISION.
       CLASS-ID. M504PSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC Z9.99.
       PROCEDURE DIVISION RETURNING LV.
           MOVE 12,5 TO LV
           GOBACK.
       END METHOD GETV.
       END OBJECT.
       END CLASS M504PSC.
