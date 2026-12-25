      *>--- conformance-case
      *> id: 1985-GR-VI_2_3_3-2-middle-program-control-85
      *> rules: [1985-GR-VI.2.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.2.3.3 GR2: "All separately compiled source programs
      *> in a sequence of programs must be terminated by an end program
      *> header except for the last program in the sequence." The
      *> control of 1985-GR-VI_2_3_3-2-middle-program-85: the first two
      *> programs of three have their end program headers, the last has
      *> none. Each displays its line.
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
       PROGRAM-ID. SEQTWO.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "TWO".
           EXIT PROGRAM.
       END PROGRAM SEQTWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQTHR.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "THREE".
           EXIT PROGRAM.
