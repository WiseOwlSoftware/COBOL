      *>--- conformance-case
      *> id: 1985-GR-VI_2_3_3-2-middle-program-85
      *> rules: [1985-GR-VI.2.3.3-2]
      *> flag: {kind: syntax, at: [85], why: "the text of the sequence
      *>    shows it", conflict: "SEQTWO has no end program header, and
      *>    the Identification Division of SEQTHR begins"}
      *> control: 1985-GR-VI_2_3_3-2-middle-program-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.2.3.3 GR2: "All separately compiled source programs
      *> in a sequence of programs must be terminated by an end program
      *> header except for the last program in the sequence." The
      *> second program of three has no end program header: the marks
      *> stand at the program that lacks it and where the third program
      *> begins. Fails when a compiler checks only the first program of
      *> the sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQONE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ONE".
           CALL "SEQTWO".
           CALL "SEQTHR".
           STOP RUN.
       END PROGRAM SEQONE.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. SEQTWO.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "TWO".
           EXIT PROGRAM.
<<     IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQTHR.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "THREE".
           EXIT PROGRAM.
