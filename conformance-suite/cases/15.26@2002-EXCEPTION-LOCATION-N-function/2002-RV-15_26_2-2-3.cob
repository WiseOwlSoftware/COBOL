      *>--- conformance-case
      *> id: 2002-RV-15_26_2-2-3
      *> rules: [2002-RV-15.26.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.26.2 RV2: a) when no exception condition was raised
      *> the value "is one national space character". b) Otherwise it
      *> is the name of the runtime element from its FUNCTION-ID,
      *> METHOD-ID or PROGRAM-ID paragraph with a semicolon and a
      *> space, the paragraph-name, with OF and the section-name only
      *> "if the paragraph is within a section", with a semicolon and
      *> a space, and "An implementor-defined identifier of the
      *> source line", so the value is longer than its two names. The
      *> RAISE statements stand in a program, a function and a
      *> method, in paragraphs that are in no section.
           >>TURN EC-USER-LOC CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       FUNCTION-ID. LOCFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOC PIC N(80).
       LINKAGE SECTION.
       01 LR PIC 9.
       PROCEDURE DIVISION RETURNING LR.
       FUN-P.
           RAISE EXCEPTION EC-USER-LOC
           MOVE FUNCTION EXCEPTION-LOCATION-N TO LOC
           IF LOC (1:15) = N"LOCFUN; FUN-P; "
               DISPLAY "FUNCTION OK"
           ELSE
               DISPLAY "FUNCTION WRONG"
           END-IF
           MOVE 1 TO LR
           EXIT FUNCTION.
       END FUNCTION LOCFUN.
       IDENTIFICATION DIVISION.
       CLASS-ID. LOCCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. LOCMET.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LOC PIC N(80).
       PROCEDURE DIVISION.
       MET-P.
           RAISE EXCEPTION EC-USER-LOC
           MOVE FUNCTION EXCEPTION-LOCATION-N TO LOC
           IF LOC (1:15) = N"LOCMET; MET-P; "
               DISPLAY "METHOD OK"
           ELSE
               DISPLAY "METHOD WRONG"
           END-IF
           EXIT METHOD.
       END METHOD LOCMET.
       END FACTORY.
       END CLASS LOCCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPAR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS LOCCLS
           FUNCTION LOCFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOC PIC N(80).
       01 N PIC 9.
       PROCEDURE DIVISION.
       ONLY-P.
           IF FUNCTION EXCEPTION-LOCATION-N = N" " AND FUNCTION
                  LENGTH (FUNCTION EXCEPTION-LOCATION-N) = 1
               DISPLAY "NO EXCEPTION OK"
           ELSE
               DISPLAY "NO EXCEPTION WRONG"
           END-IF
           RAISE EXCEPTION EC-USER-LOC
           MOVE FUNCTION EXCEPTION-LOCATION-N TO LOC
           IF LOC (1:16) = N"LOCPAR; ONLY-P; "
               DISPLAY "PARAGRAPH ALONE OK"
           ELSE
               DISPLAY "PARAGRAPH ALONE WRONG"
           END-IF
           IF FUNCTION LENGTH (FUNCTION EXCEPTION-LOCATION-N) > 16
               DISPLAY "LINE IDENTIFIER OK"
           ELSE
               DISPLAY "LINE IDENTIFIER WRONG"
           END-IF
           COMPUTE N = LOCFUN
           INVOKE LOCCLS "LOCMET"
           STOP RUN.
       END PROGRAM LOCPAR.
