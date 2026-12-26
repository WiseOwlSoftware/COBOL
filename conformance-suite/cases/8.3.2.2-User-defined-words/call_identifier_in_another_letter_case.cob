      *>--- conformance-case
      *> id: call_identifier_in_another_letter_case
      *> rules: [GR-8.3.2.2-L5.2, 2014-GR-8.3.1.1.1-L5.2,
      *>    2002-GR-8.3.1.1.1-L5.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 (§2014:8.3.1.1.1, §2002:8.3.1.1.1): "When the
      *> COBOL call convention is implied or COBOL is specified in the
      *> CALL-CONVENTION compiler directive, the program-name is treated
      *> as a COBOL word that maps to the externalized name of the
      *> program". The first program-name is the content of a data item
      *> in lower case, the second the same word in upper case; the
      *> program is declared as SubPrgI.
      *> Fails if the content of an identifier is compared with the
      *> declared name character for character: NOT FOUND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(7) VALUE "subprgi".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL N
               ON EXCEPTION DISPLAY "NOT FOUND"
           END-CALL
           MOVE "SUBPRGI" TO N
           CALL N
               ON EXCEPTION DISPLAY "NOT FOUND"
           END-CALL
           STOP RUN.
       END PROGRAM MAINPRGI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SubPrgI.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "IN SUBPRGI"
           GOBACK.
       END PROGRAM SubPrgI.
