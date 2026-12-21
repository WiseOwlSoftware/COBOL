      *>--- conformance-case
      *> id: 2002-GR-8_4_2_12_3-2-2
      *> rules: [2002-GR-8.4.2.12.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.12.3 GR2 (Program-address-identifier). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.4.2.12.3 GR2: for a COBOL program the address is that of
      *> the OUTERMOST program identified by the externalized program-name.
      *> HOLDER contains a program SUBX; a separate outermost program SUBX
      *> follows. MAINP is a different outermost program, in which the
      *> contained SUBX of HOLDER is not in scope, so ADDRESS OF PROGRAM
      *> "SUBX" there is the address of the outermost SUBX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "SUBX"
           CALL PP
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HOLDER.
       PROCEDURE DIVISION.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       PROCEDURE DIVISION.
           DISPLAY "CONTAINED"
           GOBACK.
       END PROGRAM SUBX.
       END PROGRAM HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       PROCEDURE DIVISION.
           DISPLAY "OUTERMOST"
           GOBACK.
       END PROGRAM SUBX.
