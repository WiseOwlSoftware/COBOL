      *>--- conformance-case
      *> id: pb7243-validate-first-condition-when
      *> rules: [GR-14.9.28.4-17, GR-14.9.49.4-11, GR-14.9.50.4-6,
      *>    DOC-A.4.14-10, GR-14.6.13.1.6-T13.155,
      *>    GR-14.6.13.1.6-T13.157, DOC-A.4.14-7, GR-14.6.13.1.1-p6]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> The WHEN phrase of an exception-checking PERFORM statement
      *> (§2023:14.9.28.4 GR17; §2023:14.6.13.1.4 GR2) selects as a
      *> USE statement does, from the first exception condition the
      *> interrupted statement raised (§2023:14.9.49.4 GR11: "The
      *> exception condition that is used to determine which USE
      *> statement to select is the first one that occurs in the order
      *> of evaluation of the statement that causes the exception to
      *> exist"). Stage five of VALIDATE (§2023:14.9.50.4 GR6e) raises
      *> EC-VALIDATE-FORMAT, EC-VALIDATE-CONTENT and
      *> EC-VALIDATE-RELATION in that order, so one VALIDATE runs one
      *> WHEN phrase or one declarative at most, and then continues as
      *> if the condition had not been set to exist (GR6). (kb/Work
      *> PB7243)
      *> Run 1: format, content and relation; WHEN EC-VALIDATE runs
      *>   once, for format.
      *> Run 2: format, content and relation; no WHEN phrase names
      *>   format, so its declarative runs and WHEN EC-VALIDATE-CONTENT
      *>   does not.
      *> Run 3: content and relation, a WHEN phrase for each: only
      *>   content's runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7243W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  QTY       PIC 99.
           05  KIND      PIC X.
               88  VALUES "A" "B" ARE VALID.
           05  TAG       PIC X INVALID WHEN TAG = "X".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  USE FORMAT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 WHEN EC-VALIDATE"
           MOVE "XXCX" TO REC
           PERFORM
               VALIDATE REC
           WHEN EC-VALIDATE
               DISPLAY "  WHEN "
                   FUNCTION EXCEPTION-STATUS
           END-PERFORM
           DISPLAY "2 WHEN EC-VALIDATE-CONTENT"
           PERFORM
               VALIDATE REC
           WHEN EC-VALIDATE-CONTENT
               DISPLAY "  WHEN CONTENT"
           END-PERFORM
           DISPLAY "3 WHEN CONTENT, WHEN RELATION"
           MOVE "10CX" TO REC
           PERFORM
               VALIDATE REC
           WHEN EC-VALIDATE-CONTENT
               DISPLAY "  WHEN CONTENT"
           WHEN EC-VALIDATE-RELATION
               DISPLAY "  WHEN RELATION"
           END-PERFORM
           STOP RUN.
