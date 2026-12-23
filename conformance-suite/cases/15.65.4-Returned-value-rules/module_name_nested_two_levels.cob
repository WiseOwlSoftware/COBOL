*>--- conformance-case
*> id: module_name_nested_two_levels
*> rules: [RV-15.65.4-8, RV-15.65.4-7]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.65.4 RV8: NESTED returns "the name, as specified in the PROGRAM-ID, of the currently running, most recently
      *> nested program"; r7: CURRENT is the outermost program. Three levels: in MNC it is MNC, not MNB; back in MNB it is
      *> MNB again; the COMMON program MND called from MNB is MND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNA.
       PROCEDURE DIVISION.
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
           DISPLAY FUNCTION MODULE-NAME(NESTED) "/" FUNCTION MODULE-NAME(CURRENT)
           GOBACK.
       END PROGRAM MNC.
       END PROGRAM MNB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MND IS COMMON.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MODULE-NAME(NESTED) "/" FUNCTION MODULE-NAME(CURRENT)
           GOBACK.
       END PROGRAM MND.
       END PROGRAM MNA.
