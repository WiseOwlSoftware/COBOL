      *>--- conformance-case
      *> id: each_expansion_own_factory_data
      *> rules: [GR-9.3.12-p3]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.12 p3 (GR-9.3.12-p3): "When a class
      *> is specified as the parameterized class in an EXPANDS phrase in
      *> the REPOSITORY paragraph, a new class (an instance of a
      *> parameterized class) is created based on the specification of
      *> the parameterized class."
      *> Two expansions of one parameterized class count in their
      *> factory data: K=1 K=2 K=1 K=3 K=2. One shared factory object
      *> would count on across them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12XP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12XE
           CLASS S12XF
           CLASS S12XS
           CLASS SE EXPANDS S12XS USING S12XE
           CLASS SF EXPANDS S12XS USING S12XF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FX USAGE OBJECT REFERENCE FACTORY OF SE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SE "BUMP"
           INVOKE SE "BUMP"
           INVOKE SF "BUMP"
           SET FX TO SE
           INVOKE FX "BUMP"
           INVOKE SF "BUMP"
           STOP RUN.
       END PROGRAM S12XP.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12XE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S12XE.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12XF INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S12XF.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12XS INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       01 KE PIC X.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO K
           MOVE K TO KE
           DISPLAY "K=" KE.
       END METHOD BUMP.
       END FACTORY.
       END CLASS S12XS.
