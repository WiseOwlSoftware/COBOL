*>--- conformance-case
*> id: initialize_program_pointer
*> rules: [GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.9.20.4-6,
*>    2014-GR-14.9.19.3-4, 2014-GR-14.9.19.3-6, 2014-FMT-14.9.19.1]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> INITIALIZE of a program-pointer item executes an implicit SET ... TO the predefined address NULL,
      *> not a MOVE (§2002:14.8.19.3 GR4 and GR6). The item first receives the address of INITSUB through
      *> the program-address-identifier ADDRESS OF PROGRAM (§2002:8.4.2.12.3 GR1), so it is not NULL before
      *> the INITIALIZE and is NULL after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM "INITSUB".
           IF PP = NULL DISPLAY "BEFORE-NULL" ELSE DISPLAY "BEFORE-SET" END-IF.
           INITIALIZE PP.
           IF PP = NULL DISPLAY "AFTER-NULL" ELSE DISPLAY "AFTER-SET" END-IF.
           STOP RUN.
       END PROGRAM INITPP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITSUB.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM INITSUB.
