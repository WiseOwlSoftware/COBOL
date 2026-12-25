      *>--- conformance-case
      *> id: set-interface-from-universal-object-reference
      *> rules: [SR-14.9.39.3-10, 2014-SR-14.9.35.2-10,
      *>    2002-SR-14.8.35.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-interface-from-universal-object-reference-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR10. The sender of the marked SET statement is
      *> a universal object reference, which is none of the senders a)
      *> to e) that the rule allows for a receiver described with an
      *> interface-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIUN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE SETIUNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RI USAGE OBJECT REFERENCE SETIUNI.
       01  RZ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET RI TO RZ.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SETIUN.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SETIUNI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE SETIUNI.
