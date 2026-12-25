      *>--- conformance-case
      *> id: pb133-omitted-cond-not-formal
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb133-omitted-cond-not-formal-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.8.3 SR1 (§2002:8.8.4.1.7.2 SR1, §2014:8.8.4.1.7.2
      *> SR1): "Data-name-1 shall be a formal parameter defined in the
      *> source element in which this condition is specified." L-X,
      *> the item of the marked condition, stands in the linkage
      *> section of the program, but its USING phrase does not name
      *> it. Fails if every item of the linkage section is taken for
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMLINK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "OMLINKS" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMLINKS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC 9(4).
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL L-A.
       SUB-PARA.
<<         IF L-X IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GIVEN"
           END-IF
           EXIT PROGRAM.
       END PROGRAM OMLINKS.
       END PROGRAM OMLINK.
