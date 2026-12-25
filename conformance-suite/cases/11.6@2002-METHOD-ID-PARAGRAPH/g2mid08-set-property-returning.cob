      *>--- conformance-case
      *> id: g2mid08-set-property-returning
      *> rules: [2002-SR-11.6.2-7, 2014-SR-11.7.2-7, SR-11.7.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2mid08-set-property-returning-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR7 - "the method shall have a single USING
      *> parameter specified in the procedure division header and no
      *> RETURNING phrase": the method has the single USING parameter
      *> and a RETURNING phrase too.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. SET PROPERTY PX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X.
       01  LK-R PIC X.
       PROCEDURE DIVISION USING LK-A RETURNING LK-R.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS G2MIDR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MIDRM.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2MIDRM.
