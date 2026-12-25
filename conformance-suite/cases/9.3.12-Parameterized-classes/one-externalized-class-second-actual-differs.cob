      *>--- conformance-case
      *> id: one-externalized-class-second-actual-differs
      *> rules: [GR-9.3.12-p4, 2002-GR-9.3.12-p4, 2014-GR-9.3.12-p4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general rule
      *>    is a requirement on the source text: the two externalized
      *>    names are written in it"}
      *> control: one-externalized-class-second-actual-differs-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:9.3.12: "If two classes expand a parameterized class with
      *> different actual parameters, they are not the same class
      *> instance and shall not have the same externalized class-name."
      *> FirstBox and OtherBox have the same first actual parameter and
      *> differ in the second alone; both externalize "Shared". The
      *> second is refused. Fails if a compiler compares only the first
      *> actual parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCElem INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XCElem.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCElem2 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XCElem2.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCBox INHERITS BASE USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T
           CLASS U.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump AS "Bump".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           GOBACK.
       END METHOD Bump.
       END FACTORY.
       END CLASS XCBox.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCMAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XCElem
           CLASS XCElem2
           CLASS XCBox
           CLASS FirstBox AS "Shared" EXPANDS XCBox
               USING XCElem XCElem
<<         CLASS OtherBox AS "Shared" EXPANDS XCBox
               USING XCElem XCElem2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION.
           INVOKE FirstBox "Bump" RETURNING N
           DISPLAY "F " N
           INVOKE OtherBox "Bump" RETURNING N
           DISPLAY "O " N
           STOP RUN.
       END PROGRAM XCMAINP.
