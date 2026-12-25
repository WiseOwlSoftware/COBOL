      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L2_1-2
      *> rules: [2002-SR-14.7.2.2-L2.1, 2014-SR-14.8.2.2-L2.1,
      *>    GR-14.8.3.3-L2.1, SR-14.9.23.3-5]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; the source of both elements is in the compilation
      *>    group"}
      *> control: 2002-SR-14_7_2_2-L2_1-2-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: "Currency symbols match if and only if the corresponding
      *> currency strings are the same." The symbol is $ in both and
      *> stands for USD in one and EUR in the other. The control gives
      *> both EUR. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CC.
       01 RES PIC $$$9.99.
       PROCEDURE DIVISION.
           INVOKE CC "NEW" RETURNING O
<<         INVOKE O "GETV" RETURNING RES
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. CC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC $$$9.99.
       PROCEDURE DIVISION RETURNING LV.
           MOVE 12.5 TO LV
           GOBACK.
       END METHOD GETV.
       END OBJECT.
       END CLASS CC.
