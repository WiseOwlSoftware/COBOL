      *>--- conformance-case
      *> id: call-prototype-by-reference-instance-data
      *> rules: [2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3,
      *>    SR-14.9.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-prototype-by-reference-instance-data-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR3 (§2014:14.9.4.2 SR3, §2002:14.8.4.2 SR3),
      *> under the heading of every format: "If the BY REFERENCE phrase
      *> is specified or implied, identifier-2 shall not be defined in
      *> the working-storage or file section of a factory or an
      *> instance object." OBJ-W is instance data, and the marked CALL
      *> is of the format with AS. The control passes it BY CONTENT.
      *> Fails if a compiler checks the section of identifier-2 only in
      *> a CALL without AS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3PIDS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P3PIDS.
       IDENTIFICATION DIVISION.
       CLASS-ID. P3PIDK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           PROGRAM P3PIDS.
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
<<         CALL "P3PIDS" AS P3PIDS USING BY REFERENCE OBJ-W
           DISPLAY OBJ-W
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS P3PIDK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3PID.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P3PIDK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE P3PIDK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P3PIDK "NEW" RETURNING O
           INVOKE O "M1"
           STOP RUN.
       END PROGRAM P3PID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3PIDS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       S1.
           DISPLAY L
           MOVE "GONE" TO L
           GOBACK.
       END PROGRAM P3PIDS.
