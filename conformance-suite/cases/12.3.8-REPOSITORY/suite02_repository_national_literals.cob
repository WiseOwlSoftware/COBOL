      *>--- conformance-case
      *> id: suite02_repository_national_literals
      *> rules: [2002-SR-12.2.7.2-2, 2014-SR-12.3.7.2-2, SR-12.3.8.3-2, 2002-SR-11.2.2-1, 2002-SR-11.4.2-1, 2002-SR-11.5.2-1, 2002-SR-11.9.2-1, 2014-SR-11.3.2-1, SR-11.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR2 (§2014:12.3.7.2 SR2 and §2002:12.2.7.2 SR2
      *> the same for a national literal): "Literal-1, literal-2,
      *> literal-3, literal-4, and literal-5 shall be alphanumeric
      *> literals or national literals".
      *> Each of the five is a national literal: the class, interface,
      *> function and program have an externalized name of a national
      *> literal that differs from the name R7ARPM gives them, and the
      *> property Z has the name PZ in it. Fails if a national literal
      *> is refused, or if the name does not lead to the definition the
      *> literal names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ARPP AS N"R7ARPPX" PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM R7ARPP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. R7ARPF AS N"R7ARPFX".
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X.
       01  R PIC X(9).
       PROCEDURE DIVISION USING L RETURNING R.
       MAIN-P.
           STRING "FUNCTION" L DELIMITED BY SIZE INTO R
           GOBACK.
       END FUNCTION R7ARPF.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. R7ARPI AS N"R7ARPIX".
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       END METHOD SHOW.
       END INTERFACE R7ARPI.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7ARPC AS N"R7ARPCX" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE R7ARPI AS N"R7ARPIX".
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS R7ARPI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z PIC X(9) VALUE "PROPERTYZ" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "INTERFACE".
       END METHOD SHOW.
       END OBJECT.
       END CLASS R7ARPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ARPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MY-C AS N"R7ARPCX"
           INTERFACE MY-I AS N"R7ARPIX"
           FUNCTION MY-F AS N"R7ARPFX"
           PROGRAM MY-P AS N"R7ARPPX"
           PROPERTY PZ AS N"Z".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE MY-C.
       01  I USAGE OBJECT REFERENCE MY-I.
       01  W PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE MY-C "NEW" RETURNING O
           MOVE PZ OF O TO W
           DISPLAY W
           SET I TO O
           INVOKE I "SHOW"
           MOVE FUNCTION MY-F ("1") TO W
           DISPLAY W
           CALL MY-P
           STOP RUN.
       END PROGRAM R7ARPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ARPP AS N"R7ARPPX".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PROGRAM"
           GOBACK.
       END PROGRAM R7ARPP.
