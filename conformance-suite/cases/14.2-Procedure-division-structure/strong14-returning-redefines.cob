      *>--- conformance-case
      *> id: strong14-returning-redefines
      *> rules: [SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14_returning_item_control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR5: "The data description entry for data-name-2
      *> shall not contain a BASED clause or a REDEFINES clause." L2 is
      *> described with REDEFINES L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RTBM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14RTBS" AS NESTED RETURNING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RTBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L PIC X(4).
<<     PROCEDURE DIVISION RETURNING L2.
       SUB-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14RTBS.
       END PROGRAM S14RTBM.
