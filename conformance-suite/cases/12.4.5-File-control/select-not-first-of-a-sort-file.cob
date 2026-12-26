      *>--- conformance-case
      *> id: select-not-first-of-a-sort-file
      *> rules: [SR-12.4.5.2-1, 2014-SR-12.4.4.2-1, 2002-SR-12.3.4.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select-not-first-of-a-sort-file-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR1, ALL FORMATS (§2014:12.4.4.2 SR1,
      *> §2002:12.3.4.2 SR1): "The SELECT clause shall be specified
      *> first in the file control entry." SRT has a sort-merge file
      *> description entry, so its entry is of format 4; it opens with
      *> the ASSIGN clause. l1c11-select-not-first is a file with an FD
      *> entry.
      *> Fails if the rule is asked of the other formats only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELNFSD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         ASSIGN TO "SELNFSD.TMP" SELECT SRT.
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
