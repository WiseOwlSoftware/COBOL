      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-10-2
      *> rules: [2002-GR-9.3.7.1.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 rule 10: the methods of the two interfaces
      *> have the same entry convention. ENTRY-CONVENTION IS COBOL is
      *> written on an interface whose implementing class writes
      *> none, and on a class whose interface writes none; COBOL is
      *> the convention applied where none is written
      *> (docs/conformance), so both conform.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IfcX.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetVal.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GetVal.
       END INTERFACE IfcX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IfcI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetTwo.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GetTwo.
       END INTERFACE IfcI.
       IDENTIFICATION DIVISION.
       CLASS-ID. ClsI INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IfcX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IfcX.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetVal.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
       END METHOD GetVal.
       END OBJECT.
       END CLASS ClsI.
       IDENTIFICATION DIVISION.
       CLASS-ID. ClsX INHERITS FROM BASE.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IfcI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IfcI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetTwo.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R.
       END METHOD GetTwo.
       END OBJECT.
       END CLASS ClsX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ClsI
           CLASS ClsX
           INTERFACE IfcX
           INTERFACE IfcI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE ClsI.
       01 OI USAGE OBJECT REFERENCE IfcX.
       01 OD USAGE OBJECT REFERENCE ClsX.
       01 OJ USAGE OBJECT REFERENCE IfcI.
       01 V PIC 9(3) VALUE ZERO.
       PROCEDURE DIVISION.
           INVOKE ClsI "New" RETURNING OC
           SET OI TO OC
           INVOKE OI "GetVal" RETURNING V
           DISPLAY V
           INVOKE ClsX "New" RETURNING OD
           SET OJ TO OD
           INVOKE OJ "GetTwo" RETURNING V
           DISPLAY V
           STOP RUN.
       END PROGRAM MainP.
