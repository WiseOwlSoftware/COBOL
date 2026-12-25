      *>--- conformance-case
      *> id: pb7803-prototype-synchronized-differs
      *> rules: [SR-13.7.3-2, 2014-SR-13.7.2-2, 2002-SR-13.6.2-2, 2002-SR-10.5.2-2, 2014-SR-10.6.2-2, SR-10.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the formal parameter's entry in the prototype PB7803P (L-A) and its entry in the definition (D-A), which describe it differently"}
      *> control: pb7803_prototype_synchronized_same
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR2: "The description of the formal parameters and
      *> the returning item that appear in the linkage section of a
      *> function prototype or a program prototype shall match the
      *> description of the formal parameters and the returning item in the
      *> corresponding function definition or program definition,
      *> respectively." (§2002:13.6.2 SR2 and §2014:13.7.2 SR2 say the
      *> same.)
      *> This leg: a formal parameter of a program prototype is
      *> SYNCHRONIZED and that of its definition is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803P IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L-A PIC X(3) SYNC.
       PROCEDURE DIVISION USING L-A.
       END PROGRAM PB7803P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803PM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7803P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(3) SYNC VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL PB7803P USING W-A
           DISPLAY "W-A=" W-A
           STOP RUN.
       END PROGRAM PB7803PM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803PD AS "PB7803P".
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 D-A PIC X(3).
       PROCEDURE DIVISION USING D-A.
       P-MAIN.
           DISPLAY "D-A=" D-A
           MOVE "XYZ" TO D-A
           GOBACK.
       END PROGRAM PB7803PD.
