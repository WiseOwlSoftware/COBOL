      *>--- conformance-case
      *> id: 2002-GR-9_3_5-L2_2-2
      *> rules: [2002-GR-9.3.5-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:9.3.5: "each inherited class upward in the hierarchy of
      *> inheritance is inspected in left to right order as written in
      *> the INHERITS clause until either a method with the method-name
      *> specified in the invocation is defined in the inspected class
      *> or all inherited classes have been inspected".
      *> KA and KB each define the method M, and the classes KC and KD
      *> define none. KC inherits from KA KB, KD from KB KA; KA is
      *> defined before KB and named before it in both REPOSITORY
      *> paragraphs. The M of an object of KC is KA's, the M of an
      *> object of KD is KB's.
      *> Fails if the inherited classes are inspected in the order of
      *> their definitions or of the REPOSITORY entries (KA-M for KD),
      *> or from right to left (KB-M for KC).
       IDENTIFICATION DIVISION.
       CLASS-ID. KA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "KA-M".
       END METHOD M.
       END OBJECT.
       END CLASS KA.
       IDENTIFICATION DIVISION.
       CLASS-ID. KB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "KB-M".
       END METHOD M.
       END OBJECT.
       END CLASS KB.
       IDENTIFICATION DIVISION.
       CLASS-ID. KC INHERITS FROM KA KB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KA
           CLASS KB.
       END CLASS KC.
       IDENTIFICATION DIVISION.
       CLASS-ID. KD INHERITS FROM KB KA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KA
           CLASS KB.
       END CLASS KD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KC
           CLASS KD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE KC.
       01 OD USAGE OBJECT REFERENCE KD.
       PROCEDURE DIVISION.
           INVOKE KC "NEW" RETURNING OC
           INVOKE KD "NEW" RETURNING OD
           INVOKE OC "M"
           INVOKE OD "M"
           STOP RUN.
       END PROGRAM MAINPROG.
