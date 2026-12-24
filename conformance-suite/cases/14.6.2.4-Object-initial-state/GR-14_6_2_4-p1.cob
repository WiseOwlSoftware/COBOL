      *>--- conformance-case
      *> id: GR-14_6_2_4-p1
      *> rules: [GR-14.6.2.4-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.2.4. Object data is initialized when the object is
      *> created. An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       CLASS-ID. CINI INHERITS FROM BASE.
       OPTIONS.
           INITIALIZE WORKING-STORAGE SECTION TO X"23".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "cini.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 P PIC X(3).
       01 DT.
          05 EL PIC X(2) OCCURS DYNAMIC CAPACITY CAP FROM 2 TO 5.
       01 DL PIC X DYNAMIC LIMIT 10.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       S.
           DISPLAY "[" P "]".
           IF CAP = 2 AND FUNCTION LENGTH (DL) = 0
               DISPLAY "CAP2 LEN0".
           MOVE "abc" TO P.
           MOVE "abc" TO DL.
           MOVE "zz" TO EL (4).
           OPEN OUTPUT F.
           DISPLAY "OPEN " FS.
           CLOSE F.
       END METHOD SHOW.
       END OBJECT.
       END CLASS CINI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJINI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CINI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CINI.
       PROCEDURE DIVISION.
       M.
           INVOKE CINI "NEW" RETURNING O.
           INVOKE O "SHOW".
           INVOKE CINI "NEW" RETURNING O.
           INVOKE O "SHOW".
           STOP RUN.
       END PROGRAM OBJINI.
