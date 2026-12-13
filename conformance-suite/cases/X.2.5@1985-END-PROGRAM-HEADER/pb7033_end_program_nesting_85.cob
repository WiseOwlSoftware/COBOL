      *>--- conformance-case
      *> id: pb7033_end_program_nesting_85
      *> rules: [1985-SR-X.2.5.3-1, 1985-SR-X.2.5.3-2, 1985-SR-X.2.5.3-3,
      *>     1985-GR-X.2.5.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.2.5.3 SR1: the program-name of an end program header
      *> "must conform to the rules for forming a user-defined word";
      *> the names below carry hyphens and digits. SR2: it "must be
      *> identical to a program-name declared in a preceding PROGRAM-ID
      *> paragraph": each header names the program it closes. SR3: the
      *> PROGRAM-ID of PB7033-INNER stands between the PROGRAM-ID of
      *> PB7033-MID and PB7033-MID's end program header, so the header
      *> naming PB7033-INNER "must precede that referencing" PB7033-MID.
      *> §1985:X.2.5.4 GR2: "The end program header indicates the end of
      *> the specified COBOL source program": the statements after the
      *> header of a contained program belong to the program that
      *> contains it, so each program's last DISPLAY follows its CALL.
      *> Each leg fails if the compiler closes the wrong program at a
      *> header: an output line would come from the wrong program or a
      *> header would be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OUTER START".
           CALL "PB7033-MID".
           DISPLAY "OUTER END".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-MID.
       PROCEDURE DIVISION.
       MID-PARA.
           DISPLAY "MID START".
           CALL "PB7033-INNER".
           DISPLAY "MID END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-INNER.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM PB7033-INNER.
       END PROGRAM PB7033-MID.
       END PROGRAM PB7033-OUTER.
