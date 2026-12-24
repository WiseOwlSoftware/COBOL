      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-6
      *> rules: [2002-SR-12.2.7.2-6, 2014-SR-12.3.7.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.2 SR6: "If the CLASS phrase is specified without
      *> the EXPANDS phrase: a) If literal-1 is specified, there shall
      *> be information in the external repository for the class
      *> literal-1. b) If literal-1 is not specified, there shall be
      *> information in the external repository for the class
      *> class-name-1." The class-name of the CLASS phrase, without
      *> literal-1, names a class defined before the program in the
      *> same compilation group; the program invokes its factory
      *> method, and the value 42 shows that this class is used. A
      *> compiler that has no information for a class compiled just
      *> before refuses the program. The test
      *> pb7833-class-literal-names-nothing holds the refusal: a
      *> literal for which there is no information.
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Answer AS "Answer".
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-N.
           MOVE 42 TO LS-N
           GOBACK.
       END METHOD Answer.
       END FACTORY.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPOTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 0.
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "Answer" RETURNING WS-N
           MOVE WS-N TO WS-E
           DISPLAY "ANSWER " WS-E
           STOP RUN.
       END PROGRAM REPOTEST.
