      *>--- conformance-case
      *> id: 2002-GR-14_8_13_3-4
      *> rules: [2002-GR-14.8.13.3-4, 2014-GR-14.9.13.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.3 GR4: "execution continues in the activating
      *> element in an implementor-defined fashion" (§2014:14.9.13.3
      *> GR4 likewise). WiseOwl COBOL's
      *> determination (docs/CONFORMANCE.md 2002-DOC-B.1-45): an
      *> ordinary return to the call site of the .NET caller, which
      *> goes on there. A test of the suite has no such caller; the
      *> test NonCobolActivatorReturnTests has one. Here a COBOL
      *> program activates the element through the same boundary, and
      *> goes on after its CALL. Both rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE 'N'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 'BEFORE CALL'
           CALL 'SUBPG' USING WS-FLAG
           DISPLAY 'AFTER CALL ' WS-FLAG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-FLAG PIC X.
       PROCEDURE DIVISION USING LS-FLAG.
       SUB-PARA.
           MOVE 'Y' TO LS-FLAG
           DISPLAY 'IN SUB'
           EXIT PROGRAM.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
