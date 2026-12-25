      *>--- conformance-case
      *> id: 2014-GR-14_6_3-p9
      *> rules: [2014-GR-14.6.3-p9, 2002-GR-14.5.3-p9, GR-14.6.3-p9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.3 (§2014:14.6.3, §2002:14.5.3): there is no next
      *> executable statement "if there are no procedure division
      *> statements in a program, function, or method. In these cases, an
      *> implicit GOBACK statement without any optional phrases is
      *> executed." The function DEF has no procedure division
      *> statements, so control returns to the statement that references
      *> it. The value returned is undefined and is not shown.
      *> Fails if the function is refused or if control does not come
      *> back.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DEF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION DEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
           DISPLAY "1"
           MOVE FUNCTION DEF TO W
           DISPLAY "2"
           STOP RUN.
       END PROGRAM DEMAIN.
