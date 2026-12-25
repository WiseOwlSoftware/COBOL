      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2-4
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_2_2-2-4-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR2: "The ANY LENGTH clause may be specified only
      *> in an elementary level 1 entry in the linkage section of a
      *> function, of a contained program, or of a method that is not a
      *> property method." (§2002:13.16.2.2 SR1 and §2014:13.18.2.2 SR2 say
      *> the same.)
      *> This leg: the method is a property method.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
      * 2014 13.18.2.2 SR2: ANY LENGTH in a set property method.
      * Refused.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY P1.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAIN.
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM ALMAIN.
