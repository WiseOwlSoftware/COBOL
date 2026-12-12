      *> kb/Work PB7011: the library of pb7011_skeleton_reads_its_definitions_define,
      *> compiled apart (its build step). A class BOX and the PARAMETERIZED class HOLD
      *> USING ELEM whose constant K is FROM the compilation variable XV, which
      *> this group defines before the definition (12.3.8.4 and 7.3.11.4 general rule 1).
       IDENTIFICATION DIVISION.
       CLASS-ID. P7011BOX AS "P7011-Box" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "BOX".
       END METHOD SHOW.
       END OBJECT.
       END CLASS P7011BOX.

       >>DEFINE XV AS 5
       IDENTIFICATION DIVISION.
       CLASS-ID. P7011HOLD AS "P7011-Hold"
           INHERITS FROM BASE USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELEM.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT FROM XV.
       01 ITEM USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "K " K.
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS P7011HOLD.
