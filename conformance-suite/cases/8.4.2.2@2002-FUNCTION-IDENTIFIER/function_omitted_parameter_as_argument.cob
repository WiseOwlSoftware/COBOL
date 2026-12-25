      *>--- conformance-case
      *> id: function_omitted_parameter_as_argument
      *> rules: [2002-GR-8.4.2.2.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.3 GR7: a reference in the activated function
      *> to a parameter for which the omitted-argument condition is
      *> true sets EC-PROGRAM-ARG-OMITTED to exist, except as an
      *> argument or in the omitted-argument condition.
      *> OMARGO is activated without its argument and passes its
      *> parameter X to OMARGI: no exception, and OMARGI finds its
      *> own parameter omitted (§2002:8.8.4.1.7.3). The MOVE of X
      *> that follows is a reference of the other kind: the USE
      *> procedure runs, so the checking was on.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMARGI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Y PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL Y RETURNING R.
       M-P.
           IF Y IS OMITTED
               MOVE "OMIT" TO R
           ELSE
               MOVE "HERE" TO R
           END-IF
           GOBACK.
       END FUNCTION OMARGI.
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMARGO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMARGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 X PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL X RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       H-P.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE "DONE" TO R
           MOVE FUNCTION OMARGI (X) TO W
           DISPLAY "AS ARGUMENT " W
           MOVE X TO W
           DISPLAY "AFTER THE MOVE"
           GOBACK.
       END FUNCTION OMARGO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMARGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMARGO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION OMARGO (OMITTED) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM OMARGM.
