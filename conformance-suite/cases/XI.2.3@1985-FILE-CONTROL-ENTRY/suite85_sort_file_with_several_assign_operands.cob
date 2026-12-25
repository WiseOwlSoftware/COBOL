      *>--- conformance-case
      *> id: suite85_sort_file_with_several_assign_operands
      *> rules: [1985-FMT-XI.2.3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.2: SELECT file-name-1 ASSIGN TO
      *> {implementor-name-1 | literal-1} ... : the ellipsis permits
      *> several operands. The word TO is not underlined, so it may be
      *> left out. SF has two literals and no TO, and it is sorted: 1,
      *> 2, 3. A compiler that takes one operand alone, or asks for the
      *> word TO, does not translate the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85SAS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN "s85sas1.tmp" "s85sas2.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-REC.
           02  S-KEY PIC 9.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE 3 TO S-KEY.
           RELEASE S-REC.
           MOVE 1 TO S-KEY.
           RELEASE S-REC.
           MOVE 2 TO S-KEY.
           RELEASE S-REC.
       OUT-S SECTION.
       OUT-P.
           RETURN SF AT END DISPLAY "NO RECORD".
           DISPLAY S-REC.
           RETURN SF AT END DISPLAY "NO RECORD".
           DISPLAY S-REC.
           RETURN SF AT END DISPLAY "NO RECORD".
           DISPLAY S-REC.
