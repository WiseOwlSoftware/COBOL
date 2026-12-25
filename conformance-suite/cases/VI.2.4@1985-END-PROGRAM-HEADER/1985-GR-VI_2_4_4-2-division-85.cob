      *>--- conformance-case
      *> id: 1985-GR-VI_2_4_4-2-division-85
      *> rules: [1985-GR-VI.2.4.4-2]
      *> flag: {kind: syntax, at: [85], why: "the statement after the
      *>    header is read in the text"}
      *> control: 1985-GR-VI_2_3_3-2-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.2.4.4 GR2: "If the next source statement after the
      *> program terminated by the end program header is a COBOL
      *> statement, it must be the Identification Division header of a
      *> program to be compiled separately from that program terminated
      *> by the end program header." The marked division header, which
      *> is not that of the Identification Division, follows the end
      *> program header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQONE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ONE".
           CALL "SEQTWO".
           STOP RUN.
       END PROGRAM SEQONE.
<<     ENVIRONMENT DIVISION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQTWO.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "TWO".
           EXIT PROGRAM.
