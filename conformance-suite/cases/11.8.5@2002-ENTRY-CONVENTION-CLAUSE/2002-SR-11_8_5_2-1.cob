      *>--- conformance-case
      *> id: 2002-SR-11_8_5_2-1
      *> rules: [2002-SR-11.8.5.2-1, 2002-FMT-11.8.5.1,
      *>    2002-GR-8.3.1.1.2.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:11.8.5.2 SR1: "The ENTRY-CONVENTION clause may be
      *> specified only in a class definition, a function definition,
      *> a function-prototype definition, an interface definition, a
      *> program prototype definition, or a program definition that is
      *> not contained within another program."
      *> The clause stands in a function definition and in two program
      *> definitions, neither contained in another. The harness
      *> promises that the convention is one a COBOL program activates
      *> a program or a function by, so the reference to the function
      *> gives its value and the CALL reaches the second program,
      *> which changes the argument passed by reference and leaves the
      *> one passed by content. A program refused, or an activation
      *> that the clause breaks, fails.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ECFUNC.
       OPTIONS.
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       01 R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
       FUNC-PARA.
           STRING "F" A DELIMITED BY SIZE INTO R
           GOBACK.
       END FUNCTION ECFUNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOUTER.
       OPTIONS.
           ENTRY-CONVENTION SUITE-ENTRY-CONVENTION.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ECFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC X(3) VALUE "ABC".
       01 WS-R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION ECFUNC(WS-A) TO WS-R
           DISPLAY WS-R
           CALL "ECOTHER" USING BY REFERENCE WS-A BY CONTENT WS-B
           DISPLAY "BACK " WS-A " " WS-B
           STOP RUN.
       END PROGRAM ECOUTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOTHER.
       OPTIONS.
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Y.
       MAIN-PARA.
           DISPLAY "CALLED " X " " Y
           MOVE "XYZ" TO X
           MOVE "XYZ" TO Y
           GOBACK.
       END PROGRAM ECOTHER.
