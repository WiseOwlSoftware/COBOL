      *>--- conformance-case
      *> id: pointer_arguments_of_inline_invocation
      *> rules: [2002-SR-13.16.58.2-7, 2014-SR-13.18.60.2-8,
      *>    SR-13.18.60.3-8, 2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR8 and SR9 (§2014:13.18.60.2 SR8 and SR9,
      *> §2002:13.16.58.2 SR7 and SR8) list where a program-pointer and a
      *> data-pointer may be referenced; an argument of an inline method
      *> invocation is one of the places, and of an INVOKE statement
      *> another.
      *> Each method returns NULL or SET for the pointer it is given.
      *> Fails if a pointer is refused as an argument, or if the method
      *> does not get its value.
       IDENTIFICATION DIVISION.
       CLASS-ID. PTRINLC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE PROGRAM-POINTER.
       01 LR PIC X(4).
       PROCEDURE DIVISION USING LP RETURNING LR.
       MAIN.
           IF LP = NULL MOVE "NULL" TO LR
           ELSE MOVE "SET " TO LR END-IF.
       END METHOD MP.
       METHOD-ID. MD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       01 LR PIC X(4).
       PROCEDURE DIVISION USING LP RETURNING LR.
       MAIN.
           IF LP = NULL MOVE "NULL" TO LR
           ELSE MOVE "SET " TO LR END-IF.
       END METHOD MD.
       END OBJECT.
       END CLASS PTRINLC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRINLM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PTRINLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE PTRINLC.
       01 PP USAGE PROGRAM-POINTER.
       01 DP USAGE POINTER.
       01 W  PIC X.
       01 X  PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PTRINLC "NEW" RETURNING O
           SET PP TO NULL
           SET DP TO NULL
           MOVE O :: "MP" (PP) TO X
           DISPLAY "PROGRAM-POINTER " X
           MOVE O :: "MD" (DP) TO X
           DISPLAY "DATA-POINTER    " X
           SET DP TO ADDRESS OF W
           MOVE O :: "MD" (DP) TO X
           DISPLAY "DATA-POINTER    " X
           INVOKE O "MP" USING PP RETURNING X
           DISPLAY "INVOKE          " X
           STOP RUN.
       END PROGRAM PTRINLM.
