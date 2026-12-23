      *>--- conformance-case
      *> id: 2002-RV-15_21_3-3
      *> rules: [2002-RV-15.21.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.21.3 3): with no argument-2, for "a national
      *> character for which there is no corresponding alphanumeric
      *> character representation, an implementor-defined
      *> substitution character is used as the corresponding
      *> alphanumeric character and the EC-DATA-CONVERSION exception
      *> condition is set to exist." For characters that have a
      *> representation nothing is raised. Whether N-W has one is the
      *> implementor's: either its conversion raises the exception,
      *> or the result is a representation that NATIONAL-OF turns
      *> back into N-W. A result that is neither, a silent
      *> substitution, is wrong.
           >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RAISED PIC X VALUE "N".
       01 N-S PIC N(3) VALUE N"XYZ".
       01 N-W PIC N(1) VALUE NX"4E16".
       01 A-S PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-CONVERSION.
       H-P.
           MOVE "Y" TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION DISPLAY-OF (N-S) TO A-S
           IF RAISED = "N" AND A-S = "XYZ"
               DISPLAY "REPRESENTED OK"
           ELSE
               DISPLAY "REPRESENTED WRONG"
           END-IF
           MOVE FUNCTION DISPLAY-OF (N-W) TO A-S
           IF RAISED = "Y"
               DISPLAY "RAISED OR CONVERTED"
           ELSE
               IF FUNCTION NATIONAL-OF (FUNCTION DISPLAY-OF (N-W)) = N-W
                   DISPLAY "RAISED OR CONVERTED"
               ELSE
                   DISPLAY "SILENT SUBSTITUTION"
               END-IF
           END-IF
           STOP RUN.
