      *>--- conformance-case
      *> id: pb7805-inspect-replacing-an-invocation
      *> rules: [SR-8.4.3.4.3-1, 2002-SR-8.4.2.4.2-1,
      *>    2014-SR-8.4.2.4.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO SR1 of the inline method invocation (2002 and 2014
      *> 8.4.2.4.2, 2023 8.4.3.4.3): "Inline method invocation shall
      *> not be specified as a receiving operand." INSPECT REPLACING
      *> changes identifier-1. pb7805_inspect_tallying_an_invocation
      *> counts in it.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7805IK.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WORD-OF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC X(4).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE "ABBA" TO LK-R.
           GOBACK.
       END METHOD WORD-OF.
       END FACTORY.
       END CLASS PB7805IK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7805IK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT PB7805IK :: "WORD-OF"
             REPLACING ALL "A" BY "X".
           MOVE T TO E.
           DISPLAY E.
           STOP RUN.
       END PROGRAM PB7805I.
