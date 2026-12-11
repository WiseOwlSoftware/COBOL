      *>--- conformance-case
      *> id: pb5577-validate-content-when-once
      *> rules: [GR-14.9.50.4-6, GR-8.4.3.2.4-1]
      *> accept: [2002, 2014, 2023]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46), its content
      *> validation stage over more than one content-validation entry
      *> with a WHEN phrase. Each entry's condition-1 decides once per
      *> check whether the entry applies (§2002:13.16.61.3 GR22), and a
      *> function in it is activated when the condition is evaluated
      *> (§2023:8.4.3.2.4 GR1). TRACE displays its argument, so the
      *> output counts the activations: each WHEN's function runs ONCE
      *> per check, in entry order, whatever the shape of the check.
      *>   A  two VALID entries, both with WHEN, value in the first set
      *>   B  two INVALID entries, both with WHEN, value in neither set
      *>   C  a VALID entry with no WHEN beside one with WHEN
      *>   D  two VALID entries, both with WHEN, value in neither set:
      *>      both apply, so EC-VALIDATE-CONTENT
      *> Expected: CHECK 1 2 3 4 5 6 7, each once, and one exception,
      *> after D's two checks.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "CHECK " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A         PIC X VALUE "A".
               88  VALUE "A" VALID WHEN FUNCTION TRACE("1") = 1.
               88  VALUE "Z" VALID WHEN FUNCTION TRACE("2") = 1.
           05  B         PIC X VALUE "B".
               88  VALUE "X" INVALID WHEN FUNCTION TRACE("3") = 1.
               88  VALUE "Y" INVALID WHEN FUNCTION TRACE("4") = 1.
           05  C         PIC X VALUE "C".
               88  VALUE "C" VALID.
               88  VALUE "D" VALID WHEN FUNCTION TRACE("5") = 1.
       01  G2.
           05  D         PIC X VALUE "Q".
               88  VALUE "A" VALID WHEN FUNCTION TRACE("6") = 1.
               88  VALUE "Z" VALID WHEN FUNCTION TRACE("7") = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           VALIDATE G
           DISPLAY "2 invalid"
           VALIDATE G2
           STOP RUN.
       END PROGRAM PB5577W.
