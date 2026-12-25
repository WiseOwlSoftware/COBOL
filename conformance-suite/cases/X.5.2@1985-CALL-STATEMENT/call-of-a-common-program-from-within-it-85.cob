      *>--- conformance-case
      *> id: call-of-a-common-program-from-within-it-85
      *> rules: [1985-GR-X.5.2.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.4 GR4b: "includes the CALL statement, that common
      *> program is called unless the calling program is contained
      *> within that common program."
      *> Two programs are named CMTWICE: the common one contained in
      *> CMOUT, and a separately compiled one. The program CMSIDE of
      *> CMOUT is not contained in the common one, so its CALL reaches
      *> that one. CMDEEP is contained in the common one, so its CALL
      *> reaches the separately compiled one.
      *> A compiler without the exception calls the common program from
      *> CMDEEP again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMOUT.
       PROCEDURE DIVISION.
       M-P.
           CALL "CMSIDE".
           DISPLAY "END".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMSIDE.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "SIDE".
           CALL "CMTWICE".
           EXIT PROGRAM.
       END PROGRAM CMSIDE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTWICE IS COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TIMES-IN PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       C-P.
           ADD 1 TO TIMES-IN.
           IF TIMES-IN = 2
               DISPLAY "COMMON ONE ENTERED AGAIN"
               STOP RUN.
           DISPLAY "COMMON ONE".
           CALL "CMDEEP".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMDEEP.
       PROCEDURE DIVISION.
       D-P.
           DISPLAY "DEEP".
           CALL "CMTWICE".
           EXIT PROGRAM.
       END PROGRAM CMDEEP.
       END PROGRAM CMTWICE.
       END PROGRAM CMOUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTWICE.
       PROCEDURE DIVISION.
       T-P.
           DISPLAY "SEPARATE ONE".
           EXIT PROGRAM.
       END PROGRAM CMTWICE.
