      *>--- conformance-case
      *> id: invoke-second-argument-by-value
      *> rules: [2002-SR-14.8.22.2-5, 2014-SR-14.9.22.2-5,
      *>    SR-14.9.23.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-second-argument-by-value-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR5: "If a BY VALUE phrase is specified for an
      *> argument, a BY VALUE phrase shall be specified or implied for
      *> the corresponding formal parameter in the procedure division
      *> header." The rule is SR5 of §2014:14.9.22.2 and §2002:14.8.22.2
      *> too. The first argument complies. The second is passed BY VALUE
      *> and its formal parameter P2 is BY REFERENCE.
      *> Fails if only the first argument of the list is matched with
      *> its formal parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVARG2K.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9(4).
       01 P2 PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P1 P2.
           IF P1 = 42 AND P2 = 43 DISPLAY "42 AND 43" END-IF.
       END METHOD M1.
       END FACTORY.
       END CLASS INVARG2K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVARG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVARG2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 42.
       01 Y PIC 9(4) VALUE 43.
       PROCEDURE DIVISION.
<<         INVOKE INVARG2K "M1" USING BY REFERENCE X BY VALUE Y.
           STOP RUN.
       END PROGRAM INVARG2.
