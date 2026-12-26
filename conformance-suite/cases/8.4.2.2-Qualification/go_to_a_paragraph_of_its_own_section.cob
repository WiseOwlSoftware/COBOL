      *>--- conformance-case
      *> id: go_to_a_paragraph_of_its_own_section
      *> rules: [SR-8.4.2.2.1-6, 2014-SR-8.4.1.1-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 and §2014:8.4.1.1, rule 6: a name need not be
      *> qualified where "The name is a paragraph-name and the section
      *> containing the reference also contains the named paragraph."
      *> S-A and S-B each have a paragraph P1 and a GO TO P1 with no
      *> qualifier. Each GO TO goes to the P1 of its own section, past
      *> the paragraph that displays WRONG.
      *> A compiler whose GO TO looks in the whole program reports an
      *> ambiguous name, or goes to one of the two P1 from both
      *> sections. S-COUNT ends the run then, which would not end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTOWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S-MAIN SECTION.
       MAIN-P.
           PERFORM S-A
           PERFORM S-B
           DISPLAY "END"
           STOP RUN.
       S-A SECTION.
       A-START.
           ADD 1 TO S-COUNT
           IF S-COUNT > 2 STOP RUN END-IF
           GO TO P1.
       A-WRONG.
           DISPLAY "WRONG".
       P1.
           DISPLAY "P1 IN S-A".
       S-B SECTION.
       B-START.
           ADD 1 TO S-COUNT
           IF S-COUNT > 2 STOP RUN END-IF
           GO TO P1.
       B-WRONG.
           DISPLAY "WRONG".
       P1.
           DISPLAY "P1 IN S-B".
