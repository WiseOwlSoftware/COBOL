      *>--- conformance-case
      *> id: pb7033_exit_program_forms_85
      *> rules: [1985-SR-X.5.4.3-1, 1985-SR-X.5.4.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.3 SR1: "If an EXIT PROGRAM statement appears in a
      *> consecutive sequence of imperative statements within a
      *> sentence, it must appear as the last statement in that
      *> sequence": in PB7033-CD it ends the imperative sequence of the
      *> IF, after a DISPLAY. SR2: "The EXIT PROGRAM statement must not
      *> appear in a declarative procedure in which the GLOBAL phrase is
      *> specified": the declarative of PB7033-CB below has no GLOBAL
      *> phrase, so it may hold EXIT PROGRAM.
      *> §1985:X.5.4.4 GR2: executing EXIT PROGRAM in a called program
      *> that is not initial "causes execution to continue with the next
      *> executable statement following the CALL statement in the
      *> calling program". PB7033-CB reads past the end of a file whose
      *> READ has no AT END phrase; the at end condition invokes the one
      *> USE procedure written for the file, whose EXIT PROGRAM returns
      *> to the caller before the line "CB NOT REACHED".
      *> The legs fail if a form is refused, if control stays in the
      *> called program after EXIT PROGRAM, or if PB7033-CD continues
      *> past its EXIT PROGRAM when FLAG is Y (a second "CD FELL
      *> THROUGH" line would appear).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y-FLAG PIC X VALUE "Y".
       01  N-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7033-CB".
           DISPLAY "CA RESUMED".
           CALL "PB7033-CD" USING Y-FLAG.
           CALL "PB7033-CD" USING N-FLAG.
           DISPLAY "CA END".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "PB7033E1".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN-FILE.
       ERR-PARA.
           DISPLAY "CB DECLARATIVE".
           EXIT PROGRAM.
       END DECLARATIVES.
       CB-SEC SECTION.
       CB-PARA.
           DISPLAY "CB START".
           OPEN OUTPUT IN-FILE.
           MOVE "ONE.." TO IN-REC.
           WRITE IN-REC.
           CLOSE IN-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE.
           READ IN-FILE.
           DISPLAY "CB NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM PB7033-CB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CD.
       DATA DIVISION.
       LINKAGE SECTION.
       01  FLAG PIC X.
       PROCEDURE DIVISION USING FLAG.
       CD-PARA.
           IF FLAG = "Y"
               DISPLAY "CD EXIT"
               EXIT PROGRAM
           END-IF.
           DISPLAY "CD FELL THROUGH".
           EXIT PROGRAM.
       END PROGRAM PB7033-CD.
       END PROGRAM PB7033-CA.
