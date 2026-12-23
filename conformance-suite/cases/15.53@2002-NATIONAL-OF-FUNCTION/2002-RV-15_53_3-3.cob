      *>--- conformance-case
      *> id: 2002-RV-15_53_3-3
      *> rules: [2002-RV-15.53.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.53.3 3): with no argument-2, for "an alphanumeric
      *> character for which there is no corresponding national
      *> character representation, an implementor-defined
      *> substitution character is used as the corresponding national
      *> character and the EC-DATA-CONVERSION exception condition is
      *> set to exist." For characters that have a representation
      *> nothing is raised. HIGH-VALUE is the character of the
      *> highest position in the native sequence; whether it has one
      *> is the implementor's: either its conversion raises the
      *> exception, or the result is a character that DISPLAY-OF
      *> turns back into that character. A result that is neither, a
      *> silent substitution, is wrong.
           >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RAISED PIC X VALUE "N".
       01 A-S PIC X(3) VALUE "XYZ".
       01 A-W PIC X(1) VALUE HIGH-VALUE.
       01 N-R PIC N(3).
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
           MOVE FUNCTION NATIONAL-OF (A-S) TO N-R
           IF RAISED = "N" AND N-R = N"XYZ"
               DISPLAY "REPRESENTED OK"
           ELSE
               DISPLAY "REPRESENTED WRONG"
           END-IF
           MOVE FUNCTION NATIONAL-OF (A-W) TO N-R
           IF RAISED = "Y"
               DISPLAY "RAISED OR CONVERTED"
           ELSE
               IF FUNCTION DISPLAY-OF (FUNCTION NATIONAL-OF (A-W)) = A-W
                   DISPLAY "RAISED OR CONVERTED"
               ELSE
                   DISPLAY "SILENT SUBSTITUTION"
               END-IF
           END-IF
           STOP RUN.
