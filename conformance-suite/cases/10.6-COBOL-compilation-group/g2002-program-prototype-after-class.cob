      *>--- conformance-case
      *> id: g2002-program-prototype-after-class
      *> rules: [SR-10.6.2-1, 2014-SR-10.6.2-1, 2002-SR-10.5.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-program-prototype-after-class-control
      *> source-format: fixed
      *>---
      *> §2023:10.6.2 SR1 - "function-prototypes and program-prototypes
      *> shall precede all other types of source units": the program
      *> prototype follows a class definition.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRLCLB.
       END CLASS PRLCLB.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. PRLPTB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION USING R.
       END PROGRAM PRLPTB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRLMNB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PRLMNB.
