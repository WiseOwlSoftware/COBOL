      *>--- conformance-case
      *> id: any-length-not-in-the-header-of-a-method
      *> rules: [SR-13.18.2.3-3, 2014-SR-13.18.2.2-3,
      *>    2002-SR-13.16.2.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: any-length-not-in-the-header-of-a-method-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.2.2 SR2 (§2014:13.18.2.2 SR3 and §2023:13.18.2.3
      *> SR3 the same): if the source element that contains the ANY
      *> LENGTH clause "is a contained program or is a method, the
      *> subject of the entry shall be referenced in its procedure
      *> division header". The method R7AALM has K in its header and
      *> not L. Fails if the marked entry is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7AALC0 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. R7AALM.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01  L PIC X ANY LENGTH.
       01  K PIC X(3).
       PROCEDURE DIVISION USING K.
       MAIN-P.
           GOBACK.
       END METHOD R7AALM.
       END OBJECT.
       END CLASS R7AALC0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AALP0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
       END PROGRAM R7AALP0.
