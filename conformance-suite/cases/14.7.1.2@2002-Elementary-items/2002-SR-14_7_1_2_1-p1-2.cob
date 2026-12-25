      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-p1-2
      *> rules: [2002-SR-14.7.1.2.1-p1, 2014-SR-14.8.1.2.1-p1,
      *>    SR-14.8.2.3.2-p3, SR-14.8.2.3.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-byref-method-argument-legal
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2: "If either the formal parameter or the
      *> corresponding argument is an object reference, the
      *> corresponding argument or formal parameter shall be an object
      *> reference following these rules:" (The 2002 text, 14.7.1.2.1,
      *> and the 2014 text, 14.8.1.2.1, state the same.) The argument
      *> is an object reference and the formal parameter is
      *> alphanumeric. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BPU IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE P.
       END PROGRAM S14BPU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BPX IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE P.
       END PROGRAM S14BPX.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14BPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S14BPU
           PROGRAM S14BPX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Y USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 U USAGE OBJECT REFERENCE.
       01 X PIC X(8).
       PROCEDURE DIVISION.
           CALL S14BPU USING U
<<         CALL S14BPX USING Y
           CONTINUE.
       END METHOD N.
       END OBJECT.
       END CLASS S14BPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BPM.
       PROCEDURE DIVISION.
           DISPLAY "BY REFERENCE IN A METHOD"
           GOBACK.
       END PROGRAM S14BPM.
