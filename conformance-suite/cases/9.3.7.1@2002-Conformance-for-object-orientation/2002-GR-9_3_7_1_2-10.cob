      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-10
      *> rules: [2002-GR-9.3.7.1.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR10 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability rule: never DISPLAY an unedited numeric
      *> item. DISPLAY V shows PIC 9(3) V directly. GR10: explicit COBOL
      *> entry convention conforms to implicit; SET OI TO OC needs it;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Ifc.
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
       END INTERFACE Ifc.
       IDENTIFICATION DIVISION.
       CLASS-ID. Cls INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE Ifc.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS Ifc.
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
       END CLASS Cls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Cls
           INTERFACE Ifc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE Cls.
       01 OI USAGE OBJECT REFERENCE Ifc.
       01 V PIC 9(3) VALUE ZERO.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Cls "NEW" RETURNING OC
           SET OI TO OC
           INVOKE OI "GetVal" RETURNING V
           MOVE V TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM MainP.
