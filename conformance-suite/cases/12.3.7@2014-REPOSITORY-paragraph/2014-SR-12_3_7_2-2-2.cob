      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-2
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR2 (§2023:12.3.8.3 SR2 the same): the literals
      *> of the AS phrases "shall be alphanumeric literals or national
      *> literals and shall be neither figurative constants nor
      *> zero-length literals". The interface and the program are
      *> externalized under national literals and specified with the same
      *> literals; the property is one of the class S021C, whose name the
      *> national literal gives.
      *> Fails if one of them is refused, or if another unit is found.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021S AS N"S021SX" IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S021S.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021I AS N"S021IX".
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE S021I.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S021I AS N"S021IX".
       OBJECT. IMPLEMENTS S021I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC X(3) VALUE "BAL" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPK".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS S021C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021C
           INTERFACE TALKY AS N"S021IX"
           PROPERTY AMT AS N"BAL"
           PROGRAM SUBP AS N"S021SX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S021C.
       01 T USAGE OBJECT REFERENCE TALKY.
       01 W PIC X(3).
       PROCEDURE DIVISION.
           INVOKE S021C "NEW" RETURNING O
           SET T TO O
           INVOKE T "SPEAK"
           MOVE AMT OF O TO W
           DISPLAY W
           CALL SUBP
           STOP RUN.
       END PROGRAM S021N1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021S AS N"S021SX".
       PROCEDURE DIVISION.
           DISPLAY "SUB".
       END PROGRAM S021S.
