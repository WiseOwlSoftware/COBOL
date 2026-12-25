      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2-4-ok
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_2_2-2-4: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1K.
      * 2014 13.18.2.2 SR2: ANY LENGTH in a set property method.
      * Refused.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY P1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS C1K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAINK.
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM ALMAINK.
