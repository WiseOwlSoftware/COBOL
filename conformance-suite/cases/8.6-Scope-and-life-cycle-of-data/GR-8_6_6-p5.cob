      *>--- conformance-case
      *> id: GR-8_6_6-p5
      *> rules: [GR-8.6.6-p5, 2014-GR-8.6.5-p5, 2002-GR-8.6.5-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.6 (GR-8.6.6-p5): "Functions and methods are always
      *> recursive. Their data is initialized in the same way as
      *> recursive programs."
      *> A method is recursive, with static working-storage and
      *> local-storage per invocation.
       IDENTIFICATION DIVISION.
       CLASS-ID. MRCL INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DEPTH.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LV PIC 9 VALUE 5.
       01  M PIC 9.
       01  E PIC X.
       01  NX PIC X.
       01  LX PIC X.
       LINKAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION USING N.
           ADD 1 TO CNT
           MOVE N TO NX
           MOVE LV TO LX
           DISPLAY "IN " NX " " LX
           MOVE N TO LV
           IF N > 1
               COMPUTE M = N - 1
               INVOKE SELF "DEPTH" USING M
           END-IF
           MOVE CNT TO E
           MOVE LV TO LX
           DISPLAY "OUT " LX " " E
           GOBACK.
       END METHOD DEPTH.
       END FACTORY.
       END CLASS MRCL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MRCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           INVOKE MRCL "DEPTH" USING K
           STOP RUN.
       END PROGRAM MRM.
