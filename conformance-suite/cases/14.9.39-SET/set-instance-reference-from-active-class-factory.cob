      *>--- conformance-case
      *> id: set-instance-reference-from-active-class-factory
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb389-active-class-factory-presence-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 b) 3 (§2014:14.9.35.2 SR12, §2002:14.8.35.2
      *> SR12): "the presence or absence of the FACTORY phrase shall be
      *> the same as in the description of the data item referenced by
      *> identifier-3". The sender A is described with FACTORY OF
      *> ACTIVE-CLASS and the receiver RCV without FACTORY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETACFS.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SETACFS.

       IDENTIFICATION DIVISION.
       CLASS-ID. SETACFSC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 RCV USAGE OBJECT REFERENCE SETACFSC.
       01 A  USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO NULL.
<<         SET RCV TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS SETACFSC.
