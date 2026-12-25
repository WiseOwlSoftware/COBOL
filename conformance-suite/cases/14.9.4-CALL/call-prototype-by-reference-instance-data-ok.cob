      *>--- conformance-case
      *> id: call-prototype-by-reference-instance-data-ok
      *> rules: [2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3,
      *>    SR-14.9.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of call-prototype-by-reference-instance-data: the
      *> instance data item is passed BY CONTENT, so the called program
      *> shows it and its own MOVE does not reach it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3PIDCS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P3PIDCS.
       IDENTIFICATION DIVISION.
       CLASS-ID. P3PIDCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           PROGRAM P3PIDCS.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-W PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
           CALL "P3PIDCS" AS P3PIDCS USING BY CONTENT OBJ-W
           DISPLAY OBJ-W
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS P3PIDCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3PIDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P3PIDCK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE P3PIDCK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P3PIDCK "NEW" RETURNING O
           INVOKE O "M1"
           STOP RUN.
       END PROGRAM P3PIDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3PIDCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       S1.
           DISPLAY L
           MOVE "GONE" TO L
           GOBACK.
       END PROGRAM P3PIDCS.
