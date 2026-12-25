      *>--- conformance-case
      *> id: outermost-program-called-by-a-function
      *> rules: [2002-SR-8.4.5.2-3, 2014-SR-8.4.5.2-3, SR-8.4.6.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.3 SR3 (§2002:8.4.5.2 SR3, §2014:8.4.5.2 SR3): "If
      *> the program-name is that of an outermost program, that
      *> program-name may be referenced by statements included in any
      *> source element in the run unit."
      *> The CALL statement stands in a user-defined function, and
      *> PNFNSB is an outermost program that follows the function in
      *> the compilation group. Fails if the name in a CALL statement
      *> of a function is looked for in the function alone.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PNFNFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
       MAIN-PARA.
           CALL "PNFNSB"
           MOVE "R" TO L-R
           GOBACK.
       END FUNCTION PNFNFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNFNMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PNFNFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE PNFNFN TO W
           DISPLAY "W=" W
           STOP RUN.
       END PROGRAM PNFNMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNFNSB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM PNFNSB.
