      *>--- conformance-case
      *> id: call_prototype_not_exception_alone
      *> rules: [FMT-14.9.4.2, 2014-FMT-14.9.4.1, 2002-FMT-14.8.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.2, the format with a program-prototype-name or
      *> NESTED (§2014:14.9.4.1, §2002:14.8.4.1): the phrases ON
      *> EXCEPTION and NOT ON EXCEPTION stand between choice indicators
      *> within brackets, so each may be written without the other. NOT
      *> ON EXCEPTION stands alone here, once with NESTED and once with
      *> the program-prototype-name. Both programs are there: each shows
      *> its argument, and then the phrase is executed.
      *> Fails if NOT ON EXCEPTION is taken only beside ON EXCEPTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNEAS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       END PROGRAM CPNEAS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNEAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM CPNEAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CPNEAN" AS NESTED USING X
               NOT ON EXCEPTION DISPLAY "CALLED 1"
           END-CALL
           CALL CPNEAS USING X
               NOT ON EXCEPTION DISPLAY "CALLED 2"
           END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNEAN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CONTAINED " L
           GOBACK.
       END PROGRAM CPNEAN.
       END PROGRAM CPNEAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPNEAS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "SEPARATE " L
           GOBACK.
       END PROGRAM CPNEAS.
