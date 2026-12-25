      *>--- conformance-case
      *> id: pb5580-inherited-prototypes-conflict-control
      *> rules: [2002-SR-11.2.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of pb5580-inherited-prototypes-conflict:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58PAK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "AAAA" TO R.
       END METHOD M1.
       END OBJECT.
       END CLASS P58PAK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58PBK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "BBBB" TO R.
       END METHOD M1.
       END OBJECT.
       END CLASS P58PBK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58PCK INHERITS FROM P58PAK P58PBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58PAK
           CLASS P58PBK.
       END CLASS P58PCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P58PCMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P58PCMK.
