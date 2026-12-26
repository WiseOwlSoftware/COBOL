      *>--- conformance-case
      *> id: select-not-first-of-a-sort-file-control
      *> rules: [SR-12.4.5.2-1, 2014-SR-12.4.4.2-1, 2002-SR-12.3.4.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of select-not-first-of-a-sort-file: the entry
      *> opens with its SELECT clause. The SORT returns 1 before 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELNFSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "SELNFSD.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC 9.
       WORKING-STORAGE SECTION.
       01  RESULT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SRT ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "SORTED " RESULT
           STOP RUN.
       IN-P.
           MOVE 2 TO SRT-REC
           RELEASE SRT-REC
           MOVE 1 TO SRT-REC
           RELEASE SRT-REC.
       OUT-P.
           RETURN SRT AT END MOVE 0 TO SRT-REC END-RETURN
           MOVE SRT-REC TO RESULT (1:1)
           RETURN SRT AT END MOVE 0 TO SRT-REC END-RETURN
           MOVE SRT-REC TO RESULT (2:1).
