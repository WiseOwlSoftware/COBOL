      *>--- conformance-case
      *> id: call_value_without_by
      *> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1, FMT-14.9.4.2]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.2 (§2014:14.9.4.1, §2002:14.8.4.1): in the format
      *> with a program-prototype-name, BY is an optional word of the
      *> BY VALUE phrase. The CALL leaves it out before VALUE.
      *> The called program adds 1 to its parameter and shows 8. The
      *> argument of the calling program keeps 7, for the parameter of
      *> a phrase VALUE is a separate item.
      *> Fails if VALUE without BY is refused, or if the argument is
      *> passed by reference.
       PROGRAM-ID. K6VALS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC S9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE L.
       END PROGRAM K6VALS.
       PROGRAM-ID. K6VALM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM K6VALS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC S9(4) USAGE BINARY VALUE 7.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL K6VALS USING VALUE N
           MOVE N TO E
           DISPLAY "CALLER " E
           STOP RUN.
       END PROGRAM K6VALM.
       PROGRAM-ID. K6VALS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       LINKAGE SECTION.
       01  L PIC S9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE L.
       P1.
           ADD 1 TO L
           MOVE L TO E
           DISPLAY "CALLED " E
           GOBACK.
       END PROGRAM K6VALS.
