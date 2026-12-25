      *>--- conformance-case
      *> id: cancel-class-name
      *> rules: [2002-SR-14.8.5.2-3, 2014-SR-14.9.5.2-3, SR-14.9.5.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cancel-class-name-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR3 (the same in §2014:14.9.5.2 SR3 and
      *> §2002:14.8.5.2 SR3): "Program-prototype-name-1 shall be a
      *> program prototype specified in the REPOSITORY paragraph." The
      *> REPOSITORY paragraph specifies the name on the marked line,
      *> but as a class. Fails if every name that the paragraph
      *> specifies is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KCNAP IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM KCNAP.
       IDENTIFICATION DIVISION.
       CLASS-ID. KCNAC.
       END CLASS KCNAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KCNAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KCNAC
           PROGRAM KCNAP.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CANCEL KCNAC
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM KCNAM.
