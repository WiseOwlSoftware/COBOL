      *>--- conformance-case
      *> id: 2002-RV-15_27_2-3
      *> rules: [2002-RV-15.27.2-3, 2014-RV-15.29.2-3,
      *>    2014-GR-14.6.12.1-p2, 2014-RV-15.29-p1,
      *>    2002-GR-14.5.12.1-p2, 2002-RV-15.27-p1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:15.27.2 RV3: "The names of the statements are given in
      *> table 13, Procedural statements, in the column labeled
      *> 'Statement name'." A size error of a DIVIDE and one of a
      *> COMPUTE: the function returns the two names as table 13 writes
      *> them. A name in another form (with a phrase, in lowercase
      *> letters), or the name of another statement, prints STMT OTHER.
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 10.
       01 Z PIC 9(4) VALUE 0.
       01 R PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE A BY Z GIVING R
               ON SIZE ERROR
                   IF FUNCTION EXCEPTION-STATEMENT = "DIVIDE"
                       DISPLAY "STMT DIVIDE"
                   ELSE
                       DISPLAY "STMT OTHER"
                   END-IF
           END-DIVIDE
           COMPUTE R = A / Z
               ON SIZE ERROR
                   IF FUNCTION EXCEPTION-STATEMENT = "COMPUTE"
                       DISPLAY "STMT COMPUTE"
                   ELSE
                       DISPLAY "STMT OTHER"
                   END-IF
           END-COMPUTE
           STOP RUN.
