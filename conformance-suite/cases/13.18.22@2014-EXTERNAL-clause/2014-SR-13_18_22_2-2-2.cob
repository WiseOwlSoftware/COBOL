      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-2-2
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>    2002-SR-13.16.20.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_22_2-2-2-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR2 (§2014:13.18.22.2 SR2, §2002:13.16.20.2
      *> SR2): "the externalized name of the subject of the entry that
      *> includes the EXTERNAL clause shall not be the same as the
      *> externalized name of any other entry that includes the
      *> EXTERNAL clause." The other entry is a file description entry
      *> here: the file F and the record HR both have the externalized
      *> name ONE. A compiler that keeps the names of files and of
      *> records apart accepts it. (Every such pair is also against
      *> §2023:8.3.2.2, which is no syntax rule: a name "shall identify
      *> the same kind of entity or item".)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UQFDFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL AS "ONE".
       01 FR PIC X.
       WORKING-STORAGE SECTION.
<<     01 HR PIC X IS EXTERNAL AS "ONE".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
