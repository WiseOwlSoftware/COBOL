      *>--- conformance-case
      *> id: invoke-second-argument-omitted-not-optional
      *> rules: [2002-SR-14.8.22.2-17, 2014-SR-14.9.22.2-18,
      *>    SR-14.9.23.3-18]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-second-argument-omitted-not-optional-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR18: "If an OMITTED phrase is specified, an
      *> OPTIONAL phrase shall be specified for the corresponding formal
      *> parameter in the procedure division header." The rule is SR18
      *> of §2014:14.9.22.2 and SR17 of §2002:14.8.22.2. A is OPTIONAL
      *> and B is not. The marked statement omits the argument of B.
      *> Fails if the OPTIONAL phrase of the first formal parameter, or
      *> of any, is taken for that of the corresponding one.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVOMI2K.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. REQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL A B.
           IF A IS OMITTED DISPLAY "A OMITTED" END-IF
           IF B = 7 DISPLAY "B IS 7" END-IF.
       END METHOD REQ.
       END FACTORY.
       END CLASS INVOMI2K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVOMI2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVOMI2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
<<         INVOKE INVOMI2K "REQ" USING N OMITTED.
           STOP RUN.
       END PROGRAM INVOMI2.
