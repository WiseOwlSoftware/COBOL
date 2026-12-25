*>--- conformance-case
*> id: module_name_nested_two_levels
*> rules: [RV-15.65.4-8, RV-15.65.4-7, RV-15.6-T21.59]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> §2023:15.65.4 RV8: NESTED returns "the name, as specified in the PROGRAM-ID, of the currently running, most recently
      *> nested program"; r7: CURRENT is the outermost program. Three levels: in MNC it is MNC, not MNB; back in MNB it is
      *> MNB again; the COMMON program MND called from MNB is MND. The form of the name that CURRENT gives is the
      *> implementor's (r4), so none is shown: MNA keeps its own, and MNC and MND compare theirs with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUTERMOST-NAME PIC X(60) IS GLOBAL.
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME(CURRENT) TO OUTERMOST-NAME
           IF OUTERMOST-NAME = SPACES DISPLAY "NO NAME" END-IF
           CALL "MNB"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNB.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MODULE-NAME(NESTED)
           CALL "MNC"
           CALL "MND"
           DISPLAY FUNCTION MODULE-NAME(NESTED)
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNC.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MODULE-NAME(NESTED)
           IF FUNCTION MODULE-NAME(CURRENT) = OUTERMOST-NAME
               DISPLAY "CURRENT IS THE OUTERMOST"
           ELSE DISPLAY "CURRENT IS ANOTHER" END-IF
           GOBACK.
       END PROGRAM MNC.
       END PROGRAM MNB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MND IS COMMON.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MODULE-NAME(NESTED)
           IF FUNCTION MODULE-NAME(CURRENT) = OUTERMOST-NAME
               DISPLAY "CURRENT IS THE OUTERMOST"
           ELSE DISPLAY "CURRENT IS ANOTHER" END-IF
           GOBACK.
       END PROGRAM MND.
       END PROGRAM MNA.
