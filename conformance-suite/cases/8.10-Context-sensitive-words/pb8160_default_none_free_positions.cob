      *>--- conformance-case
      *> id: pb8160_default_none_free_positions
      *> rules: [SR-8.10-T2.29, 2002-SR-8.10-T1.35,
      *>     2014-SR-8.10-T1.47]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: DEFAULT NONE is the keyword,
      *> and in N-1 OF NONE the word qualifies the reference, where no
      *> format prints it. B-1 and B-2 are not numeric. The default of
      *> B-1 is the value of N-1 and goes to D-1; the clause with NONE
      *> leaves the DESTINATION clause of B-2 ignored
      *> (§2002:13.16.16.3 GR2, GR4; §2014:13.18.17.3 GR2, GR4;
      *> §2023:13.18.17.4 GR2, GR4), so D-2 keeps 77.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NONE.
           05  N-1 PIC 99 VALUE 9.
       01  REC-1.
           05  B-1 PIC 99 DEFAULT N-1 OF NONE
               DESTINATION IS D-1.
           05  B-2 PIC 99 DEFAULT NONE DESTINATION IS D-2.
       01  D-1 PIC 99 VALUE 77.
       01  D-2 PIC 99 VALUE 77.
       01  E-1 PIC 99/.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XYXY" TO REC-1
           VALIDATE REC-1
           MOVE D-1 TO E-1
           DISPLAY E-1
           MOVE D-2 TO E-1
           DISPLAY E-1
           STOP RUN.
