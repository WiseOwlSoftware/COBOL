      *>--- conformance-case
      *> id: end_marker_of_each_definition
      *> rules: [2002-SR-10.6.2-2, 2002-SR-10.6.2-4,
      *>    2002-SR-10.6.2-5, 2002-SR-10.6.2-6, 2002-SR-10.6.2-7,
      *>    2002-SR-10.6.2-8, 2002-SR-10.6.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:10.6.2: every end marker of the general format, each
      *> with the name of the paragraph it closes: a function
      *> prototype (SR9), a program prototype (SR8), a function
      *> (SR7), an interface (SR6), a class with a method named in
      *> its marker and a property method whose marker has no name
      *> (SR5, SR4), a contained and a containing program (SR2).
      *> Some names are written in the other case of letters, which
      *> makes no difference to a COBOL word (§2002:8.1.2.1 GR3a).
      *> Each unit does one thing, in the order of the calls: the
      *> contained program, the function 7 times 2, the method, the
      *> property's value 5.
      *> Fails if a marker is refused, or if one closes the wrong
      *> unit, so that a name is not found.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMKPP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC 9.
       PROCEDURE DIVISION USING LK-A.
       END PROGRAM emkpp.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. EMKFP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-B PIC 9.
       PROCEDURE DIVISION RETURNING LK-B.
       END FUNCTION EMKFP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. EMKF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-X PIC 99.
       01  LK-R PIC 99.
       PROCEDURE DIVISION USING LK-X RETURNING LK-R.
       FUN-PARA.
           COMPUTE LK-R = LK-X * 2
           GOBACK.
       END FUNCTION Emkf.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. EMKI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE emki.
       IDENTIFICATION DIVISION.
       CLASS-ID. EMKC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
       SHOW-PARA.
           DISPLAY "METHOD"
           EXIT METHOD.
       END METHOD show-it.
       METHOD-ID. GET PROPERTY EMKV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-V PIC 9.
       PROCEDURE DIVISION RETURNING LK-V.
       GET-PARA.
           MOVE 5 TO LK-V
           EXIT METHOD.
       END METHOD.
       END FACTORY.
       END CLASS EMKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EMKC
           FUNCTION EMKF
           PROPERTY EMKV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 7.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "EMKN"
           MOVE FUNCTION EMKF (N) TO E
           DISPLAY "FUNCTION " E
           INVOKE EMKC "SHOW-IT"
           MOVE EMKV OF EMKC TO E
           DISPLAY "PROPERTY " E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMKN.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "CONTAINED"
           EXIT PROGRAM.
       END PROGRAM EMKN.
       END PROGRAM emkm.
