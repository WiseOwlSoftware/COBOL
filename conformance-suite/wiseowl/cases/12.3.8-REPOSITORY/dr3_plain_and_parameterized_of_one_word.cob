      *>--- conformance-case
      *> id: dr3_plain_and_parameterized_of_one_word
      *> rules: [SR-12.3.8.3-4, SR-12.3.8.3-6, SR-12.3.8.3-7,
      *>    SR-12.3.8.3-9, GR-12.3.8.4-5, GR-12.3.8.4-6,
      *>    GR-12.3.8.4-8, GR-12.3.8.4-9, DOC-A.1-161,
      *>    DOC-A.1-162, 2014-SR-12.3.7.2-6,
      *>    2014-SR-12.3.7.2-9, 2014-GR-12.3.7.3-6,
      *>    2014-GR-12.3.7.3-9, 2002-SR-12.2.7.2-6,
      *>    2002-SR-12.2.7.2-9, 2002-GR-12.2.7.3-6,
      *>    2002-GR-12.2.7.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. A word is the externalized name of one
      *> class of the group and the declared name of another, one
      *> of them parameterized. A REPOSITORY specifier names one
      *> class, parameterized or not (§2023:12.3.8.3 SR6 and SR9),
      *> and determination D-R3 (docs/conformance/3/D-R3.md) takes
      *> the externalized name first, warning COBOL2969 of the
      *> other. An EXPANDS phrase refers to the class its own
      *> specifier names (SR4 and SR7: it "shall be defined in the
      *> same REPOSITORY paragraph"), so it expands that one.
      *>
      *> DERIVATION.
      *>
      *>   PARAMETERIZED  D3QT is externalized by D3QE, which has a
      *>                  USING clause: D3QU expands it.
      *>   PLAIN          CLASS D3QW AS "D3QX" names the plain D3QT.
      *>   PLAIN          D3QS is externalized by D3QF, no USING.
      *>   PARAMETERIZED  CLASS D3QV AS "D3QY" names the parameterized
      *>                  D3QS, which D3QR expands.
      *>   EXPANSION      the interface twin: D3QIT is externalized by
      *>                  the parameterized D3QIE, whose method D3QK
      *>                  implements through its expansion D3QIU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3QM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3QA
           CLASS D3QK
           CLASS D3QT
           CLASS D3QU EXPANDS D3QT USING D3QA
           CLASS D3QW AS "D3QX"
           CLASS D3QS
           CLASS D3QV AS "D3QY"
           CLASS D3QR EXPANDS D3QV USING D3QA
           INTERFACE D3QIT
           INTERFACE D3QIU EXPANDS D3QIT USING D3QA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE D3QIU.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D3QU "SAY"
           INVOKE D3QW "SAY"
           INVOKE D3QS "SAY"
           INVOKE D3QR "SAY"
           INVOKE D3QK "NEW" RETURNING O
           INVOKE O "SPEAK"
           STOP RUN.
       END PROGRAM D3QM.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3QA
           INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "ACTUAL".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3QA.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3QT AS "D3QX"
           INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "PLAIN".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3QT.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3QE AS "D3QT"
           INHERITS FROM BASE USING F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS F.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "PARAMETERIZED".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3QE.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3QF AS "D3QS"
           INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "PLAIN".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3QF.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3QS AS "D3QY"
           INHERITS FROM BASE USING F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS F.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "PARAMETERIZED".
       END METHOD SAY.
       END FACTORY.
       END CLASS D3QS.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. D3QIT AS "D3QIX".
       PROCEDURE DIVISION.
       METHOD-ID. WHISPER.
       PROCEDURE DIVISION.
       END METHOD WHISPER.
       END INTERFACE D3QIT.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. D3QIE AS "D3QIT" USING F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS F.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE D3QIE.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3QK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS D3QA
           INTERFACE D3QIT
           INTERFACE D3QIU EXPANDS D3QIT USING D3QA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS D3QIU.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "EXPANSION".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS D3QK.
