      *>--- conformance-case
      *> id: 2002-RV-15_45-T1_3
      *> rules: [2002-RV-15.47-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Type national of MAX for national arguments (§2002:15.47 Table
      *> 1 row 5): it stands as argument-1 of DISPLAY-OF, which shall
      *> be of class national. Of type alphanumeric the reference in
      *> DISPLAY-OF is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 N2 PIC N(3) USAGE NATIONAL VALUE N"ABD".
       01 X  PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION MAX(N1 N2)) TO X
           IF X = "ABD"
               DISPLAY "MAX NATIONAL OK"
           ELSE
               DISPLAY "MAX NATIONAL BAD"
           END-IF
           STOP RUN.
