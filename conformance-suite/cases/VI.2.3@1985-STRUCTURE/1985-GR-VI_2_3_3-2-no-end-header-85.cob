      *>--- conformance-case
      *> id: 1985-GR-VI_2_3_3-2-no-end-header-85
      *> rules: [1985-GR-VI.2.3.3-2]
      *> flag: {kind: syntax, at: [85], why: "the text of the sequence
      *>    shows it", conflict: "SEQONE has no end program header, and
      *>    the Identification Division of SEQTWO begins"}
      *> control: 1985-GR-VI_2_3_3-2-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.2.3.3 GR2: "All separately compiled source programs in
      *> a sequence of programs must be terminated by an end program
      *> header except for the last program in the sequence." The first
      *> program of two has no end program header: the marks stand at
      *> the program that lacks it and where the second program begins.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. SEQONE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ONE".
           CALL "SEQTWO".
           STOP RUN.
<<     IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQTWO.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "TWO".
           EXIT PROGRAM.
