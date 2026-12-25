      *>--- conformance-case
      *> id: r85_perform_range_reaches_another_program_by_call
      *> rules: [1985-GR-VI.6.21.4-13, 1985-GR-VI.6.21.4-11, 1985-GR-X.5.4.4-2, 1985-GR-VI.6.21.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR13: "Procedure-name-1 and procedure-name-2
      *> must not name sections or paragraphs in any other program in
      *> the run unit, irrespective of whether or not the other program
      *> contains or is contained within the program which includes the
      *> PERFORM statement." Then: "Statements in other programs in the
      *> run unit may only be obeyed as a result of executing a PERFORM
      *> statement, if the range of that PERFORM statement includes
      *> CALL and EXIT PROGRAM statements."
      *> Both programs hold paragraphs P1 and P2. Each PERFORM executes
      *> the paragraph of its own program, and the range of the outer
      *> PERFORM P1 THRU P2 reaches the inner statements through its
      *> CALL alone: the inner EXIT PROGRAM returns into the range,
      *> whose P2 then runs. A name bound across programs shows the
      *> wrong word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       M.
           PERFORM P1 THRU P2 2 TIMES.
           IF N = 2 DISPLAY "P2 RAN TWICE".
           STOP RUN.
       P1.
           DISPLAY "OUTER P1".
           CALL "OWN85PC1".
       P2.
           ADD 1 TO N.
           DISPLAY "OUTER P2".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85PC1.
       PROCEDURE DIVISION.
       M.
           PERFORM P2.
           PERFORM P1.
           EXIT PROGRAM.
       P1.
           DISPLAY "INNER P1".
       P2.
           DISPLAY "INNER P2".
       END PROGRAM OWN85PC1.
       END PROGRAM OWN85PC.
