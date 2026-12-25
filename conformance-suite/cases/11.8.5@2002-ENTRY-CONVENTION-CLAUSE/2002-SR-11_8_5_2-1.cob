      *>--- conformance-case
      *> id: 2002-SR-11_8_5_2-1
      *> rules: [2002-SR-11.8.5.2-1, 2002-FMT-11.8.5.1,
      *>    2002-SR-8.10-T1.14, 2014-SR-8.10-T1.18, 2002-FMT-10.5.1,
      *>    2002-FMT-11.1.1, 2014-FMT-11.2.1, 2002-FMT-11.8.1,
      *>    2014-FMT-11.9.6.1, FMT-11.9.7.2, SR-11.9.7.3-1,
      *>    2014-SR-11.9.6.2-1, 2002-GR-14.8.4.3-10, GR-14.9.4.4-10,
      *>    SR-8.10-T1.25]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:11.8.5.2 SR1: "The ENTRY-CONVENTION clause may be
      *> specified only in a class definition, a function definition,
      *> a function-prototype definition, an interface definition, a
      *> program prototype definition, or a program definition that is
      *> not contained within another program."
      *> The clause stands in a definition of each of the six kinds.
      *> The harness promises that the convention is one a COBOL
      *> program activates a program or a function by, so the function
      *> gives its value and the CALL reaches the second program,
      *> which changes the argument passed by reference and leaves the
      *> one passed by content.
      *> What attributes the convention has is the implementor's and
      *> is not shown. The refusal of the clause in a contained
      *> program is pb232-entry-convention-contained.
      *> Fails if the clause is refused in any of the six places, or
      *> if it breaks an activation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ECFP IS PROTOTYPE.
       OPTIONS.
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION ECFP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECPP IS PROTOTYPE.
       OPTIONS.
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       PROCEDURE DIVISION.
       END PROGRAM ECPP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ECIF.
       OPTIONS.
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       END INTERFACE ECIF.
       IDENTIFICATION DIVISION.
       CLASS-ID. ECCL.
       OPTIONS.
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       END CLASS ECCL.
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
