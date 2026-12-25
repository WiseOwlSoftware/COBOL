      *>--- conformance-case
      *> id: release-from-boolean-function
      *> rules: [2002-SR-14.8.30.2-2, 2014-SR-14.9.30.2-2,
      *>    SR-14.9.32.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_30_2-2-legal
      *> source-format: fixed
      *>---
      *> §2002:14.8.30.2 SR2 (§2014:14.9.30.2 SR2,
      *> §2023:14.9.32.3 SR2): "If identifier-1 is a
      *> function-identifier, it shall reference an alphanumeric or
      *> national function." BOOLEAN-OF-INTEGER is a boolean function,
      *> whose value a MOVE statement may send to the record. A compiler
      *> that shares the check of the WRITE statement, which admits a
      *> boolean function, accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELBOOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SORT-FILE.
       01 SORT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               COLLATING SEQUENCE IS STD-ALPHA
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           RELEASE SORT-REC FROM FUNCTION UPPER-CASE("delta")
<<         RELEASE SORT-REC FROM FUNCTION BOOLEAN-OF-INTEGER (5, 5)
           RELEASE SORT-REC FROM FUNCTION REVERSE("OMEGA").
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
             RETURN SORT-FILE
               AT END MOVE "Y" TO WS-EOF
               NOT AT END DISPLAY SORT-REC
             END-RETURN
           END-PERFORM.
