*>--- conformance-case
*> id: pb7700_null_to_function_pointer
*> rules: [GR-9.3.6-L3.4, GR-8.4.3.10.4-3, 2014-GR-9.3.6-L3.4]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7700. §2023:9.3.6 GRL3.4c (§2014:9.3.6 GRL3.4c): a BY CONTENT argument matches a formal parameter of class pointer
      *> when "the conformance rules" of a SET statement, the argument the sending operand, are met. A SET of a function-pointer
      *> admits NULL (§2023:14.9.39.3 SR20 "shall be the predefined address NULL or ..."), so M matches and its formal holds
      *> the null address. LO is the same argument for an object reference formal: NULL there is the null object reference.
      *> USAGE FUNCTION-POINTER begins in COBOL-2014.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7700F IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION PB7700F.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7700K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           FUNCTION PB7700F.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 FP-T TYPEDEF USAGE FUNCTION-POINTER TO PB7700F.
       01 LF TYPE FP-T.
       01 LO USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING LF LO.
           IF LF = NULL DISPLAY "LF NULL" ELSE DISPLAY "LF SET" END-IF
           IF LO = NULL DISPLAY "LO NULL" ELSE DISPLAY "LO SET" END-IF.
       END METHOD M.
       END OBJECT.
       END CLASS PB7700K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7700M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7700K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB7700K.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7700K "NEW" RETURNING T
           INVOKE T "M" USING BY CONTENT NULL BY CONTENT NULL
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB7700M.
