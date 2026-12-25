      *>--- conformance-case
      *> id: 1985-GR-VI_2_3_3-2-control-85
      *> rules: [1985-GR-VI.2.3.3-2, 1985-GR-VI.2.4.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.2.3.3 GR2: "All separately compiled source programs in
      *> a sequence of programs must be terminated by an end program
      *> header except for the last program in the sequence."
      *> §1985:VI.2.4.4 GR2: the next source statement after the end
      *> program header, if a COBOL statement, "must be the
      *> Identification Division header of a program to be compiled
      *> separately from that program terminated by the end program
      *> header".
      *> A sequence of two programs: the first has its end program
      *> header, and the header of the second follows it. Expected: each
      *> displays its line.
      *> The control of 1985-GR-VI_2_3_3-2-no-end-header-85,
      *> 1985-GR-VI_2_4_4-2-paragraph-85 and
      *> 1985-GR-VI_2_4_4-2-division-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQONE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ONE".
           CALL "SEQTWO".
           STOP RUN.
       END PROGRAM SEQONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQTWO.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "TWO".
           EXIT PROGRAM.
