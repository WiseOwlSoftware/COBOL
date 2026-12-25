      *>--- conformance-case
      *> id: based_entries_of_a_function_and_a_method
      *> rules: [GR-8.6.5-p3, 2014-GR-8.6.4-p3, 2002-GR-8.6.4-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.5, §2014:8.6.4, §2002:8.6.4: the association of a
      *> based entry ends, "when the based entry is defined in the
      *> working-storage or local-storage section, at the end of the
      *> life cycle of the data items defined in that section" and,
      *> "when the based entry is defined in the linkage section, at
      *> the end of the execution of the runtime element".
      *> A function and a method are runtime elements as a program is.
      *> Each has one based entry in its local-storage section and one
      *> in its linkage section, finds both unassociated, associates
      *> them with an item that lives on, and is activated again.
      *> Fails if the pointer of such an entry is kept from one
      *> activation of the function, or of the method of one object, to
      *> the next: the second activation then shows ASSOCIATED.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BASFNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WF PIC X(2) VALUE "wf".
       LOCAL-STORAGE SECTION.
       01  BL PIC X(2) BASED.
       LINKAGE SECTION.
       01  BK PIC X(2) BASED.
       01  R PIC X.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           IF ADDRESS OF BL = NULL
               DISPLAY "FUNCTION LOCAL UNASSOCIATED"
           ELSE
               DISPLAY "FUNCTION LOCAL ASSOCIATED"
           END-IF
           IF ADDRESS OF BK = NULL
               DISPLAY "FUNCTION LINKAGE UNASSOCIATED"
           ELSE
               DISPLAY "FUNCTION LINKAGE ASSOCIATED"
           END-IF
           SET ADDRESS OF BL TO ADDRESS OF WF
           SET ADDRESS OF BK TO ADDRESS OF WF
           DISPLAY BL BK
           MOVE "r" TO R
           GOBACK.
       END FUNCTION BASFNM.
       IDENTIFICATION DIVISION.
       CLASS-ID. BASCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. BASM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  BL PIC X(2) BASED.
       LINKAGE SECTION.
       01  BK PIC X(2) BASED.
       01  PW PIC X(2).
       PROCEDURE DIVISION USING PW.
       M-P.
           IF ADDRESS OF BL = NULL
               DISPLAY "METHOD LOCAL UNASSOCIATED"
           ELSE
               DISPLAY "METHOD LOCAL ASSOCIATED"
           END-IF
           IF ADDRESS OF BK = NULL
               DISPLAY "METHOD LINKAGE UNASSOCIATED"
           ELSE
               DISPLAY "METHOD LINKAGE ASSOCIATED"
           END-IF
           SET ADDRESS OF BL TO ADDRESS OF PW
           SET ADDRESS OF BK TO ADDRESS OF PW
           DISPLAY BL BK.
       END METHOD BASM.
       END OBJECT.
       END CLASS BASCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION BASFNM
           CLASS BASCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE BASCLS.
       01  X PIC X.
       01  WO PIC X(2) VALUE "wo".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BASFNM TO X
           MOVE FUNCTION BASFNM TO X
           INVOKE BASCLS "NEW" RETURNING O
           INVOKE O "BASM" USING WO
           INVOKE O "BASM" USING WO
           STOP RUN.
       END PROGRAM BASMAIN.
