      *>--- conformance-case
      *> id: inspect-class-of-identifier-4
      *> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4,
      *>    SR-14.9.22.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: inspect-operand-classes-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR4, §2014:14.9.21.2 SR4 and §2002:14.8.21.2
      *> SR4: if any operand "references an elementary data item or
      *> literal of class boolean or national, then all shall reference
      *> a data item or literal of class boolean or national,
      *> respectively". Identifier-4 is national, and identifier-1 and
      *> literal-1 are alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSCLS02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NV PIC N(4) VALUE N"ABAB".
       01  XV PIC X(4) VALUE "ABAB".
       01  NI PIC N VALUE N"B".
       01  XI PIC X VALUE "B".
       01  XC PIC X VALUE "C".
       01  BI PIC 1 USAGE DISPLAY VALUE B"1".
       01  C1 PIC 9 VALUE 0.
       01  C2 PIC 9 VALUE 0.
       01  C3 PIC 9 VALUE 0.
       01  CE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT NV TALLYING C1 FOR ALL N"A" BEFORE INITIAL N"B"
           MOVE C1 TO CE.
           DISPLAY CE.
<<         INSPECT XV TALLYING C2 FOR ALL "A" AFTER INITIAL NI.
           MOVE C2 TO CE.
           DISPLAY CE.
           INSPECT XV TALLYING C3 FOR ALL XI.
           MOVE C3 TO CE.
           DISPLAY CE.
           INSPECT XV REPLACING FIRST "A" BY XI.
           DISPLAY XV.
           INSPECT XV CONVERTING "A" TO "C".
           DISPLAY XV.
           INSPECT XV CONVERTING XC TO "D".
           DISPLAY XV.
           INSPECT XV CONVERTING "D" TO XI.
           DISPLAY XV.
           INSPECT NV CONVERTING N"A" TO N"C".
           IF NV = N"CBCB" DISPLAY "CBCB" ELSE DISPLAY "WRONG".
           STOP RUN.
